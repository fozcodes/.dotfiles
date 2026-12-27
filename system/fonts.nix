# A computer with a desktop also gets these fonts. On macOS, Home Manager copies them to
# ~/Library/Fonts/HomeManager.
{ pkgs, ... }:
{
  fonts.fontconfig.enable = pkgs.stdenv.hostPlatform.isLinux;

  home.packages = with pkgs; [
    iosevka-bin
    nerd-fonts.hack
    nerd-fonts.iosevka-term
    nerd-fonts.symbols-only
    victor-mono
  ];
}
