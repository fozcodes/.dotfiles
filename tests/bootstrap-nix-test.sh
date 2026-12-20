#!/usr/bin/env bash
set -euo pipefail

SCRIPT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap-nix.sh"
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT
export HOME="$TEST_DIR/home" XDG_CONFIG_HOME="$TEST_DIR/home/.config" TEST_DIR
mkdir -p "$HOME" "$TEST_DIR/bin"
export PATH="$TEST_DIR/bin:/usr/bin:/bin:/usr/sbin:/sbin"

printf '#!/bin/sh\necho Darwin\n' > "$TEST_DIR/bin/uname"
printf '#!/bin/sh\nprintf "%%s\\n" "$*" >> "$TEST_DIR/nix-calls"\n' > "$TEST_DIR/bin/nix"
chmod +x "$TEST_DIR/bin/uname" "$TEST_DIR/bin/nix"

bash "$SCRIPT" > "$TEST_DIR/output"
grep -q 'init --switch' "$TEST_DIR/nix-calls"
grep -q 'release-25.11' "$TEST_DIR/nix-calls"
grep -q 'nixpkgs-25.11-darwin' "$TEST_DIR/nix-calls"
grep -q "$XDG_CONFIG_HOME/home-manager" "$TEST_DIR/nix-calls"

rm "$TEST_DIR/nix-calls"
mkdir -p "$XDG_CONFIG_HOME/home-manager"
if bash "$SCRIPT" > "$TEST_DIR/output" 2>&1; then
  printf 'Expected an existing configuration to stop bootstrap.\n' >&2
  exit 1
fi
[[ ! -e "$TEST_DIR/nix-calls" ]]
grep -q 'Existing Home Manager configuration' "$TEST_DIR/output"

rmdir "$XDG_CONFIG_HOME/home-manager"
printf '#!/bin/sh\necho Linux\n' > "$TEST_DIR/bin/uname"
if bash "$SCRIPT" > "$TEST_DIR/output" 2>&1; then
  printf 'Expected a non-macOS system to stop bootstrap.\n' >&2
  exit 1
fi
[[ ! -e "$TEST_DIR/nix-calls" ]]
grep -q 'macOS only' "$TEST_DIR/output"

printf '#!/bin/sh\necho Darwin\n' > "$TEST_DIR/bin/uname"
printf '#!/bin/sh\nexit 42\n' > "$TEST_DIR/bin/nix"
if bash "$SCRIPT" > "$TEST_DIR/output" 2>&1; then
  printf 'Expected a failed Home Manager command to fail bootstrap.\n' >&2
  exit 1
fi

rm "$TEST_DIR/bin/nix"
cat > "$TEST_DIR/bin/curl" <<'CURL'
#!/bin/sh
while [ "$#" -gt 0 ]; do
  if [ "$1" = '--output' ]; then
    output=$2
    break
  fi
  shift
done
cat > "$output" <<'INSTALLER'
#!/bin/sh
printf '%s\n' "$*" > "$TEST_DIR/installer-args"
printf '#!/bin/sh\nprintf "%%s\\n" "$*" >> "$TEST_DIR/nix-calls"\n' > "$TEST_DIR/bin/nix"
chmod +x "$TEST_DIR/bin/nix"
INSTALLER
CURL
chmod +x "$TEST_DIR/bin/curl"
bash "$SCRIPT" > "$TEST_DIR/output"
grep -qx -- '--daemon' "$TEST_DIR/installer-args"
grep -q 'init --switch' "$TEST_DIR/nix-calls"

printf 'Bootstrap tests passed.\n'
