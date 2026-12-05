#!/usr/bin/env bash
# Claude Code status line: user@host:cwd + AI quota bars from quota-cli.
# Manual refresh: ~/.claude/statusline-quota.sh refresh
cache="${XDG_CACHE_HOME:-$HOME/.cache}/quota-statusline.json"
quota=$(command -v quota-cli || echo "$HOME/.cargo/bin/quota-cli")
mkdir -p "$(dirname "$cache")"

refresh() {
  local tmp="$cache.tmp.$$"
  if "$quota" usage --json </dev/null 2>/dev/null >"$tmp" && [ -s "$tmp" ]; then mv "$tmp" "$cache"; else rm -f "$tmp"; fi
}

if [ "${1:-}" = refresh ]; then refresh; exit; fi

input=$(cat)
cwd=$(jq -r '.workspace.current_dir' <<<"$input")
# Git: branch (or short sha if detached) + worktree name when cwd is a linked worktree (git-dir != common dir).
git_info=""
mapfile -t g < <(git -C "$cwd" --no-optional-locks rev-parse --path-format=absolute --abbrev-ref HEAD --git-dir --git-common-dir --show-toplevel 2>/dev/null)
if [ "${#g[@]}" -eq 4 ]; then
  branch=${g[0]}; [ "$branch" = HEAD ] && branch=$(git -C "$cwd" rev-parse --short HEAD 2>/dev/null)
  git_info=$(printf ' \033[01;35m⎇ %s\033[00m' "$branch")
  # ponytail: no worktree name — the path already shows the worktree folder.
  [ "${g[1]}" != "${g[2]}" ] && git_info+=$(printf ' \033[01;33m[wt]\033[00m')
fi
cwd=${cwd/#$HOME/\~}
printf '\033[01;32m%s@%s\033[00m:\033[01;34m%s\033[00m%s\n' "$(whoami)" "$(hostname -s)" "$cwd" "$git_info"

# ponytail: refresh happens on render when cache is >5 min old; no daemon/cron. Idle session = stale numbers until next render.
if [ ! -s "$cache" ] || [ -n "$(find "$cache" -mmin +5 2>/dev/null)" ]; then
  ( flock -n 9 || exit 0; refresh ) 9>"$cache.lock" >/dev/null 2>&1 &
  disown
fi

[ -s "$cache" ] || { printf 'quota …'; exit 0; }

bar() {
  local p=$1 n=$(( ($1 + 10) / 20 )) c s="" i
  if [ "$p" -ge 50 ]; then c=32; elif [ "$p" -ge 20 ]; then c=33; else c=31; fi
  for i in 1 2 3 4 5; do if [ "$i" -le "$n" ]; then s+="█"; else s+="░"; fi; done
  printf '\033[%sm%s\033[00m %s%%' "$c" "$s" "$p"
}

# Reset times shown in Beirut time (TZ=Asia/Beirut; tzdata handles DST).
# Narrow-pane layout: one provider per line (quota-cli order: Claude, Codex, OC-Go), names padded so bars align.
lines="" prev=""
while IFS=$'\t' read -r prov label pct reset; do
  case $prov in claude) name=Claude ;; codex) name=Codex ;; opencode-go) name=OC-Go ;; *) name=$prov ;; esac
  if [ "$prov" != "$prev" ]; then lines+="${lines:+$'\n'}$(printf '%-6s' "$name")"; prev=$prov; fi
  lines+=" $label $(bar "$pct")"
  [ -n "$reset" ] && lines+=" →$reset"
done < <(TZ=Asia/Beirut jq -r '.[] | .provider as $p | .windows[]
  | (if .label == "5h" then "%H:%M" elif .label == "Wk" then "%a %H:%M" else "" end) as $fmt
  | [$p, .label, .remainingPercent, (if .resetAt and $fmt != "" then (.resetAt | strflocaltime($fmt)) else "" end)] | @tsv' "$cache" 2>/dev/null)
printf '%s' "$lines"
