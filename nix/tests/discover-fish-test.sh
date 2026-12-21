#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT
export TEST_DIR
mkdir -p "$TEST_DIR/config/fish/conf.d/nested"
git -C "$TEST_DIR" init -q
printf 'ignored.fish\n' > "$TEST_DIR/.gitignore"
printf 'shared fixture\n' > "$TEST_DIR/config/fish/conf.d/shared.fish"
printf 'PRIVATE_FIXTURE_CONTENT\n' > "$TEST_DIR/config/fish/conf.d/ignored.fish"
printf 'LOCAL_FIXTURE_CONTENT\n' > "$TEST_DIR/config/fish/conf.d/nested/new.fish"
git -C "$TEST_DIR" add config/fish/conf.d/shared.fish

python3 "$ROOT/nix/discover-fish.py" --root "$TEST_DIR" > "$TEST_DIR/manifest.json"
python3 - <<'PY'
import json, os
from pathlib import Path
text = (Path(os.environ['TEST_DIR']) / 'manifest.json').read_text()
entries = json.loads(text)
assert {entry['target']: entry['local'] for entry in entries} == {
    '.config/fish/conf.d/shared.fish': False,
    '.config/fish/conf.d/ignored.fish': True,
    '.config/fish/conf.d/nested/new.fish': True,
}
assert 'PRIVATE_FIXTURE_CONTENT' not in text
assert 'LOCAL_FIXTURE_CONTENT' not in text
PY

ln -s shared.fish "$TEST_DIR/config/fish/conf.d/link.fish"
if python3 "$ROOT/nix/discover-fish.py" --root "$TEST_DIR" > "$TEST_DIR/output" 2>&1; then
  printf 'Discovery must reject symlinks until their ownership is defined.\n' >&2
  exit 1
fi
grep -q 'Cannot discover a symlink' "$TEST_DIR/output"
printf 'Fish discovery tests passed.\n'
