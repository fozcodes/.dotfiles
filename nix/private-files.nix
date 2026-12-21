{ privateRoot, files }:
{ config, lib, ... }:
let
  sourceFor = file: "${privateRoot}/${file.source}";
  isPresent = file: builtins.pathExists (sourceFor file);
  missingRequired = lib.filterAttrs (_: file: (file.required or true) && !(isPresent file)) files;
  invalidSources = lib.filterAttrs (_: file:
    file.source == "" || lib.hasPrefix "/" file.source || lib.elem ".." (lib.splitString "/" file.source)
  ) files;
  available = lib.filterAttrs (_: isPresent) files;
in
{
  assertions = [
    {
      assertion = lib.hasPrefix "/" privateRoot;
      message = "The private file directory must be an absolute path.";
    }
    {
      assertion = invalidSources == { };
      message = "Private file sources must be relative paths within the private directory.";
    }
    {
      assertion = missingRequired == { };
      message = "Required private files are missing: ${lib.concatStringsSep ", " (builtins.attrNames missingRequired)}";
    }
  ];

  home.file = lib.mapAttrs (_: file: {
    source = config.lib.file.mkOutOfStoreSymlink (sourceFor file);
  }) available;
}
