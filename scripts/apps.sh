#!/bin/bash
# Installs the apps of the Brewfile.

. "$(dirname "$0")/../lib/step.sh"
. "$ROOT/lib/brew.sh"

check() { check_packages apps cask; }
apply() { install_missing cask; }
extras() { note_extras apps cask brew list --cask -1; }

step "$(t '应用' 'Apps')" "$@"
