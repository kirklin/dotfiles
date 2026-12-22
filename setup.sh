#!/bin/bash
# Sets up a Mac: shows what is missing and installs what you choose.
#
#   ./setup.sh                choose from a menu
#   ./setup.sh STEP...        only these steps, for example: ./setup.sh node rust
#   ./setup.sh --all          every step
#   ./setup.sh --check        report what is missing and change nothing
#   ./setup.sh --mirror ...   download Homebrew and its packages from a mirror in China
#
# On a new Mac, without cloning anything first:
#
#   curl -fsSL https://raw.githubusercontent.com/kirklin/dotfiles/main/setup.sh | bash
#
# It needs nothing but what macOS comes with. Every step is a script of its own in scripts/.

# In the order they build on each other.
STEPS=(folders homebrew tools apps fonts store shell node rust macos)

# Everything is in functions, so that a download cut short runs nothing.

# Run through curl there is no repository around this script: download it and start over from there.
bootstrap() {
  local folder=${DOTFILES_FOLDER:-$HOME/Code/projects/dotfiles} download
  if [ ! -f "$folder/lib/ui.sh" ]; then
    if [ -e "$folder" ]; then
      echo "$folder is in the way: it exists, but isn't this version of dotfiles." >&2
      return 1
    fi
    echo "Downloading dotfiles to $folder"
    download=$(mktemp -d) || return
    curl -fsSL "${DOTFILES_ARCHIVE:-https://github.com/kirklin/dotfiles/archive/refs/heads/main.tar.gz}" |
      tar -xz -C "$download" --strip-components 1
    if [ ! -f "$download/lib/ui.sh" ]; then
      echo 'The download failed. Check the network and try again.' >&2
      return 1
    fi
    mkdir -p "$(dirname "$folder")" && mv "$download" "$folder" && chmod 755 "$folder" || return
  fi
  # The menu needs the keyboard, and standard input is still the download.
  if { : </dev/tty; } 2>/dev/null; then
    exec /bin/bash "$folder/setup.sh" "$@" </dev/tty
  fi
  exec /bin/bash "$folder/setup.sh" "$@"
}

usage() { sed -n '2,/^$/s/^# \{0,1\}//p' "$ROOT/setup.sh"; }

is_step() {
  local step
  for step in "${STEPS[@]}"; do [ "$step" = "$1" ] && return; done
  return 1
}

# Fills TITLES, READY, MISSING and NAMES, in the order of STEPS. All steps are checked at once.
survey() {
  local results i
  results=$(mktemp -d)
  start_spinner "$(t '正在检查这台 Mac' 'Checking this Mac')"
  for i in "${!STEPS[@]}"; do
    "$ROOT/scripts/${STEPS[i]}.sh" --summary >"$results/$i" 2>/dev/null </dev/null &
    PIDS[i]=$!
  done
  wait "${PIDS[@]}"
  stop_spinner
  for i in "${!STEPS[@]}"; do
    IFS=$'\t' read -r "TITLES[i]" "READY[i]" "MISSING[i]" "NAMES[i]" <"$results/$i"
  done
  rm -rf "$results"
}

state() {
  if [ "${MISSING[$1]:-0}" -eq 0 ]; then
    printf '%s✓ %s%s' "$GREEN" "$(t '已就绪' 'ready')" "$RESET"
  else
    printf '%s%s%s  %s%s%s' "$YELLOW" "$(t "缺 ${MISSING[$1]} 项" "${MISSING[$1]} missing")" "$RESET" "$DIM" "${NAMES[$1]}" "$RESET"
    [ "${MISSING[$1]}" -le 3 ] || printf '%s…%s' "$DIM" "$RESET"
  fi
}

draw_menu() {
  local i pointer box
  for i in "${!STEPS[@]}"; do
    pointer=' ' box="${DIM}○$RESET"
    [ "$i" -ne "$1" ] || pointer="${CYAN}❯$RESET"
    [ -z "${CHOSEN[i]}" ] || box="${CYAN}●$RESET"
    printf '\r %s %s %s %s\033[K\n' "$pointer" "$box" "$(pad "${TITLES[i]}" 20)" "$(state "$i")"
  done
}

restore_terminal() {
  stop_spinner
  printf '\033[?7h\033[?25h'
  stty echo 2>/dev/null
}

