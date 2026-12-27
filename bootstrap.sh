#!/usr/bin/env bash
# This script sets up a computer from a new clone. It installs Nix and applies the
# configuration. You can run it again at any time. It does not install Homebrew.
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
NIX_PROFILE_SCRIPT="${NIX_PROFILE_SCRIPT:-/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh}"

load_nix() {
  if ! command -v nix >/dev/null 2>&1 && [[ -r "$NIX_PROFILE_SCRIPT" ]]; then
    # The script from Nix can read variables that do not have a value.
    set +u
    source "$NIX_PROFILE_SCRIPT"
    set -u
  fi
  command -v nix >/dev/null 2>&1
}

install_nix() {
  local installer
  installer="$(mktemp "${TMPDIR:-/tmp}/nix-installer.XXXXXXXX")"
  printf 'This script now installs Nix. The Nix installer uses sudo. It changes the shell configuration of the system.\n'
  curl --fail --location --output "$installer" https://nixos.org/nix/install
  sh "$installer" --daemon
  rm -f "$installer"
}

case "$(uname -s)" in
  Darwin | Linux) ;;
  *)
    printf 'This script does not support the operating system %s. Use macOS or Linux.\n' "$(uname -s)" >&2
    exit 1
    ;;
esac

if [[ ! -f machine.toml ]]; then
  cp machine.example.toml machine.toml
  printf 'The script made the file machine.toml. Edit it for this computer. Then run this script again.\n'
  exit 0
fi

if ! load_nix; then
  install_nix
  if ! load_nix; then
    printf 'This shell cannot find Nix. Open a new terminal. Then run this script again.\n' >&2
    exit 1
  fi
fi

# A new computer does not have an SSH key. The submodules are public, so use HTTPS.
git -c url.https://github.com/.insteadOf=git@github.com: submodule update --init --recursive

./apply.sh
printf 'The script applied the configuration. README.md has the remaining steps.\n'
