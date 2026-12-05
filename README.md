# Claude Consult

A minimal Claude Code skill that consults authenticated Codex and OpenCode CLIs. No gateway, API keys supplied by this project, or runtime dependencies beyond the installed CLIs and Bash. Not affiliated with Anthropic, OpenAI or OpenCode.

## Install (Linux/macOS)

Check `codex login status`, `opencode --version`, and `opencode models opencode-go`. Authenticate with your existing subscriptions if needed.

```bash
git clone https://github.com/alrawas/claude-consult.git
cd claude-consult
# Review the source before running the installer.
bash install.sh v1
# For OpenCode 2.x, use v2 instead.
```

Restart Claude Code if needed. No existing files are overwritten. The installer assumes conventional OpenCode config paths; custom paths may require manual placement.

## Usage

Inside Claude Code:

- `/second-opinion models` — refresh and list the OpenCode Go catalogue without a consultation.
- `/second-opinion auto Review this implementation for concurrency issues` — research current available models and select one OpenCode Go consultant for the task.
- `/second-opinion codex Review the current diff for race conditions`
- `/second-opinion kimi Is this abstraction necessary?`
- `/second-opinion all Challenge this architecture`
- `/second-opinion opencode-go/EXACT-ID Explain this failure`

Natural language requests to consult external models also work. For example: “Choose the best currently available OpenCode Go model to review this design.” Auto mode researches public model information using Claude's web search when available, explains the choice, and never silently falls back to another provider. It sends only public model names and generic task categories to web search, not repository context. Catalogue availability does not guarantee quota or promotional pricing. Model IDs are discovered at runtime. No OpenSpec dependency.

## Update an existing installation

From your local clone, review local changes before updating:

```bash
git pull --ff-only
install -m 644 skills/second-opinion/SKILL.md "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/second-opinion/SKILL.md"
```

This explicitly replaces the installed skill; back up any local customizations first. The agent configurations are unchanged for this feature. Restart Claude Code if needed.

## Troubleshooting

- **Consultation hangs waiting for input:** both non-interactive consultation commands redirect stdin from `/dev/null`. Update the installed skill if using an older copy. A long-running inference may still hit the configured timeout; report timeouts rather than repeatedly retrying.
- **Codex rejects the configured model:** review `~/.codex/config.toml` (or the config under your custom `CODEX_HOME`) and select a model supported by your account. This skill does not pin a Codex model or modify your configuration.
- **Codex sandbox warning on Ubuntu:** install the system bubblewrap package if needed (`sudo apt install bubblewrap`). If the sandbox cannot initialize, stop and investigate; never disable it to make a consultation succeed.

## Quota status line (optional)

`statusline/statusline-quota.sh` is a Claude Code status line that shows `user@host:path`, the git branch (plus `[wt]` in a linked worktree) and remaining-quota bars per agent with reset times (5h as `HH:MM`, week as `Day HH:MM`), one agent per line for narrow split panes. Reset times use `Asia/Beirut`; change the `TZ=` on the `jq` call for another zone (DST is handled by tzdata). It needs `jq` and [quota-cli](https://crates.io/crates/quota-cli). Numbers come from a cache refreshed in the background when older than 5 minutes.

```bash
install -m 755 statusline/statusline-quota.sh ~/.claude/statusline-quota.sh
# ~/.claude/settings.json
#   "statusLine": { "type": "command", "command": "~/.claude/statusline-quota.sh" }
~/.claude/statusline-quota.sh refresh   # force a refresh
```

## Safety and limitations

Codex uses its read-only sandbox and no approvals. OpenCode uses a dedicated deny-all-tools agent and a temporary working directory; it sees the selected context Claude sends rather than inspecting the repository directly. OpenCode permissions are not an OS sandbox. Global plugins, project configuration (Codex), CLI bugs and model prompt injection remain risks. Review your configurations before use. External providers receive prompts and code excerpts, and normal subscription quotas or configured billing apply. Do not use with code you are not authorized to share. CLI sessions may be stored locally by the CLIs. An initial live Codex consultation succeeded after closing stdin and selecting a supported model. The updated invocation and OpenCode consultation route still need runtime verification. Verify agent permissions with a harmless test before use.

## Uninstall

Remove the installed `skills/second-opinion/SKILL.md` and `opencode/agents/second-opinion-reviewer.md` from the config directories printed by the installer. This does not delete CLI session history.

## References

- https://code.claude.com/docs/en/skills
- https://learn.chatgpt.com/docs/developer-commands?surface=cli
- https://opencode.ai/v1/docs/permissions/
- https://opencode.ai/docs/agents/
