# Pi also keeps credentials and sessions in ~/.pi. Make a link to each file, not to the
# folder.
{ lib, ... }:
let
  isTest = file: lib.hasSuffix ".test.ts" file || lib.hasSuffix "/test.ts" file;
  relative = file: lib.removePrefix "${toString ./.}/" (toString file);
  extensions = builtins.filter (file: !isTest file)
    (map relative (lib.filesystem.listFilesRecursive ./extensions));
in
{
  dotfiles.links.pi = {
    ".pi/agent/AGENTS.md" = "AGENTS.md";
    ".pi/agent/keybindings.json" = "keybindings.json";
    ".pi/agent/mcp.json" = "mcp.json";
    ".pi/agent/skill-publishers.json" = "skill-publishers.json";
    ".pi/agent/themes/opencode-shade.json" = "themes/opencode-shade.json";
  } // lib.genAttrs' extensions (file: lib.nameValuePair ".pi/agent/${file}" file);
  dotfiles.privateLinks.pi.".pi/agent/AGENTS-PRIVATE.md" = "AGENTS-PRIVATE.md";

  # Pi also writes to this file. Its model and provider can be different on each computer.
  dotfiles.mergedSettings.pi.".pi/agent/settings.json" = "settings";
}
