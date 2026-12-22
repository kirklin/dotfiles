#!/bin/bash
# Installs the latest LTS release of Node.js through nvm, and global packages.

. "$(dirname "$0")/../lib/step.sh"
. "$ROOT/lib/brew.sh"

PACKAGES=(@antfu/ni live-server pnpm taze)

export NVM_DIR=$HOME/.nvm
NVM=$HOMEBREW_PREFIX/opt/nvm/nvm.sh

# nvm is a shell function, so it runs in a subshell of its own.
with_nvm() (
  . "$NVM" --no-use
  "$@"
)
with_node() (
  . "$NVM" --no-use
  nvm use default && "$@"
)

# Without a Node.js there is nothing to look up, and loading nvm would already create ~/.nvm.
node_folder() {
  [ -s "$NVM" ] && [ -d "$NVM_DIR/versions/node" ] && printf '%s' "$NVM_DIR/versions/node/$(with_nvm nvm version default)"
}

check() {
  local node package
  node=$(node_folder)
  expect 'nvm' test -s "$NVM"
  expect 'Node.js' test -x "$node/bin/node"
  for package in "${PACKAGES[@]}"; do expect "$package" test -d "$node/lib/node_modules/$package"; done
}

apply() {
  local node package packages=()
  require_formula nvm
  mkdir -p "$NVM_DIR"
  if ! [ -x "$(node_folder)/bin/node" ]; then
    run "$(t '安装 Node.js LTS' 'Install Node.js LTS')" with_nvm nvm install --lts || return
    run "$(t '设为默认版本' 'Make it the default')" with_nvm nvm alias default 'lts/*' || return
  fi
  node=$(node_folder)
  for package in "${PACKAGES[@]}"; do
    [ -d "$node/lib/node_modules/$package" ] || packages[${#packages[@]}]=$package
  done
  [ ${#packages[@]} -eq 0 ] ||
    run "$(t '安装全局包：' 'Install global packages: ')$(join "${packages[@]}")" with_node npm install --global "${packages[@]}"
}

step 'Node.js' "$@"
