# This module changes configuration files that a program also changes. The home
# directory has a normal file. When you run apply.sh, this module writes the values
# from this repository to the file. It does not change other values.
{ config, lib, pkgs, root, ... }:
let
  mergeJson = pkgs.writeShellApplication {
    name = "merge-json";
    runtimeInputs = [ pkgs.coreutils pkgs.diffutils pkgs.jq ];
    text = builtins.readFile ./merge-json.sh;
  };
  # This command reads the overrides file from the repository, not from the Nix
  # store. Thus its contents do not go into the store. The file is optional.
  mergedSettings = lib.concatMapAttrs
    (program: lib.mapAttrs (_: name: "programs/${program}/${name}")) config.dotfiles.mergedSettings;
  merge = target: name: "run ${lib.getExe mergeJson} ${lib.escapeShellArgs [
    "${config.home.homeDirectory}/${target}"
    "${root}/${name}.shared.json"
    "${root}/${name}.overrides.json"
  ]}";
in
{
  options.dotfiles.mergedSettings = lib.mkOption {
    type = lib.types.attrsOf (lib.types.attrsOf lib.types.str);
    default = { };
    example = { claude = { ".claude/settings.json" = "settings"; }; };
    description = ''
      For each program, the path of a JSON file in the home directory and the name of
      the source files. Do not write ".shared.json" or ".overrides.json" in the name.
    '';
  };

  config = {
    assertions = lib.mapAttrsToList (_: name: {
      assertion = builtins.pathExists "${root}/${name}.shared.json";
      message = "The file ${name}.shared.json is missing.";
    }) mergedSettings;

    # linkGeneration deletes old links. Run this step before it, because the file can
    # be an old link and this step must read its contents.
    home.activation.mergedSettings = lib.mkIf (mergedSettings != { })
      (lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ]
        (lib.concatStringsSep "\n" (lib.mapAttrsToList merge mergedSettings)));
  };
}
