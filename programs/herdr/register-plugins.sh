#!/usr/bin/env bash

set -euo pipefail

HERDR_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
VIM_PLUGIN_ID="vim-herdr-navigation"
VIM_PLUGIN_DIR="$HERDR_DIR/vendor/vim-herdr-navigation"
AGENT_PICKER_PLUGIN_ID="foz.agent-picker"
AGENT_PICKER_PLUGIN_DIR="$HERDR_DIR/vendor/agent-picker"

if ! command -v herdr >/dev/null 2>&1; then
  printf 'Herdr is not installed. Run apply.sh, and then run %s again.\n' "$0" >&2
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  printf 'The jq command is missing. Run apply.sh, and then run %s again.\n' "$0" >&2
  exit 1
fi

if [[ ! -f "$VIM_PLUGIN_DIR/herdr-plugin.toml" ]]; then
  git -C "$HERDR_DIR" submodule update --init -- vendor/vim-herdr-navigation
fi

link_plugin() {
  local plugin_id=$1 plugin_dir=$2 registered_root

  if [[ ! -f "$plugin_dir/herdr-plugin.toml" ]]; then
    printf 'The plugin %s does not have the file %s.\n' "$plugin_id" "$plugin_dir/herdr-plugin.toml" >&2
    return 1
  fi

  registered_root="$(herdr plugin list --json \
    | jq -r --arg id "$plugin_id" '.result.plugins[]? | select(.plugin_id == $id) | .plugin_root' \
    | head -n 1)"

  if [[ -n "$registered_root" ]]; then
    if [[ "$registered_root" == "$plugin_dir" ]]; then
      printf 'The plugin %s is already installed.\n' "$plugin_id"
      return 0
    fi

    printf 'The plugin %s is already installed from %s. Remove it with "herdr plugin unlink". Then run %s again.\n' \
      "$plugin_id" "$registered_root" "$0" >&2
    return 1
  fi

  herdr plugin link "$plugin_dir"
  printf 'Installed the plugin %s.\n' "$plugin_id"
}

link_plugin "$VIM_PLUGIN_ID" "$VIM_PLUGIN_DIR"
link_plugin "$AGENT_PICKER_PLUGIN_ID" "$AGENT_PICKER_PLUGIN_DIR"

herdr plugin action list --plugin "$VIM_PLUGIN_ID"
herdr plugin action list --plugin "$AGENT_PICKER_PLUGIN_ID"
