# Settings files that an app also writes. The app owns a real file in the home
# directory. Each apply sets the keys from this repository and keeps the rest.
{ config, lib, pkgs, root, ... }:
let
  mergeJson = pkgs.writeShellApplication {
    name = "merge-json";
    runtimeInputs = [ pkgs.coreutils pkgs.diffutils pkgs.jq ];
    text = builtins.readFile ./merge-json.sh;
  };
  # The apply step reads both files from the repository, so their contents do not
  # enter the Nix store. Git ignores the overrides file, and it can be absent.
  merge = target: name: "run ${lib.getExe mergeJson} ${lib.escapeShellArgs [
    "${config.home.homeDirectory}/${target}"
    "${root}/${name}.shared.json"
    "${root}/${name}.overrides.json"
  ]}";
in
{
  options.dotfiles.mergedJson = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = { };
    example = { ".example/settings.json" = "example/settings"; };
    description = ''
      The settings for each JSON file in the home directory: a repository path
      without its ".shared.json" or ".overrides.json" ending.
    '';
  };

  config = {
    assertions = lib.mapAttrsToList (_: name: {
      assertion = builtins.pathExists "${root}/${name}.shared.json";
      message = "The shared settings ${name}.shared.json are missing from ${root}.";
    }) config.dotfiles.mergedJson;

    # Run before linkGeneration, which deletes links that Home Manager no longer
    # manages. The current settings are still readable through such a link here.
    home.activation.mergedJson = lib.mkIf (config.dotfiles.mergedJson != { })
      (lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ]
        (lib.concatStringsSep "\n" (lib.mapAttrsToList merge config.dotfiles.mergedJson)));
  };
}
