#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT
export TEST_FLAKE_DIR="$ROOT/nix" TEST_PRIVATE_ROOT="$TEST_DIR/private" TEST_SOURCE=present
export NIX_CONFIG="${NIX_CONFIG:+$NIX_CONFIG
}extra-experimental-features = nix-command flakes"
NIX="$(command -v nix || true)"
if [[ -z "$NIX" && -x /nix/var/nix/profiles/default/bin/nix ]]; then
  NIX=/nix/var/nix/profiles/default/bin/nix
fi
if [[ -z "$NIX" ]]; then
  printf 'Nix is required to test private files.\n' >&2
  exit 1
fi
mkdir -p "$TEST_PRIVATE_ROOT"
printf 'private fixture content\n' > "$TEST_PRIVATE_ROOT/present"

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
      (import (flake.outPath + "/private-files.nix") {
        privateRoot = builtins.getEnv "TEST_PRIVATE_ROOT";
        files = {
          ".config/example" = { source = builtins.getEnv "TEST_SOURCE"; };
          ".config/optional" = { source = "missing"; required = false; };
        };
      })
    ];
  };
in {
  source = configuration.config.home.file.".config/example".source;
  optionalPresent = builtins.hasAttr ".config/optional" configuration.config.home.file;
  activation = configuration.activationPackage;
}
NIXEXPR
)

source_path="$($NIX build --offline --impure --no-link --print-out-paths --expr "($expression).source")"
[[ -L "$source_path" ]]
[[ "$(readlink "$source_path")" == "$TEST_PRIVATE_ROOT/present" ]]
[[ "$($NIX eval --offline --impure --raw --expr "if ($expression).optionalPresent then \"yes\" else \"no\"")" == no ]]
generation="$($NIX build --offline --impure --no-link --print-out-paths --expr "($expression).activation")"
[[ -L "$generation/home-files/.config/example" ]]
[[ "$(readlink "$generation/home-files/.config/example")" == "$source_path" ]]
[[ ! -e "$generation/home-files/.config/optional" ]]

rm "$TEST_PRIVATE_ROOT/present"
if $NIX eval --offline --impure --raw --expr "($expression).activation.drvPath" > "$TEST_DIR/output" 2>&1; then
  printf 'A missing required private file must stop evaluation.\n' >&2
  exit 1
fi
grep -q 'Required private files are missing' "$TEST_DIR/output"

printf 'outside fixture\n' > "$TEST_DIR/outside"
export TEST_SOURCE=../outside
if $NIX eval --offline --impure --raw --expr "($expression).activation.drvPath" > "$TEST_DIR/output" 2>&1; then
  printf 'A private source outside the private directory must fail.\n' >&2
  exit 1
fi
grep -q 'Private file sources must be relative paths' "$TEST_DIR/output"
printf 'Private file tests passed.\n'
