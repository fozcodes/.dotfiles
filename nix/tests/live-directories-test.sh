#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT
export DOTFILES_NIX_ROOT="$TEST_DIR/dotfiles" USER=fixture HOME="$TEST_DIR/home"
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
export NIX_CONFIG="${NIX_CONFIG:+$NIX_CONFIG
}extra-experimental-features = nix-command flakes"
NIX=/nix/var/nix/profiles/default/bin/nix
if [[ ! -x "$NIX" ]]; then
  printf 'Nix is required to test the Home Manager generation.\n' >&2
  exit 1
fi
mkdir -p "$DOTFILES_NIX_ROOT/config/fish/conf.d" "$DOTFILES_NIX_ROOT/config/ghostty/themes" \
  "$DOTFILES_NIX_ROOT/config/alacritty" "$DOTFILES_NIX_ROOT/config/kitty" \
  "$DOTFILES_NIX_ROOT/config/leaf" "$DOTFILES_NIX_ROOT/config/rex" "$DOTFILES_NIX_ROOT/config/ssh" \
  "$DOTFILES_NIX_ROOT/config/nvim/lua" "$DOTFILES_NIX_ROOT/config/nvim/tests" "$DOTFILES_NIX_ROOT/config/nvim/utils" \
  "$DOTFILES_NIX_ROOT/ipython/profile_default/startup" "$DOTFILES_NIX_ROOT/pi/agent" \
  "$DOTFILES_NIX_ROOT/config/herdr/vendor" "$DOTFILES_NIX_ROOT/config/herdr/plugins/config/vv.golden-ratio" \
  "$DOTFILES_NIX_ROOT/emacs.d/themes" "$DOTFILES_NIX_ROOT/claude" "$HOME"
printf 'private fixture\n' > "$DOTFILES_NIX_ROOT/config/fish/conf.d/private.fish"
printf 'theme fixture\n' > "$DOTFILES_NIX_ROOT/config/ghostty/themes/theme"
for path in config/fish/config.fish config/starship.toml tmux.conf asdfrc vimrc gitconfig gitconfig.private \
  aliases.local functions.local bash_profile bashrc gitignore jjconfig.toml sql-formatter.config.json default-npm-packages config/nvim/init.lua \
  ipython/profile_default/ipython_config.py ipython/profile_default/startup/00_pandas_options.py \
  pi/agent/AGENTS.md pi/agent/keybindings.json pi/agent/settings.json \
  config/herdr/config.toml config/herdr/plugins/config/vv.golden-ratio/config.toml \
  emacs.d/evil-easymotion.el emacs.d/init.el emacs.d/sensible-defaults.el emacs.d/themes/molokai-theme.el \
  claude/CLAUDE.md claude/claude-instructions.md; do
  printf 'file fixture\n' > "$DOTFILES_NIX_ROOT/$path"
done
printf '[include]\n  path = ~/.gitconfig.private\n' > "$DOTFILES_NIX_ROOT/gitconfig"
printf '[user]\n  name = fixture\n' > "$DOTFILES_NIX_ROOT/gitconfig.private"

generation="$($NIX build --offline --impure --no-write-lock-file --no-link --print-out-paths \
  "path:$ROOT/nix#homeConfigurations.work-mac.activationPackage")"
for path in config/fish/conf.d config/ghostty config/alacritty config/kitty config/leaf config/rex config/ssh config/nvim/lua config/nvim/tests config/nvim/utils config/herdr/vendor; do
  store_link="$(readlink "$generation/home-files/.$path")"
  [[ -L "$store_link" ]]
  [[ "$(readlink "$store_link")" == "$DOTFILES_NIX_ROOT/$path" ]]
