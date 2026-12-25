{ config, lib, ... }:
{
  dotfiles.live = lib.mkIf (builtins.elem "rex" config.machine.features) [ "config/rex" ];
}
