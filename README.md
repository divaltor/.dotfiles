## Setup

Clone into `~/.dotfiles`, run `stow --adapt .`, then `mise install npm:rulesync` (Node.js 22.22+).

## Agent configuration

Edit sources, not generated client files:

- Rules: `.rulesync/rules/` (Amp account instructions stay separate).
- Skills: `.agents/skills/` (tracked, wins on name conflicts and symlinks into `~/.agents/skills/`); private skills: `~/.agents/skills/`.
- MCP: `.rulesync/mcp.jsonc`. `mcpServers` shares servers with all clients; `<target>.mcpServers` adds overrides (`null` excludes a server).
- OpenCode-only settings: `.config/opencode/opencode.json`; MCP generates separately into untracked `~/.config/opencode/opencode.jsonc`.
- Private overrides: `.rulesync.local/` (ignored by Git).

Install third-party skills with `bunx skills add <source> -g --agent amp claude-code --symlink`. This keeps files in `~/.agents/skills/` and links them into Claude Code. The other CLI clients read the shared directory directly. `agents:sync` also links shared skills into Claude Code; Rulesync generates only rules and MCP config.

```bash
mise run agents:sync -- --dry-run  # Preview
mise run agents:sync              # Apply to all four local clients
mise run agents:check             # Detect drift
```

Restart clients after syncing. MCP maps are replaced, so add servers to the source first. Skill deletion is manual; never sync home with `--delete`.

`mise run skills:sync` separately **pushes** tracked skills to Amp cloud; `metadata.scope: local` excludes a skill. Normal `agents:sync` never publishes or changes logins/subscriptions.
