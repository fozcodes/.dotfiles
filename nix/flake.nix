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
      standaloneFiles = [
        "aliases.local"
        "functions.local"
        "bash_profile"
        "bashrc"
        "gitignore"
        "jjconfig.toml"
        "sql-formatter.config.json"
        "default-npm-packages"
      ];
      pkgs = nixpkgs.legacyPackages.${builtins.currentSystem};
    in {
      homeConfigurations.work-mac = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [ ({ config, ... }: {
          assertions = (map (name: {
            assertion = builtins.pathExists "${root}/${name}";
            message = "The ${name} configuration file is missing.";
          }) standaloneFiles) ++ [
            {
              assertion = builtins.pathExists "${root}/config/fish/conf.d";
              message = "The Fish configuration directory is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/config/fish/config.fish";
              message = "The Fish startup configuration file is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/config/ghostty";
              message = "The Ghostty configuration directory is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/config/alacritty";
              message = "The Alacritty configuration directory is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/config/kitty";
              message = "The Kitty configuration directory is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/config/leaf";
              message = "The Leaf configuration directory is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/config/rex";
              message = "The Rex configuration directory is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/config/ssh";
              message = "The SSH configuration directory is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/config/nvim/init.lua";
              message = "The Neovim startup configuration file is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/config/nvim/lua";
              message = "The Neovim Lua configuration directory is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/config/nvim/tests";
              message = "The Neovim tests directory is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/config/nvim/utils";
              message = "The Neovim utilities directory is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/config/starship.toml";
              message = "The Starship configuration file is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/tmux.conf";
              message = "The tmux configuration file is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/asdfrc";
              message = "The ASDF configuration file is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/vimrc";
              message = "The Vim configuration file is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/gitconfig";
              message = "The Git configuration file is missing.";
            }
            {
              assertion = builtins.pathExists "${root}/gitconfig.private";
              message = "The private Git configuration file is missing.";
            }
          ];
          home.username = required "USER" username;
          home.homeDirectory = required "HOME" home;
          home.stateVersion = "25.11";
          programs.home-manager.enable = true;
          home.file = (builtins.listToAttrs (map (name: {
            name = ".${name}";
            value.source = config.lib.file.mkOutOfStoreSymlink "${root}/${name}";
          }) standaloneFiles)) // {
            ".config/fish/conf.d".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/fish/conf.d";
            ".config/fish/config.fish".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/fish/config.fish";
            ".config/ghostty".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/ghostty";
            ".config/alacritty".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/alacritty";
            ".config/kitty".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/kitty";
            ".config/leaf".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/leaf";
            ".config/rex".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/rex";
            ".config/ssh".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/ssh";
            ".config/nvim/init.lua".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/nvim/init.lua";
            ".config/nvim/lua".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/nvim/lua";
            ".config/nvim/tests".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/nvim/tests";
            ".config/nvim/utils".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/nvim/utils";
            ".config/starship.toml".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/starship.toml";
            ".tmux.conf".source = config.lib.file.mkOutOfStoreSymlink "${root}/tmux.conf";
            ".asdfrc".source = config.lib.file.mkOutOfStoreSymlink "${root}/asdfrc";
            ".vimrc".source = config.lib.file.mkOutOfStoreSymlink "${root}/vimrc";
            ".gitconfig".source = config.lib.file.mkOutOfStoreSymlink "${root}/gitconfig";
            ".gitconfig.private".source = config.lib.file.mkOutOfStoreSymlink "${root}/gitconfig.private";
          };
        }) ];
      };
    };
}
