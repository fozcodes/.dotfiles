# This script from Nix adds the nix command to PATH. Fish from Nix does not load it
# by default.
set -l nix_daemon_script /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
if test -e $nix_daemon_script
  source $nix_daemon_script
end

# Programs from Nix use this file to find the macOS fonts.
if test (uname) = Darwin; and test -e ~/.config/fontconfig/fonts.conf
  set -gx FONTCONFIG_FILE ~/.config/fontconfig/fonts.conf
end
