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
    'dpsa'                   'List all containers' \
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
  local category=$1 title=$2
  shift 2
  if (( ${#requested} )) && [[ ${requested[(Ie)$category]} == 0 ]]; then
    return
  fi

  if (( printed_sections )); then
    print
  fi
  print -P -- "%B$title [$category]%b"
  printf $'\e[32m%-24s\e[0m %s\n' "$@"
  (( ++printed_sections ))
}

shortcuts() {
  local -a categories requested
  local -A descriptions entry_categories entry_sections
  local argument name category printed_sections=0 verbose=0
  _shortcuts_sections _shortcuts_collect_entries

  if (( $# == 1 )) && [[ $1 == --help ]]; then
    print -r -- 'Usage: shortcuts [category ...]'
    print -r -- '       shortcuts [-v|--verbose] alias'
    print -r -- '       shortcuts --help'
    print -r -- "Categories: ${(j:, :)categories}"
    print -r -- 'With no arguments, show all shortcuts.'
    print -r -- 'Use -v or --verbose to show the alias definition and guide details.'
    return
  fi

  for argument in "$@"; do
    case $argument in
      -v|--verbose) verbose=1 ;;
      *) requested+=("$argument") ;;
    esac
  done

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

  if (( verbose )); then
    print -ru2 -- 'shortcuts: -v and --verbose require one alias from the guide. See shortcuts --help.'
    return 1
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
  local -a categories
  local -A descriptions entry_categories entry_sections
  _shortcuts_sections _shortcuts_collect_entries

  case $words[2] in
    -v|--verbose)
      (( CURRENT == 3 )) && compadd -- "${(@k)descriptions}"
      ;;
    *)
      if (( CURRENT == 2 )); then
        compadd -- --help -v --verbose "${categories[@]}" "${(@k)descriptions}"
      elif [[ ${categories[(Ie)${words[2]}]} != 0 ]]; then
        compadd -- "${categories[@]}"
      elif (( CURRENT == 3 )) && (( ${+descriptions[${words[2]}]} )); then
        compadd -- -v --verbose
      fi
      ;;
  esac
}

if (( ${+functions[compdef]} )); then
  compdef _shortcuts_completion shortcuts
fi
