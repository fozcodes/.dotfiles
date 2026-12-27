{ pkgs, ... }:
{
  home.packages = [ pkgs.git ];
  dotfiles.links.git = {
    ".gitconfig" = "gitconfig";
    ".gitignore" = "gitignore";
  };
  dotfiles.privateLinks.git.".gitconfig.private" = "gitconfig.private";
}
