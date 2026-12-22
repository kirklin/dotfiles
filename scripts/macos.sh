#!/bin/bash
# Applies my macOS settings, and restarts Finder or the Dock if one of theirs changed.

. "$(dirname "$0")/../lib/step.sh"

SCREENSHOTS=$HOME/Pictures/Screenshots

# setting LABEL "DOMAIN KEY TYPE VALUE"...
# `trackpad` as the domain stands for the built-in trackpad and for Bluetooth ones.
settings() {
  # Trackpad
  setting "$(t '轻点来点按' 'Tap to click')" \
    'trackpad Clicking bool true' \
    'currentHost com.apple.mouse.tapBehavior int 1'
  setting "$(t '三指拖移，系统手势改用四指' 'Drag with three fingers, system gestures with four')" \
    'trackpad TrackpadThreeFingerDrag bool true' \
    'trackpad TrackpadThreeFingerHorizSwipeGesture int 0' \
    'trackpad TrackpadThreeFingerVertSwipeGesture int 0' \
    'trackpad TrackpadFourFingerHorizSwipeGesture int 2' \
    'trackpad TrackpadFourFingerVertSwipeGesture int 2'
  setting "$(t '四指下滑查看当前 App 的窗口' 'Swipe down with four fingers for App Exposé')" \
    'com.apple.dock showAppExposeGestureEnabled bool true'

  # Finder
  setting "$(t '显示路径栏' 'Show the path bar')" 'com.apple.finder ShowPathbar bool true'
  setting "$(t '显示状态栏' 'Show the status bar')" 'com.apple.finder ShowStatusBar bool true'
  setting "$(t '显示所有文件扩展名' 'Show all filename extensions')" 'NSGlobalDomain AppleShowAllExtensions bool true'
  setting "$(t '文件夹排在最前' 'Keep folders on top')" 'com.apple.finder _FXSortFoldersFirst bool true'
  setting "$(t '默认搜索当前文件夹' 'Search the current folder')" 'com.apple.finder FXDefaultSearchScope string SCcf'
  setting "$(t '不在 U 盘和网络盘上生成 .DS_Store' 'No .DS_Store on USB and network drives')" \
    'com.apple.desktopservices DSDontWriteUSBStores bool true' \
    'com.apple.desktopservices DSDontWriteNetworkStores bool true'

  # Dock
  setting "$(t '隐藏最近使用的 App' 'Hide recent apps')" 'com.apple.dock show-recents bool false'
  setting "$(t '窗口最小化到 App 图标' 'Minimize windows into their app icon')" 'com.apple.dock minimize-to-application bool true'

  # Typing
  setting "$(t '关闭智能引号' 'No smart quotes')" 'NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled bool false'
  setting "$(t '关闭智能破折号' 'No smart dashes')" 'NSGlobalDomain NSAutomaticDashSubstitutionEnabled bool false'
  setting "$(t '关闭自动纠错' 'No autocorrect')" 'NSGlobalDomain NSAutomaticSpellingCorrectionEnabled bool false'

  # Dialogs and screenshots
  setting "$(t '默认展开保存对话框' 'Expand save dialogs')" \
    'NSGlobalDomain NSNavPanelExpandedStateForSaveMode bool true' \
    'NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 bool true'
  setting "$(t '默认展开打印对话框' 'Expand print dialogs')" \
    'NSGlobalDomain PMPrintingExpandedStateForPrint bool true' \
    'NSGlobalDomain PMPrintingExpandedStateForPrint2 bool true'
  setting "$(t '截图保存到 ~/Pictures/Screenshots' 'Save screenshots to ~/Pictures/Screenshots')" \
    "com.apple.screencapture location string $SCREENSHOTS"

  # Not in use. Remove the # to turn them on.
  # setting "$(t '自动隐藏程序坞，不延迟' 'Hide the Dock, without delay')" \
  #   'com.apple.dock autohide bool true' 'com.apple.dock autohide-delay float 0'
  # setting "$(t '截图后立刻保存，不显示缩略图' 'Save screenshots at once, without the thumbnail')" \
  #   'com.apple.screencapture show-thumbnail bool false'
}

# preference read|write DOMAIN KEY [TYPE VALUE]
preference() {
  local action=$1 domain=$2 key=$3
  shift 3
  if [ "$domain" = currentHost ]; then
    defaults -currentHost "$action" NSGlobalDomain "$key" "$@"
  else
    defaults "$action" "$domain" "$key" "$@"
  fi
}

# each_key COMMAND SPEC...: calls the command with the domain, key, type and value of each.
each_key() {
  local command=$1 spec domain key type value
  shift
  for spec in "$@"; do
    read -r domain key type value <<<"$spec"
    if [ "$domain" = trackpad ]; then
      "$command" com.apple.AppleMultitouchTrackpad "$key" "$type" "$value" &&
        "$command" com.apple.driver.AppleBluetoothMultitouch.trackpad "$key" "$type" "$value" || return
    else
      "$command" "$domain" "$key" "$type" "$value" || return
    fi
  done
}

is_set() {
  local expected=$4
  case $3:$4 in bool:true) expected=1 ;; bool:false) expected=0 ;; esac
  [ "$(preference read "$1" "$2" 2>/dev/null)" = "$expected" ]
}

write() {
  is_set "$@" && return
  preference write "$1" "$2" "-$3" "$4" || return
  CHANGED+=" $1"
}

check() {
  setting() { expect "$1" each_key is_set "${@:2}"; }
  settings
  expect "$(t '截图文件夹' 'Screenshots folder')" test -d "$SCREENSHOTS"
}

apply() {
  CHANGED=''
  mkdir -p "$SCREENSHOTS"
  setting() { each_key write "${@:2}"; }
  settings
  case $CHANGED in *finder* | *NSGlobalDomain* | *desktopservices*) killall Finder ;; esac
  case $CHANGED in *dock*) killall Dock ;; esac
  case $CHANGED in *screencapture*) killall SystemUIServer ;; esac
  case $CHANGED in *rackpad*) note "$(t '触控板设置要注销并重新登录后才完全生效。' 'Log out and back in for the trackpad settings to take full effect.')" ;; esac
}

step "$(t 'macOS 设置' 'macOS settings')" "$@"
