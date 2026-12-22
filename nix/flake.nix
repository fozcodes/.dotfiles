{
  description = "Standalone Home Manager configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-25.11-darwin";
    home-manager = {
      url = "github:nix-community/home-manager/release-25.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, ... }:
    let
      dotfiles = builtins.getEnv "DOTFILES_NIX_ROOT";
      username = builtins.getEnv "USER";
      home = builtins.getEnv "HOME";
      required = name: value:
        if value == "" then throw "${name} is required; use the apply script"
        else value;
      root = required "DOTFILES_NIX_ROOT" dotfiles;
      pkgs = nixpkgs.legacyPackages.${builtins.currentSystem};
    in {
      homeConfigurations.work-mac = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit root username home required; };
        modules = [ ./home.nix ];
      };
    };
}
