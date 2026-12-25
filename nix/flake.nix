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
      lib = nixpkgs.lib;

      required = name:
        let value = builtins.getEnv name;
        in if value == "" then throw "${name} is required; use the apply script" else value;

      # machine.toml describes this clone's computer. Git ignores it.
      machineFile = "${required "DOTFILES_NIX_ROOT"}/machine.toml";
      machine =
        if builtins.pathExists machineFile then builtins.fromTOML (builtins.readFile machineFile)
        else throw "machine.toml is missing; copy machine.example.toml to machine.toml and edit it";

      # Modules cannot choose imports from pkgs, so the platform folder is chosen here.
      mkHome = { system, machine }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${system};
          extraSpecialArgs = {
            root = required "DOTFILES_NIX_ROOT";
            username = required "USER";
            homeDirectory = required "HOME";
          };
          modules = [ ./machine.nix { inherit machine; } ./home ]
            ++ lib.optional (lib.hasSuffix "-darwin" system) ./home/darwin;
        };

      # Generic combinations for tests. These are not real computers.
      profiles = lib.listToAttrs (lib.concatMap ({ name, system }:
        map (role: {
          name = "${name}-${role}";
          value = mkHome {
            inherit system;
            machine = { inherit role; features = [ "rex" ]; };
          };
        }) [ "work" "personal" ]) [
          { name = "darwin"; system = "aarch64-darwin"; }
          { name = "linux"; system = "x86_64-linux"; }
        ]);
    in {
      homeConfigurations = profiles // {
        current = mkHome { system = builtins.currentSystem; inherit machine; };
      };
    };
}
