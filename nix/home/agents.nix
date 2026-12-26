# Coding agents keep credentials and sessions in the same directories, so link files one by one.
{
  # Pi keeps its model, provider, and other settings for each computer.
  dotfiles.mergedJson.".pi/agent/settings.json" = "pi/agent/settings";
  dotfiles.mergedJson.".claude/settings.json" = "claude/settings";

  dotfiles.live = [
    "claude/CLAUDE.md"
    "claude/claude-instructions.md"
    "pi/agent/AGENTS.md"
    "pi/agent/keybindings.json"
    "pi/agent/mcp.json"
    "pi/agent/skill-publishers.json"
    "pi/agent/themes/opencode-shade.json"
    "pi/agent/extensions/btw.ts"
    "pi/agent/extensions/comment.ts"
    "pi/agent/extensions/git-main-guard/index.ts"
    "pi/agent/extensions/git-main-guard/logic.ts"
    "pi/agent/extensions/herdr-agent-state.ts"
    "pi/agent/extensions/history-yank.ts"
    "pi/agent/extensions/jira/README.md"
    "pi/agent/extensions/jira/index.ts"
    "pi/agent/extensions/jira/jira.ts"
    "pi/agent/extensions/model-profile.ts"
    "pi/agent/extensions/shaded-input.ts"
    "pi/agent/extensions/slash-anywhere.ts"
    "pi/agent/extensions/split.ts"
    "pi/agent/extensions/toggle-extensions.ts"
    "pi/agent/extensions/toggle-extensions/details.ts"
    "pi/agent/extensions/toggle-extensions/package-config.ts"
    "pi/agent/extensions/toggle-extensions/subagents-template.ts"
    "pi/agent/extensions/toggle-skills.ts"
    "pi/agent/extensions/toggle-skills/display.ts"
    "pi/agent/extensions/toggle-skills/frontmatter.ts"
    "pi/agent/extensions/toggle-skills/provenance.ts"
    "pi/agent/extensions/usage-dashboard/LICENSE"
    "pi/agent/extensions/usage-dashboard/data.ts"
    "pi/agent/extensions/usage-dashboard/export.ts"
    "pi/agent/extensions/usage-dashboard/graph.ts"
    "pi/agent/extensions/usage-dashboard/index.ts"
    "pi/agent/extensions/user-message-border.ts"
  ];
  dotfiles.private = [ "pi/agent/AGENTS-PRIVATE.md" ];
}
