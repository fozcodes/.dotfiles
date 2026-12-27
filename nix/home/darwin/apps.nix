# Mac apps. Home Manager copies them to ~/Applications/Home Manager Apps.
# They do not update themselves. "nix flake update" updates them.
#
# Before you add an app, make sure that its package keeps the signature of the
# developer (codesign -dv). macOS uses the signature to protect saved passwords.
# Brewfile lists the apps that Nix cannot manage.
{ pkgs, unstable, ... }:
{
  home.packages = [
    pkgs.emacs
    unstable.chatgpt
    unstable.discord
    unstable.ghostty-bin
    unstable.keycastr
    unstable.postman
    unstable.slack
    unstable.vscode
  ];
}
