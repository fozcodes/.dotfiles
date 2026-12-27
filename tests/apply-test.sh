#!/usr/bin/env bash
# This script tests apply.sh. It uses a false nix command and a false generation.
set -euo pipefail

SOURCE_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
TEST_DIR="$(cd -- "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$TEST_DIR"' EXIT
export HOME="$TEST_DIR/home" TEST_DIR
export PATH="$TEST_DIR/bin:/usr/bin:/bin"
ROOT="$TEST_DIR/dotfiles"
FILES="$TEST_DIR/generation/home-files"
mkdir -p "$HOME/.config" "$TEST_DIR/bin" "$ROOT" "$FILES/.config" "$FILES/Library/LaunchAgents"
cp "$SOURCE_ROOT/apply.sh" "$ROOT/"

managed=(.vimrc .config/example-directory "Library/LaunchAgents/name with spaces.plist")
# Home Manager makes two links for each file. The second link points to the repository.
mkdir -p "$TEST_DIR/store" "$ROOT/config/example-directory/nested" "$ROOT/Library/LaunchAgents"
for path in "${managed[@]}"; do
  source="$ROOT/${path#.}"
  [[ -e "$source" ]] || printf 'content\n' > "$source"
  ln -s "$source" "$TEST_DIR/store/${path//\//-}"
  ln -s "$TEST_DIR/store/${path//\//-}" "$FILES/$path"
done

cat > "$TEST_DIR/bin/nix" <<'MOCK'
#!/bin/sh
if [ "$1" = --extra-experimental-features ]; then
  root=$(dirname "$(dirname "$0")")
  if [ -f "$root/sandbox-off" ]; then echo false; else echo true; fi
  exit
fi
if [ "$1" = eval ]; then printf '.app/settings.json'; exit; fi
printf '%s\n' "$@" > "$TEST_DIR/nix-arguments"
printf '%s\n' "$TEST_DIR/generation"
MOCK
cat > "$TEST_DIR/bin/nix-env" <<'MOCK'
#!/bin/sh
printf '%s\n' "$*" > "$TEST_DIR/recorded"
MOCK
chmod +x "$TEST_DIR/bin/nix-env"
cat > "$TEST_DIR/generation/activate" <<'MOCK'
#!/bin/sh
[ -e "$TEST_DIR/recorded" ] || exit 1
printf '%s\n' "$*" > "$TEST_DIR/arguments"
printf '%s\n' "$DOTFILES_ROOT" > "$TEST_DIR/root"
printf '%s\n' "$NIX_CONFIG" > "$TEST_DIR/nix-config"
MOCK
chmod +x "$TEST_DIR/bin/nix" "$TEST_DIR/generation/activate"

fail() { printf '%s\n' "$1" >&2; exit 1; }
expect_refusal() {
  local reason="$1"; shift
  if bash "$ROOT/apply.sh" "$@" > "$TEST_DIR/output" 2>&1; then fail "Must refuse: $reason"; fi
  [[ ! -e "$TEST_DIR/arguments" ]] || fail "Must not activate: $reason"
}

expect_refusal 'missing machine.toml'
grep -q 'machine.example.toml' "$TEST_DIR/output"
printf 'use = "workstation"\n' > "$ROOT/machine.toml"
expect_refusal 'unknown argument' work-mac

touch "$TEST_DIR/sandbox-off"
expect_refusal 'sandbox disabled without confirmation' --check
grep -q 'Continue without the sandbox' "$TEST_DIR/output"
printf 'n\n' | expect_refusal 'sandbox disabled and declined' --check
grep -Fq 'README.md#enable-the-nix-build-sandbox' "$TEST_DIR/output"
printf 'y\n' | bash "$ROOT/apply.sh" --check > "$TEST_DIR/output" 2>&1
[[ ! -e "$TEST_DIR/recorded" ]] || fail 'Confirmation with --check must not activate.'
rm "$TEST_DIR/sandbox-off"

# Each of these items at a managed path must stop apply.sh: a file, a folder, a link to
# the repository, and a link to a missing file.
for path in "${managed[@]}"; do
  target="$HOME/$path"
  mkdir -p "$(dirname "$target")"
  for kind in file directory link broken-link; do
    case "$kind" in
      file) touch "$target" ;;
      directory) mkdir "$target" ;;
      link) ln -s "$ROOT/apply.sh" "$target" ;;
      broken-link) ln -s "$TEST_DIR/missing" "$target" ;;
    esac
    expect_refusal "$kind at $path"
    grep -Fq "Home Manager did not make this file: $target" "$TEST_DIR/output"
    rm -r "$target"
  done
done

# These are the types of link that rcm made: a link to a file, a folder of links, and a
# link to a file that the repository no longer has.
old_directory="$HOME/.config/example-directory"
make_old_links() {
  mkdir -p "$old_directory/nested" "$HOME/.app"
  ln -s "$ROOT/vimrc" "$HOME/.vimrc"
  ln -s "$ROOT/config/example-directory/nested/deleted" "$old_directory/nested/deleted"
  ln -s "$ROOT/app/settings.json" "$HOME/.app/settings.json"
}
make_old_links
expect_refusal 'old links without the option'
grep -q -- '--replace-old-links' "$TEST_DIR/output"
[[ -L "$HOME/.vimrc" ]] || fail 'Must not move links without the option.'
printf 'local\n' > "$old_directory/local-file"
expect_refusal 'a local file between old links' --replace-old-links
[[ -L "$HOME/.vimrc" && -f "$old_directory/local-file" ]] || fail 'A refused run must move nothing.'
rm "$old_directory/local-file"
bash "$ROOT/apply.sh" --replace-old-links > "$TEST_DIR/output"
for path in .vimrc .config/example-directory .app/settings.json; do
  [[ ! -e "$HOME/$path" && ! -L "$HOME/$path" ]] || fail "Must move the old link: $path"
done
[[ "$(find "$HOME/.local/state/dotfiles" -type l | wc -l | tr -d ' ')" == 3 ]] || fail 'Must keep the old links.'
[[ -e "$TEST_DIR/arguments" ]] || fail 'Must apply after it moves the old links.'
rm "$TEST_DIR/arguments" "$TEST_DIR/recorded"

bash "$ROOT/apply.sh" --check > "$TEST_DIR/output"
[[ ! -e "$TEST_DIR/arguments" && ! -e "$TEST_DIR/recorded" ]] || fail '--check must not record or activate.'

# A link from an earlier generation must not stop apply.sh.
for path in "${managed[@]}"; do ln -s "/nix/store/example-home-manager-files/$path" "$HOME/$path"; done
bash "$ROOT/apply.sh"
[[ "$(< "$TEST_DIR/root")" == "$ROOT" ]]
[[ "$(< "$TEST_DIR/recorded")" == "--profile $HOME/.local/state/nix/profiles/home-manager --set $TEST_DIR/generation" ]] \
  || fail 'Must record the generation.'
grep -Fxq "git+file://$ROOT#homeConfigurations.current.activationPackage" "$TEST_DIR/nix-arguments"
grep -Fxq -- '--impure' "$TEST_DIR/nix-arguments"
grep -Fq 'extra-experimental-features = nix-command flakes' "$TEST_DIR/nix-config"

printf 'The tests of apply.sh passed.\n'
