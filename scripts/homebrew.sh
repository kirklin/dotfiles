#!/bin/bash
# Installs Homebrew and Apple's Command Line Tools, which bring Git and the compilers.

. "$(dirname "$0")/../lib/step.sh"
. "$ROOT/lib/brew.sh"

REPOSITORY=https://github.com/kirklin/dotfiles.git

check() {
  expect 'Command Line Tools' xcode-select -p
  expect 'Homebrew' have_brew
  expect "$(t '本仓库的 Git 历史' 'Git history of this repository')" test -e "$ROOT/.git"
}

install_homebrew() {
  local installer=''
  if [ -n "${HOMEBREW_BREW_GIT_REMOTE-}" ]; then # setup.sh --mirror
    installer=$(curl -fsSL --connect-timeout 10 https://mirrors.ustc.edu.cn/misc/brew-install.sh)
  fi
  [ -n "$installer" ] ||
    installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh) || return
  note "$(t '接下来是 Homebrew 官方安装程序，会要求输入登录密码。' "Homebrew's own installer takes over and asks for your login password.")"
  /bin/bash -c "$installer"
}

install_command_line_tools() {
  xcode-select --install
  note "$(t '请在弹出的窗口里点“安装”，装好后会自动继续。' 'Click Install in the window that opened; this continues once it is done.')"
  until xcode-select -p >/dev/null 2>&1; do sleep 5; done
}

# On a new Mac setup.sh downloads this repository without Git. This makes it a clone.
adopt_repository() {
  cd "$ROOT" &&
    git init --quiet --initial-branch=main &&
    git remote add origin "$REPOSITORY" &&
    git fetch --quiet origin main &&
    git reset --quiet --mixed origin/main &&
    git branch --quiet --set-upstream-to=origin/main
}

apply() {
  have_brew || install_homebrew || return
  xcode-select -p >/dev/null 2>&1 || install_command_line_tools
  [ -e "$ROOT/.git" ] ||
    run "$(t '取回本仓库的 Git 历史' 'Fetch the Git history of this repository')" adopt_repository
}

step 'Homebrew' "$@"
