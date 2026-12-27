{
  description = "The configuration, tools, and apps of my computers";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    # Use this source only for a package that is too old in the release. The name in
    # the modules is "unstable".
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
        in if value == "" then throw "The variable ${name} is empty. Use apply.sh to build the configuration." else value;

      # machine.toml describes the computer that has this clone. Git ignores the file.
      machineFile = "${required "DOTFILES_ROOT"}/machine.toml";
      machine =
        if builtins.pathExists machineFile then builtins.fromTOML (builtins.readFile machineFile)
        else throw "The file machine.toml is missing. Copy machine.example.toml to machine.toml. Then edit machine.toml.";

      # If the license of a package is not free, add the name of the package here.
      config.allowUnfreePredicate = package:
        builtins.elem (lib.getName package) [
          "1password-cli" "chatgpt" "databricks-cli" "discord" "ngrok" "postman" "slack" "vscode"
        ];

      # A module cannot use its own options to select its imports. Select the files here.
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

      # The tests use these three examples. They are not real computers.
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
