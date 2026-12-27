# This file defines the keys and values that machine.toml can contain. If a key or
# a value is not correct, the build stops.
{ config, lib, pkgs, ... }:
{
  options.machine = {
    use = lib.mkOption {
      type = lib.types.enum [ "workstation" "server" ];
      description = "The purpose of the computer. You must set this value.";
    };
    features = lib.mkOption {
      type = lib.types.listOf (lib.types.enum [ "bluetooth-sleep" ]);
      default = [ ];
      description = "The optional features that this computer uses.";
    };
  };

  config.assertions = [
    {
      assertion = config.machine.use != "server" || pkgs.stdenv.hostPlatform.isLinux;
      message = "A server must use Linux. Change the value of use in machine.toml.";
    }
    {
      assertion = pkgs.stdenv.hostPlatform.isDarwin || !builtins.elem "bluetooth-sleep" config.machine.features;
      message = "The feature bluetooth-sleep needs macOS. Remove it from machine.toml.";
    }
  ];
}
