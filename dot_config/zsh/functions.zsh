function zle-keymap-select {
  if [[ ${KEYMAP} == vicmd ]] ||
     [[ $1 = 'block' ]]; then
    echo -ne '\e[1 q'
  elif [[ ${KEYMAP} == main ]] ||
       [[ ${KEYMAP} == viins ]] ||
       [[ ${KEYMAP} = '' ]] ||
       [[ $1 = 'beam' ]]; then
    echo -ne '\e[5 q'
  fi
}

zle-line-init() {
    zle set-local-history -n 1 # up/down skip commands shared from other shells; ctrl-r still finds them
    echo -ne "\e[5 q"
}

preexec() { echo -ne '\e[5 q' ;} # Start each command with a beam shape cursor.

# The repository's main branch: main or trunk, locally or on origin or
# upstream, otherwise master
function git_main_branch() {
  command git rev-parse --git-dir &>/dev/null || return
  local ref
  for ref in refs/{heads,remotes/{origin,upstream}}/{main,trunk}; do
    if command git show-ref -q --verify $ref; then
      # The name after the last /. Oh My Zsh's ${ref:t} doesn't work in bash
      echo ${ref##*/}
      return
    fi
  done
  echo master
}

# The macOS settings that change while it waits, each after its domain, to find
# the key that a setting writes
function defaults_diff() {
  local before=$(mktemp) after=$(mktemp)
  _defaults_dump >$before
  read -s '?Change the setting, then press Enter'
  echo
  _defaults_dump >$after
  diff $before $after
  rm -f $before $after
}

function _defaults_dump() {
  { defaults read; defaults -currentHost read } 2>/dev/null |
    awk '/^    [^ }]/ { domain = $0; sub(/ = .*/, "", domain); sub(/^ +/, "", domain) }
         { line = $0; sub(/^ +/, "", line); print domain ": " line }'
}

# yazi
function yy() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}
