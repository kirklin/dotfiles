#!/bin/bash
# Installs the command-line tools of the Brewfile.

. "$(dirname "$0")/../lib/step.sh"
. "$ROOT/lib/brew.sh"

check() { check_packages tools formula; }
apply() { install_missing formula; }
extras() { note_extras tools brew brew leaves --installed-on-request; }

step "$(t '命令行工具' 'Command-line tools')" "$@"
