# Every computer gets these items. A server gets only these items.
{ username, homeDirectory, ... }:
{
  imports = [
    ../lib/links.nix
    ../lib/merged-settings.nix
    ../packages/common.nix

    ../programs/bash
    ../programs/claude
    ../programs/docker
    ../programs/fish
    ../programs/git
    ../programs/herdr
    ../programs/jujutsu
    ../programs/neovim
    ../programs/pi
    ../programs/ssh
    ../programs/starship
    ../programs/tmux
    ../programs/vim
  ];

  home.username = username;
  home.homeDirectory = homeDirectory;
  home.stateVersion = "25.11";
  programs.home-manager.enable = true;
}
