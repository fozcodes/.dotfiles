#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT
export HOME="$TEST_DIR/home" TEST_DIR
mkdir -p "$HOME/.config/fish" "$HOME/.config/nvim" "$HOME/.ipython/profile_default/startup" "$HOME/.pi/agent" "$HOME/.config/herdr/plugins/config/vv.golden-ratio" "$HOME/.emacs.d/themes" "$HOME/.claude" "$TEST_DIR/bin"
export PATH="$TEST_DIR/bin:/usr/bin:/bin"

PI_FILES=(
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
)

cat > "$TEST_DIR/bin/home-manager" <<'MOCK'
#!/bin/sh
printf '%s\n' "$@" > "$TEST_DIR/arguments"
printf '%s\n' "$DOTFILES_NIX_ROOT" > "$TEST_DIR/root"
printf '%s\n' "$NIX_CONFIG" > "$TEST_DIR/nix-config"
MOCK
chmod +x "$TEST_DIR/bin/home-manager"

if bash "$ROOT/apply-home.sh" > "$TEST_DIR/output" 2>&1; then
  printf 'Missing machine name must fail.\n' >&2
  exit 1
fi
[[ ! -e "$TEST_DIR/arguments" ]]

mkdir "$HOME/.config/fish/conf.d"
if bash "$ROOT/apply-home.sh" work-mac > "$TEST_DIR/output" 2>&1; then
  printf 'An existing Fish directory must block activation.\n' >&2
  exit 1
fi
[[ ! -e "$TEST_DIR/arguments" ]]
grep -q 'not managed by Home Manager' "$TEST_DIR/output"
rmdir "$HOME/.config/fish/conf.d"

mkdir "$HOME/.config/ghostty"
if bash "$ROOT/apply-home.sh" work-mac > "$TEST_DIR/output" 2>&1; then
  printf 'An existing Ghostty directory must block activation.\n' >&2
  exit 1
fi
[[ ! -e "$TEST_DIR/arguments" ]]
grep -q 'not managed by Home Manager' "$TEST_DIR/output"
rmdir "$HOME/.config/ghostty"

for app in alacritty kitty leaf rex ssh; do
  mkdir "$HOME/.config/$app"
  if bash "$ROOT/apply-home.sh" work-mac > "$TEST_DIR/output" 2>&1; then
    printf 'An existing %s directory must block activation.\n' "$app" >&2
    exit 1
  fi
  [[ ! -e "$TEST_DIR/arguments" ]]
  grep -q 'not managed by Home Manager' "$TEST_DIR/output"
  rmdir "$HOME/.config/$app"
done

for directory in lua tests utils; do
  mkdir "$HOME/.config/nvim/$directory"
  if bash "$ROOT/apply-home.sh" work-mac > "$TEST_DIR/output" 2>&1; then
    printf 'An existing Neovim %s directory must block activation.\n' "$directory" >&2
    exit 1
  fi
  [[ ! -e "$TEST_DIR/arguments" ]]
  grep -q 'not managed by Home Manager' "$TEST_DIR/output"
  rmdir "$HOME/.config/nvim/$directory"
done

for path in .config/fish/config.fish .config/nvim/init.lua .config/starship.toml .tmux.conf .asdfrc .vimrc .gitconfig .gitconfig.private \
  .git-completion.bash .save_notes.fish .bash_profile .bashrc .gitignore .jjconfig.toml .sql-formatter.config.json .default-npm-packages \
  .ipython/profile_default/ipython_config.py .ipython/profile_default/startup/00_pandas_options.py \
  .pi/agent/AGENTS.md .pi/agent/keybindings.json .pi/agent/settings.json \
  .config/herdr/config.toml .config/herdr/plugins/config/vv.golden-ratio/config.toml .config/herdr/vendor \
  .emacs.d/evil-easymotion.el .emacs.d/init.el .emacs.d/sensible-defaults.el .emacs.d/themes/molokai-theme.el \
  .claude/CLAUDE.md .claude/claude-instructions.md .docker/config.json Library/LaunchAgents/com.ian.fosbery.rex-golden-ratio.plist; do
  mkdir -p "$(dirname "$HOME/$path")"
  if [[ "$path" == .config/herdr/vendor ]]; then mkdir "$HOME/$path"; else touch "$HOME/$path"; fi
  if bash "$ROOT/apply-home.sh" work-mac > "$TEST_DIR/output" 2>&1; then
    printf 'An existing %s file must block activation.\n' "$path" >&2
    exit 1
  fi
  [[ ! -e "$TEST_DIR/arguments" ]]
  grep -q 'not managed by Home Manager' "$TEST_DIR/output"
  if [[ "$path" == .config/herdr/vendor ]]; then rmdir "$HOME/$path"; else rm "$HOME/$path"; fi
