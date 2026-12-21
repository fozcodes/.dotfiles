#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT
export TEST_DIR HOME="$TEST_DIR/home" USER=fixture XDG_STATE_HOME="$TEST_DIR/home/.local/state"
REPO="$TEST_DIR/repo"
mkdir -p "$REPO/nix/hosts/work-mac" "$REPO/config/fish/conf.d" "$TEST_DIR/bin" \
  "$XDG_STATE_HOME/nix/profiles/home-manager/home-files/.config/fish/conf.d" "$HOME/.config/fish/conf.d"
cp "$ROOT/apply-home.sh" "$REPO/apply-home.sh"
cp "$ROOT/nix/discover-fish.py" "$REPO/nix/discover-fish.py"
touch "$REPO/nix/hosts/work-mac/fish-enabled"
printf 'private.fish\n' > "$REPO/.gitignore"
printf 'shared fixture\n' > "$REPO/config/fish/conf.d/shared.fish"
printf 'private fixture\n' > "$REPO/config/fish/conf.d/private.fish"
git -C "$REPO" init -q
git -C "$REPO" add config/fish/conf.d/shared.fish
printf '#!/bin/sh\nexit 0\n' > "$TEST_DIR/bin/nix"
cat > "$TEST_DIR/bin/home-manager" <<'MOCK'
#!/bin/sh
cp "$DOTFILES_FISH_MANIFEST" "$TEST_DIR/captured-manifest"
printf '%s\n' "$DOTFILES_FISH_MANIFEST" > "$TEST_DIR/manifest-path"
printf '%s\n' "$@" > "$TEST_DIR/arguments"
exit "${MOCK_FAILURE:-0}"
MOCK
chmod +x "$TEST_DIR/bin/nix" "$TEST_DIR/bin/home-manager"
export PATH="$TEST_DIR/bin:/usr/bin:/bin"

previous="$XDG_STATE_HOME/nix/profiles/home-manager/home-files/.config/fish/conf.d"
ln -s /missing/source "$previous/removed.fish"
if bash "$REPO/apply-home.sh" work-mac > "$TEST_DIR/output" 2>&1; then
  printf 'Missing managed Fish files must block activation.\n' >&2
  exit 1
fi
grep -q 'Previously managed Fish files are missing' "$TEST_DIR/output"
[[ ! -e "$TEST_DIR/arguments" ]]

ln -s "$REPO/config/fish/conf.d/shared.fish" "$HOME/.config/fish/conf.d/shared.fish"
if bash "$REPO/apply-home.sh" work-mac --allow-fish-removals > "$TEST_DIR/output" 2>&1; then
  printf 'Existing rcm links must block activation.\n' >&2
  exit 1
fi
grep -q 'Fish target is not managed by Home Manager' "$TEST_DIR/output"
[[ ! -e "$TEST_DIR/arguments" ]]
rm "$HOME/.config/fish/conf.d/shared.fish"

bash "$REPO/apply-home.sh" work-mac --allow-fish-removals > "$TEST_DIR/output" 2>&1
grep -q 'Allowing removal of previously managed Fish files' "$TEST_DIR/output"
[[ ! -e "$(< "$TEST_DIR/manifest-path")" ]]
python3 - <<'PY'
import json, os
from pathlib import Path
entries = json.loads((Path(os.environ['TEST_DIR']) / 'captured-manifest').read_text())
assert {entry['target']: entry['local'] for entry in entries} == {
    '.config/fish/conf.d/shared.fish': False,
    '.config/fish/conf.d/private.fish': True,
}
PY

if MOCK_FAILURE=1 bash "$REPO/apply-home.sh" work-mac --allow-fish-removals > "$TEST_DIR/output" 2>&1; then
  printf 'An activation failure must be reported.\n' >&2
  exit 1
fi
[[ ! -e "$(< "$TEST_DIR/manifest-path")" ]]

rm "$REPO/nix/hosts/work-mac/fish-enabled"
if bash "$REPO/apply-home.sh" work-mac > "$TEST_DIR/output" 2>&1; then
  printf 'Removing the ownership marker must not silently remove managed Fish files.\n' >&2
  exit 1
fi
grep -q 'Fish discovery is not enabled' "$TEST_DIR/output"
printf 'Fish apply tests passed.\n'
