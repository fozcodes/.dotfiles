#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT
export TEST_ROOT="$TEST_DIR/repo" TEST_FLAKE_DIR="$ROOT/nix" TEST_MANIFEST="$TEST_DIR/manifest.json"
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
mkdir -p "$TEST_ROOT/config/fish/conf.d"
git -C "$TEST_ROOT" init -q
printf 'private.fish\n' > "$TEST_ROOT/.gitignore"
printf 'shared fixture\n' > "$TEST_ROOT/config/fish/conf.d/shared.fish"
printf 'private fixture\n' > "$TEST_ROOT/config/fish/conf.d/private.fish"
printf 'untracked fixture\n' > "$TEST_ROOT/config/fish/conf.d/untracked.fish"
git -C "$TEST_ROOT" add config/fish/conf.d/shared.fish
python3 "$ROOT/nix/discover-fish.py" --root "$TEST_ROOT" > "$TEST_MANIFEST"

expression=$(cat <<'NIXEXPR'
let
  flake = builtins.getFlake ("path:" + builtins.getEnv "TEST_FLAKE_DIR");
  pkgs = flake.inputs.nixpkgs.legacyPackages.${builtins.currentSystem};
  configuration = flake.inputs.home-manager.lib.homeManagerConfiguration {
    inherit pkgs;
    modules = [
      {
        home.username = "fixture";
        home.homeDirectory = "/home/fixture";
        home.stateVersion = "25.11";
      }
      (import (flake.outPath + "/discovered-fish.nix") {
        root = builtins.getEnv "TEST_ROOT";
        entries = builtins.fromJSON (builtins.readFile (builtins.getEnv "TEST_MANIFEST"));
      })
    ];
  };
in configuration.activationPackage
NIXEXPR
)
generation="$($NIX build --offline --impure --no-link --print-out-paths --expr "$expression")"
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
