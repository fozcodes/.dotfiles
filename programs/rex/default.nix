{ lib, pkgs, ... }:
{
  dotfiles.links.rex = {
    ".config/rex" = "config";
  } // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    "Library/LaunchAgents/com.ian.fosbery.rex-golden-ratio.plist" = "golden-ratio.plist";
  };
}
