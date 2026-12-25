# Herdr keeps logs, sessions, and plugin state in the same directory, so link only its configuration.
{
  dotfiles.live = [
    "config/herdr/config.toml"
    "config/herdr/plugins/config/vv.golden-ratio/config.toml"
    "config/herdr/vendor"
  ];
}
