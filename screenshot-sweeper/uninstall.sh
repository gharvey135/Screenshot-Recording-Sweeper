#!/bin/bash
# Stops and removes the screenshot sweeper. Your organized folders are left untouched.
set -euo pipefail

LABEL="com.user.sweep-screenshots"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
rm -f "$PLIST" "$HOME/bin/sweep-screenshots.sh"

echo "Uninstalled. Your Screenshots | Recordings folder was not touched."
