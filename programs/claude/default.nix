# Claude keeps credentials and sessions in the same directory, so link files one by one.
{
  dotfiles.links.claude = {
    ".claude/CLAUDE.md" = "CLAUDE.md";
    ".claude/claude-instructions.md" = "claude-instructions.md";
  };
  dotfiles.mergedSettings.claude.".claude/settings.json" = "settings";
}
