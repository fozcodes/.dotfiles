# Command-line tools for macOS only.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    mas
    vfkit # Podman runs its virtual machine with this.
    (callPackage ../../packages/gnu-prefixed.nix { })
  ];
}
