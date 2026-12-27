# Programs from Nix use this file to find the macOS fonts. The variable FONTCONFIG_FILE
# in programs/fish/conf.d/nix.fish has its path.
{
  dotfiles.links.fontconfig.".config/fontconfig/fonts.conf" = "fonts.conf";
}
