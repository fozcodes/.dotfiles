#!/usr/bin/env bash
# Sets up a computer from a new clone: installs Nix and applies this configuration.
# You can run it again at any time. It does not install Homebrew software.
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
NIX_PROFILE_SCRIPT="${NIX_PROFILE_SCRIPT:-/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh}"

load_nix() {
  if ! command -v nix >/dev/null 2>&1 && [[ -r "$NIX_PROFILE_SCRIPT" ]]; then
    # The Nix profile script can refer to unset variables.
    set +u
    source "$NIX_PROFILE_SCRIPT"
    set -u
  fi
  command -v nix >/dev/null 2>&1
}

install_nix() {
  local installer
  installer="$(mktemp "${TMPDIR:-/tmp}/nix-installer.XXXXXXXX")"
  printf 'Installing Nix. The official installer uses sudo and changes the system shell profiles.\n'
  curl --fail --location --output "$installer" https://nixos.org/nix/install
  sh "$installer" --daemon
  rm -f "$installer"
}

case "$(uname -s)" in
  Darwin | Linux) ;;
  *)
    printf 'Unsupported operating system: %s\n' "$(uname -s)" >&2
    exit 1
    ;;
esac

if [[ ! -f machine.toml ]]; then
  cp machine.example.toml machine.toml
  printf 'Created machine.toml. Edit it for this computer, then run this script again.\n'
  exit 0
fi

if ! load_nix; then
  install_nix
  if ! load_nix; then
    printf 'Nix is not available in this shell. Open a new terminal and run this script again.\n' >&2
    exit 1
  fi
fi

# The submodules are public. HTTPS works before this computer has an SSH key.
git -c url.https://github.com/.insteadOf=git@github.com: submodule update --init --recursive

./apply-home.sh
printf 'The configuration is applied. For the remaining steps, see README.md.\n'
