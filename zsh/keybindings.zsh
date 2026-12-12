clear_scrollback() {
  printf '\e[H\e[2J\e[3J'
  zle reset-prompt
}

zle -N clear_scrollback
bindkey '^L' clear_scrollback
