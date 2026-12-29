# A Mac also gets these apps. Home Manager copies them to
# ~/Applications/Home Manager Apps. The apps do not update themselves. To update
# them, run "nix flake update", and then run apply.sh.
#
# To search nix for apps (it's fuzzy and searches descriptions by default):
# - fuzzy: `nix --extra-experimental-features 'nix-command flakes' search nixpkgs [app-name]`
# - exact: `nix --extra-experimental-features 'nix-command flakes' search nixpkgs#[app-name] '^'`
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
  options.machine = {
    companyApps = lib.mkOption {
      type = lib.types.listOf (lib.types.enum (lib.attrNames apps));
      default = [ ];
      description = "The apps that a company installs on this computer. Nix does not install them.";
    };
    extraNixApps = lib.mkOption {
      type = lib.types.listOf (lib.types.addCheck lib.types.str (name: builtins.hasAttr name unstable));
      default = [ ];
      description = "Additional Nix package names for this Mac.";
    };
    extraBrewCasks = lib.mkOption {
      type = lib.types.listOf (lib.types.strMatching "[a-zA-Z0-9][a-zA-Z0-9+_.@/-]*");
      default = [ ];
      description = "Additional Homebrew casks for this Mac.";
    };
  };

  config.home.packages = lib.attrValues (removeAttrs apps config.machine.companyApps)
    ++ map (name: builtins.getAttr name unstable)
      (lib.subtractLists config.machine.companyApps config.machine.extraNixApps);
}
