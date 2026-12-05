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

- `/second-opinion codex Review the current diff for race conditions`
- `/second-opinion kimi Is this abstraction necessary?`
- `/second-opinion all Challenge this architecture`
- `/second-opinion opencode-go/EXACT-ID Explain this failure`

Natural language requests to consult external models also work. Model IDs are discovered at runtime. No OpenSpec dependency.

## Safety and limitations

Codex uses its read-only sandbox and no approvals. OpenCode uses a dedicated deny-all-tools agent and a temporary working directory; it sees the selected context Claude sends rather than inspecting the repository directly. OpenCode permissions are not an OS sandbox. Global plugins, project configuration (Codex), CLI bugs and model prompt injection remain risks. Review your configurations before use. External providers receive prompts and code excerpts, and normal subscription quotas or configured billing apply. Do not use with code you are not authorized to share. CLI sessions may be stored locally by the CLIs. This initial release has not been integration-tested against live authenticated services. Verify agent permissions with a harmless test before use.

## Uninstall

Remove the installed `skills/second-opinion/SKILL.md` and `opencode/agents/second-opinion-reviewer.md` from the config directories printed by the installer. This does not delete CLI session history.

## References

- https://code.claude.com/docs/en/skills
- https://learn.chatgpt.com/docs/developer-commands?surface=cli
- https://opencode.ai/v1/docs/permissions/
- https://opencode.ai/docs/agents/
