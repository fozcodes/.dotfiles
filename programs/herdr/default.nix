# Herdr also keeps logs and sessions in ~/.config/herdr. Make a link to each file, not
# to the folder. On a new computer, run register-plugins.sh one time.
{ pkgs, ... }:
{
  home.packages = [ pkgs.herdr ];
  dotfiles.links.herdr = {
    ".config/herdr/config.toml" = "config.toml";
    ".config/herdr/plugins/config/vv.golden-ratio/config.toml" = "golden-ratio.toml";
    ".config/herdr/vendor" = "vendor";
  };
}
