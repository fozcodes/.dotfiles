# Herdr keeps logs, sessions, and plugin state in the same directory, so link only its configuration.
# Run register-plugins.sh once on each computer.
{ pkgs, ... }:
{
  home.packages = [ pkgs.herdr ];
  dotfiles.links.herdr = {
    ".config/herdr/config.toml" = "config.toml";
    ".config/herdr/plugins/config/vv.golden-ratio/config.toml" = "golden-ratio.toml";
    ".config/herdr/vendor" = "vendor";
  };
}