# Leaves the choice in CHOSEN; fails if you quit.
menu() {
  local current=0 count=${#STEPS[@]} key i all
  for i in "${!STEPS[@]}"; do
    CHOSEN[i]=''
    [ "${MISSING[i]:-0}" -eq 0 ] || CHOSEN[i]=1
  done
  printf '\n%s%s%s\n' "$BOLD" "$(t '要设置哪些？' 'What should be set up?')" "$RESET"
  printf '%s%s%s\n\n' "$DIM" "$(t '↑↓ 移动   空格 选择   a 全选   回车 开始   q 退出' '↑↓ move   space select   a all   return start   q quit')" "$RESET"
  trap restore_terminal EXIT
  stty -echo
  printf '\033[?25l\033[?7l' # Hide the cursor and don't wrap lines.
  while :; do
    draw_menu "$current"
    IFS= read -rsn1 key || return 1
    [ "$key" != $'\033' ] || IFS= read -rsn2 -t 1 key
    case $key in
      '[A' | k) current=$(((current + count - 1) % count)) ;;
      '[B' | j) current=$(((current + 1) % count)) ;;
      ' ') if [ -n "${CHOSEN[current]}" ]; then CHOSEN[current]=''; else CHOSEN[current]=1; fi ;;
      a)
        all=1
        for i in "${!STEPS[@]}"; do [ -n "${CHOSEN[i]}" ] || all=''; done
        for i in "${!STEPS[@]}"; do if [ -n "$all" ]; then CHOSEN[i]=''; else CHOSEN[i]=1; fi; done
        ;;
      '') break ;;
      q) restore_terminal && return 1 ;;
    esac
    printf '\033[%dA' "$count"
  done
  restore_terminal
}

# perform STEP...: runs the steps one after the other and sums up.
perform() {
  local step failed=()
  SECONDS=0
  for step in "$@"; do
    "$ROOT/scripts/$step.sh" && continue
    failed[${#failed[@]}]=$step
    if [ "$step" = homebrew ]; then
      note "$(t '其他步骤大多依赖 Homebrew，先停在这里。' 'Most other steps build on Homebrew, so this stops here.')"
      break
    fi
  done
  printf '\n'
  if [ ${#failed[@]} -gt 0 ]; then
    failure "$(t '没有完成：' 'Not finished: ')$(join "${failed[@]}")"
    note "$(t '重试：' 'Try again: ')./setup.sh ${failed[*]}"
    return 1
  fi
  success "$(t '全部完成' 'All done')  $DIM$((SECONDS / 60)):$(printf '%02d' $((SECONDS % 60)))$RESET"
}

check_all() {
  local step status=0
  for step in "$@"; do "$ROOT/scripts/$step.sh" --check || status=1; done
  return "$status"
}

main() {
  local mode=menu argument i steps=()
  ROOT=$(cd "$(dirname "${BASH_SOURCE[0]:-.}")" && pwd)
  if [ ! -f "$ROOT/lib/ui.sh" ]; then
    bootstrap "$@"
    return
  fi
  . "$ROOT/lib/ui.sh"

  for argument in "$@"; do
    case $argument in
      --all) mode=all ;;
      --check) mode=check ;;
      --mirror)
        export HOMEBREW_API_DOMAIN=https://mirrors.ustc.edu.cn/homebrew-bottles/api
        export HOMEBREW_BOTTLE_DOMAIN=https://mirrors.ustc.edu.cn/homebrew-bottles
        export HOMEBREW_BREW_GIT_REMOTE=https://mirrors.ustc.edu.cn/brew.git
        ;;
      -h | --help) usage && return ;;
      *)
        if ! is_step "$argument"; then
          failure "$(t "没有“${argument}”这个步骤或选项。" "There is no step or option called $argument.")"
          note "$(t '步骤：' 'Steps: ')${STEPS[*]}"
          return 2
        fi
        steps[${#steps[@]}]=$argument
        ;;
    esac
  done

  if [ "$mode" = check ]; then
    [ ${#steps[@]} -gt 0 ] || steps=("${STEPS[@]}")
    check_all "${steps[@]}"
  elif [ "$mode" = all ]; then
    perform "${STEPS[@]}"
  elif [ ${#steps[@]} -gt 0 ]; then
    perform "${steps[@]}"
  elif [ -t 0 ] && [ -t 1 ]; then
    TITLES=() READY=() MISSING=() NAMES=() CHOSEN=() PIDS=()
    survey
    menu || return 0
    for i in "${!STEPS[@]}"; do [ -z "${CHOSEN[i]}" ] || steps[${#steps[@]}]=${STEPS[i]}; done
    [ ${#steps[@]} -gt 0 ] || return 0
    perform "${steps[@]}"
  else
    usage
    return 2
  fi
}

main "$@"
