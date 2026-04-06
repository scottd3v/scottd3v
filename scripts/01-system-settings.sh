#!/bin/bash
set -euo pipefail

echo "============================================"
echo "  01 - System Settings"
echo "  Making macOS behave like a workstation"
echo "============================================"
echo ""

# --- Dock ---
echo ">> Configuring Dock..."
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock tilesize -int 36
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.5
defaults write com.apple.dock minimize-to-application -bool true
defaults write com.apple.dock show-recents -bool false
echo "   Auto-hide: on | Tile size: 36 | No recent apps"

# --- Finder ---
echo ""
echo ">> Configuring Finder..."
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"
echo "   Show: extensions, hidden files, path bar, status bar"
echo "   Default view: list | Search: current folder"

# --- Energy ---
echo ""
echo ">> Configuring Energy Settings..."
sudo pmset -a sleep 0
sudo pmset -a disksleep 0
sudo pmset -a displaysleep 15
sudo pmset -a powernap 0
echo "   Sleep: never | Display sleep: 15 min | Power Nap: off"

# --- Screen Sharing ---
echo ""
echo ">> Enabling Screen Sharing..."
sudo launchctl load -w /System/Library/LaunchDaemons/com.apple.screensharing.plist 2>/dev/null || true
echo "   Screen Sharing: enabled"

# --- Misc ---
echo ""
echo ">> Applying other tweaks..."
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
echo "   Auto-correct: off | Fast key repeat | No .DS_Store on network drives"

# --- Restart affected apps ---
echo ""
echo ">> Restarting Dock and Finder to apply changes..."
killall Dock 2>/dev/null || true
killall Finder 2>/dev/null || true

echo ""
echo "============================================"
echo "  Done! System settings configured."
echo "============================================"
