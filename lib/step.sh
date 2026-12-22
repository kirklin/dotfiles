# The frame shared by the scripts in scripts/. Each of them defines
#
#   check   calls `expect` or `missing` for everything the step looks after
#   apply   puts right what `check` found missing, listed in TODO
#   extras  optional: remarks for --check
#
# and ends with `step TITLE "$@"`. A step changes only what is missing, then checks again:
# it succeeds when nothing is missing any more, whatever the commands in between reported.

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
. "$ROOT/lib/ui.sh"

READY=0  # How many things are in place.
TODO=()  # The names of the missing ones,
ABOUT=() # and what each of them is.

missing() {
  TODO[${#TODO[@]}]=$1
  ABOUT[${#ABOUT[@]}]=${2-}
}

# expect NAME COMMAND...: the thing is in place if the command succeeds.
expect() {
  local name=$1
  shift
  if "$@" >/dev/null 2>&1; then READY=$((READY + 1)); else missing "$name"; fi
}

inspect() {
  READY=0 TODO=() ABOUT=()
  check
}

list_missing() {
  local i width=0
  for i in "${!TODO[@]}"; do
    [ ${#TODO[i]} -le "$width" ] || width=${#TODO[i]}
  done
  for i in "${!TODO[@]}"; do
    if [ -n "${ABOUT[i]}" ]; then
      pending "$(pad "${TODO[i]}" "$width")  $DIM${ABOUT[i]}$RESET"
    else
      pending "${TODO[i]}"
    fi
  done
}

usage() {
  sed -n '2,/^$/s/^# \{0,1\}//p' "$0"
  t '用法' 'Usage'
  printf ': %s [--check]\n\n' "$0"
  t '  --check   只检查，不做任何改动' '  --check   report what is missing and change nothing'
  printf '\n'
}

step() {
  local title=$1 mode=${2-}
  case $mode in
    '' | --check) ;;
    --summary) # For the menu of setup.sh: title, count in place, count missing, names.
      inspect
      printf '%s\t%s\t%s\t%s\n' "$title" "$READY" "${#TODO[@]}" "$(join "${TODO[@]:0:3}")"
      return
      ;;
    -h | --help) usage && return ;;
    *) usage >&2 && return 2 ;;
  esac

  heading "$title"
  inspect
  [ "$READY" -eq 0 ] || success "$(t "$READY 项已就绪" "$READY in place")"
  list_missing
  if [ "$mode" = --check ]; then
    if declare -F extras >/dev/null; then extras; fi
    [ ${#TODO[@]} -eq 0 ]
    return
  fi
  [ ${#TODO[@]} -gt 0 ] || return 0

  apply
  inspect
  if [ ${#TODO[@]} -eq 0 ]; then
    success "$(t "${title}：全部就绪" "$title: all in place")"
  else
    failure "$(t "还缺 ${#TODO[@]} 项：" "${#TODO[@]} still missing: ")$(join "${TODO[@]}")"
    return 1
  fi
}
