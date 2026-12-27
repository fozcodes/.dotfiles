{ pkgs, ... }:
{
  home.packages = [ pkgs.tmux ];
  dotfiles.links.tmux.".tmux.conf" = "tmux.conf";
}
