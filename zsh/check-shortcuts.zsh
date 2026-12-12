#!/usr/bin/env zsh

expect_error() {
  local expected=$1 stdout stderr
  shift
  # Capture stdout inside the substitution and forward stderr to the outer one.
  stderr=$(
    { stdout=$(shortcuts "$@"); } 2>&1 && exit 1
    [[ -z $stdout ]]
  ) || return 1
  [[ $stderr == *"$expected"* ]]
}

check_completion() (
  local -a words=("$@" '')
  local CURRENT=$#words
  # Inspect the candidates that would be passed to Zsh's completion widget.
  compadd() {
    shift
    print -rl -- "$@"
  }
  _shortcuts_completion
)

(( ${+functions[shortcuts]} && ${+aliases[gst]} )) || exit 1
setopt errexit

plain_guide=$(shortcuts)
verbose_guide=$(shortcuts -v)
[[ $plain_guide == *'Docker Compose [docker]'* ]]
[[ $plain_guide == *' Start services in the background'$'\n'* ]]
# Remove the command and restore the alias column to compare both guides.
[[ $(print -r -- "$verbose_guide" | while IFS= read -r line; do
  if [[ $line == $'\e[32m'* ]]; then
    alias_name=${line%%$'\e[0m  \e[33m'*}
    alias_name=${alias_name%"${alias_name##*[^ ]}"}
    printf $'\e[32m%-24s\e[0m %s\n' "${alias_name#$'\e[32m'}" "${line#*$'\e[0m — '}"
  else
    print -r -- "$line"
  fi
done) == "$plain_guide" ]]
[[ $(shortcuts --verbose) == "$verbose_guide" ]]
[[ $(shortcuts --) == "$plain_guide" ]]

docker_guide=$(shortcuts -v docker)
[[ $docker_guide == *'Docker [docker]'*'Docker Compose [docker]'*'docker compose up -d'* ]]
dcup_line=$'\e[32mdcup            \e[0m  \e[33mdocker compose up -d\e[0m — Start services in the background'
dcupf_line=$'\e[32mdcupf           \e[0m  \e[33mdocker compose up -d && docker compose logs -f\e[0m — Start services in the background and follow their logs'
[[ $docker_guide == *"$dcup_line"$'\n'* && $docker_guide == *"$dcupf_line" ]]
[[ $verbose_guide == *$'\e[32mgswc feature/example\e[0m  \e[33m'* ]]
[[ $verbose_guide == *"$docker_guide"* ]]
[[ $(shortcuts docker -v) == "$docker_guide" ]]
[[ $(shortcuts -v -- docker) == "$docker_guide" ]]
[[ $(shortcuts -v git docker) == *'Status and history [git]'*'Docker Compose [docker]'* ]]

[[ $(shortcuts dcup) == 'dcup    Start services in the background' ]]
alias_details=$(shortcuts -v dcup)
[[ $alias_details == *'Command      docker compose up -d'*'Description  Start services in the background'* ]]
[[ $(shortcuts dcup -v) == "$alias_details" ]]
[[ $(shortcuts -- dcup) == "$(shortcuts dcup)" ]]
[[ $(shortcuts --help) == *'Usage:'*'Options:'*'Categories:'*'Examples:'* ]]

# Shell syntax in an alias definition must be printed literally.
(
  aliases[dcup]='print -r -- "$(printf expanded)" && false'
  [[ $(shortcuts -v docker) == *"${aliases[dcup]}"* ]]
  [[ $(shortcuts -v dcup) == *"${aliases[dcup]}"* ]]
)

expect_error "unknown option '-x'" -x
expect_error "unknown option '--invalid'" docker --invalid
expect_error "unknown category or shortcut 'invalid'" invalid
expect_error "unknown category or shortcut 'invalid'" git invalid
expect_error "unknown category or shortcut '-v'" docker -- -v
expect_error "unknown category or shortcut '--help'" -- --help
expect_error 'use --help by itself' --help docker

[[ ${_comps[shortcuts]} == _shortcuts_completion ]]
candidates=$(check_completion shortcuts)
[[ $candidates == *--help* && $candidates == *--verbose* && $candidates == *docker* ]]
candidates=$(check_completion shortcuts -v)
[[ $candidates == *docker* && $candidates == *dcup* ]]
candidates=$(check_completion shortcuts -v -- docker)
[[ $candidates == *git* && $candidates != *--verbose* && $candidates != *dcup* ]]
[[ $(check_completion shortcuts dcup) == $'-v\n--verbose' ]]
