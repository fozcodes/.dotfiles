# ASDF manages project runtimes. Nix does not install them.
{
  dotfiles.live = [
    "asdfrc"
    "default-npm-packages"
    "ipython/profile_default/ipython_config.py"
    "ipython/profile_default/startup/00_pandas_options.py"
  ];
}
