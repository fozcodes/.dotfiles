# Every computer gets these command-line tools. If a tool has configuration in this
# repository, it has a folder in programs/ and is not in this list.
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
