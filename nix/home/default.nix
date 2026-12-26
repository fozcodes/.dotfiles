# Configuration that every computer gets. ./darwin adds the macOS configuration.
{ username, homeDirectory, ... }:
{
  imports = [
    ./links.nix
    ./merged.nix
    ./packages.nix
    ./shell.nix
    ./terminals.nix
    ./editors.nix
    ./git.nix
    ./languages.nix
    ./agents.nix
    ./herdr.nix
    ./tools.nix
    ./rex.nix
  ];

  home.username = username;
  home.homeDirectory = homeDirectory;
  home.stateVersion = "25.11";
  programs.home-manager.enable = true;
}
