# Configuration that every computer gets, servers included. ./workstation and
# ./darwin add to it.
{ username, homeDirectory, ... }:
{
  imports = [
    ./links.nix
    ./merged.nix
    ./packages.nix
    ./shell.nix
    ./editors.nix
    ./git.nix
    ./languages.nix
    ./agents.nix
    ./herdr.nix
    ./tools.nix
  ];

  home.username = username;
  home.homeDirectory = homeDirectory;
  home.stateVersion = "25.11";
  programs.home-manager.enable = true;
}
