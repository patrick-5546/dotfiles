#!/usr/bin/env zsh
# Claude Code and Copilot CLI Notification/Stop hook: a desktop notification
# through the terminal (OSC 777), which Ghostty shows, so it works the same
# locally and over SSH. In tmux, the sequence goes to the agent's pane wrapped
# for passthrough, which needs `allow-passthrough all` so it reaches Ghostty
# from a hidden window, or to the pane a terminal shows when no terminal shows
# the agent's session. Skips the notification when you're already looking at
# the agent's pane.
#
# Copilot CLI passes `copilot` as the argument. It runs the hook under Claude
# Code's event names, which give it Claude Code's fields, except that its
# transcript is a log of its own events and it has no last_assistant_message.

app=${1:-claude}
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
# A turn that ends while sub-agents or workflows run isn't the end: each wakes
# the agent when it finishes, and the last turn notifies. Shells and monitors
# don't count, since a server or a watcher can outlast the work
[[ $event == Stop ]] && jq -e 'any(.background_tasks[]?; .type == "subagent" or .type == "workflow")' <<<"$input" >/dev/null && exit 0
# Nor is one that ends with input queued for the next turn, such as the result
# of an agent that finished as the turn ended, which background_tasks no longer
# lists. Claude Code records its queue in the transcript, which it writes out
# before the hook runs
[[ $event == Stop ]] && tail -n 200 "$transcript" 2>/dev/null | grep -F '"type":"queue-operation"' |
  jq -ne 'reduce inputs.operation as $op (0; if $op == "enqueue" then . + 1
    elif $op == "dequeue" or $op == "remove" then . - 1 elif $op == "popAll" then 0 else . end) > 0' >/dev/null && exit 0

if [[ $app == copilot ]]; then
  # Background agents and shells finishing: Copilot reads their results in a
  # new turn, and its Stop notifies
  [[ $type == (agent|shell)_* ]] && exit 0
  # Its notifications have no transcript path
  sid=$(jq -r '.sessionId // empty' <<<"$input")
  [[ -z $transcript && -n $sid ]] && transcript=${COPILOT_HOME:-$HOME/.copilot}/session-state/$sid/events.jsonl
  # Its message names only the action, such as "Run command: ls", and its
  # title says why
  t=$(jq -r '.title // empty' <<<"$input")
  [[ -n $t && $t != "$msg" ]] && msg="$t: $msg"
  name="Copilot CLI"
  question=elicitation_dialog
  blocks='select(.type == "assistant.message" and .agentId == null) | .data
    | (select((.content // "") != "") | {type: "text", text: .content}),
      (.toolRequests[]? | {type: "tool_use", name, input: .arguments})'
else
  name="Claude Code"
  question=permission_prompt
  blocks='select(.type == "assistant") | .message.content[]?'
fi

# The last assistant content blocks in the transcript, oldest first, in
# Claude Code's form. Sub-agents' events in Copilot's transcript have an agentId
last_blocks() {
  [[ -r $transcript ]] || return
  # Copilot writes its events a moment after it starts the hook, so wait, up
  # to 2s, for the hook's own start event, which follows the turn's
  if [[ $app == copilot ]]; then
    local ms=$(jq 'def ms: if type == "string" then (.[0:19] + "Z" | fromdate) * 1000 + (.[20:23] | tonumber) else . end;
      .timestamp | ms' <<<"$input" 2>/dev/null)
    for _ in {1..20}; do
      tail -n 50 "$transcript" | jq -e --argjson ms "${ms:-null}" \
        'select(.type == "hook.start" and .data.input.timestamp == $ms)' >/dev/null 2>&1 && break
      sleep 0.1
    done
  fi
  tail -n 200 "$transcript" | jq -c "$blocks" 2>/dev/null
}

# Plain text: Markdown marks and link targets removed
plain() { sed -E 's/^[[:space:]]*([>*-]+|[0-9]+\.)[[:space:]]+//; s/\*\*|`//g; s/\[([^]]*)\]\([^)]*\)/\1/g'; }

# A question arrives as a generic prompt, a permission prompt from Claude Code
# and an information request from Copilot: show the question
if [[ $type == "$question" ]]; then
  q=$(last_blocks | jq -rs 'map(select(.type == "tool_use")) | last
    | if .name == "AskUserQuestion" then .input.questions[0].question
      elif .name == "ask_user" then .input.message else empty end // empty')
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
title="$name${cwd:+ · ${cwd:t}}"

# Control characters would end the sequence early, and ; separates the title
# from the body
msg=${msg//[[:cntrl:]]/ }
title=${${title//[[:cntrl:]]/ }//;/,}
osc=$'\e]777;notify;'"$title;$msg"$'\a'

if [[ -n $TMUX_PANE ]]; then
  read -r sess win tty <<<$(tmux display -p -t "$TMUX_PANE" '#{session_id} #{window_id} #{pane_tty}' 2>/dev/null)
  [[ -n $sess ]] || exit 0
  # The terminals, used last first: the session and window each shows, whether
  # it has focus, which tmux knows through focus-events, and the pane it shows
  clients=$(tmux list-clients -F '#{client_activity} #{session_id} #{window_id} #{m:*focused*,#{client_flags}} #{client_name} #{pane_tty}' 2>/dev/null | sort -rn)
  # Quiet when a terminal that has focus shows the agent's window
  awk -v w="$win" '$3 == w && $4 == 1 {f = 1} END {exit !f}' <<<"$clients" && exit 0
  # Tell a terminal showing the agent's session, else the one used last
  read -r _ csess _ cfocused cname ctty <<<$(awk -v s="$sess" '$2 == s {print; exit}' <<<"$clients"; print -r -- "${clients%%$'\n'*}")
  [[ -n $cname ]] || exit 0
  # Ghostty doesn't show notifications from the tab you're in, so when that
  # terminal has focus, tell tmux instead: a message in its status line, and a
  # bell that marks the agent's window until you visit it
  if [[ $cfocused == 1 ]]; then
    tmux display-message -c "$cname" -d 5000 "$title: ${msg//\#/##}" 2>/dev/null
    [[ -w $tty ]] && print -rn -- $'\a' >"$tty"
    exit 0
  fi
  # From the agent's pane when the terminal shows its session, else from the
  # pane the terminal shows, since tmux drops it from a session no terminal shows
  [[ $csess == "$sess" ]] || tty=$ctty
  [[ -w $tty ]] || exit 0
  # tmux passthrough: wrap in DCS and double each ESC inside
  esc=$'\e'
  print -rn -- "${esc}Ptmux;${osc//$esc/$esc$esc}${esc}\\" >"$tty"
  # Coming back to a terminal showing that session shows the agent's pane
  # (client-focus-in in ~/.config/tmux/tmux.conf)
  tmux set -t "$csess" @notify-pane "$TMUX_PANE" 2>/dev/null
else
  print -rn -- "$osc" >/dev/tty
fi
