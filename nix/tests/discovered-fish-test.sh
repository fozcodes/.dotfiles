#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT
export TEST_ROOT="$TEST_DIR/repo" TEST_MANIFEST="$TEST_DIR/manifest.json"
export DOTFILES_NIX_ROOT="$TEST_ROOT" DOTFILES_FISH_MANIFEST="$TEST_MANIFEST" USER=fixture HOME="$TEST_DIR/home"
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
export NIX_CONFIG="${NIX_CONFIG:+$NIX_CONFIG
}extra-experimental-features = nix-command flakes"
NIX="$(command -v nix || true)"
if [[ -z "$NIX" && -x /nix/var/nix/profiles/default/bin/nix ]]; then
  NIX=/nix/var/nix/profiles/default/bin/nix
fi
if [[ -z "$NIX" ]]; then
  printf 'Nix is required to test discovered Fish files.\n' >&2
  exit 1
fi
mkdir -p "$TEST_ROOT/config/fish/conf.d" "$TEST_ROOT/config/ghostty/themes" "$HOME"
cp -R "$ROOT/nix" "$TEST_DIR/flake"
mkdir -p "$TEST_DIR/flake/hosts/work-mac"
touch "$TEST_DIR/flake/hosts/work-mac/fish-enabled"
cp "$ROOT/config/ghostty/themes/nightfox" "$ROOT/config/ghostty/themes/warm-burnout-dark" \
  "$ROOT/config/ghostty/themes/warm-burnout-light" "$TEST_ROOT/config/ghostty/themes/"
git -C "$TEST_ROOT" init -q
printf 'private.fish\n' > "$TEST_ROOT/.gitignore"
printf 'shared fixture\n' > "$TEST_ROOT/config/fish/conf.d/shared.fish"
printf 'private fixture\n' > "$TEST_ROOT/config/fish/conf.d/private.fish"
printf 'untracked fixture\n' > "$TEST_ROOT/config/fish/conf.d/untracked.fish"
git -C "$TEST_ROOT" add config/fish/conf.d/shared.fish
python3 "$ROOT/nix/discover-fish.py" --root "$TEST_ROOT" > "$TEST_MANIFEST"

generation="$($NIX build --offline --impure --no-write-lock-file --no-link --print-out-paths \
  "path:$TEST_DIR/flake#homeConfigurations.work-mac.activationPackage")"
files="$generation/home-files/.config/fish/conf.d"
shared_store="$(readlink "$files/shared.fish")"
[[ "$shared_store" == /nix/store/* ]]
cmp "$shared_store" "$TEST_ROOT/config/fish/conf.d/shared.fish"
for name in private.fish untracked.fish; do
  store_link="$(readlink "$files/$name")"
  [[ -L "$store_link" ]]
  [[ "$(readlink "$store_link")" == "$TEST_ROOT/config/fish/conf.d/$name" ]]
done
printf 'Discovered Fish generation tests passed.\n'
