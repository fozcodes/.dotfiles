{ root, entries }:
{ config, lib, ... }:
let
  safeEntry = entry:
    lib.hasPrefix "config/fish/conf.d/" entry.source
    && lib.hasPrefix ".config/fish/conf.d/" entry.target
    && !(lib.elem ".." (lib.splitString "/" entry.source))
    && !(lib.elem ".." (lib.splitString "/" entry.target));
  destinations = map (entry: entry.target) entries;
  shared = builtins.filter (entry: !entry.local) entries;
  local = builtins.filter (entry: entry.local) entries;
  privateFiles = builtins.listToAttrs (map (entry: {
    name = entry.target;
    value.source = entry.source;
  }) local);
  sourceFor = entry:
    let path = "${root}/${entry.source}";
    in builtins.path {
      path = builtins.toPath path;
      name = config.lib.strings.storeFileName (builtins.baseNameOf path);
    };
in
{
  imports = [ (import ./private-files.nix { privateRoot = root; files = privateFiles; }) ];

  assertions = [
    {
      assertion = lib.hasPrefix "/" root;
      message = "The dotfiles root must be an absolute path.";
    }
    {
      assertion = lib.all safeEntry entries;
      message = "Discovered Fish files must remain inside the Fish configuration directory.";
    }
    {
      assertion = builtins.length destinations == builtins.length (lib.unique destinations);
      message = "Discovered Fish files must have distinct destinations.";
    }
    {
      assertion = lib.all (entry: builtins.pathExists "${root}/${entry.source}") entries;
      message = "A discovered Fish source disappeared before evaluation. Run discovery again.";
    }
  ];

  home.file = builtins.listToAttrs (map (entry: {
    name = entry.target;
    value.source = sourceFor entry;
  }) shared);
}
