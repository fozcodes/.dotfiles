{ unstable, ... }:
{
  home.packages = [ unstable.neovim ];
  dotfiles.links.neovim = {
    ".config/nvim/init.lua" = "init.lua";
    ".config/nvim/lua" = "lua";
    ".config/nvim/tests" = "tests";
    ".config/nvim/utils" = "utils";
  };
}
