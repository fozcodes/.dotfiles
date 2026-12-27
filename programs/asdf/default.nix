# ASDF installs the languages for projects, such as Python and Erlang. Nix supplies the
# libraries that ASDF uses to compile them.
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

  # programs/fish/conf.d/python_bullshit.fish needs this path.
  xdg.dataFile."asdf-libraries".source = libraries;

  # A compiled version of Python or Erlang always uses the exact libraries from its
  # compilation. Nix does not know this and can delete them. This step makes a link to
  # the libraries. Nix does not delete libraries that have such a link.
  home.activation.keepAsdfLibraries = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run mkdir -p "$HOME/.local/state/dotfiles/asdf-libraries"
    run nix-store --realise ${libraries} \
      --add-root "$HOME/.local/state/dotfiles/asdf-libraries/${builtins.substring 11 12 (toString libraries)}" > /dev/null
  '';
}
