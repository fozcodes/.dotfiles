# The settings that machine.toml can contain. An unknown or invalid setting stops the build.
{ lib, ... }:
{
  options.machine = {
    role = lib.mkOption {
      type = lib.types.enum [ "work" "personal" ];
      description = "Whether this is a work or a personal computer. There is no default.";
    };
    features = lib.mkOption {
      type = lib.types.listOf (lib.types.enum [ "rex" ]);
      default = [ ];
      description = "Optional modules that this computer uses.";
    };
  };
}
