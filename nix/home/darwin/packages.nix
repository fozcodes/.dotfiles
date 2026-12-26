# Command-line tools for macOS only.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    mas
    (callPackage ../../packages/gnu-prefixed.nix { })
  ];
}
