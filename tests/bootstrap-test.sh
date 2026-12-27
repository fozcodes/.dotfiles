#!/usr/bin/env bash
# This script tests bootstrap.sh. It uses false commands and does not install software.
set -euo pipefail

SOURCE_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT
export HOME="$TEST_DIR/home" TEST_DIR NIX_PROFILE_SCRIPT="$TEST_DIR/no-profile"
export PATH="$TEST_DIR/bin:/usr/bin:/bin"
ROOT="$TEST_DIR/dotfiles"
mkdir -p "$HOME" "$TEST_DIR/bin" "$ROOT"
cp "$SOURCE_ROOT/bootstrap.sh" "$SOURCE_ROOT/machine.example.toml" "$ROOT/"

fail() { printf '%s\n' "$1" >&2; exit 1; }
command_file() { cat > "$1"; chmod +x "$1"; }
run() { bash "$ROOT/bootstrap.sh" > "$TEST_DIR/output" 2>&1; }
command_file "$ROOT/apply.sh" <<< $'#!/bin/sh\ncommand -v nix > /dev/null || exit 1\ntouch "$TEST_DIR/applied"'
command_file "$TEST_DIR/bin/git" <<< $'#!/bin/sh\nprintf "%s\\n" "$*" > "$TEST_DIR/git-arguments"'
command_file "$TEST_DIR/bin/uname" <<< $'#!/bin/sh\necho "${TEST_OS:-Darwin}"'
command_file "$TEST_DIR/bin/curl" <<'MOCK'
#!/bin/sh
while [ "$1" != --output ]; do shift; done
cat > "$2" <<'INSTALLER'
printf '%s\n' "$*" > "$TEST_DIR/installer-arguments"
cat > "$TEST_DIR/bin/nix" <<'NIX'
#!/bin/sh
root=$(dirname "$(dirname "$0")")
case "$5" in
  sandbox) if [ -e "$root/sandbox-enabled" ]; then echo true; else echo false; fi ;;
  sandbox-fallback) if [ -e "$root/sandbox-enabled" ]; then echo false; else echo true; fi ;;
esac
NIX
chmod +x "$TEST_DIR/bin/nix"
INSTALLER
MOCK
command_file "$TEST_DIR/bin/sudo" <<'MOCK'
#!/bin/sh
case "$1" in
  tee) cat >> "$TEST_DIR/nix.conf"; touch "$TEST_DIR/sandbox-enabled" ;;
  launchctl|systemctl)
    printf '%s\n' "$*" >> "$TEST_DIR/restarts"
    [ ! -e "$TEST_DIR/restart-fails" ] ;;
esac
MOCK

if TEST_OS=Other run; then fail 'Must refuse another operating system.'; fi
[[ ! -e "$ROOT/machine.toml" ]] || fail 'A refused run must not create machine.toml.'

run
cmp "$ROOT/machine.toml" "$ROOT/machine.example.toml"
[[ ! -e "$TEST_DIR/applied" && ! -e "$TEST_DIR/installer-arguments" ]] || fail 'The first run must only create machine.toml.'

printf 'edited\n' > "$ROOT/machine.toml"
run
[[ "$(< "$TEST_DIR/installer-arguments")" == --daemon ]]
grep -q 'submodule update --init' "$TEST_DIR/git-arguments"
[[ -e "$TEST_DIR/applied" ]] || fail 'The second run must apply the configuration.'
grep -qx 'sandbox = true' "$TEST_DIR/nix.conf"
grep -qx 'sandbox-fallback = false' "$TEST_DIR/nix.conf"
grep -qx 'launchctl kickstart -k system/org.nixos.nix-daemon' "$TEST_DIR/restarts"
[[ "$(< "$ROOT/machine.toml")" == edited ]] || fail 'Must keep machine.toml.'

rm "$TEST_DIR/installer-arguments" "$TEST_DIR/applied"
TEST_OS=Linux run
[[ ! -e "$TEST_DIR/installer-arguments" ]] || fail 'Must not install Nix again.'
[[ -e "$TEST_DIR/applied" ]]
[[ "$(wc -l < "$TEST_DIR/restarts" | tr -d ' ')" == 1 ]] || fail 'An unchanged configuration must not restart the daemon.'

rm "$TEST_DIR/sandbox-enabled" "$TEST_DIR/applied"
touch "$TEST_DIR/restart-fails"
if TEST_OS=Linux run; then fail 'A failed restart must stop setup.'; fi
[[ ! -e "$TEST_DIR/applied" ]] || fail 'A failed restart must not apply.'
grep -qx 'systemctl restart nix-daemon.service' "$TEST_DIR/restarts"
rm "$TEST_DIR/restart-fails"
TEST_OS=Linux run
[[ -e "$TEST_DIR/applied" ]] || fail 'A successful retry must apply.'
[[ "$(grep -c '^systemctl restart nix-daemon.service$' "$TEST_DIR/restarts")" == 2 ]] || fail 'A retry must restart the daemon.'
[[ ! -e "$HOME/.local/state/dotfiles/nix-daemon-restart-pending" ]] || fail 'A successful restart must clear the pending state.'

rm "$TEST_DIR/bin/nix" "$TEST_DIR/applied"
command_file "$TEST_DIR/bin/curl" <<< $'#!/bin/sh\nexit 22'
if run; then fail 'A failed download must stop setup.'; fi
[[ ! -e "$TEST_DIR/applied" ]] || fail 'Must not apply after a failed download.'

printf 'The tests of bootstrap.sh passed.\n'
