{ pkgs, ... }:
{
  home.packages = [ pkgs.fish ];
  dotfiles.links.fish = {
    ".config/fish/config.fish" = "config.fish";
    ".config/fish/conf.d" = "conf.d";
    ".save_notes.fish" = "save_notes.fish";
  };
}
