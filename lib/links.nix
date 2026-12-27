# This module makes links from the home directory to files in programs/. For
# example, programs/git/default.nix contains this line:
#
#   dotfiles.links.git = { ".gitconfig" = "gitconfig"; };
#
# The line makes a link from ~/.gitconfig to programs/git/gitconfig.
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
    links = linkOption "For each program, the path in the home directory and the file. If a file is missing, the build stops.";
    privateLinks = linkOption "The same for files that Git ignores. If a file is missing, Nix shows a warning and does not make the link.";
  };

  config = {
    assertions = lib.mapAttrsToList (home: file: {
      assertion = exists home file;
      message = "The file ${file} is missing. The link ~/${home} needs it.";
    }) links;
    warnings = lib.mapAttrsToList (home: file: "The private file ${file} is missing. Nix did not make the link ~/${home}.")
      (lib.filterAttrs (home: file: !exists home file) privateLinks);
    home.file = lib.mapAttrs (_: file: {
      source = config.lib.file.mkOutOfStoreSymlink "${root}/${file}";
    }) (links // lib.filterAttrs exists privateLinks);
  };
}
