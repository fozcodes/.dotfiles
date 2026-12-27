#!/usr/bin/env bash
# Evaluates each generic configuration and checks how links and machine.toml
# behave. Builds nothing and activates nothing.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
TEST_DIR="$(cd -- "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$TEST_DIR"' EXIT
export NIX_CONFIG="${NIX_CONFIG:+$NIX_CONFIG
}extra-experimental-features = nix-command flakes"
PATH="$PATH:/nix/var/nix/profiles/default/bin"
export DOTFILES_NIX_ROOT="$TEST_DIR/dotfiles" USER=example

fail() { printf '%s\n' "$1" >&2; exit 1; }
evaluate() {
  nix eval --impure --no-write-lock-file "path:$ROOT/nix#homeConfigurations.$1" "${@:2}"
}
expect_failure() {
  local expected="$1"; shift
  if evaluate "$@" > "$TEST_DIR/output" 2>&1; then fail "Must fail: $expected"; fi
  grep -Fq -- "$expected" "$TEST_DIR/output" || { cat "$TEST_DIR/output" >&2; fail "Missing message: $expected"; }
}
managed_paths() {
  evaluate "$1" --json --apply 'c: { inherit (c.config.dotfiles) live private; }' | tr -d '[]{}"' | tr ',' '\n' | sed 's/^live://; s/^private://' | sed '/^$/d'
}

# Use the committed files only, as in a new clone. Private files are absent.
mkdir "$DOTFILES_NIX_ROOT"
git -C "$ROOT" ls-files -z | (cd "$ROOT" && xargs -0 tar -cf - ) | tar -xf - -C "$DOTFILES_NIX_ROOT"

for configuration in mac-workstation linux-workstation linux-server; do
  evaluate "$configuration" --raw --apply 'c: c.activationPackage.drvPath' > /dev/null 2> "$TEST_DIR/output" \
    || { cat "$TEST_DIR/output" >&2; fail "$configuration does not evaluate."; }
  grep -Fq 'private file gitconfig.private is missing' "$TEST_DIR/output" || fail 'A missing private file must give a warning.'
  duplicates="$(managed_paths "$configuration" 2>/dev/null | sort | uniq -d)"
  [[ -z "$duplicates" ]] || fail "Paths listed more than once: $duplicates"
done
if managed_paths linux-workstation 2>/dev/null | grep -q '^Library/'; then fail 'Linux must not link Library/ paths.'; fi
managed_paths mac-workstation 2>/dev/null | grep -q '^Library/' || fail 'macOS must link the LaunchAgent.'
managed_paths linux-workstation 2>/dev/null | grep -Fxq 'config/ghostty' || fail 'A workstation must get terminal configuration.'
if managed_paths linux-server 2>/dev/null | grep -Fxq 'config/ghostty'; then fail 'A server must not get terminal configuration.'; fi
managed_paths linux-server 2>/dev/null | grep -Fxq 'tmux.conf' || fail 'A server must get tmux configuration.'


mv "$DOTFILES_NIX_ROOT/tmux.conf" "$TEST_DIR/"
expect_failure 'managed path tmux.conf is missing' mac-workstation --raw --apply 'c: c.activationPackage.drvPath'
mv "$TEST_DIR/tmux.conf" "$DOTFILES_NIX_ROOT/"
mv "$DOTFILES_NIX_ROOT/pi/agent/settings.shared.json" "$TEST_DIR/"
expect_failure 'pi/agent/settings.shared.json are missing' mac-workstation --raw --apply 'c: c.activationPackage.drvPath'
mv "$TEST_DIR/settings.shared.json" "$DOTFILES_NIX_ROOT/pi/agent/"

expect_failure 'machine.toml is missing' current --raw --apply 'c: c.activationPackage.drvPath'
machine() { printf '%s\n' "$1" > "$DOTFILES_NIX_ROOT/machine.toml"; }
machine 'features = []'
expect_failure 'machine.use' current --raw --apply 'c: c.config.machine.use'
machine 'use = "other"'
expect_failure 'machine.use' current --raw --apply 'c: c.config.machine.use'
machine $'use = "workstation"\nunknown = true'
expect_failure 'machine.unknown' current --raw --apply 'c: c.activationPackage.drvPath'
machine $'use = "workstation"\nfeatures = ["unknown"]'
expect_failure 'machine.features' current --raw --apply 'c: c.config.machine.features'
cp "$ROOT/machine.example.toml" "$DOTFILES_NIX_ROOT/machine.toml"
evaluate current --raw --apply 'c: c.activationPackage.drvPath' > /dev/null 2>&1 || fail 'machine.example.toml must be valid.'
if [[ "$(uname -s)" == Darwin ]]; then
  enabled() { evaluate "$1" --json --apply 'c: c.config.launchd.agents ? bluetooth-sleep' 2>/dev/null; }
  [[ "$(enabled current)" == false ]] || fail 'An optional module must stay off without its feature.'
  [[ "$(enabled mac-workstation)" == true ]] || fail 'A feature must turn on its module.'
  machine $'use = "workstation"\ncompanyApps = ["slack"]'
  has_slack() { evaluate "$1" --json --apply 'c: builtins.any (p: (p.pname or "") == "slack") c.config.home.packages' 2>/dev/null; }
  [[ "$(has_slack mac-workstation)" == true ]] || fail 'Nix must install Slack by default.'
  [[ "$(has_slack current)" == false ]] || fail 'Nix must not install a company app.'
fi

printf 'Configuration tests passed.\n'
