#!/bin/bash

# ==============================================================================
# macOS System Settings Script
# macOS 系统设置脚本
#
# Safe to run repeatedly. Finder and the Dock restart at the end.
# 可重复执行。结束时会重启访达和程序坞。
# ==============================================================================

set -euo pipefail

SCREENSHOT_DIR="$HOME/Pictures/Screenshots"

# --- Trackpad & Gestures / 触控板与手势 ---
echo "[INFO] Configuring the trackpad... / 正在设置触控板..."
# The built-in trackpad and Bluetooth ones each have their own domain / 内置触控板和蓝牙触控板各有一份设置
for domain in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
  # Tap to click / 轻点来点按
  defaults write "$domain" Clicking -bool true

  # Drag with three fingers; the system gestures move to four / 三指拖移，系统手势改用四指
  defaults write "$domain" TrackpadThreeFingerDrag -bool true
  defaults write "$domain" TrackpadThreeFingerHorizSwipeGesture -int 0
  defaults write "$domain" TrackpadThreeFingerVertSwipeGesture -int 0
  defaults write "$domain" TrackpadFourFingerHorizSwipeGesture -int 2
  defaults write "$domain" TrackpadFourFingerVertSwipeGesture -int 2
done
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

# App Exposé: swipe down with four fingers / App Exposé：四指下滑
defaults write com.apple.dock showAppExposeGestureEnabled -bool true

# --- Finder / 访达 ---
echo "[INFO] Configuring Finder... / 正在设置访达..."
# Show the path bar and the status bar / 显示路径栏和状态栏
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
# Show all filename extensions / 显示所有文件扩展名
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
# Keep folders on top when sorting by name / 按名称排序时文件夹置顶
defaults write com.apple.finder _FXSortFoldersFirst -bool true
# Search the current folder by default / 默认搜索当前文件夹
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"
# Don't create .DS_Store on network and USB volumes / 不在网络共享盘和 U 盘上生成 .DS_Store
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# --- Dock / 程序坞 ---
echo "[INFO] Configuring the Dock... / 正在设置程序坞..."
# Hide recent apps / 隐藏最近使用的 App
defaults write com.apple.dock show-recents -bool false
# Minimize windows into their app icon / 窗口最小化时收进 App 图标
defaults write com.apple.dock minimize-to-application -bool true
# Optional: hide the Dock automatically, without delay / 可选：自动隐藏程序坞并去掉延迟
# defaults write com.apple.dock autohide -bool true
# defaults write com.apple.dock autohide-delay -float 0
# defaults write com.apple.dock autohide-time-modifier -float 0.3

# --- Text Input / 文字输入 ---
echo "[INFO] Configuring text input... / 正在设置文字输入..."
# Turn off smart quotes, smart dashes and autocorrect / 关闭智能引号、智能破折号和自动纠错
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false

# --- Dialogs & Screenshots / 对话框与截图 ---
echo "[INFO] Configuring dialogs and screenshots... / 正在设置对话框与截图..."
# Expand the save and print dialogs / 默认展开保存和打印对话框
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true
# Save screenshots to ~/Pictures/Screenshots / 截图保存到 ~/Pictures/Screenshots
mkdir -p "$SCREENSHOT_DIR"
defaults write com.apple.screencapture location -string "$SCREENSHOT_DIR"
# Optional: save at once, without the floating thumbnail / 可选：关闭浮动缩略图，截完立刻保存
# defaults write com.apple.screencapture show-thumbnail -bool false

# --- Apply / 使设置生效 ---
echo "[INFO] Restarting Finder and the Dock... / 正在重启访达和程序坞..."
for app in Finder Dock SystemUIServer; do
  killall "$app" 2>/dev/null || true
done

echo ""
echo "[SUCCESS] macOS settings applied! / macOS 设置完成！"
echo "Log out and back in for the trackpad settings to take full effect."
echo "触控板设置需要注销并重新登录后才能完全生效。"
