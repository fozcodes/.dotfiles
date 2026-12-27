{
  description = "Dotfiles, tools, and apps for my computers";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    # Only for packages that are too old in the release. Modules use it as "unstable".
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, nixpkgs-unstable, home-manager, ... }:
    let
      lib = nixpkgs.lib;

      required = name:
        let value = builtins.getEnv name;
        in if value == "" then throw "${name} is required; use the apply script" else value;

      # machine.toml describes this clone's computer. Git ignores it.
      machineFile = "${required "DOTFILES_ROOT"}/machine.toml";
      machine =
        if builtins.pathExists machineFile then builtins.fromTOML (builtins.readFile machineFile)
        else throw "machine.toml is missing; copy machine.example.toml to machine.toml and edit it";

      # Packages without a free license need a name here.
      config.allowUnfreePredicate = package:
        builtins.elem (lib.getName package) [
          "1password-cli" "chatgpt" "databricks-cli" "discord" "ngrok" "postman" "slack" "vscode"
        ];

      # Modules cannot choose imports from their own options, so choose the files here.
      mkHome = { system, machine }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs { inherit system config; };
          extraSpecialArgs = {
            unstable = import nixpkgs-unstable { inherit system config; };
            root = required "DOTFILES_ROOT";
            username = required "USER";
            homeDirectory = required "HOME";
          };
          modules = [ ./computers/settings.nix { inherit machine; } ./computers/common.nix ]
            ++ lib.optional (machine.use or null == "workstation") ./computers/workstation.nix
            ++ lib.optional (lib.hasSuffix "-darwin" system) ./computers/mac.nix;
        };

      # Each supported use case, for tests. These are not real computers.
      useCases = {
        mac-workstation = mkHome {
          system = "aarch64-darwin";
          machine = { use = "workstation"; features = [ "bluetooth-sleep" ]; };
        };
        linux-workstation = mkHome {
          system = "x86_64-linux";
          machine.use = "workstation";
        };
        linux-server = mkHome {
          system = "x86_64-linux";
          machine.use = "server";
        };
      };
    in {
      homeConfigurations = useCases // {
        current = mkHome { system = builtins.currentSystem; inherit machine; };
      };
    };
}
