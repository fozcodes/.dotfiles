# ASDF manages project runtimes. Nix supplies the libraries to compile them.
{ lib, pkgs, ... }:
let
  libraries = pkgs.callPackage ./libraries.nix { };
in
{
  home.packages = [ pkgs.asdf-vm ];
  dotfiles.links.asdf = {
    ".asdfrc" = "asdfrc";
    ".default-npm-packages" = "default-npm-packages";
  };

  # programs/fish/conf.d/python_bullshit.fish uses this path.
  xdg.dataFile."asdf-libraries".source = libraries;

  # A compiled runtime contains the store path of each library. Nix does not know
  # that, so keep each library set until you delete its link by hand.
  home.activation.keepAsdfLibraries = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run mkdir -p "$HOME/.local/state/dotfiles/asdf-libraries"
    run nix-store --realise ${libraries} \
      --add-root "$HOME/.local/state/dotfiles/asdf-libraries/${builtins.substring 11 12 (toString libraries)}" > /dev/null
  '';
}
