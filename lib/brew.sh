# Homebrew, and the packages listed in the Brewfile. Needs lib/step.sh.

if [ -z "${HOMEBREW_PREFIX-}" ]; then
  if [ "$(uname -m)" = arm64 ]; then HOMEBREW_PREFIX=/opt/homebrew; else HOMEBREW_PREFIX=/usr/local; fi
fi
PATH=$HOMEBREW_PREFIX/bin:$PATH
export HOMEBREW_NO_ENV_HINTS=1

have_brew() { [ -x "$HOMEBREW_PREFIX/bin/brew" ]; }

require_brew() { have_brew || "$ROOT/scripts/homebrew.sh" || exit 1; }

# require_formula NAME: for steps that build on a command-line tool.
require_formula() {
  [ -d "$HOMEBREW_PREFIX/opt/$1" ] && return
  require_brew
  run "$(t "安装 $1" "Install $1")" brew install --formula "$1" || exit 1
}

# group_of KIND NAME: the step that installs a Brewfile entry.
group_of() {
  case $1:$2 in
    brew:*) echo tools ;;
    cask:font-* | cask:*/font-*) echo fonts ;;
    cask:*) echo apps ;;
    mas:*) echo store ;;
  esac
}

# packages GROUP: name, description and App Store id of its entries, separated by tabs.
packages() {
  local line about
  local entry='^(brew|cask|mas) "([^"]+)"(, id: ([0-9]+))?[[:space:]]*(#[[:space:]]*(.*))?$'
  while IFS= read -r line; do
    case $line in '' | '#'*) continue ;; esac
    if ! [[ $line =~ $entry ]]; then
      failure "$(t "Brewfile 里有一行看不懂：$line" "Brewfile has a line this script can't read: $line")"
      continue
    fi
    [ "$(group_of "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}")" = "$1" ] || continue
    about=${BASH_REMATCH[6]}
    printf '%s\t%s\t%s\n' "${BASH_REMATCH[2]}" "$(t "${about%% | *}" "${about##* | }")" "${BASH_REMATCH[4]}"
  done <"$ROOT/Brewfile"
}

# check_packages GROUP formula|cask
check_packages() {
  local installed='' name about id
  if have_brew; then installed=$(brew list "--$2" -1); fi
  while IFS=$'\t' read -r name about id; do
    case $'\n'$installed$'\n' in
      *$'\n'"${name##*/}"$'\n'*) READY=$((READY + 1)) ;;
      *) missing "$name" "$about" ;;
    esac
  done < <(packages "$1")
}

# install_missing formula|cask: installs what the last check found missing. Homebrew keeps the
# terminal, to show the progress of downloads and to ask for the password some apps need.
install_missing() {
  local name
  require_brew
  brew install "--$1" "${TODO[@]}"
  [ ${#TODO[@]} -gt 1 ] || return
  # One bad entry can stop the whole batch, so what is left gets a try of its own.
  inspect
  for name in "${TODO[@]}"; do brew install "--$1" "$name"; done
}

# note_extras GROUP KIND COMMAND...: names what the command lists but the Brewfile doesn't.
note_extras() {
  local group=$1 kind=$2 known name extra=()
  shift 2
  have_brew || return 0
  known=$'\n'$(packages "$group" 2>/dev/null | cut -f 1 | sed 's|.*/||')$'\n'
  for name in $("$@"); do
    [ "$(group_of "$kind" "$name")" = "$group" ] || continue
    case $known in *$'\n'"${name##*/}"$'\n'*) ;; *) extra[${#extra[@]}]=$name ;; esac
  done
  [ ${#extra[@]} -eq 0 ] ||
    note "$(t '已安装但不在 Brewfile 里：' 'Installed but not in the Brewfile: ')$(join "${extra[@]}")"
}
