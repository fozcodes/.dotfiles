# Command-line tools for a computer with a desktop.
{ pkgs, unstable, ... }:
{
  home.packages = with pkgs; [
    # Cloud
    unstable.argo-workflows
    aws-iam-authenticator
    awscli2
    databricks-cli
    k9s
    kubectl
    kubeseal
    openconnect
    podman
    podman-compose
    saml2aws
    snowflake-cli
    ssm-session-manager-plugin
    stoken
    unstable._1password-cli

    # Development
    autoconf
    automake
    beads
    chromedriver
    cmake
    exercism
    unstable.gemini-cli
    mkcert
    ngrok
    ninja
    nushell
    pkg-config
    pqrs
    siege
    xan
    yarn
    (callPackage ./custom/jupyterlab.nix { })
    (callPackage ./custom/playwright-cli { })
    (callPackage ./custom/serverless { })
    (callPackage ./custom/telnet.nix { })
    (callPackage ./custom/thefuck.nix { })
    (callPackage ./custom/try.nix { })
    (callPackage ./custom/xsv.nix { })

    # Documents, images, and video
    unstable.ffmpeg
    unstable.ghostscript
    unstable.imagemagick
    (unstable.tesseract.override { enableLanguages = [ "eng" "osd" ]; })
    graphviz
    html-tidy
    magic-wormhole
    pandoc # JupyterLab exports notebooks with this.
    python3Packages.weasyprint
    texliveFull
    tealdeer # Installs the tldr command.
  ];
}