done
[[ ! -e "$generation/home-files/.config/mcphub" && ! -L "$generation/home-files/.config/mcphub" ]]
[[ ! -e "$generation/home-files/.config/nvim-old" && ! -L "$generation/home-files/.config/nvim-old" ]]
[[ ! -e "$generation/home-files/.config/nvim/lazy-lock.json" && ! -L "$generation/home-files/.config/nvim/lazy-lock.json" ]]
[[ ! -e "$generation/home-files/.tidy.txt" && ! -L "$generation/home-files/.tidy.txt" ]]
[[ ! -e "$generation/home-files/.tmate.conf" && ! -L "$generation/home-files/.tmate.conf" ]]
[[ ! -e "$generation/home-files/.ipython/profile_default/history.sqlite" && ! -L "$generation/home-files/.ipython/profile_default/history.sqlite" ]]
[[ ! -e "$generation/home-files/.ipython/profile_default/startup/README" && ! -L "$generation/home-files/.ipython/profile_default/startup/README" ]]
for path in auth.json sessions npm extensions skills AGENTS-PRIVATE.md; do
  [[ ! -e "$generation/home-files/.pi/agent/$path" && ! -L "$generation/home-files/.pi/agent/$path" ]]
done
for path in .plugins.lock herdr-client.log herdr-server.log plugins.json release-notes.json session-history.json session.json; do
  [[ ! -e "$generation/home-files/.config/herdr/$path" && ! -L "$generation/home-files/.config/herdr/$path" ]]
done
for path in config/fish/config.fish config/starship.toml tmux.conf asdfrc vimrc gitconfig gitconfig.private \
  aliases.local functions.local bash_profile bashrc gitignore jjconfig.toml sql-formatter.config.json default-npm-packages config/nvim/init.lua \
  ipython/profile_default/ipython_config.py ipython/profile_default/startup/00_pandas_options.py \
  pi/agent/AGENTS.md pi/agent/keybindings.json pi/agent/settings.json \
  config/herdr/config.toml config/herdr/plugins/config/vv.golden-ratio/config.toml \
  emacs.d/evil-easymotion.el emacs.d/init.el emacs.d/sensible-defaults.el emacs.d/themes/molokai-theme.el \
  claude/CLAUDE.md claude/claude-instructions.md; do
  store_link="$(readlink "$generation/home-files/.$path")"
  [[ -L "$store_link" ]]
  [[ "$(readlink "$store_link")" == "$DOTFILES_NIX_ROOT/$path" ]]
done

ln -s "$generation/home-files/.gitconfig" "$HOME/.gitconfig"
ln -s "$generation/home-files/.gitconfig.private" "$HOME/.gitconfig.private"
[[ "$(GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL="$HOME/.gitconfig" git config --global --includes --get user.name)" == fixture ]]

printf 'added later\n' > "$DOTFILES_NIX_ROOT/config/fish/conf.d/new.fish"
[[ -f "$generation/home-files/.config/fish/conf.d/new.fish" ]]
printf 'changed later\n' > "$DOTFILES_NIX_ROOT/tmux.conf"
grep -qx 'changed later' "$generation/home-files/.tmux.conf"
printf 'updated startup fixture\n' > "$DOTFILES_NIX_ROOT/ipython/profile_default/startup/00_pandas_options.py"
grep -qx 'updated startup fixture' "$generation/home-files/.ipython/profile_default/startup/00_pandas_options.py"
mv "$DOTFILES_NIX_ROOT/config/ghostty" "$DOTFILES_NIX_ROOT/config/ghostty.saved"
if $NIX eval --offline --impure --no-write-lock-file --raw \
  "path:$ROOT/nix#homeConfigurations.work-mac.activationPackage.drvPath" > "$TEST_DIR/output" 2>&1; then
  printf 'A missing Ghostty directory must fail.\n' >&2
  exit 1
