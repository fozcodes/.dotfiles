# Command-line tools that every computer gets, servers included. A tool with
# configuration in this repository has a folder in programs/ instead.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # Shell
    direnv
    fzf
    peco

    # Files and text
    bat
    fd
    jq
    less
    lsd
    ripgrep
    tree
    yq-go

    # Version control
    gh
    git-filter-repo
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
