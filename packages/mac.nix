# A Mac also gets these command-line tools.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    mas
    vfkit # Podman uses this to run its virtual machine.
    (callPackage ./custom/gnu-prefixed.nix { })
  ];
}
