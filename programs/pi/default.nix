# Pi keeps credentials and sessions in the same directory, so link files one by one.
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

  # Pi keeps its model, provider, and other settings for each computer.
  dotfiles.mergedSettings.pi.".pi/agent/settings.json" = "settings";
}
