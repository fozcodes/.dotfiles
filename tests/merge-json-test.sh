#!/usr/bin/env bash
set -euo pipefail

MERGE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)/lib/merge-json.sh"
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT
cd "$TEST_DIR"
fail() { printf '%s\n' "$1" >&2; exit 1; }
same() { jq -e --argjson expected "$2" '. == $expected' "$1" > /dev/null || { cat "$1" >&2; fail "$3"; }; }
merge() { bash "$MERGE" "$1" shared.json "${2:-absent.json}"; }

printf '{"theme":"dark","list":["repo"],"nested":{"a":1}}' > shared.json
expected='{"model":"local","theme":"dark","list":["repo"],"nested":{"a":1,"b":2}}'
current='{"model":"local","theme":"light","list":["app","repo"],"nested":{"a":0,"b":2}}'

merge "new dir/settings.json"
same "new dir/settings.json" "$(cat shared.json)" 'A missing file must get the shared settings.'

printf '%s' "$current" > settings.json
merge settings.json
same settings.json "$expected" 'Shared keys must win and other keys must stay.'
touch -t 200001010000 settings.json
merge settings.json
[[ settings.json -ot shared.json ]] || fail 'A correct file must not be rewritten.'

printf '{"theme":"blue","list":["repo","here"],"nested":{"c":3},"extra":false}' > overrides.json
merge settings.json overrides.json
same settings.json '{"model":"local","theme":"blue","list":["repo","here"],"nested":{"a":1,"b":2,"c":3},"extra":false}' \
  'Overrides must replace values and add list entries.'

# If the target is a link, it must become a normal file. The source must not change.
printf '%s' "$current" > source.json
ln -s source.json linked.json
merge linked.json
[[ ! -L linked.json ]] || fail 'The link must become a real file.'
same linked.json "$expected" 'The settings behind a link must be kept.'
same source.json "$current" 'The source of a link must not change.'

for invalid in '{broken' '[]' '{} {}'; do
  printf '%s' "$invalid" > invalid.json
  if merge invalid.json 2> /dev/null; then fail "Must refuse: $invalid"; fi
  [[ "$(< invalid.json)" == "$invalid" ]] || fail 'A refused file must not change.'
  if merge source.json invalid.json 2> /dev/null; then fail "Must refuse overrides: $invalid"; fi
  same source.json "$current" 'Invalid overrides must not change the settings.'
done
ln -s missing.json broken.json
if merge broken.json 2> /dev/null; then fail 'Must refuse a broken link.'; fi
[[ -z "$(find . -name '*.json.*')" ]] || fail 'Temporary files must be removed.'

printf 'The tests of merge-json.sh passed.\n'
