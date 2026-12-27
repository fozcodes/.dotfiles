{ pkgs, ... }:
{
  home.packages = [
    pkgs.bash-completion
    pkgs.bashInteractive # The Bash in macOS is too old for some scripts.
  ];
  dotfiles.links.bash = {
    ".bash_profile" = "bash_profile";
    ".bashrc" = "bashrc";
    ".git-completion.bash" = "git-completion.bash";
  };
}
