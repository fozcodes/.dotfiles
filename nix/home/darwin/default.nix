# Configuration for macOS only.
{ config, lib, ... }:
{
  imports = [
    ./bluetooth-sleep.nix
    ./packages.nix
  ];

  dotfiles.live = lib.mkIf (builtins.elem "rex" config.machine.features) [
    "Library/LaunchAgents/com.ian.fosbery.rex-golden-ratio.plist"
  ];
}
