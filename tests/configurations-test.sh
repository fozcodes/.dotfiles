#!/usr/bin/env bash
# This script makes sure that Nix accepts each example configuration. It also tests the
# links and machine.toml. It does not build or apply a configuration.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
TEST_DIR="$(cd -- "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$TEST_DIR"' EXIT
export NIX_CONFIG="${NIX_CONFIG:+$NIX_CONFIG
}extra-experimental-features = nix-command flakes"
PATH="$PATH:/nix/var/nix/profiles/default/bin"
export DOTFILES_ROOT="$TEST_DIR/dotfiles" USER=example

fail() { printf '%s\n' "$1" >&2; exit 1; }
evaluate() {
  nix eval --impure --no-write-lock-file "path:$TEST_DIR/flake#homeConfigurations.$1" "${@:2}"
}
expect_failure() {
  local expected="$1"; shift
  if evaluate "$@" > "$TEST_DIR/output" 2>&1; then fail "Must fail: $expected"; fi
  grep -Fq -- "$expected" "$TEST_DIR/output" || { cat "$TEST_DIR/output" >&2; fail "Missing message: $expected"; }
}
# This function prints the home path, a tab, and the file of each link.
links() {
  evaluate "$1" --raw --apply 'c: let inherit (builtins) attrNames concatMap concatStringsSep; in
    concatStringsSep "\n" (concatMap (links: concatMap (program: map (home:
      "${home}\tprograms/${program}/${links.${program}.${home}}") (attrNames links.${program})) (attrNames links))
    [ c.config.dotfiles.links c.config.dotfiles.privateLinks ])' 2>/dev/null
}
has_link() { links "$1" | cut -f1 | grep -Fxq "$2"; }

# Copy only the files that Git tracks. A new clone has the same files.
mkdir "$DOTFILES_ROOT"
git -C "$ROOT" ls-files -z | (cd "$ROOT" && xargs -0 tar -cf - ) | tar -xf - -C "$DOTFILES_ROOT"
# The tests change the first copy. Nix reads this second copy, which does not change.
cp -R "$DOTFILES_ROOT" "$TEST_DIR/flake"

for configuration in mac-workstation linux-workstation linux-server; do
  evaluate "$configuration" --raw --apply 'c: c.activationPackage.drvPath' > /dev/null 2> "$TEST_DIR/output" \
    || { cat "$TEST_DIR/output" >&2; fail "$configuration is not correct."; }
  grep -Fq 'private file programs/git/gitconfig.private is missing' "$TEST_DIR/output" || fail 'A missing private file must give a warning.'
  duplicates="$(links "$configuration" | cut -f1 | sort | uniq -d)"
  [[ -z "$duplicates" ]] || fail "Home paths with more than one file: $duplicates"
done
if links linux-workstation | grep -q '^Library/'; then fail 'Linux must not link Library/ paths.'; fi
links mac-workstation | grep -q '^Library/' || fail 'macOS must link the LaunchAgent.'
has_link linux-workstation .config/ghostty || fail 'A workstation must get terminal configuration.'
if has_link linux-server .config/ghostty; then fail 'A server must not get terminal configuration.'; fi
has_link linux-server .tmux.conf || fail 'A server must get tmux configuration.'
if links mac-workstation | grep -E 'test\.ts$'; then fail 'Tests must not be linked.'; fi

# Git must have a submodule for each path in .gitmodules.
while read -r _ path; do
  git -C "$ROOT" ls-files -s -- "$path" | grep -q '^160000' || fail "The submodule $path is missing."
done < <(git -C "$ROOT" config -f .gitmodules --get-regexp 'submodule\..*\.path')

