# Claude Code Configuration Repository

A shared repository for managing [Claude Code](https://docs.anthropic.com/en/docs/claude-code) custom commands, agents, and global configuration.

## Quick Start

```bash
git clone https://github.com/tlattimore/claude-config.git
cd claude-config
./setup.sh
```

`setup.sh` creates symlinks from `~/.claude/commands/` and `~/.claude/agents/` to this repository, and syncs `GLOBAL_CLAUDE.md` → `~/.claude/CLAUDE.md` and `settings.json` → `~/.claude/settings.json`. Re-run after pulling updates.

## Repository Structure

```
claude-config/
├── CLAUDE.md              # Project instructions for Claude Code
├── GLOBAL_CLAUDE.md       # Global instructions (synced to ~/.claude/CLAUDE.md)
├── README.md              # This file
├── settings.json          # Claude Code settings (synced to ~/.claude/settings.json)
├── commands/              # Custom slash commands (each .md becomes a /command)
├── agents/                # Custom agents (each .md becomes an agent)
└── setup.sh               # Setup/sync script
```

## Adding Commands and Agents

1. Create a `.md` file in `commands/` or `agents/`.
2. Run `./setup.sh`.

To remove: delete the file, then run `./setup.sh` to clean up the broken symlink.

## Tools

- [GitLab CLI (glab)](https://gitlab.com/gitlab-org/cli/#installation) — used by the `push`, `address-comments`, and `code-reviewer` commands/agents.

