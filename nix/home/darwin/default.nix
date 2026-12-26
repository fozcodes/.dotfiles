# Configuration for macOS only.
{
  imports = [
    ./bluetooth-sleep.nix
    ./packages.nix
  ];

  dotfiles.live = [
    "Library/LaunchAgents/com.ian.fosbery.rex-golden-ratio.plist"
  ];
}
