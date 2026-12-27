#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'Usage: %s [--check | --replace-old-links]\n' "$0" >&2
  printf '  --check  Build the configuration and find conflicts, but do not apply it.\n' >&2
  printf '  --replace-old-links  Move aside the links that rcm made to this repository, then apply.\n' >&2
  exit 2
}

check_only=false
replace_old_links=false
case "$#:${1:-}" in
  0:) ;;
  1:--check) check_only=true ;;
  1:--replace-old-links) replace_old_links=true ;;
  *) usage ;;
esac

DOTFILES_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
export DOTFILES_ROOT
export NIX_CONFIG="${NIX_CONFIG:+$NIX_CONFIG
}extra-experimental-features = nix-command flakes
warn-dirty = false"

if [[ ! -f "$DOTFILES_ROOT/machine.toml" ]]; then
  printf 'machine.toml is missing. Copy machine.example.toml to machine.toml and edit it.\n' >&2
  exit 1
fi

if ! command -v nix >/dev/null 2>&1 && [[ -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
  set +u
  source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  set -u
fi

# A Git reference copies only tracked files to the Nix store. Ignored files stay out.
flake="git+file://$DOTFILES_ROOT"
generation="$(nix build --impure --no-link --print-out-paths "$flake#homeConfigurations.current.activationPackage")"

# rcm linked ~/.name to "name" at the top of this repository, where the files were
# then. It made real directories and linked the files in them.
rcm_source() {
  local path="${1#"$HOME/"}"
  printf '%s/%s' "$DOTFILES_ROOT" "${path#.}"
}

# Succeed only if TARGET is a link from rcm, or a directory that contains only such links.
is_old_link() {
  local target="$1" entry found=false
  if [[ -L "$target" ]]; then
    [[ "$(readlink "$target")" == "$(rcm_source "$target")" ]]
    return
  fi
  [[ -d "$target" ]] || return 1
  while IFS= read -r -d '' entry; do
    [[ -L "$entry" && "$(readlink "$entry")" == "$(rcm_source "$entry")" ]] || return 1
    found=true
  done < <(find "$target" ! -type d -print0)
  "$found"
}

saved_links="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/old-links-$(date +%Y%m%d-%H%M%S)"
move_aside() {
  local destination="$saved_links/${1#"$HOME/"}"
  mkdir -p "$(dirname "$destination")"
  mv "$1" "$destination"
  printf 'Moved an old link: %s\n' "$1"
}

# Home Manager silently skips an existing link that has the same contents.
# Stop instead, so that each managed path has one owner.
conflicts=0
old_links=()
while IFS= read -r -d '' source; do
  target="$HOME/${source#"$generation/home-files/"}"
  [[ -e "$target" || -L "$target" ]] || continue
  if [[ -L "$target" && "$(readlink "$target")" == /nix/store/*-home-manager-files/* ]]; then
    continue
  fi
  if is_old_link "$target"; then
    old_links+=("$target")
    continue
  fi
  printf 'Existing target is not managed by Home Manager: %s\n' "$target" >&2
  conflicts=$((conflicts + 1))
done < <(find "$generation/home-files/" -type l -print0)

# An app owns these files now. rcm linked them to files that the repository no longer has.
merged_files="$(nix eval --impure --raw "$flake#homeConfigurations.current.config.dotfiles.mergedSettings" \
  --apply 'programs: builtins.concatStringsSep "\n" (builtins.concatMap builtins.attrNames (builtins.attrValues programs))')"
while IFS= read -r path; do
  target="$HOME/$path"
  if [[ -L "$target" && ! -e "$target" ]] && is_old_link "$target"; then
    old_links+=("$target")
  fi
done <<< "$merged_files"

if ((${#old_links[@]} > 0)) && ! "$replace_old_links"; then
  printf 'Old link to this repository: %s\n' "${old_links[@]}" >&2
  printf 'To replace the old links, run: %s --replace-old-links\n' "$0" >&2
fi
if ((conflicts > 0)); then
  printf 'Inspect these files and move them before you apply the configuration.\n' >&2
  exit 1
fi
if ((${#old_links[@]} > 0)); then
  "$replace_old_links" || exit 1
  for target in "${old_links[@]}"; do move_aside "$target"; done
  printf 'The old links are in %s\n' "$saved_links"
fi

if "$check_only"; then
  printf 'No conflicts found. Built %s\n' "$generation"
  exit 0
fi

# These are the two steps of "home-manager switch". Run them directly so that a
# new computer does not need Home Manager first. The first step records the
# generation, so that you can go back to it.
profiles="${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles"
mkdir -p "$profiles"
nix-env --profile "$profiles/home-manager" --set "$generation"
exec "$generation/activate" --driver-version 1
