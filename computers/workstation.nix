# What a computer with a desktop also gets, on macOS and Linux.
{
  imports = [
    ../packages/workstation.nix
    ../system/fonts.nix

    ../programs/alacritty
    ../programs/asdf
    ../programs/emacs
    ../programs/ghostty
    ../programs/ipython
    ../programs/kitty
    ../programs/leaf
    ../programs/rex
    ../programs/sql-formatter
  ];
}
