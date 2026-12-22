#!/usr/bin/env bash
# mac-gui-tidy.sh : clean, consistent macOS GUI tweaks (Apple Silicon, macOS 15/26)
#
#   ./mac-gui-tidy.sh            apply everything (backs up current settings first)
#   ./mac-gui-tidy.sh --revert   restore the most recent backup
#
# Close System Settings before running. Everything here is a user-level
# preference (no sudo, no SIP changes) and can be reverted.

set -euo pipefail

BACKUP_ROOT="$HOME/.mac-gui-tidy-backups"
DOMAINS=(com.apple.dock com.apple.finder NSGlobalDomain com.apple.screencapture com.apple.WindowManager com.apple.spaces)

restart_ui() { killall Dock Finder SystemUIServer cfprefsd 2>/dev/null || true; }

if [[ "${1:-}" == "--revert" ]]; then
  latest=$(ls -1d "$BACKUP_ROOT"/* 2>/dev/null | tail -n1 || true)
  [[ -z "$latest" ]] && { echo "No backup found in $BACKUP_ROOT"; exit 1; }
  echo "Restoring from $latest"
  for d in "${DOMAINS[@]}"; do
    [[ -f "$latest/$d.plist" ]] && defaults import "$d" "$latest/$d.plist"
  done
  restart_ui
  echo "Reverted. Log out and back in if anything looks stale."
  exit 0
fi

# ---------- 0. Backup ----------
stamp=$(date +%Y%m%d-%H%M%S)
mkdir -p "$BACKUP_ROOT/$stamp"
for d in "${DOMAINS[@]}"; do
  defaults export "$d" "$BACKUP_ROOT/$stamp/$d.plist" 2>/dev/null || true
done
echo "Backed up current settings to $BACKUP_ROOT/$stamp"

# ---------- 1. Dock: clean and out of the way ----------
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0           # appears instantly
defaults write com.apple.dock autohide-time-modifier -float 0.35 # snappier slide
defaults write com.apple.dock show-recents -bool false         # no "recent apps" clutter
defaults write com.apple.dock tilesize -int 46
defaults write com.apple.dock mineffect -string scale          # cleaner than genie
defaults write com.apple.dock minimize-to-application -bool true
defaults write com.apple.dock show-process-indicators -bool true
defaults write com.apple.dock mru-spaces -bool false           # stop Spaces reordering themselves

# ---------- 2. Finder: show what matters ----------
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder _FXSortFoldersFirst -bool true
defaults write com.apple.finder FXPreferredViewStyle -string Nlsv   # list view by default
defaults write com.apple.finder FXDefaultSearchScope -string SCcf   # search current folder
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.finder NewWindowTarget -string PfHm        # new windows open Home
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true
defaults write com.apple.finder ShowHardDrivesOnDesktop -bool false
defaults write com.apple.finder WarnOnEmptyTrash -bool false

# ---------- 3. Global UI: faster, less fiddly ----------
defaults write NSGlobalDomain NSWindowResizeTime -float 0.001
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true   # full Save dialogs
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true      # full Print dialogs
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false   # save locally by default
defaults write NSGlobalDomain AppleInterfaceStyleSwitchesAutomatically -bool true  # Auto light/dark

# ---------- 4. Screenshots: tidy folder, no drop shadow ----------
mkdir -p "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture type -string png
defaults write com.apple.screencapture disable-shadow -bool true

# ---------- 5. Window management (native tiling, macOS 15+) ----------
defaults write com.apple.WindowManager EnableTilingByEdgeDrag -bool true
defaults write com.apple.WindowManager EnableTopTilingByEdgeDrag -bool true
defaults write com.apple.WindowManager EnableTilingOptionAccelerator -bool true  # hold Option to tile
defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false      # no gaps between tiles
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false  # clicking wallpaper no longer hides all windows
defaults write com.apple.WindowManager GloballyEnabled -bool false               # Stage Manager off

# Hot corners  (0 none, 2 Mission Control, 4 Desktop, 5 Screen saver, 10 Display sleep,
#               11 Launchpad, 12 Notification Centre, 13 Lock Screen, 14 Quick Note)
defaults write com.apple.dock wvous-tl-corner -int 2  ; defaults write com.apple.dock wvous-tl-modifier -int 0
defaults write com.apple.dock wvous-tr-corner -int 12 ; defaults write com.apple.dock wvous-tr-modifier -int 0
defaults write com.apple.dock wvous-bl-corner -int 4  ; defaults write com.apple.dock wvous-bl-modifier -int 0
defaults write com.apple.dock wvous-br-corner -int 13 ; defaults write com.apple.dock wvous-br-modifier -int 0

restart_ui
echo "Done. Revert any time with: $0 --revert"
