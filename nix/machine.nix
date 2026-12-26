# The settings that machine.toml can contain. An unknown or invalid setting stops the build.
{ config, lib, pkgs, ... }:
{
  options.machine = {
    use = lib.mkOption {
      type = lib.types.enum [ "workstation" "server" ];
      description = "What the computer is for. There is no default.";
    };
    features = lib.mkOption {
      type = lib.types.listOf (lib.types.enum [ "bluetooth-sleep" "rex" ]);
      default = [ ];
      description = "Optional modules that this computer uses.";
    };
  };

  config.assertions = [
    {
      assertion = config.machine.use != "server" || pkgs.stdenv.hostPlatform.isLinux;
      message = "machine.toml: a server must run Linux.";
    }
    {
      assertion = config.machine.use == "workstation" || !builtins.elem "rex" config.machine.features;
      message = "machine.toml: the rex feature needs a workstation.";
    }
    {
      assertion = pkgs.stdenv.hostPlatform.isDarwin || !builtins.elem "bluetooth-sleep" config.machine.features;
      message = "machine.toml: the bluetooth-sleep feature needs macOS.";
    }
  ];
}
