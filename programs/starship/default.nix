{ pkgs, ... }:
{
  home.packages = [ pkgs.starship ];
  dotfiles.links.starship.".config/starship.toml" = "starship.toml";
}
