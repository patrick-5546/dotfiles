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
five_hour_reset=$(j '.rate_limits.five_hour.resets_at | strflocaltime("%H:%M")')
seven_day=$(j '.rate_limits.seven_day.used_percentage')
# How much of the 7-day limit is there to use by the end of today, and of the next working day: the share of the
# window's weekday time up to then, so each working day gets the same and weekends nothing
# shellcheck disable=SC2016  # jq's variables, not the shell's
seven_day_pace=$(j '.rate_limits.seven_day.resets_at as $end | (now | strflocaltime("%F")) as $today
  | [range($end - 604800; $end; 1800) | select(strflocaltime("%u") | tonumber <= 5) | strflocaltime("%F")] as $work
  | select($work | length > 0)
  | [$today, (first($work[] | select(. > $today)) // $today)]
  | map(. as $day | [$work[] | select(. <= $day)] | length * 100 / ($work | length) | round)
  | @tsv')

# The 16 standard terminal colors, so the terminal's theme (Tokyo Night) applies
rst=$'\033[0m'
c_host=$'\033[36m'; c_model=$'\033[34m'  # cyan, blue
c_dir=$'\033[33m';  c_git=$'\033[32m'    # yellow, green
c_ctx=$'\033[35m';  c_limits=$'\033[97m' # magenta, bright white: Claude Code dims plain white
c_warn=$'\033[33m'; c_over=$'\033[31m'   # yellow, red
sep=$'\033[90m'" | ${rst}"              # bright black: Tokyo Night's comment gray

round() { [ -n "$1" ] && printf '%.0f' "$1" 2>/dev/null; }

# A percentage's color: its usual one, then yellow from 70% and red from 90% as it runs out
level() {
  if [ "$1" -ge 90 ]; then printf '%s' "$c_over"
  elif [ "$1" -ge 70 ]; then printf '%s' "$c_warn"
  else printf '%s' "$2"; fi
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

if p=$(round "$pct") && [ -n "$p" ]; then
  add "$(level "$p" "$c_ctx")ctx ${p}%${rst}"
fi

# Usage limits, which Claude Code sends only on plans that have them. In white rather than a color until they're high,
# since they're for the whole account rather than this session
limits=""
if p=$(round "$five_hour") && [ -n "$p" ]; then
  # When it resets, once it's high enough to matter
  limits="$(level "$p" "$c_limits")5h ${p}%"
  [ "$p" -ge 70 ] && [ -n "$five_hour_reset" ] && limits="$limits ↻$five_hour_reset"
  limits="$limits$rst"
fi
if p=$(round "$seven_day") && [ -n "$p" ]; then
  if read -r today next <<<"$seven_day_pace" && [ -n "$next" ]; then
    # Yellow once it's into the next working day's share, and red once it's past that too
    c=$c_limits
    [ "$p" -gt "$today" ] && c=$c_warn
    { [ "$p" -gt "$next" ] || [ "$p" -ge 90 ]; } && c=$c_over
    limits="${limits:+$limits }${c}7d ${p}/${today}%${rst}"
  else
    limits="${limits:+$limits }$(level "$p" "$c_limits")7d ${p}%${rst}"
  fi
fi
add "$limits"

[ -n "$out" ] && printf '%s\n' "$out"
exit 0
