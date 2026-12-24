#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 || "$1" != "work-mac" ]]; then
  printf 'Usage: %s work-mac\n' "$0" >&2
  exit 2
fi

DOTFILES_NIX_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
export DOTFILES_NIX_ROOT
export NIX_CONFIG="${NIX_CONFIG:+$NIX_CONFIG
}extra-experimental-features = nix-command flakes"

if ! command -v nix >/dev/null 2>&1 && [[ -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
  set +u
  source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  set -u
fi
if ! command -v home-manager >/dev/null 2>&1 && [[ -x "$HOME/.nix-profile/bin/home-manager" ]]; then
  PATH="$HOME/.nix-profile/bin:$PATH"
  export PATH
fi

managed_paths=(
  .docker/config.json Library/LaunchAgents/com.ian.fosbery.rex-golden-ratio.plist
  .config/fish/conf.d .config/fish/config.fish .config/ghostty .config/alacritty .config/kitty .config/leaf .config/rex .config/ssh
  .config/nvim/init.lua .config/nvim/lua .config/nvim/tests .config/nvim/utils
  .config/herdr/config.toml .config/herdr/plugins/config/vv.golden-ratio/config.toml .config/herdr/vendor
  .emacs.d/evil-easymotion.el .emacs.d/init.el .emacs.d/sensible-defaults.el .emacs.d/themes/molokai-theme.el
  .claude/CLAUDE.md .claude/claude-instructions.md
  .pi/agent/AGENTS.md .pi/agent/keybindings.json .pi/agent/settings.json
  .pi/agent/mcp.json .pi/agent/skill-publishers.json .pi/agent/themes/opencode-shade.json
  .pi/agent/extensions/btw.ts .pi/agent/extensions/comment.ts
  .pi/agent/extensions/git-main-guard/index.ts .pi/agent/extensions/git-main-guard/logic.ts
  .pi/agent/extensions/herdr-agent-state.ts .pi/agent/extensions/history-yank.ts
  .pi/agent/extensions/jira/README.md .pi/agent/extensions/jira/index.ts .pi/agent/extensions/jira/jira.ts
  .pi/agent/extensions/model-profile.ts .pi/agent/extensions/shaded-input.ts .pi/agent/extensions/slash-anywhere.ts .pi/agent/extensions/split.ts
  .pi/agent/extensions/toggle-extensions.ts .pi/agent/extensions/toggle-extensions/details.ts
  .pi/agent/extensions/toggle-extensions/package-config.ts
  .pi/agent/extensions/toggle-extensions/subagents-template.ts
  .pi/agent/extensions/toggle-skills.ts .pi/agent/extensions/toggle-skills/display.ts
  .pi/agent/extensions/toggle-skills/frontmatter.ts
  .pi/agent/extensions/toggle-skills/provenance.ts
  .pi/agent/extensions/usage-dashboard/LICENSE .pi/agent/extensions/usage-dashboard/data.ts .pi/agent/extensions/usage-dashboard/export.ts
  .pi/agent/extensions/usage-dashboard/graph.ts .pi/agent/extensions/usage-dashboard/index.ts
  .pi/agent/extensions/user-message-border.ts
  .ipython/profile_default/ipython_config.py .ipython/profile_default/startup/00_pandas_options.py
  .config/starship.toml .tmux.conf .asdfrc .vimrc .gitconfig .gitconfig.private
  .bash_profile .bashrc .git-completion.bash .gitignore .jjconfig.toml .sql-formatter.config.json .default-npm-packages .save_notes.fish
)
for path in "${managed_paths[@]}"; do
  target="$HOME/$path"
  if [[ -e "$target" || -L "$target" ]]; then
    if [[ -L "$target" ]]; then
      link="$(readlink "$target")"
      case "$link" in
        /nix/store/*-home-manager-files/*) continue ;;
      esac
    fi
    printf 'Existing target is not managed by Home Manager: %s\n' "$target" >&2
    printf 'Inspect and transfer ownership before applying the configuration.\n' >&2
    exit 1
  fi
done

exec home-manager --flake "path:$DOTFILES_NIX_ROOT/nix#work-mac" --impure switch
