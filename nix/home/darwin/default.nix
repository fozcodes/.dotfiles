# Configuration for macOS only.
{
  imports = [
    ./apps.nix
    ./bluetooth-sleep.nix
    ./packages.nix
  ];

  dotfiles.live = [
    "config/fontconfig/fonts.conf"
    "Library/LaunchAgents/com.ian.fosbery.rex-golden-ratio.plist"
  ];
}
