#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'Usage: %s [--check | --replace-old-links]\n' "$0" >&2
  printf '  --check  Build the configuration and find conflicts. Do not apply it.\n' >&2
  printf '  --replace-old-links  Move the links that rcm made to a backup folder. Then apply.\n' >&2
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
  printf 'The file machine.toml is missing. Copy machine.example.toml to machine.toml. Then edit machine.toml.\n' >&2
  exit 1
fi

if ! command -v nix >/dev/null 2>&1 && [[ -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
  set +u
  source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  set -u
fi

# This reads the system file, not the running daemon. Restart the daemon after a change.
if ! sandbox="$(env -i PATH="$PATH" HOME="$HOME" NIX_CONF_DIR=/etc/nix NIX_USER_CONF_FILES=/dev/null \
  nix --extra-experimental-features nix-command config show sandbox)"; then
  printf 'Cannot read the Nix sandbox setting. Nothing changed.\n' >&2
  exit 1
fi
if [[ "$sandbox" != true ]]; then
  printf 'The Nix system configuration does not enable the build sandbox. Builds can access files outside the Nix store.\n' >&2
  printf 'Continue without the sandbox? [y/N] ' >&2
  if ! read -r answer || [[ "$answer" != y && "$answer" != Y && "$answer" != yes && "$answer" != YES ]]; then
    printf 'Nothing changed. To enable the sandbox, see README.md#enable-the-nix-build-sandbox.\n' >&2
    exit 1
  fi
fi

# With a Git reference, Nix copies only the files that Git tracks to its store.
flake="git+file://$DOTFILES_ROOT"
generation="$(nix build --impure --no-link --print-out-paths "$flake#homeConfigurations.current.activationPackage")"

# rcm is the tool that made the links before Home Manager. It linked ~/.name to
# the file "name" in the top folder of this repository. For a folder, it made a
# normal folder and linked each file in it.
rcm_source() {
  local path="${1#"$HOME/"}"
  printf '%s/%s' "$DOTFILES_ROOT" "${path#.}"
}

# This function succeeds if TARGET is a link from rcm. It also succeeds if TARGET
# is a folder that contains only such links.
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
  printf 'Moved this old link: %s\n' "$1"
}

# If a different link has the same contents, Home Manager does not replace it and
# does not stop. This script stops, because each path must have one owner.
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
  printf 'Home Manager did not make this file: %s\n' "$target" >&2
  conflicts=$((conflicts + 1))
done < <(find "$generation/home-files/" -type l -print0)

# Programs own these files now. rcm linked them to files that are no longer in
# this repository.
merged_files="$(nix eval --impure --raw "$flake#homeConfigurations.current.config.dotfiles.mergedSettings" \
  --apply 'programs: builtins.concatStringsSep "\n" (builtins.concatMap builtins.attrNames (builtins.attrValues programs))')"
while IFS= read -r path; do
  target="$HOME/$path"
  if [[ -L "$target" && ! -e "$target" ]] && is_old_link "$target"; then
    old_links+=("$target")
  fi
done <<< "$merged_files"

if ((${#old_links[@]} > 0)) && ! "$replace_old_links"; then
  printf 'This link is from rcm: %s\n' "${old_links[@]}" >&2
  printf 'To replace the links from rcm, run %s --replace-old-links\n' "$0" >&2
fi
if ((conflicts > 0)); then
  printf 'Nothing changed. Read each file and move it to a different location. Then run this script again.\n' >&2
  exit 1
fi
if ((${#old_links[@]} > 0)); then
  "$replace_old_links" || exit 1
  for target in "${old_links[@]}"; do move_aside "$target"; done
  printf 'The backup folder of the old links is %s\n' "$saved_links"
fi

if "$check_only"; then
  printf 'There are no conflicts. The build is %s\n' "$generation"
  exit 0
fi

# "home-manager switch" does these two steps. This script does them itself,
# because a new computer does not have Home Manager. The first step records the
# generation. You need that record to go back to this generation.
profiles="${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles"
mkdir -p "$profiles"
nix-env --profile "$profiles/home-manager" --set "$generation"
exec "$generation/activate" --driver-version 1
