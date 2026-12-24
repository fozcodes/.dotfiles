{ config, pkgs, root, username, home, required, ... }:

let
  standaloneFiles = [
    "bash_profile"
    "bashrc"
    "git-completion.bash"
    "gitignore"
    "jjconfig.toml"
    "sql-formatter.config.json"
    "default-npm-packages"
    "save_notes.fish"
  ];
  piFiles = [
    "mcp.json"
    "skill-publishers.json"
    "themes/opencode-shade.json"
    "extensions/btw.ts"
    "extensions/comment.ts"
    "extensions/git-main-guard/index.ts"
    "extensions/git-main-guard/logic.ts"
    "extensions/herdr-agent-state.ts"
    "extensions/history-yank.ts"
    "extensions/jira/README.md"
    "extensions/jira/index.ts"
    "extensions/jira/jira.ts"
    "extensions/model-profile.ts"
    "extensions/shaded-input.ts"
    "extensions/slash-anywhere.ts"
    "extensions/split.ts"
    "extensions/toggle-extensions.ts"
    "extensions/toggle-extensions/details.ts"
    "extensions/toggle-extensions/package-config.ts"
    "extensions/toggle-extensions/subagents-template.ts"
    "extensions/toggle-skills.ts"
    "extensions/toggle-skills/display.ts"
    "extensions/toggle-skills/frontmatter.ts"
    "extensions/toggle-skills/provenance.ts"
    "extensions/usage-dashboard/LICENSE"
    "extensions/usage-dashboard/data.ts"
    "extensions/usage-dashboard/export.ts"
    "extensions/usage-dashboard/graph.ts"
    "extensions/usage-dashboard/index.ts"
    "extensions/user-message-border.ts"
  ];
