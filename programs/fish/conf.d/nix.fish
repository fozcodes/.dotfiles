# Load the Nix environment. The Nix installer puts this only in the Fish of the system.
set -l nix_daemon_script /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
if test -e $nix_daemon_script
  source $nix_daemon_script
end

# Tell Nix programs where the macOS fonts are.
if test (uname) = Darwin; and test -e ~/.config/fontconfig/fonts.conf
  set -gx FONTCONFIG_FILE ~/.config/fontconfig/fonts.conf
end
