{ pkgs, ... }:
{
  home.packages = [
    pkgs.bash-completion
    pkgs.bashInteractive # Scripts need a newer Bash than the one in macOS.
  ];
  dotfiles.links.bash = {
    ".bash_profile" = "bash_profile";
    ".bashrc" = "bashrc";
    ".git-completion.bash" = "git-completion.bash";
  };
}
