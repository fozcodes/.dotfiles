{ pkgs, ... }:
{
  home.packages = [ pkgs.emacs ];
  dotfiles.links.emacs = {
    ".emacs.d/init.el" = "init.el";
    ".emacs.d/evil-easymotion.el" = "evil-easymotion.el";
    ".emacs.d/sensible-defaults.el" = "sensible-defaults.el";
    ".emacs.d/themes/molokai-theme.el" = "themes/molokai-theme.el";
  };
}
