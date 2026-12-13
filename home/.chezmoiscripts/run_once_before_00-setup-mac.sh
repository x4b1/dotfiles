#!/bin/bash
set -e

# Touch ID for sudo, in the file that survives macOS updates
[ -f /etc/pam.d/sudo_local ] ||
  sed 's/^#auth/auth/' /etc/pam.d/sudo_local.template | sudo tee /etc/pam.d/sudo_local >/dev/null

# Disable Power Nap
sudo pmset -a powernap 0
# Disable Wake for Network Access
sudo pmset -a womp 0
# Cancel any existing wake events
sudo pmset repeat cancel
# Disable all scheduled wake events
sudo pmset schedule cancelall

# Keyboard: fast key repeat, no press-and-hold accents (needed for vim motions)
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15

# Finder: show extensions, hidden files, path bar; list view by default
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true

# Dock: auto-hide, no recents
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock show-recents -bool false

# Screenshots: PNG in ~/Screenshots
mkdir -p "$HOME/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Screenshots"
defaults write com.apple.screencapture type -string "png"

killall Finder Dock SystemUIServer 2>/dev/null || true
