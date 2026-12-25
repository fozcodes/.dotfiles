# Links home paths to files and directories in this repository. Each module lists
# its own paths, relative to the repository root. The home path adds a leading
# dot, except for paths in Library/.
{ config, lib, root, ... }:
let
  cfg = config.dotfiles;
  exists = path: builtins.pathExists "${root}/${path}";
  homePath = path: if lib.hasPrefix "Library/" path then path else ".${path}";
  liveLink = path: lib.nameValuePair (homePath path) {
    source = config.lib.file.mkOutOfStoreSymlink "${root}/${path}";
  };
  paths = description: lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    inherit description;
  };
in
{
  options.dotfiles = {
    live = paths "Tracked paths to link. A missing path stops the build.";
    private = paths "Paths that Git ignores. A missing path gives a warning and no link.";
  };

  config = {
    assertions = map (path: {
      assertion = exists path;
      message = "The managed path ${path} is missing from ${root}.";
    }) cfg.live;
    warnings = map (path: "The private file ${path} is missing from ${root}, so it is not linked.")
      (builtins.filter (path: !exists path) cfg.private);
    home.file = lib.listToAttrs (map liveLink (cfg.live ++ builtins.filter exists cfg.private));
  };
}
