omz="$HOME/.oh-my-zsh"
plugins="$omz/custom/plugins"
plugin_names=(zsh-autosuggestions zsh-syntax-highlighting)

check "Git is installed" command -v git
check "Zsh is installed" command -v zsh

login_shell=$(getent passwd "$(id -un)" | cut -d: -f7) || login_shell=""
check "Zsh is the default shell" test "${login_shell##*/}" = zsh
check "Oh My Zsh is installed" test -r "$omz/oh-my-zsh.sh"

for plugin in "${plugin_names[@]}"; do
  check "$plugin is installed" test -r "$plugins/$plugin/$plugin.zsh"
done

check "~/.zshrc is a symlink" test -L "$HOME/.zshrc"
check "~/.zshrc points to this repo" test "$HOME/.zshrc" -ef "$repo/zsh/.zshrc"

if command -v zsh >/dev/null; then
  for config_file in "$repo/zsh/.zshrc" "$repo"/zsh/*.zsh; do
    check "Zsh syntax for zsh/${config_file##*/}" zsh -n "$config_file"
  done
  check "Shortcut guide and completion in a new Zsh session" \
    zsh -ic 'unset HISTFILE; source "$1"' zsh "$repo/zsh/check-shortcuts.zsh"
fi
