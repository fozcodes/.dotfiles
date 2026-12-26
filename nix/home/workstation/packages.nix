# Command-line tools for a computer with a desktop.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # Cloud
    aws-iam-authenticator
    awscli2
    databricks-cli
    k9s
    kubectl
    kubeseal
    openconnect
    podman-compose
    saml2aws
    snowflake-cli
    stoken

    # Development
    beads
    exercism
    herdr
    mkcert
    nushell
    pqrs
    siege
    xan
    yarn
    (callPackage ../../packages/playwright-cli { })
    (callPackage ../../packages/try.nix { })

    # Documents and files
    graphviz
    html-tidy
    magic-wormhole
    python3Packages.weasyprint
    tealdeer # Installs the tldr command.
    (callPackage ../../packages/leaf.nix { })
  ];
}