done
for path in "${PI_FILES[@]}"; do
  mkdir -p "$(dirname "$HOME/$path")"
  touch "$HOME/$path"
  if bash "$ROOT/apply-home.sh" work-mac > "$TEST_DIR/output" 2>&1; then
    printf 'An existing %s file must block activation.\n' "$path" >&2
    exit 1
  fi
  [[ ! -e "$TEST_DIR/arguments" ]]
  grep -q 'not managed by Home Manager' "$TEST_DIR/output"
  rm "$HOME/$path"
done

ln -s /nix/store/example-home-manager-files/.config/fish/conf.d "$HOME/.config/fish/conf.d"
ln -s /nix/store/example-home-manager-files/.config/ghostty "$HOME/.config/ghostty"
for directory in lua tests utils; do
  ln -s "/nix/store/example-home-manager-files/.config/nvim/$directory" "$HOME/.config/nvim/$directory"
done
for app in alacritty kitty leaf rex ssh; do
  ln -s "/nix/store/example-home-manager-files/.config/$app" "$HOME/.config/$app"
done
for path in .config/fish/config.fish .config/nvim/init.lua .config/starship.toml .tmux.conf .asdfrc .vimrc .gitconfig .gitconfig.private \
  .git-completion.bash .save_notes.fish .bash_profile .bashrc .gitignore .jjconfig.toml .sql-formatter.config.json .default-npm-packages \
  .ipython/profile_default/ipython_config.py .ipython/profile_default/startup/00_pandas_options.py \
  .pi/agent/AGENTS.md .pi/agent/keybindings.json .pi/agent/settings.json \
  .config/herdr/config.toml .config/herdr/plugins/config/vv.golden-ratio/config.toml .config/herdr/vendor \
  .emacs.d/evil-easymotion.el .emacs.d/init.el .emacs.d/sensible-defaults.el .emacs.d/themes/molokai-theme.el \
  .claude/CLAUDE.md .claude/claude-instructions.md .docker/config.json Library/LaunchAgents/com.ian.fosbery.rex-golden-ratio.plist; do
  mkdir -p "$(dirname "$HOME/$path")"
  ln -s "/nix/store/example-home-manager-files/$path" "$HOME/$path"
done
for path in "${PI_FILES[@]}"; do
  mkdir -p "$(dirname "$HOME/$path")"
  ln -s "/nix/store/example-home-manager-files/$path" "$HOME/$path"
done
printf 'local aliases\n' > "$HOME/.aliases.local"
printf 'local functions\n' > "$HOME/.functions.local"
bash "$ROOT/apply-home.sh" work-mac
[[ "$(< "$HOME/.aliases.local")" == 'local aliases' ]]
[[ "$(< "$HOME/.functions.local")" == 'local functions' ]]
[[ "$(< "$TEST_DIR/root")" == "$ROOT" ]]
grep -Fxq "path:$ROOT/nix#work-mac" "$TEST_DIR/arguments"
grep -Fxq -- '--impure' "$TEST_DIR/arguments"
grep -Fxq 'switch' "$TEST_DIR/arguments"
grep -Fq 'extra-experimental-features = nix-command flakes' "$TEST_DIR/nix-config"

printf 'Home Manager apply tests passed.\n'
