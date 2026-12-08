#!/usr/bin/env bash
# Claude Code status line: model | dir | git branch | context %
# Quiet by design: any failure just omits that segment.
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"
input=$(cat 2>/dev/null)

j() { printf '%s' "$input" | jq -r "$1 // empty" 2>/dev/null; }

model=$(j '.model.display_name')
cwd=$(j '.workspace.current_dir')
[ -z "$cwd" ] && cwd=$(j '.cwd')
pct=$(j '.context_window.used_percentage')

# The 16 standard terminal colors, so the terminal's theme (Tokyo Night) applies
rst=$'\033[0m'
c_model=$'\033[34m'; c_dir=$'\033[33m'   # blue, yellow
c_git=$'\033[32m';   c_ctx=$'\033[35m'   # green, magenta
sep=$'\033[90m'" | ${rst}"              # bright black: Tokyo Night's comment gray

out=""
add() { if [ -z "$out" ]; then out="$1"; else out="${out}${sep}$1"; fi; }

[ -n "$model" ] && add "${c_model}${model}${rst}"

if [ -n "$cwd" ]; then
  add "${c_dir}$(basename "$cwd")${rst}"
  branch=$(git --no-optional-locks -C "$cwd" symbolic-ref --short -q HEAD 2>/dev/null \
    || git --no-optional-locks -C "$cwd" rev-parse --short HEAD 2>/dev/null)
  [ -n "$branch" ] && add "${c_git}${branch}${rst}"
fi

if [ -n "$pct" ]; then
  p=$(printf '%.0f' "$pct" 2>/dev/null) && add "${c_ctx}ctx ${p}%${rst}"
fi

[ -n "$out" ] && printf '%s\n' "$out"
exit 0
