#!/usr/bin/env bash
# This script installs Homebrew and the apps in Brewfile. It does not upgrade an app
# that is already installed.
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

if [[ "$(uname -s)" != Darwin ]]; then
  printf 'This script works only on macOS.\n' >&2
  exit 1
fi

DOTFILES_ROOT="$(cd .. && pwd -P)"
export DOTFILES_ROOT
export NIX_CONFIG="${NIX_CONFIG:+$NIX_CONFIG
}extra-experimental-features = nix-command flakes
warn-dirty = false"
if ! command -v nix >/dev/null 2>&1 && [[ -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
  set +u
  source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  set -u
fi

# Nix validates the cask names before they become lines in a temporary Brewfile.
extra_casks="$(nix eval --impure --raw \
  "git+file://$DOTFILES_ROOT#homeConfigurations.current.config.machine.extraBrewCasks" \
  --apply 'names: builtins.concatStringsSep "\n" (map (name: "cask ${builtins.toJSON name}") names)')"
bundle_dir="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-brew.XXXXXXXX")"
trap 'rm -rf "$bundle_dir"' EXIT
cp Brewfile "$bundle_dir/Brewfile"
printf '\n%s\n' "$extra_casks" >> "$bundle_dir/Brewfile"

find_brew() {
  local candidate
  for candidate in "$(command -v brew || true)" /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x "$candidate" ]]; then
      printf '%s\n' "$candidate"
      return
    fi
  done
  return 1
}

# Some apps need Rosetta, because their developers made them for Intel processors.
if [[ "$(uname -m)" == arm64 ]] && ! arch -x86_64 /usr/bin/true 2>/dev/null; then
  sudo softwareupdate --install-rosetta
fi

if ! find_brew >/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$("$(find_brew)" shellenv)"

export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1 HOMEBREW_NO_AUTOREMOVE=1
brew bundle install --no-upgrade --file="$bundle_dir/Brewfile"