in {
  assertions = (map (name: {
    assertion = builtins.pathExists "${root}/${name}";
    message = "The ${name} configuration file is missing.";
  }) standaloneFiles) ++ (map (name: {
    assertion = builtins.pathExists "${root}/pi/agent/${name}";
    message = "The Pi file ${name} is missing.";
  }) piFiles) ++ [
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
      assertion = builtins.pathExists "${root}/claude/CLAUDE.md";
      message = "The Claude instructions file is missing.";
    }
    {
      assertion = builtins.pathExists "${root}/claude/claude-instructions.md";
      message = "The Claude writing instructions file is missing.";
    }
    {
      assertion = builtins.pathExists "${root}/emacs.d/evil-easymotion.el";
      message = "The Emacs easymotion configuration file is missing.";
    }
    {
      assertion = builtins.pathExists "${root}/emacs.d/init.el";
      message = "The Emacs startup configuration file is missing.";
    }
    {
      assertion = builtins.pathExists "${root}/emacs.d/sensible-defaults.el";
      message = "The Emacs defaults configuration file is missing.";
    }
    {
      assertion = builtins.pathExists "${root}/emacs.d/themes/molokai-theme.el";
      message = "The Emacs theme file is missing.";
    }
    {
      assertion = builtins.pathExists "${root}/config/herdr/config.toml";
      message = "The Herdr configuration file is missing.";
    }
    {
      assertion = builtins.pathExists "${root}/config/herdr/plugins/config/vv.golden-ratio/config.toml";
      message = "The Herdr golden-ratio plugin configuration file is missing.";
    }
    {
      assertion = builtins.pathExists "${root}/config/herdr/vendor";
      message = "The Herdr vendor directory is missing.";
    }
    {
      assertion = builtins.pathExists "${root}/pi/agent/AGENTS.md";
      message = "The Pi instructions configuration file is missing.";
    }
    {
      assertion = builtins.pathExists "${root}/pi/agent/keybindings.json";
      message = "The Pi keybindings configuration file is missing.";
    }
    {
      assertion = builtins.pathExists "${root}/pi/agent/settings.json";
      message = "The Pi settings configuration file is missing.";
    }
    {
      assertion = builtins.pathExists "${root}/ipython/profile_default/ipython_config.py";
      message = "The IPython configuration file is missing.";
    }
    {
      assertion = builtins.pathExists "${root}/ipython/profile_default/startup/00_pandas_options.py";
      message = "The IPython startup configuration file is missing.";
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
    {
      assertion = builtins.pathExists "${root}/docker/config.json";
      message = "The Docker configuration file is missing.";
    }
    {
      assertion = builtins.pathExists "${root}/Library/LaunchAgents/com.ian.fosbery.rex-golden-ratio.plist";
      message = "The Rex LaunchAgent file is missing.";
    }
  ];
  home.username = required "USER" username;
  home.homeDirectory = required "HOME" home;
  home.stateVersion = "25.11";
  home.packages = with pkgs; [ pwgen cloudflared yq-go ];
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
    ".claude/CLAUDE.md".source = config.lib.file.mkOutOfStoreSymlink "${root}/claude/CLAUDE.md";
    ".claude/claude-instructions.md".source = config.lib.file.mkOutOfStoreSymlink "${root}/claude/claude-instructions.md";
    ".emacs.d/evil-easymotion.el".source = config.lib.file.mkOutOfStoreSymlink "${root}/emacs.d/evil-easymotion.el";
    ".emacs.d/init.el".source = config.lib.file.mkOutOfStoreSymlink "${root}/emacs.d/init.el";
    ".emacs.d/sensible-defaults.el".source = config.lib.file.mkOutOfStoreSymlink "${root}/emacs.d/sensible-defaults.el";
    ".emacs.d/themes/molokai-theme.el".source = config.lib.file.mkOutOfStoreSymlink "${root}/emacs.d/themes/molokai-theme.el";
    ".config/herdr/config.toml".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/herdr/config.toml";
    ".config/herdr/plugins/config/vv.golden-ratio/config.toml".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/herdr/plugins/config/vv.golden-ratio/config.toml";
    ".config/herdr/vendor".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/herdr/vendor";
    ".pi/agent/AGENTS.md".source = config.lib.file.mkOutOfStoreSymlink "${root}/pi/agent/AGENTS.md";
    ".pi/agent/keybindings.json".source = config.lib.file.mkOutOfStoreSymlink "${root}/pi/agent/keybindings.json";
    ".pi/agent/settings.json".source = config.lib.file.mkOutOfStoreSymlink "${root}/pi/agent/settings.json";
    ".ipython/profile_default/ipython_config.py".source = config.lib.file.mkOutOfStoreSymlink "${root}/ipython/profile_default/ipython_config.py";
    ".ipython/profile_default/startup/00_pandas_options.py".source = config.lib.file.mkOutOfStoreSymlink "${root}/ipython/profile_default/startup/00_pandas_options.py";
    ".config/starship.toml".source = config.lib.file.mkOutOfStoreSymlink "${root}/config/starship.toml";
    ".tmux.conf".source = config.lib.file.mkOutOfStoreSymlink "${root}/tmux.conf";
    ".asdfrc".source = config.lib.file.mkOutOfStoreSymlink "${root}/asdfrc";
    ".vimrc".source = config.lib.file.mkOutOfStoreSymlink "${root}/vimrc";
    ".gitconfig".source = config.lib.file.mkOutOfStoreSymlink "${root}/gitconfig";
    ".gitconfig.private".source = config.lib.file.mkOutOfStoreSymlink "${root}/gitconfig.private";
    ".docker/config.json".source = config.lib.file.mkOutOfStoreSymlink "${root}/docker/config.json";
    "Library/LaunchAgents/com.ian.fosbery.rex-golden-ratio.plist".source = config.lib.file.mkOutOfStoreSymlink "${root}/Library/LaunchAgents/com.ian.fosbery.rex-golden-ratio.plist";
  } // builtins.listToAttrs (map (name: {
    name = ".pi/agent/${name}";
    value.source = config.lib.file.mkOutOfStoreSymlink "${root}/pi/agent/${name}";
  }) piFiles);
}
