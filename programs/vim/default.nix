{ pkgs, ... }:
{
  home.packages = [ pkgs.vim ];
  dotfiles.links.vim.".vimrc" = "vimrc";
}
