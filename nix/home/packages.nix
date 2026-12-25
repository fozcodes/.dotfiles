{ pkgs, ... }:
{
  home.packages = with pkgs; [ pwgen cloudflared yq-go ];
}
