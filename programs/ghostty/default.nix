{ pkgs, unstable, ... }:
{
  # Nix cannot build Ghostty on macOS. On macOS, use the build from the developer.
  home.packages = [ (if pkgs.stdenv.hostPlatform.isDarwin then unstable.ghostty-bin else unstable.ghostty) ];
  dotfiles.links.ghostty.".config/ghostty" = "config";
}
