# Mac apps without configuration in this repository. Home Manager copies them to ~/Applications/Home Manager Apps.
# They do not update themselves. "nix flake update" updates them.
#
# Before you add an app, make sure that its package keeps the signature of the
# developer (codesign -dv). macOS uses the signature to protect saved passwords.
# Brewfile lists the apps that Nix cannot manage.
{ config, lib, unstable, ... }:
let
  apps = {
    inherit (unstable) chatgpt discord keycastr postman slack vscode;
  };
in
{
  options.machine.companyApps = lib.mkOption {
    type = lib.types.listOf (lib.types.enum (lib.attrNames apps));
    default = [ ];
    description = "Apps that a company installs on this computer. Nix does not install them.";
  };

  config.home.packages = lib.attrValues (removeAttrs apps config.machine.companyApps);
}
