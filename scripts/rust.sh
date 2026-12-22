#!/bin/bash
# Installs the stable Rust toolchain through rustup.

. "$(dirname "$0")/../lib/step.sh"
. "$ROOT/lib/brew.sh"

# Homebrew leaves rustup off the PATH, because it conflicts with its rust formula.
RUSTUP=$HOMEBREW_PREFIX/opt/rustup/bin/rustup

# Asking rustup would already create ~/.rustup.
default_toolchain() {
  [ -d "${RUSTUP_HOME:-$HOME/.rustup}" ] && "$RUSTUP" default
}

check() {
  expect 'rustup' test -x "$RUSTUP"
  expect "$(t '默认工具链' 'Default toolchain')" default_toolchain
}

apply() {
  require_formula rustup
  run "$(t '安装 Rust 稳定版' 'Install stable Rust')" "$RUSTUP" default stable
}

step 'Rust' "$@"
