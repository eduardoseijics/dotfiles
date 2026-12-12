_shortcuts_sections() {
  "$1" git 'Status and history' \
    'gst'                    'Show full repository status' \
    'gss'                    'Show short repository status' \
    'gd / gds'               'Show unstaged / staged changes' \
    'glog'                   'Show commit history as a graph'

  "$1" git 'Branches and commits' \
    'branch'                 'Show the current branch name' \
    'gb / gba'               'List local / all branches' \
    'gsw main'               'Switch to main' \
    'gsw -'                  'Switch to the previous branch' \
    'gswc feature/example'   'Create a branch and switch to it' \
    'ga file.ts / gaa'       'Stage one file / all changes' \
    'grst file.ts'           'Unstage a file and keep its changes' \
    'gcmsg "message"'        'Commit staged changes'

  "$1" git 'Remote operations' \
    'gf'                     'Fetch remote updates' \
    'gl / gp'                'Pull / push' \
    'ggl / ggp'              'Pull / push the current branch on origin' \
    'gpsup'                  'Push and set the upstream branch'

  "$1" git 'GitHub' \
    'ghwho'                  'Check which GitHub account SSH authenticates as'

  "$1" git 'Stash' \
    'gsta -u -m "name"'      'Stash changes and untracked files' \
    'gstl'                   'List stashes' \
    'gsts'                   'Show the latest stash patch' \
    'gstaa / gstp'           'Apply and keep / pop the latest stash'

  "$1" docker 'Docker' \
    'dps'                    'List running containers' \
    'dpss'                   'List running containers with Compose service and project' \
    'dpsa'                   'List all containers' \
    'dexec'                  'Run a command interactively in a running container' \
    'dstop'                  'Stop the specified containers' \
    'dstopall'               'Stop all running containers' \
    'dstats'                 'Show live container resource usage'

  "$1" docker 'Docker Compose' \
    'dcls'                   'List Compose projects' \
    'dcup'                   'Start services in the background' \
    'dcstop'                 'Stop services' \
    'dcdown'                 'Stop services and remove project containers and networks' \
    'dcl'                    'Show service logs' \
    'dclf'                   'Follow service logs' \
    'dcupf'                  'Start services in the background and follow their logs'

  "$1" terminal 'Terminal' \
    'ls -lah'                'List all files with readable sizes' \
    'cd -'                   'Return to the previous directory' \
    'tail -f app.log'        'Follow a log file' \
    'Ctrl+R'                 'Search command history' \
    'Ctrl+L'                 'Clear the screen and scrollback' \
    'alias gst'              'Show what an alias runs'
}

