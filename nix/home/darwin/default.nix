# Configuration for macOS only.
{ config, lib, ... }:
{
  imports = [ ./packages.nix ];

  dotfiles.live = lib.mkIf (builtins.elem "rex" config.machine.features) [
    "Library/LaunchAgents/com.ian.fosbery.rex-golden-ratio.plist"
  ];
}
