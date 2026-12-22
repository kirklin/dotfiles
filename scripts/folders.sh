#!/bin/bash
# Creates the folders that code lives in.

. "$(dirname "$0")/../lib/step.sh"

FOLDERS=(
  Code/projects # My own repositories
  Code/forks    # Forks of other people's
  Code/repros   # Minimal reproductions of bugs
  Code/archive  # Projects that are over
  go            # GOPATH
)

check() {
  local folder
  for folder in "${FOLDERS[@]}"; do expect "~/$folder" test -d "$HOME/$folder"; done
}

apply() {
  local folder
  for folder in "${FOLDERS[@]}"; do mkdir -p "$HOME/$folder"; done
}

step "$(t '代码目录' 'Folders')" "$@"
