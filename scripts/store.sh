#!/bin/bash
# Installs the App Store apps of the Brewfile. Sign in to the App Store first.

. "$(dirname "$0")/../lib/step.sh"
. "$ROOT/lib/brew.sh"

# An app counts wherever it came from: some are also offered outside the App Store.
check() {
  local name about id
  while IFS=$'\t' read -r name about id; do
    if [ -d "/Applications/$name.app" ]; then READY=$((READY + 1)); else missing "$name" "$about"; fi
  done < <(packages store)
}

apply() {
  local name about id ids=()
  while IFS=$'\t' read -r name about id; do
    [ -d "/Applications/$name.app" ] || ids[${#ids[@]}]=$id
  done < <(packages store)
  require_formula mas
  note "$(t '请先在 App Store 登录 Apple 账户；安装时会要求输入登录密码。' 'Sign in to the App Store first. Installing asks for your login password.')"
  for id in "${ids[@]}"; do mas get "$id"; done
}

step 'App Store' "$@"
