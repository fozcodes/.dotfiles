# Command-line tools that every computer gets, servers included.
{ pkgs, unstable, ... }:
{
  home.packages = with pkgs; [
    # Shell
    bash-completion
    bashInteractive # Scripts need a newer Bash than the one in macOS.
    direnv
    fish
    fzf
    peco
    starship
    tmux

    # Files and text
    bat
    fd
    jq
    less
    lsd
    unstable.neovim
    ripgrep
    tree
    vim
    yq-go

    # Version control
    gh
    git
    git-filter-repo
    jujutsu
    tree-sitter

    # System and network
    btop
    cloudflared
    gnupg
    htop
    pwgen
    tcptraceroute
    wget
  ];
}
