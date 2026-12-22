#!/bin/bash
# Installs the fonts of the Brewfile.

. "$(dirname "$0")/../lib/step.sh"
. "$ROOT/lib/brew.sh"

check() { check_packages fonts cask; }
apply() { install_missing cask; }
extras() { note_extras fonts cask brew list --cask -1; }

step "$(t '字体' 'Fonts')" "$@"