# Callbacks populate the caller's local arrays through Zsh's dynamic scope.
_shortcuts_collect_entries() {
  local category=$1 title=$2 example name description
  shift 2
  if [[ ${categories[(Ie)$category]} == 0 ]]; then
    categories+=("$category")
  fi

  while (( $# )); do
    description=$2
    # A row can show several aliases separated by ' / ', each with example arguments.
    for example in "${(@s: / :)1}"; do
      name=${example%% *}
      if (( ${+aliases[$name]} )); then
        descriptions[$name]=$description
        entry_categories[$name]=$category
        entry_sections[$name]=$title
      fi
    done
    shift 2
  done
}

_shortcuts_print_section() {
  local category=$1 title=$2 example name
  local -a commands
  shift 2
  if (( ${#requested} )) && [[ ${requested[(Ie)$category]} == 0 ]]; then
    return
  fi

  if (( printed_sections )); then
    print
  fi
  print -P -- "%B$title [$category]%b"
  if (( verbose )); then
    while (( $# )); do
      commands=()
      for example in "${(@s: / :)1}"; do
        name=${example%% *}
        # Keep example arguments after expanding the alias at the start.
        commands+=("${aliases[$name]-$name}${example#$name}")
      done
      printf $'\e[32m%-16s\e[0m  \e[33m%s\e[0m — %s\n' \
        "$1" "${(j: / :)commands}" "$2"
      shift 2
    done
  else
    printf $'\e[32m%-24s\e[0m %s\n' "$@"
  fi
  (( ++printed_sections ))
}

# The command and completion share the option parser through local caller state.
_shortcuts_parse_arguments() {
  local argument
  for argument in "$@"; do
    if (( options_ended )); then
      requested+=("$argument")
      continue
    fi

    case $argument in
      --) options_ended=1 ;;
      --help) show_help=1 ;;
      -v|--verbose) verbose=1 ;;
      -?*)
        print -ru2 -- "shortcuts: unknown option '$argument'. See shortcuts --help."
        return 1
        ;;
      *) requested+=("$argument") ;;
    esac
  done

  if (( show_help && $# != 1 )); then
    print -ru2 -- 'shortcuts: use --help by itself.'
    return 1
  fi
}

shortcuts() {
  local -a categories requested
  local -A descriptions entry_categories entry_sections
  local name category printed_sections=0 verbose=0 show_help=0 options_ended=0
  _shortcuts_parse_arguments "$@" || return 1
  _shortcuts_sections _shortcuts_collect_entries

  if (( show_help )); then
    print -r -- 'Usage: shortcuts [-v|--verbose] [--] [category ...]'
    print -r -- '       shortcuts [-v|--verbose] [--] alias'
    print -r -- '       shortcuts --help'
    print
    print -r -- 'Options:'
    print -r -- '  -v, --verbose  Include commands in the guide or show details for one alias.'
    print -r -- '  --help         Show this help.'
    print -r -- '  --             Treat all remaining arguments as operands.'
    print
    print -r -- "Categories: ${(j:, :)categories}"
    print -r -- 'With no operands, show the full guide.'
    print -r -- 'Examples: shortcuts -v, shortcuts -v docker, shortcuts -v dcup'
    print -r -- '          shortcuts git docker, shortcuts -v -- docker'
    print -r -- 'Also accepted: shortcuts docker -v, shortcuts dcup -v'
    print -r -- 'From the dotfiles checkout, run ./install.sh doctor to check the setup.'
    return
  fi

  if (( ${#requested} == 1 )); then
    name=$requested[1]
    if [[ -n $name ]] && (( ${+descriptions[$name]} )); then
      if (( verbose )); then
        printf '%-13s%s\n' \
          Alias "$name" \
          Command "${aliases[$name]}" \
          Description "${descriptions[$name]}" \
          Category "${entry_categories[$name]}" \
          Section "${entry_sections[$name]}"
      else
        printf '%s    %s\n' "$name" "${descriptions[$name]}"
      fi
      return
    fi
  fi

  for category in "${requested[@]}"; do
    if [[ ${categories[(Ie)$category]} == 0 ]]; then
      print -ru2 -- "shortcuts: unknown category or shortcut '$category'. Available categories: ${(j:, :)categories}. See shortcuts --help."
      return 1
    fi
  done

  _shortcuts_sections _shortcuts_print_section
}

_shortcuts_completion() {
  local -a categories requested
  local -A descriptions entry_categories entry_sections
  local category verbose=0 show_help=0 options_ended=0
  _shortcuts_parse_arguments "${(@)words[2,CURRENT-1]}" 2>/dev/null || return 1
  (( show_help )) && return 1
  _shortcuts_sections _shortcuts_collect_entries

  # An alias lookup accepts one operand. A category can be followed by more categories.
  local -a candidates
  if (( ! ${#requested} )); then
    candidates=("${categories[@]}" "${(@k)descriptions}")
  else
    for category in "${requested[@]}"; do
      if [[ ${categories[(Ie)$category]} == 0 ]]; then
        # After an alias, offer only the verbose option for the trailing form.
        if (( ${#requested} == 1 && ${+descriptions[$category]} && ! verbose && ! options_ended )); then
          compadd -- -v --verbose
          return
        fi
        return 1
      fi
    done
    candidates=("${categories[@]}")
  fi

  if (( ! options_ended )); then
    candidates+=(--)
    (( verbose )) || candidates+=(-v --verbose)
    (( CURRENT == 2 && ${#words} == 2 )) && candidates+=(--help)
  fi
  compadd -- "${candidates[@]}"
}

if (( ${+functions[compdef]} )); then
  compdef _shortcuts_completion shortcuts
fi
