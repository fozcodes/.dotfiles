# A computer with a desktop also gets these items, on macOS and on Linux.
{
  imports = [
    ../packages/workstation.nix
    ../system/fonts.nix

    ../programs/asdf
    ../programs/emacs
    ../programs/ghostty
    ../programs/ipython
    ../programs/leaf
    ../programs/rex
    ../programs/sql-formatter
  ];
}