fi
grep -q 'Ghostty configuration directory is missing' "$TEST_DIR/output"
mv "$DOTFILES_NIX_ROOT/config/ghostty.saved" "$DOTFILES_NIX_ROOT/config/ghostty"
for app in alacritty kitty leaf rex ssh; do
  mv "$DOTFILES_NIX_ROOT/config/$app" "$DOTFILES_NIX_ROOT/config/$app.saved"
  if $NIX eval --offline --impure --no-write-lock-file --raw \
    "path:$ROOT/nix#homeConfigurations.work-mac.activationPackage.drvPath" > "$TEST_DIR/output" 2>&1; then
    printf 'A missing %s directory must fail.\n' "$app" >&2
    exit 1
  fi
  grep -qi "$app configuration directory is missing" "$TEST_DIR/output"
  mv "$DOTFILES_NIX_ROOT/config/$app.saved" "$DOTFILES_NIX_ROOT/config/$app"
done
mv "$DOTFILES_NIX_ROOT/config/herdr/vendor" "$DOTFILES_NIX_ROOT/config/herdr/vendor.saved"
if $NIX eval --offline --impure --no-write-lock-file --raw \
  "path:$ROOT/nix#homeConfigurations.work-mac.activationPackage.drvPath" > "$TEST_DIR/output" 2>&1; then
  printf 'A missing Herdr vendor directory must fail.\n' >&2
  exit 1
fi
grep -q 'Herdr vendor directory is missing' "$TEST_DIR/output"
mv "$DOTFILES_NIX_ROOT/config/herdr/vendor.saved" "$DOTFILES_NIX_ROOT/config/herdr/vendor"
for directory in lua tests utils; do
  mv "$DOTFILES_NIX_ROOT/config/nvim/$directory" "$DOTFILES_NIX_ROOT/config/nvim/$directory.saved"
  if $NIX eval --offline --impure --no-write-lock-file --raw \
    "path:$ROOT/nix#homeConfigurations.work-mac.activationPackage.drvPath" > "$TEST_DIR/output" 2>&1; then
    printf 'A missing Neovim %s directory must fail.\n' "$directory" >&2
    exit 1
  fi
  grep -q 'Neovim .* directory is missing' "$TEST_DIR/output"
  mv "$DOTFILES_NIX_ROOT/config/nvim/$directory.saved" "$DOTFILES_NIX_ROOT/config/nvim/$directory"
done
for file in config/fish/config.fish config/starship.toml tmux.conf asdfrc vimrc gitconfig gitconfig.private \
  aliases.local functions.local bash_profile bashrc gitignore jjconfig.toml sql-formatter.config.json default-npm-packages config/nvim/init.lua \
  ipython/profile_default/ipython_config.py ipython/profile_default/startup/00_pandas_options.py \
  pi/agent/AGENTS.md pi/agent/keybindings.json pi/agent/settings.json \
  config/herdr/config.toml config/herdr/plugins/config/vv.golden-ratio/config.toml \
  emacs.d/evil-easymotion.el emacs.d/init.el emacs.d/sensible-defaults.el emacs.d/themes/molokai-theme.el \
  claude/CLAUDE.md claude/claude-instructions.md; do
  mv "$DOTFILES_NIX_ROOT/$file" "$DOTFILES_NIX_ROOT/$file.saved"
  if $NIX eval --offline --impure --no-write-lock-file --raw \
    "path:$ROOT/nix#homeConfigurations.work-mac.activationPackage.drvPath" > "$TEST_DIR/output" 2>&1; then
    printf 'A missing %s file must fail.\n' "$file" >&2
    exit 1
  fi
  grep -qi 'configuration file is missing' "$TEST_DIR/output"
  mv "$DOTFILES_NIX_ROOT/$file.saved" "$DOTFILES_NIX_ROOT/$file"
done
rm -rf "$DOTFILES_NIX_ROOT/config/fish/conf.d"
if $NIX eval --offline --impure --no-write-lock-file --raw \
  "path:$ROOT/nix#homeConfigurations.work-mac.activationPackage.drvPath" > "$TEST_DIR/output" 2>&1; then
  printf 'A missing Fish directory must fail.\n' >&2
  exit 1
fi
grep -q 'Fish configuration directory is missing' "$TEST_DIR/output"
printf 'Live directory tests passed.\n'
