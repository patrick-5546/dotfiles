#!/usr/bin/env bash
# Claude Code status line: [host |] model effort | dir | git branch | context % | usage limits
# Quiet by design: any failure just omits that segment.
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"
input=$(cat 2>/dev/null)

j() { printf '%s' "$input" | jq -r "$1 // empty" 2>/dev/null; }

model=$(j '.model.display_name')
effort=$(j '.effort.level')
cwd=$(j '.workspace.current_dir')
[ -z "$cwd" ] && cwd=$(j '.cwd')
pct=$(j '.context_window.used_percentage')
five_hour=$(j '.rate_limits.five_hour.used_percentage')
seven_day=$(j '.rate_limits.seven_day.used_percentage')

# The 16 standard terminal colors, so the terminal's theme (Tokyo Night) applies
rst=$'\033[0m'
c_host=$'\033[36m'; c_model=$'\033[34m'  # cyan, blue
c_dir=$'\033[33m';  c_git=$'\033[32m'    # yellow, green
c_ctx=$'\033[35m';  c_limits=$'\033[90m' # magenta, bright black
sep=$'\033[90m'" | ${rst}"              # bright black: Tokyo Night's comment gray

# A labeled percentage in its color, then yellow from 70% and red from 90% as it runs out
level() {
  local p c=$3
  p=$(printf '%.0f' "$2" 2>/dev/null) || return
  [ "$p" -ge 70 ] && c=$'\033[33m'
  [ "$p" -ge 90 ] && c=$'\033[31m'
  printf '%s%s %s%%%s' "$c" "$1" "$p" "$rst"
}

out=""
add() {
  [ -n "$1" ] || return 0
  if [ -z "$out" ]; then out="$1"; else out="${out}${sep}$1"; fi
}

# Only over SSH, to tell a remote session from a local one
if [ -n "$SSH_CONNECTION" ]; then
  host=$(hostname -s 2>/dev/null)
  [ -n "$host" ] && add "${c_host}${host}${rst}"
fi

[ -n "$model" ] && add "${c_model}${model}${effort:+ $effort}${rst}"

if [ -n "$cwd" ]; then
  add "${c_dir}$(basename "$cwd")${rst}"
  branch=$(git --no-optional-locks -C "$cwd" symbolic-ref --short -q HEAD 2>/dev/null \
    || git --no-optional-locks -C "$cwd" rev-parse --short HEAD 2>/dev/null)
  [ -n "$branch" ] && add "${c_git}${branch}${rst}"
fi

[ -n "$pct" ] && add "$(level ctx "$pct" "$c_ctx")"

# Usage limits, which Claude Code sends only on plans that have them. Gray until they're high, since they're for
# the whole account rather than this session
limits=""
[ -n "$five_hour" ] && limits=$(level 5h "$five_hour" "$c_limits")
[ -n "$seven_day" ] && limits="${limits:+$limits }$(level 7d "$seven_day" "$c_limits")"
add "$limits"

[ -n "$out" ] && printf '%s\n' "$out"
exit 0
