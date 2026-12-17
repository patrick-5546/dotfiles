#!/bin/bash
# Adds undercurls to macOS's terminfo entry for tmux, in ~/.terminfo. Neovim
# takes them from the entry, not from tmux, and draws plain underlines without
# them. chezmoi runs this after applying files, and again whenever it changes.
set -euo pipefail

printf "\n# Install tmux's terminfo entry\n"
{
    /usr/bin/infocmp -x -A /usr/share/terminfo tmux-256color
    printf '\tSmulx=\\E[4:%%p1%%dm,\n'
} | /usr/bin/tic -x -o "$HOME/.terminfo" -
