# Configuration for macOS only.
{ config, lib, ... }:
{
  dotfiles.live = lib.mkIf (builtins.elem "rex" config.machine.features) [
    "Library/LaunchAgents/com.ian.fosbery.rex-golden-ratio.plist"
  ];
}
