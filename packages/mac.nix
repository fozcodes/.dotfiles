# Command-line tools for macOS only.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    mas
    vfkit # Podman runs its virtual machine with this.
    (callPackage ./custom/gnu-prefixed.nix { })
  ];
}
