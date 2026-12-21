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
      theme = name: builtins.path {
        path = builtins.toPath "${root}/config/ghostty/themes/${name}";
        inherit name;
      };
      pkgs = nixpkgs.legacyPackages.${builtins.currentSystem};
    in {
      homeConfigurations.work-mac = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [ {
          home.username = required "USER" username;
          home.homeDirectory = required "HOME" home;
          home.stateVersion = "25.11";
          programs.home-manager.enable = true;
          home.file = {
            ".config/ghostty/themes/nightfox".source = theme "nightfox";
            ".config/ghostty/themes/warm-burnout-dark".source = theme "warm-burnout-dark";
            ".config/ghostty/themes/warm-burnout-light".source = theme "warm-burnout-light";
          };
        } ];
      };
    };
}
