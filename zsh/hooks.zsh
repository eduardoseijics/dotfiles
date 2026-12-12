autoload -Uz add-zsh-hook

show_expanded_alias() {
  local -a words
  words=("${(@z)1}")
  if (( ${#words} && ${+aliases[${words[1]}]} )); then
    print -ru2 -- "→ $3"
  fi
}

add-zsh-hook preexec show_expanded_alias

keep_current_path() {
  printf '\e]9;9;%s\e\\' "$(wslpath -w "$PWD")"
}

add-zsh-hook precmd keep_current_path
