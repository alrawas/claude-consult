#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
case "${1:-}" in
  v1|v2) version=$1 ;;
  *) echo 'Usage: bash install.sh v1|v2 (your OpenCode major version)' >&2; exit 2 ;;
esac
skill="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/second-opinion/SKILL.md"
agent="${XDG_CONFIG_HOME:-$HOME/.config}/opencode/agents/second-opinion-reviewer.md"
for dest in "$skill" "$agent"; do
  if [[ -e "$dest" || -L "$dest" ]]; then echo "Already exists: $dest (not overwritten)" >&2; exit 1; fi
done
mkdir -p -- "$(dirname "$skill")" "$(dirname "$agent")"
install -m 644 -- "$root/skills/second-opinion/SKILL.md" "$skill"
install -m 644 -- "$root/opencode/reviewer-$version.md" "$agent"
printf 'Installed:\n%s\n%s\n' "$skill" "$agent"
