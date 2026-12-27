# Home Manager copies these to ~/Library/Fonts/HomeManager on macOS.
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
