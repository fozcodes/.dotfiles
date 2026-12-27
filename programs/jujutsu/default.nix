{ pkgs, ... }:
{
  home.packages = [ pkgs.jujutsu ];
  dotfiles.links.jujutsu.".jjconfig.toml" = "jjconfig.toml";
}
