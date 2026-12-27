#!/usr/bin/env bash
# Usage: merge-json TARGET SHARED OVERRIDES
#
# This script changes TARGET, a JSON file that a program also changes. It writes the
# values from SHARED and OVERRIDES to TARGET. It does not change other values.
#
# OVERRIDES is optional. If the two files have different values for one key, the
# value in OVERRIDES applies. If the key is a list, the result has the items from
# both files.
#
# If TARGET is a link, the script replaces the link with a normal file.
set -euo pipefail

target="$1"
shared="$2"
overrides="$3"

check_json() {
  if ! jq -es 'length == 1 and (.[0] | type == "object")' "$1" > /dev/null; then
    printf 'This file is not a JSON object: %s. Correct the file. Then run apply.sh again.\n' "$1" >&2
    exit 1
  fi
}

if [[ -L "$target" && ! -e "$target" ]]; then
  printf 'This link points to a missing file: %s. Remove the link. Then run apply.sh again.\n' "$target" >&2
  exit 1
fi

mkdir -p "$(dirname "$target")"
merged="$(mktemp "$target.XXXXXX")"
trap 'rm -f "$merged"' EXIT

current=/dev/null
if [[ -s "$target" ]]; then current="$target"; check_json "$current"; fi
check_json "$shared"
if [[ -e "$overrides" ]]; then check_json "$overrides"; else overrides=/dev/null; fi

jq -n --slurpfile current "$current" --slurpfile shared "$shared" --slurpfile overrides "$overrides" '
  def combine($base; $extra):
    if ($base | type) == "object" and ($extra | type) == "object" then
      reduce ($extra | keys_unsorted[]) as $key ($base;
        .[$key] = if has($key) then combine(.[$key]; $extra[$key]) else $extra[$key] end)
    elif ($base | type) == "array" and ($extra | type) == "array" then $base + ($extra - $base)
    else $extra end;
  ($current[0] // {}) * combine($shared[0]; $overrides[0] // {})
' > "$merged"

# If the file is already correct, do not write it.
if [[ ! -L "$target" ]] && cmp -s "$merged" "$target"; then exit 0; fi
mv -f "$merged" "$target"
