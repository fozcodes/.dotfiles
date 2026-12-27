# Claude also keeps credentials and sessions in ~/.claude. Make a link to each file,
# not to the folder.
{
  dotfiles.links.claude = {
    ".claude/CLAUDE.md" = "CLAUDE.md";
    ".claude/claude-instructions.md" = "claude-instructions.md";
  };
  dotfiles.mergedSettings.claude.".claude/settings.json" = "settings";
}
