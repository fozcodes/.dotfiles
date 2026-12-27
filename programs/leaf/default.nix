{ pkgs, ... }:
{
  home.packages = [ (pkgs.callPackage ../../packages/custom/leaf.nix { }) ];
  dotfiles.links.leaf.".config/leaf" = "config";
}
