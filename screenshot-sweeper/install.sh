#!/bin/bash
# Installs the screenshot sweeper as a macOS launch agent.
#
# Usage: ./install.sh [--interval SECONDS] [--delay MINUTES] [--month-format FORMAT]
#   --interval      how often to check          default: 1800 (30 minutes)
#   --delay         minimum file age to move    default: 60 (minutes)
#   --month-format  month folder name format    default: "%B %Y"
set -euo pipefail

INTERVAL=1800
DELAY=60
MONTH_FORMAT="%B %Y"

while [ $# -gt 0 ]; do
  case "$1" in
    --interval) INTERVAL="$2"; shift 2 ;;
    --delay) DELAY="$2"; shift 2 ;;
    --month-format) MONTH_FORMAT="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [ "$(uname)" != "Darwin" ]; then
  echo "This installer is for macOS only." >&2
  exit 1
fi

LABEL="com.user.sweep-screenshots"
HERE="$(cd "$(dirname "$0")" && pwd)"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

mkdir -p "$HOME/bin" "$HOME/Library/LaunchAgents" "$HOME/Desktop/Screenshots | Recordings"
cp "$HERE/sweep-screenshots.sh" "$HOME/bin/sweep-screenshots.sh"
chmod +x "$HOME/bin/sweep-screenshots.sh"

cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>/bin/bash</string><string>$HOME/bin/sweep-screenshots.sh</string></array>
  <key>EnvironmentVariables</key><dict>
    <key>DELAY_MINUTES</key><string>$DELAY</string>
    <key>MONTH_FORMAT</key><string>$MONTH_FORMAT</string>
  </dict>
  <key>StartInterval</key><integer>$INTERVAL</integer>
  <key>RunAtLoad</key><true/>
</dict></plist>
EOF

launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"

echo "Installed. Checking every $INTERVAL seconds, moving files older than $DELAY minutes."
echo "If nothing moves, allow Desktop access when macOS asks, or add /bin/bash to Full Disk Access."
