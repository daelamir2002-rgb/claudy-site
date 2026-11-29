#!/bin/bash
# Claudy for Mac, one-line install:
#   curl -fsSL https://daelamir2002-rgb.github.io/claudy-site/install.sh | bash
# Downloads the app from this site, puts it in Applications and opens it. Claudy then walks you through setup.
# Read it before running it: this is everything it does.
set -euo pipefail
URL="https://daelamir2002-rgb.github.io/claudy-site/downloads/Claudy-mac.zip"

if [ "$(uname -s)" != "Darwin" ]; then echo "Claudy is for macOS."; exit 1; fi
if [ "$(uname -m)" != "arm64" ]; then echo "Claudy needs a Mac with Apple Silicon (M1 or newer)."; exit 1; fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
echo "→ Downloading Claudy…"
curl -fL --progress-bar -o "$TMP/Claudy.zip" "$URL"
ditto -x -k "$TMP/Claudy.zip" "$TMP"
[ -d "$TMP/Claudy.app" ] || { echo "The download looks broken. Try again in a minute."; exit 1; }

# an update: quit the running Claudy first
osascript -e 'tell application id "local.claudy.app" to quit' >/dev/null 2>&1 || true
for _ in $(seq 1 30); do pgrep -xq Claudy || break; sleep 0.1; done
pkill -x Claudy 2>/dev/null || true

# where: next to an existing Claudy, else /Applications when writable, else ~/Applications
if [ -d "$HOME/Applications/Claudy.app" ] && [ ! -d "/Applications/Claudy.app" ]; then DEST="$HOME/Applications"
elif [ -w "/Applications" ]; then DEST="/Applications"
else DEST="$HOME/Applications"; fi
mkdir -p "$DEST"
rm -rf "$DEST/Claudy.app"
ditto "$TMP/Claudy.app" "$DEST/Claudy.app"
xattr -dr com.apple.quarantine "$DEST/Claudy.app" 2>/dev/null || true

echo "→ Opening Claudy ($DEST/Claudy.app)"
open "$DEST/Claudy.app"
echo "✓ Done. A setup window is opening: connect your Claude account and allow 3 permissions."
