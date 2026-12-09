#!/usr/bin/env bash
# Stage a clean Mac for recording: tidy Dock, plain wallpaper, dark terminal, no desktop clutter.
# For disposable machines (GitHub macOS runners, Devin, a VM). Do not run it on your own Mac:
# it empties the Dock and replaces the wallpaper.
# Safe to re-run; every step sets a final state. Nothing here needs a GUI click or a prompt.
# usage: mac-setup.sh            (env: MAC_SETUP_LOG=<file> to keep a log of what happened)
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
log() { echo "mac-setup: $*"; [ -n "${MAC_SETUP_LOG:-}" ] && echo "$*" >> "$MAC_SETUP_LOG"; return 0; }

# --- display: use the largest 16:9-ish mode the display offers (VMs often start at 1024x768)
if command -v displayplacer >/dev/null 2>&1 || brew install displayplacer >/dev/null 2>&1; then
  displayplacer list > "${TMPDIR:-/tmp}/displays.txt" 2>&1 || true
  id=$(sed -n 's/^Persistent screen id: //p' "${TMPDIR:-/tmp}/displays.txt" | head -1)
  log "display modes: $(grep -oE 'res:[0-9]+x[0-9]+' "${TMPDIR:-/tmp}/displays.txt" | sort -u | tr '\n' ' ')"
  for res in 1920x1080 1680x1050 1600x900 1440x900 1280x800; do
    if grep -q "res:$res " "${TMPDIR:-/tmp}/displays.txt" && displayplacer "id:$id res:$res scaling:off origin:(0,0) degree:0" >/dev/null 2>&1; then
      log "display set to $res"; break
    fi
  done
else
  log "displayplacer unavailable; keeping the default display mode"
fi

# --- Dock: small, no default app row, no recents
defaults write com.apple.dock persistent-apps -array
defaults write com.apple.dock persistent-others -array
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock tilesize -int 40
defaults write com.apple.dock magnification -bool false
defaults write com.apple.dock mineffect -string scale
killall Dock 2>/dev/null || true

# --- Desktop: no icons, no widgets, clicking the wallpaper does not scatter windows
defaults write com.apple.finder CreateDesktop -bool false
defaults write com.apple.WindowManager StandardHideWidgets -int 1
defaults write com.apple.WindowManager StageManagerHideWidgets -int 1
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false
killall Finder 2>/dev/null || true

# --- Wallpaper: a dark gradient, set through AppKit (no Automation permission involved)
wall="$HOME/Pictures/elf-guides-wallpaper.png"
if command -v ffmpeg >/dev/null 2>&1; then
  mkdir -p "$HOME/Pictures"
  ffmpeg -v error -y -f lavfi -i "gradients=s=1920x1080:c0=0x1e1e2e:c1=0x45475a:x0=0:y0=0:x1=1920:y1=1080" -frames:v 1 "$wall" \
    && swift "$HERE/set-wallpaper.swift" "$wall" && log "wallpaper set" || log "wallpaper not set"
fi

# --- Terminal.app (fallback terminal): dark built-in profile
defaults write com.apple.Terminal "Default Window Settings" -string Pro
defaults write com.apple.Terminal "Startup Window Settings" -string Pro

# --- Ghostty: the terminal guides run in. All colours are set here, so no theme lookup can fail.
if [ -d /Applications/Ghostty.app ] || brew install --cask ghostty >/dev/null 2>&1; then
  xattr -dr com.apple.quarantine /Applications/Ghostty.app 2>/dev/null || true
  mkdir -p "$HOME/.config/ghostty"
  cat > "$HOME/.config/ghostty/config" <<'CFG'
# Written by elf-guides scripts/mac-setup.sh
font-size = 14
window-padding-x = 14
window-padding-y = 12
window-width = 104
window-height = 30
window-position-x = 24
window-position-y = 48
window-save-state = never
confirm-close-surface = false
quit-after-last-window-closed = true
auto-update = off
background = 1e1e2e
foreground = cdd6f4
cursor-color = f5e0dc
selection-background = 585b70
selection-foreground = cdd6f4
palette = 0=#45475a
palette = 1=#f38ba8
palette = 2=#a6e3a1
palette = 3=#f9e2af
palette = 4=#89b4fa
palette = 5=#f5c2e7
palette = 6=#94e2d5
palette = 7=#bac2de
palette = 8=#585b70
palette = 9=#f38ba8
palette = 10=#a6e3a1
palette = 11=#f9e2af
palette = 12=#89b4fa
palette = 13=#f5c2e7
palette = 14=#94e2d5
palette = 15=#a6adc8
# run-in-terminal.sh writes the command for this run here
config-file = ?guide-run
CFG
  log "ghostty ready"
else
  log "ghostty not installed; guides will run in Terminal.app"
fi
