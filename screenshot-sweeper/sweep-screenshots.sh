#!/bin/bash
# Moves macOS screenshots and screen recordings off the Desktop into
# month folders once they are older than DELAY_MINUTES.
#
# Settings (override with environment variables):
#   SRC            folder to watch            default: $HOME/Desktop
#   DEST_NAME      main folder name inside SRC default: Screenshots | Recordings
#   DELAY_MINUTES  minimum age before moving  default: 60
#   MONTH_FORMAT   strftime format for month  default: %B %Y   (e.g. December 2026)

SRC="${SRC:-$HOME/Desktop}"
DEST="$SRC/${DEST_NAME:-Screenshots | Recordings}"
DELAY_MINUTES="${DELAY_MINUTES:-60}"
MONTH_FORMAT="${MONTH_FORMAT:-%B %Y}"

find "$SRC" -maxdepth 1 -type f \
  \( -name "Screenshot*" -o -name "Screen Recording*" \) \
  -mmin +"$DELAY_MINUTES" -print0 |
while IFS= read -r -d '' f; do
  month=$(stat -f "%Sm" -t "$MONTH_FORMAT" "$f")
  mkdir -p "$DEST/$month"
  mv -n "$f" "$DEST/$month/"
done
