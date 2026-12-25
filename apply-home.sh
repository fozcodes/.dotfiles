#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'Usage: %s [--check]\n' "$0" >&2
  printf '  --check  Build the configuration and find conflicts, but do not apply it.\n' >&2
  exit 2
}

check_only=false
case "$#:${1:-}" in
  0:) ;;
  1:--check) check_only=true ;;
  *) usage ;;
esac

DOTFILES_NIX_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
export DOTFILES_NIX_ROOT
export NIX_CONFIG="${NIX_CONFIG:+$NIX_CONFIG
}extra-experimental-features = nix-command flakes"

if [[ ! -f "$DOTFILES_NIX_ROOT/machine.toml" ]]; then
  printf 'machine.toml is missing. Copy machine.example.toml to machine.toml and edit it.\n' >&2
  exit 1
fi

if ! command -v nix >/dev/null 2>&1 && [[ -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
  set +u
  source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  set -u
fi
if ! command -v home-manager >/dev/null 2>&1 && [[ -x "$HOME/.nix-profile/bin/home-manager" ]]; then
  PATH="$HOME/.nix-profile/bin:$PATH"
  export PATH
fi

flake="path:$DOTFILES_NIX_ROOT/nix"
generation="$(nix build --impure --no-link --print-out-paths "$flake#homeConfigurations.current.activationPackage")"

# Home Manager silently skips an existing link that has the same contents.
# Stop instead, so that each managed path has one owner.
conflicts=0
while IFS= read -r -d '' source; do
  target="$HOME/${source#"$generation/home-files/"}"
  [[ -e "$target" || -L "$target" ]] || continue
  if [[ -L "$target" && "$(readlink "$target")" == /nix/store/*-home-manager-files/* ]]; then
    continue
  fi
  printf 'Existing target is not managed by Home Manager: %s\n' "$target" >&2
  conflicts=$((conflicts + 1))
done < <(find "$generation/home-files/" -type l -print0)
if ((conflicts > 0)); then
  printf 'Inspect and transfer ownership before applying the configuration.\n' >&2
  exit 1
fi

if "$check_only"; then
  printf 'No conflicts found. Built %s\n' "$generation"
  exit 0
fi

exec home-manager --flake "$flake#current" --impure switch
