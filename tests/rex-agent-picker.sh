#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

printf '#!/usr/bin/env bash\nif [[ "$1" == ls ]]; then printf '\''{"sessions":[]}\\n'\''; elif [[ "$1" == whoami ]]; then printf '\''{"session_id":"session:source"}\\n'\''; else printf '\''{}\\n'\''; fi\n' > "$tmp/rex"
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
cat > "$tmp/rex" <<'REX'
#!/usr/bin/env bash
set -euo pipefail
case "$1" in
  whoami) printf '{"session_id":"session:source"}\n' ;;
  ls) printf '{"sessions":[{"session_id":"session:target","label":"Target"}]}\n' ;;
  api)
    if [[ "$4" == block:test && "${AFTER_CLOSE:-}" == 1 ]]; then
      exit 1
    fi
    case "$5" in
      session.view)
        if [[ "${AFTER_CLOSE:-}" == 1 ]]; then
          printf '{"windows":[]}\n'
        else
          printf '{"windows":[{"window_id":"window:target","label":"Target","layers":[{"layer_id":"layer:picker","blocks":[{"creator_name":"com.superlogical.terminal","block_id":"block:target"}]}]}]}\n'
        fi ;;
      block.method)
        if [[ "$6" == *program_status* ]]; then
          printf '{"records":[{"app":"pi","state":"idle"}]}\n'
        else
          printf '{"foreground":{"argv0":"pi","cwd":"/tmp/project"}}\n'
        fi ;;
      *) printf '{}\n' ;;
    esac ;;
  do) printf '%s\n' "${@: -1}" > "$RECORD" ;;
  -C) printf '%s\n' "$*" > "$SWITCH_RECORD" ;;
esac
REX
printf '#!/usr/bin/env bash\nhead -n 1\n' > "$tmp/fzf"
export RECORD="$tmp/selection.json" SWITCH_RECORD="$tmp/switch"
env -u REX_SESSION REX_BLOCK=block:test REX_BIN="$tmp/rex" FZF_BIN="$tmp/fzf" \
  bash "$root/config/rex/agent_picker.sh" pick client:test
source_session="$(jq -r '.source_session' "$RECORD")"
if [[ "$source_session" != session:source ]]; then
  printf 'Picker passed %s rather than a stable session ID to the selection process\n' "$source_session" >&2
  exit 1
fi
AFTER_CLOSE=1 REX_BIN="$tmp/rex" FZF_BIN="$tmp/fzf" \
  bash "$root/config/rex/agent_picker.sh" select_after_close "$tmp/rex" "$source_session" \
  block:test session:target window:target client:test
[[ -f "$SWITCH_RECORD" ]] || { printf 'Picker did not switch sessions\n' >&2; exit 1; }
[[ "$(<"$SWITCH_RECORD")" == '-C client:test do session.select session_id=session:target window_id=window:target' ]] || {
  printf 'Picker switched to the wrong session or window\n' >&2
  exit 1
}

printf 'Rex agent picker tests passed\n'
