#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

printf '#!/usr/bin/env bash\nif [[ "$1" == ls ]]; then printf '\''{"sessions":[]}\\n'\''; else printf '\''{}\\n'\''; fi\n' > "$tmp/rex"
printf '#!/usr/bin/env bash\nexit 0\n' > "$tmp/fzf"
chmod +x "$tmp/rex" "$tmp/fzf"

output="$(env -u REX_SESSION REX_BLOCK=block:test REX_BIN="$tmp/rex" FZF_BIN="$tmp/fzf" \
  bash "$root/config/rex/agent_picker.sh" pick client:test 2>&1)" || {
  printf 'Picker failed without a session ID: %s\n' "$output" >&2
  exit 1
}
[[ "$output" == *'No Pi agents found in any Rex session.'* ]] || {
  printf 'Picker did not accept a pane ID without a session ID: %s\n' "$output" >&2
  exit 1
}

if output="$(env -u REX_SESSION -u REX_BLOCK REX_BIN="$tmp/rex" FZF_BIN="$tmp/fzf" \
  bash "$root/config/rex/agent_picker.sh" pick client:test 2>&1)"; then
  printf 'Picker accepted a missing session and pane ID\n' >&2
  exit 1
fi
[[ "$output" == *'Rex session, pane, or client ID is missing'* ]] || {
  printf 'Picker reported the wrong error: %s\n' "$output" >&2
  exit 1
}
printf 'Rex agent picker tests passed\n'
