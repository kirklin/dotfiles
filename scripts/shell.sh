#!/bin/bash
# Sets up zsh: Oh My Zsh, its plugins, and links from ~ to the files in home/.
# A file that is in the way of a link is kept beside it as a backup.

. "$(dirname "$0")/../lib/step.sh"
. "$ROOT/lib/brew.sh"

OH_MY_ZSH=$HOME/.oh-my-zsh
PLUGINS=(
  zsh-users/zsh-autosuggestions
  zsh-users/zsh-completions
  zsh-users/zsh-syntax-highlighting
  agkozak/zsh-z
)
LOCAL=$HOME/.zshrc.local

plugin_folder() { printf '%s' "$OH_MY_ZSH/custom/plugins/${1##*/}"; }

check() {
  local plugin file
  expect 'Oh My Zsh' test -f "$OH_MY_ZSH/oh-my-zsh.sh"
  for plugin in "${PLUGINS[@]}"; do expect "${plugin##*/}" test -d "$(plugin_folder "$plugin")"; done
  for file in "$ROOT"/home/.[!.]*; do
    if [ "$HOME/${file##*/}" -ef "$file" ]; then
      READY=$((READY + 1))
    else
      missing "~/${file##*/}" "$(t '还没有链接到本仓库' 'not linked to this repository yet')"
    fi
  done
  if [ -f "$LOCAL" ]; then
    READY=$((READY + 1))
  else
    missing '~/.zshrc.local' "$(t '只属于这台 Mac 的设置' 'settings of this Mac only')"
  fi
}

clone() {
  [ -d "$2" ] || run "$(t "下载 ${1##*/}" "Download ${1##*/}")" git clone --depth 1 "https://github.com/$1.git" "$2"
}

link() {
  local file=$1 target=$HOME/${1##*/} backup
  [ "$target" -ef "$file" ] && return
  if [ -e "$target" ] || [ -L "$target" ]; then
    backup=$target.backup-$(date +%Y%m%d-%H%M%S)
    mv "$target" "$backup" || return
    note "$(t "原来的 ~/${target##*/} 已备份为 ~/${backup##*/}" "The former ~/${target##*/} is now ~/${backup##*/}")"
  fi
  ln -s "$file" "$target" && success "~/${target##*/} → home/${file##*/}"
}

write_local() {
  {
    echo '# Settings of this Mac only. ~/.zshrc reads this file last; it is not in the repository.'
    echo
    echo '# Turn the proxy on in every new terminal:'
    echo '# p'
    if [ -n "${HOMEBREW_BOTTLE_DOMAIN-}" ]; then
      echo
      echo '# Homebrew from a mirror in China:'
      echo "export HOMEBREW_API_DOMAIN=\"${HOMEBREW_API_DOMAIN-}\""
      echo "export HOMEBREW_BOTTLE_DOMAIN=\"$HOMEBREW_BOTTLE_DOMAIN\""
      echo "export HOMEBREW_BREW_GIT_REMOTE=\"${HOMEBREW_BREW_GIT_REMOTE-}\""
    fi
  } >"$LOCAL"
}

apply() {
  local plugin file
  xcode-select -p >/dev/null 2>&1 || "$ROOT/scripts/homebrew.sh" || return # for Git
  clone ohmyzsh/ohmyzsh "$OH_MY_ZSH" || return # home/.zshrc doesn't work without it
  for plugin in "${PLUGINS[@]}"; do clone "$plugin" "$(plugin_folder "$plugin")"; done
  [ -f "$LOCAL" ] || write_local
  for file in "$ROOT"/home/.[!.]*; do link "$file"; done
  note "$(t '只属于这台 Mac 的设置请写进 ~/.zshrc.local。' 'Keep settings of this Mac only in ~/.zshrc.local.')"
  note "$(t '打开新的终端窗口后生效。' 'Open a new terminal window to use it.')"
}

step 'Zsh' "$@"