# Each folder in programs/ must be in one list in computers/.
for program in "$ROOT"/programs/*/; do
  program="$(basename "$program")"
  [[ "$(cat "$ROOT"/computers/*.nix | grep -cFx "    ../programs/$program")" == 1 ]] || fail "computers/ must list $program once."
done

mv "$DOTFILES_ROOT/programs/tmux/tmux.conf" "$TEST_DIR/"
expect_failure 'programs/tmux/tmux.conf is missing' mac-workstation --raw --apply 'c: c.activationPackage.drvPath'
mv "$TEST_DIR/tmux.conf" "$DOTFILES_ROOT/programs/tmux/"
mv "$DOTFILES_ROOT/programs/pi/settings.shared.json" "$TEST_DIR/"
expect_failure 'programs/pi/settings.shared.json is missing' mac-workstation --raw --apply 'c: c.activationPackage.drvPath'
mv "$TEST_DIR/settings.shared.json" "$DOTFILES_ROOT/programs/pi/"

expect_failure 'The file machine.toml is missing' current --raw --apply 'c: c.activationPackage.drvPath'
machine() { printf '%s\n' "$1" > "$DOTFILES_ROOT/machine.toml"; }
machine 'features = []'
expect_failure 'machine.use' current --raw --apply 'c: c.config.machine.use'
machine 'use = "other"'
expect_failure 'machine.use' current --raw --apply 'c: c.config.machine.use'
machine $'use = "workstation"\nunknown = true'
expect_failure 'machine.unknown' current --raw --apply 'c: c.activationPackage.drvPath'
machine $'use = "workstation"\nfeatures = ["unknown"]'
expect_failure 'machine.features' current --raw --apply 'c: c.config.machine.features'
cp "$ROOT/machine.example.toml" "$DOTFILES_ROOT/machine.toml"
evaluate current --raw --apply 'c: c.activationPackage.drvPath' > /dev/null 2>&1 || fail 'machine.example.toml must be valid.'
if [[ "$(uname -s)" == Darwin ]]; then
  enabled() { evaluate "$1" --json --apply 'c: c.config.launchd.agents ? bluetooth-sleep' 2>/dev/null; }
  [[ "$(enabled current)" == false ]] || fail 'An optional module must stay off without its feature.'
  [[ "$(enabled mac-workstation)" == true ]] || fail 'A feature must turn on its module.'
  machine $'use = "workstation"\ncompanyApps = ["slack"]'
  has_slack() { evaluate "$1" --json --apply 'c: builtins.any (p: (p.pname or "") == "slack") c.config.home.packages' 2>/dev/null; }
  [[ "$(has_slack mac-workstation)" == true ]] || fail 'Nix must install Slack by default.'
  [[ "$(has_slack current)" == false ]] || fail 'Nix must not install a company app.'
  machine $'use = "workstation"\ncompanyApps = ["slack"]\nextraNixApps = ["slack"]'
  [[ "$(has_slack current)" == false ]] || fail 'A company app must stay excluded when it is also an extra app.'
  machine $'use = "workstation"\nextraNixApps = ["hello"]\nextraBrewCasks = ["example", "example/tap/app"]'
  has_hello() { evaluate "$1" --json --apply 'c: builtins.any (p: (p.pname or "") == "hello") c.config.home.packages' 2>/dev/null; }
  [[ "$(has_hello current)" == true ]] || fail 'Nix must install a selected extra package.'
  [[ "$(has_hello mac-workstation)" == false ]] || fail 'An extra package must not affect another computer.'
  [[ "$(evaluate current --json --apply 'c: c.config.machine.extraBrewCasks')" == '["example","example/tap/app"]' ]] || fail 'Nix must keep the selected casks.'
  machine $'use = "workstation"\nextraNixApps = ["not-a-real-package-name"]'
  expect_failure 'machine.extraNixApps' current --json --apply 'c: c.config.machine.extraNixApps'
  machine $'use = "workstation"\nextraBrewCasks = ["bad\\\"name"]'
  expect_failure 'machine.extraBrewCasks' current --json --apply 'c: c.config.machine.extraBrewCasks'
fi

printf 'The tests of the configuration passed.\n'
