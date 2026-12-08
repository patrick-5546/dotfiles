#!/usr/bin/env zsh
# Claude Code Notification/Stop hook: a desktop notification through the
# terminal (OSC 777), which Ghostty shows, so it works the same locally and
# over SSH. In tmux, the sequence goes to Claude's pane wrapped for
# passthrough, which needs `allow-passthrough all` so it reaches Ghostty from
# a hidden window. Skips the notification when you're already looking at
# Claude's pane.

input=$(cat)
event=$(jq -r '.hook_event_name // empty' <<<"$input")
type=$(jq -r '.notification_type // empty' <<<"$input")
msg=$(jq -r '.message // empty' <<<"$input")
cwd=$(jq -r '.cwd // empty' <<<"$input")
transcript=$(jq -r '.transcript_path // empty' <<<"$input")

# "Claude is waiting for your input" repeats the Stop notification a minute
# later, so skip it
[[ $type == idle_prompt ]] && exit 0
[[ $event == Notification && $msg == *"waiting for your input"* ]] && exit 0

# The last assistant content blocks in the transcript, oldest first
last_blocks() {
  [[ -r $transcript ]] || return
  tail -n 200 "$transcript" | jq -c 'select(.type == "assistant") | .message.content[]?' 2>/dev/null
}

# Plain text: Markdown marks and link targets removed
plain() { sed -E 's/^[[:space:]]*([>*-]+|[0-9]+\.)[[:space:]]+//; s/\*\*|`//g; s/\[([^]]*)\]\([^)]*\)/\1/g'; }

# A question from Claude arrives as a generic permission prompt: show the question
if [[ $type == permission_prompt ]]; then
  q=$(last_blocks | jq -rs 'map(select(.type == "tool_use")) | last
    | select(.name == "AskUserQuestion") | .input.questions[0].question // empty')
  [[ -n $q ]] && msg="Question: $(print -r -- "$q" | plain | cut -c1-130)"
fi

if [[ $event == Stop ]]; then
  # The start of the reply: from the payload if it has it, else the last
  # text block in the transcript
  reply=$(jq -r '.last_assistant_message // empty' <<<"$input")
  [[ -z $reply ]] && reply=$(last_blocks | jq -rs 'map(select(.type == "text")) | last | .text // empty')
  # First line of prose, skipping headings, cut to fit a notification
  lines=$(print -r -- "$reply" | plain)
  msg=$(print -r -- "$lines" | awk 'NF && !/^[[:space:]]*#/ {print; exit}' | cut -c1-140)
  [[ -z $msg ]] && msg=$(print -r -- "$lines" | sed -E 's/^[[:space:]]*#+[[:space:]]*//' | awk 'NF {print; exit}' | cut -c1-140)
  [[ -z $msg ]] && msg="Finished"
fi
[[ -z $msg ]] && msg="Needs your attention"
title="Claude Code${cwd:+ · ${cwd:t}}"

# Control characters would end the sequence early, and ; separates the title
# from the body
msg=${msg//[[:cntrl:]]/ }
title=${${title//[[:cntrl:]]/ }//;/,}
osc=$'\e]777;notify;'"$title;$msg"$'\a'

if [[ -n $TMUX_PANE ]]; then
  # Quiet when Claude's window is showing in a terminal that has focus.
  # tmux knows about focus through focus-events
  looking=$(tmux display -p -t "$TMUX_PANE" \
    '#{&&:#{window_active},#{m:*focused*,#{client_flags}}}' 2>/dev/null)
  [[ $looking == 1 ]] && exit 0
  tty=$(tmux display -p -t "$TMUX_PANE" '#{pane_tty}' 2>/dev/null)
  [[ -w $tty ]] || exit 0
  # Ghostty doesn't show notifications from the tab you're in, so when the
  # terminal has focus but Claude's window is hidden, tell tmux instead: a
  # message in the status line, and a bell that marks the window until you
  # visit it
  focused=$(tmux display -p -t "$TMUX_PANE" '#{m:*focused*,#{client_flags}}' 2>/dev/null)
  if [[ $focused == 1 ]]; then
    tmux display-message -d 5000 -t "$TMUX_PANE" "$title: ${msg//\#/##}" 2>/dev/null
    print -rn -- $'\a' >"$tty"
    exit 0
  fi
  # tmux passthrough: wrap in DCS and double each ESC inside
  esc=$'\e'
  print -rn -- "${esc}Ptmux;${osc//$esc/$esc$esc}${esc}\\" >"$tty"
else
  print -rn -- "$osc" >/dev/tty
fi
