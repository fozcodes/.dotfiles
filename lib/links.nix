# Links places in the home directory to files in programs/. For example, in
# programs/git/default.nix:
#
#   dotfiles.links.git = { ".gitconfig" = "gitconfig"; };
#
# links ~/.gitconfig to programs/git/gitconfig.
{ config, lib, root, ... }:
let
  # { git = { ".gitconfig" = "gitconfig"; }; } -> { ".gitconfig" = "programs/git/gitconfig"; }
  flatten = links: lib.concatMapAttrs
    (program: lib.mapAttrs (_: file: "programs/${program}/${file}")) links;
  exists = _: file: builtins.pathExists "${root}/${file}";
  links = flatten config.dotfiles.links;
  privateLinks = flatten config.dotfiles.privateLinks;
  linkOption = description: lib.mkOption {
    type = lib.types.attrsOf (lib.types.attrsOf lib.types.str);
    default = { };
    inherit description;
  };
in
{
  options.dotfiles = {
    links = linkOption "For each program, the home path and the file. A missing file stops the build.";
    privateLinks = linkOption "The same for files that Git ignores. A missing file gives a warning and no link.";
  };

  config = {
    assertions = lib.mapAttrsToList (home: file: {
      assertion = exists home file;
      message = "${file} is missing from ${root}. ~/${home} needs it.";
    }) links;
    warnings = lib.mapAttrsToList (home: file: "The private file ${file} is missing, so ~/${home} is not linked.")
      (lib.filterAttrs (home: file: !exists home file) privateLinks);
    home.file = lib.mapAttrs (_: file: {
      source = config.lib.file.mkOutOfStoreSymlink "${root}/${file}";
    }) (links // lib.filterAttrs exists privateLinks);
  };
}
