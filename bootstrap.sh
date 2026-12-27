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

# Read the system configuration without user or shell overrides.
system_setting() {
  env -i PATH="$PATH" HOME="$HOME" NIX_CONF_DIR=/etc/nix NIX_USER_CONF_FILES=/dev/null \
    nix --extra-experimental-features nix-command config show "$1"
}

configure_sandbox() {
  local sandbox fallback pending
  pending="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/nix-daemon-restart-pending"
  sandbox="$(system_setting sandbox)"
  fallback="$(system_setting sandbox-fallback)"
  if [[ "$sandbox" == true && "$fallback" == false && ! -e "$pending" ]]; then
    return
  fi

  mkdir -p "$(dirname "$pending")"
  touch "$pending"
  if [[ "$sandbox" != true || "$fallback" != false ]]; then
    printf 'Nix will enable the build sandbox in /etc/nix/nix.conf. sudo asks for your password.\n'
    printf '\nsandbox = true\nsandbox-fallback = false\n' | sudo tee -a /etc/nix/nix.conf >/dev/null
  fi
  case "$(uname -s)" in
    Darwin) sudo launchctl kickstart -k system/org.nixos.nix-daemon ;;
    Linux) sudo systemctl restart nix-daemon.service ;;
  esac || {
    printf 'Could not restart the Nix daemon. Restart it before you run bootstrap.sh again.\n' >&2
    exit 1
  }
  [[ "$(system_setting sandbox)" == true && "$(system_setting sandbox-fallback)" == false ]] || {
    printf 'The Nix system configuration did not accept the sandbox settings. Check /etc/nix/nix.conf.\n' >&2
    exit 1
  }
  rm -f "$pending"
}

configure_sandbox

# A new computer does not have an SSH key. The submodules are public, so use HTTPS.
git -c url.https://github.com/.insteadOf=git@github.com: submodule update --init --recursive

./apply.sh
printf 'The script applied the configuration. README.md has the remaining steps.\n'
