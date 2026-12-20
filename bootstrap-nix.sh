#!/usr/bin/env bash

set -euo pipefail

HOME_MANAGER_URL="github:nix-community/home-manager/release-25.11"
NIXPKGS_URL="github:NixOS/nixpkgs/nixpkgs-25.11-darwin"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/home-manager"

if [[ "$(uname -s)" != "Darwin" ]]; then
  printf 'This bootstrap script supports macOS only.\n' >&2
  exit 1
fi

# Do not apply or replace an existing configuration, including broken links.
for path in "$CONFIG_DIR" "${XDG_CONFIG_HOME:-$HOME/.config}/nixpkgs/home.nix" \
  "${XDG_CONFIG_HOME:-$HOME/.config}/nixpkgs/flake.nix" "$HOME/.nixpkgs/home.nix"; do
  if [[ -e "$path" || -L "$path" ]]; then
    printf 'Existing Home Manager configuration found at %s. Inspect it before continuing.\n' "$path" >&2
    exit 1
  fi
done

if ! command -v nix >/dev/null 2>&1 && [[ -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
  # The Nix profile script can refer to unset variables.
  set +u
  source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  set -u
fi

if ! command -v nix >/dev/null 2>&1; then
  installer="$(mktemp "${TMPDIR:-/tmp}/nix-installer.XXXXXXXX")"
  trap 'rm -f "$installer"' EXIT
  printf 'The official Nix installer requires sudo and changes system shell profiles.\n'
  printf 'It may also write a Nix hook in a Homebrew Fish configuration directory.\n'
  printf 'Downloading the official Nix installer.\n'
  curl --fail --location --output "$installer" https://nixos.org/nix/install
  sh "$installer" --daemon
  rm -f "$installer"
  trap - EXIT

  if [[ -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
    set +u
    source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
    set -u
  fi
fi

if ! command -v nix >/dev/null 2>&1; then
  printf 'Nix is not available in this shell. Open a new terminal and rerun this script.\n' >&2
  exit 1
fi

# Home Manager invokes Nix itself, so pass these settings to child processes too.
export NIX_CONFIG="${NIX_CONFIG:+$NIX_CONFIG
}extra-experimental-features = nix-command flakes"

printf 'Creating a standalone Home Manager configuration at %s.\n' "$CONFIG_DIR"
nix run "$HOME_MANAGER_URL" -- init --switch \
  --home-manager-url "$HOME_MANAGER_URL" --nixpkgs-url "$NIXPKGS_URL" "$CONFIG_DIR"

printf '\nHome Manager configuration: %s\n' "$CONFIG_DIR"
printf 'No rcm-managed files were migrated. Homebrew packages and ASDF were not changed.\n'
printf 'Open a new terminal before using Home Manager. For future changes, run:\n'
printf '%s\n' "  NIX_CONFIG='extra-experimental-features = nix-command flakes' home-manager switch"
