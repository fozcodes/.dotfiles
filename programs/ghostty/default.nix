{ pkgs, unstable, ... }:
{
  # Nix cannot build Ghostty on macOS, so use the release from the developer there.
  home.packages = [ (if pkgs.stdenv.hostPlatform.isDarwin then unstable.ghostty-bin else unstable.ghostty) ];
  dotfiles.links.ghostty.".config/ghostty" = "config";
}
