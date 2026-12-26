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

flake="path:$DOTFILES_NIX_ROOT/nix"
generation="$(nix build --impure --no-link --print-out-paths "$flake#homeConfigurations.current.activationPackage")"

# rcm linked each file to this repository. It made real directories and linked
# the files in them. Succeed only if TARGET is such a link to SOURCE, or a
# directory that contains only such links. A link to a deleted file also counts.
is_old_link() {
  local target="$1" source="$2" entry found=false
  [[ -n "$source" ]] || return 1
  if [[ -L "$target" ]]; then
    [[ "$(readlink "$target")" == "$source" ]]
    return
  fi
  [[ -d "$target" ]] || return 1
  while IFS= read -r -d '' entry; do
    [[ -L "$entry" && "$(readlink "$entry")" == "$source/${entry#"$target/"}" ]] || return 1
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
  if is_old_link "$target" "$(readlink "$(readlink "$source")" 2>/dev/null || true)"; then
    old_links+=("$target")
    continue
  fi
  printf 'Existing target is not managed by Home Manager: %s\n' "$target" >&2
  conflicts=$((conflicts + 1))
done < <(find "$generation/home-files/" -type l -print0)

# An app owns these files now. rcm linked them to files that the repository no longer has.
merged_files="$(nix eval --impure --raw "$flake#homeConfigurations.current.config.dotfiles.mergedJson" \
  --apply 'files: builtins.concatStringsSep "\n" (builtins.attrNames files)')"
while IFS= read -r path; do
  target="$HOME/$path"
  if [[ -L "$target" && ! -e "$target" && "$(readlink "$target")" == "$DOTFILES_NIX_ROOT/${path#.}" ]]; then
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
