#!/usr/bin/env bash
# This script tests the Homebrew installer without installing software.
set -euo pipefail

SOURCE_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
TEST_DIR="$(cd -- "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$TEST_DIR"' EXIT
export TEST_DIR HOME="$TEST_DIR/home" TMPDIR="$TEST_DIR/tmp"
export PATH="$TEST_DIR/bin:/usr/bin:/bin"
mkdir -p "$HOME" "$TMPDIR" "$TEST_DIR/bin" "$TEST_DIR/dotfiles/packages"
cp "$SOURCE_ROOT/packages/install-homebrew-apps.sh" "$TEST_DIR/dotfiles/packages/"
printf 'cask "shared-app"\n' > "$TEST_DIR/dotfiles/packages/Brewfile"

cat > "$TEST_DIR/bin/uname" <<'MOCK'
#!/bin/sh
case "$1" in -s) echo Darwin ;; -m) echo x86_64 ;; esac
MOCK
cat > "$TEST_DIR/bin/nix" <<'MOCK'
#!/bin/sh
[ ! -e "$TEST_DIR/nix-fails" ] || exit 1
printf 'cask "extra-app"\n'
MOCK
cat > "$TEST_DIR/bin/brew" <<'MOCK'
#!/bin/sh
case "$1" in
  shellenv) echo ':' ;;
  bundle)
    [ "$HOMEBREW_NO_AUTO_UPDATE" = 1 ] && [ "$HOMEBREW_NO_INSTALL_CLEANUP" = 1 ] && [ "$HOMEBREW_NO_AUTOREMOVE" = 1 ] || exit 1
    printf '%s\n' "$@" > "$TEST_DIR/arguments"
    for argument in "$@"; do
      case "$argument" in --file=*) cp "${argument#--file=}" "$TEST_DIR/used-brewfile" ;; esac
    done ;;
esac
MOCK
chmod +x "$TEST_DIR/bin/"*

fail() { printf '%s\n' "$1" >&2; exit 1; }
bash "$TEST_DIR/dotfiles/packages/install-homebrew-apps.sh"
grep -Fxq 'cask "shared-app"' "$TEST_DIR/used-brewfile" || fail 'The shared app must remain in the Brewfile.'
grep -Fxq 'cask "extra-app"' "$TEST_DIR/used-brewfile" || fail 'The extra app must be in the Brewfile.'
grep -Fxq -- '--no-upgrade' "$TEST_DIR/arguments" || fail 'The installer must not upgrade apps.'
[[ "$(find "$TMPDIR" -mindepth 1 -print | wc -l | tr -d ' ')" == 0 ]] || fail 'The temporary Brewfile must be removed.'
rm "$TEST_DIR/arguments"
touch "$TEST_DIR/nix-fails"
if bash "$TEST_DIR/dotfiles/packages/install-homebrew-apps.sh"; then fail 'An invalid configuration must stop the installer.'; fi
[[ ! -e "$TEST_DIR/arguments" ]] || fail 'The installer must not call brew bundle after a Nix error.'

printf 'The tests of the Homebrew installer passed.\n'
