{ pkgs, ... }:
{
  home.packages = with pkgs; [ btop cloudflared pwgen tree-sitter yq-go ];
}
