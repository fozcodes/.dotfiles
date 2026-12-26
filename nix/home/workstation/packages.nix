{ pkgs, ... }:
{
  home.packages = with pkgs; [
    beads
    databricks-cli
    kubectl
    nushell
    podman-compose
    python3Packages.weasyprint
    snowflake-cli
    (callPackage ../../packages/leaf.nix { })
    (callPackage ../../packages/playwright-cli { })
  ];
}
