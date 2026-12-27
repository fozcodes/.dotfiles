# A Mac also gets these apps. Home Manager copies them to
# ~/Applications/Home Manager Apps. The apps do not update themselves. To update
# them, run "nix flake update", and then run apply.sh.
#
# Before you add an app, run "codesign -dv" on the app from Nix. Make sure that the
# app has the signature of its developer. macOS uses the signature to protect saved
# passwords. If the signature is missing, add the app to Brewfile instead.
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
    description = "The apps that a company installs on this computer. Nix does not install them.";
  };

  config.home.packages = lib.attrValues (removeAttrs apps config.machine.companyApps);
}
