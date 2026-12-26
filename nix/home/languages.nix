# ASDF manages project runtimes. Nix supplies the libraries to compile them.
{ lib, pkgs, ... }:
let
  libraries = pkgs.callPackage ../packages/asdf-libraries.nix { };
in
{
  dotfiles.live = [
    "asdfrc"
    "default-npm-packages"
    "ipython/profile_default/ipython_config.py"
    "ipython/profile_default/startup/00_pandas_options.py"
  ];

  # config/fish/conf.d/python_bullshit.fish uses this path.
  xdg.dataFile."asdf-libraries".source = libraries;

  # A compiled runtime contains the store path of each library. Nix does not know
  # that, so keep each library set until you delete its link by hand.
  home.activation.keepAsdfLibraries = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run mkdir -p "$HOME/.local/state/dotfiles/asdf-libraries"
    run nix-store --realise ${libraries} \
      --add-root "$HOME/.local/state/dotfiles/asdf-libraries/${builtins.substring 11 12 (toString libraries)}" > /dev/null
  '';
}
