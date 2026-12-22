# Terminal output shared by every script: language, colors, status lines and the spinner.

LC_CTYPE=UTF-8 # Measure text in characters, not bytes.

if [ -t 1 ] && [ -z "${NO_COLOR-}" ]; then
  BOLD=$'\033[1m' DIM=$'\033[2m' RED=$'\033[31m' GREEN=$'\033[32m'
  YELLOW=$'\033[33m' CYAN=$'\033[36m' RESET=$'\033[0m'
else
  BOLD='' DIM='' RED='' GREEN='' YELLOW='' CYAN='' RESET=''
fi

# Follows the first language in System Settings; set DOTFILES_LANG to zh or en to override it.
if [ -z "${DOTFILES_LANG-}" ]; then
  case $(defaults read -g AppleLanguages 2>/dev/null | sed -n 2p) in
    *zh*) DOTFILES_LANG=zh ;;
    *) DOTFILES_LANG=en ;;
  esac
fi
export DOTFILES_LANG

# t CHINESE ENGLISH: prints the text in the language in use.
t() {
  if [ "$DOTFILES_LANG" = zh ]; then printf '%s' "$1"; else printf '%s' "$2"; fi
}

heading() { printf '\n%s%s%s\n' "$BOLD" "$1" "$RESET"; }
success() { printf '  %s✓%s %s\n' "$GREEN" "$RESET" "$1"; }
pending() { printf '  %s○%s %s\n' "$YELLOW" "$RESET" "$1"; }
failure() { printf '  %s✗%s %s\n' "$RED" "$RESET" "$1" >&2; }
note() { printf '    %s%s%s\n' "$DIM" "$1" "$RESET"; }

# pad TEXT COLUMNS: fills the text up to a width, counting Chinese characters as two columns.
pad() {
  local ascii=${1//[![:ascii:]]/}
  local width=$((${#1} * 2 - ${#ascii}))
  printf '%s%*s' "$1" $(($2 > width ? $2 - width : 0)) ''
}

# join ITEM...: puts the items in one line.
join() {
  local separator joined=$1
  separator=$(t '、' ', ')
  shift
  for item in "$@"; do joined+=$separator$item; done
  printf '%s' "$joined"
}

SPINNER=''

start_spinner() {
  [ -t 1 ] || return 0
  printf '\033[?25l'
  (
    while :; do
      for frame in ⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏; do
        printf '\r  %s%s%s %s' "$CYAN" "$frame" "$RESET" "$1"
        sleep 0.08
      done
    done
  ) &
  SPINNER=$!
}

stop_spinner() {
  [ -n "$SPINNER" ] || return 0
  { kill "$SPINNER" && wait "$SPINNER"; } 2>/dev/null
  SPINNER=''
  printf '\r\033[K\033[?25h'
}

trap stop_spinner EXIT
trap 'exit 130' INT TERM

# run LABEL COMMAND...: runs a command that asks nothing, and shows its output only if it fails.
# The command stays in the foreground, so Ctrl-C reaches it.
run() {
  local label=$1 log status
  shift
  log=$(mktemp -t dotfiles)
  start_spinner "$label"
  "$@" >"$log" 2>&1 </dev/null
  status=$?
  stop_spinner
  if [ "$status" -eq 0 ]; then
    success "$label"
  else
    failure "$label"
    tail -n 15 "$log" | sed 's/^/    /' >&2
  fi
  rm -f "$log"
  return "$status"
}
