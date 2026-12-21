#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 || "$1" != "work-mac" || ( $# -eq 2 && "$2" != "--allow-fish-removals" ) ]]; then
  printf 'Usage: %s work-mac [--allow-fish-removals]\n' "$0" >&2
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

for name in nightfox warm-burnout-dark warm-burnout-light; do
  target="$HOME/.config/ghostty/themes/$name"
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

state_home="${XDG_STATE_HOME:-$HOME/.local/state}"
if [[ -d "$state_home/nix/profiles" ]]; then
  profile="$state_home/nix/profiles/home-manager"
else
  profile="/nix/var/nix/profiles/per-user/${USER:?USER is required}/home-manager"
fi
if [[ -L "$profile" && ! -e "$profile" ]]; then
  printf 'The current Home Manager profile is a broken link: %s\n' "$profile" >&2
  exit 1
fi

fish_marker="$DOTFILES_NIX_ROOT/nix/hosts/work-mac/fish-enabled"
if [[ -f "$fish_marker" ]]; then
  if [[ ! -d "$profile/home-files" ]]; then
    printf 'Cannot inspect the current Home Manager generation: %s\n' "$profile" >&2
    exit 1
  fi
  manifest="$(mktemp "${TMPDIR:-/tmp}/dotfiles-fish.XXXXXXXX")"
  trap 'rm -f "$manifest"' EXIT
  discovery_args=(--root "$DOTFILES_NIX_ROOT" --previous-home-files "$profile/home-files" --check-targets "$HOME")
  if [[ $# -eq 2 ]]; then
    discovery_args+=(--allow-removals)
  fi
  python3 "$DOTFILES_NIX_ROOT/nix/discover-fish.py" "${discovery_args[@]}" > "$manifest"
  export DOTFILES_FISH_MANIFEST="$manifest"
elif [[ $# -eq 2 ]]; then
  printf 'Fish discovery is not enabled for work-mac.\n' >&2
  exit 1
elif [[ -e "$profile/home-files/.config/fish/conf.d" || -L "$profile/home-files/.config/fish/conf.d" ]]; then
  printf 'The current generation manages Fish files, but Fish discovery is not enabled.\n' >&2
  exit 1
fi

home-manager --flake "path:$DOTFILES_NIX_ROOT/nix#work-mac" --impure switch
