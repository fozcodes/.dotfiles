#!/usr/bin/env bash
# merge-json TARGET SHARED OVERRIDES: update TARGET, a JSON file that an app also writes.
# SHARED and OVERRIDES set keys in TARGET; other keys stay. OVERRIDES is optional.
# It replaces values in SHARED, but adds its list entries to the lists in SHARED.
# If TARGET is a link, a real file with the same contents replaces it.
set -euo pipefail

target="$1"
shared="$2"
overrides="$3"

check_json() {
  if ! jq -es 'length == 1 and (.[0] | type == "object")' "$1" > /dev/null; then
    printf 'Not a JSON object; fix it before applying: %s\n' "$1" >&2
    exit 1
  fi
}

if [[ -L "$target" && ! -e "$target" ]]; then
  printf 'Broken link; inspect it before applying: %s\n' "$target" >&2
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

# Do not touch a file that is already correct.
if [[ ! -L "$target" ]] && cmp -s "$merged" "$target"; then exit 0; fi
mv -f "$merged" "$target"
