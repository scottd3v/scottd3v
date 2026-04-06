#!/bin/bash
set -euo pipefail

echo "============================================"
echo "  07 - Storage Tricks"
echo "  Moving heavy stuff to external drive"
echo "============================================"
echo ""

EXTERNAL_DRIVE="/Volumes/SreedMacMini-External"

# --- Check external drive ---
echo ">> Checking external drive..."
if [[ ! -d "$EXTERNAL_DRIVE" ]]; then
    echo "   ERROR: External drive not found at $EXTERNAL_DRIVE"
    echo "   Please plug in your external drive and try again."
    exit 1
fi
echo "   External drive found."

# --- Show current disk usage ---
echo ""
echo ">> Current SSD usage:"
df -h / | tail -1 | awk '{print "   Used: " $3 " / " $2 " (" $5 " full)"}'
echo ""

# --- Helper function ---
move_to_external() {
    local SOURCE="$1"
    local DEST="$2"
    local LABEL="$3"

    if [[ -L "$SOURCE" ]]; then
        echo "   $LABEL: already symlinked, skipping."
        return
    fi

    mkdir -p "$DEST"

    if [[ -d "$SOURCE" ]]; then
        echo "   $LABEL: moving to external drive..."
        # Copy contents preserving permissions
        rsync -a "$SOURCE/" "$DEST/" 2>/dev/null || true
        rm -rf "$SOURCE"
    else
        echo "   $LABEL: source doesn't exist yet, creating on external drive..."
    fi

    # Create symlink
    ln -s "$DEST" "$SOURCE"
    echo "   $LABEL: symlinked $SOURCE -> $DEST"
}

# --- Xcode DerivedData ---
echo ">> Moving Xcode DerivedData..."
XCODE_DERIVED="$HOME/Library/Developer/Xcode/DerivedData"
XCODE_EXTERNAL="$EXTERNAL_DRIVE/xcode-derived"
mkdir -p "$(dirname "$XCODE_DERIVED")"
move_to_external "$XCODE_DERIVED" "$XCODE_EXTERNAL" "Xcode DerivedData"

# --- npm cache ---
echo ""
echo ">> Moving npm cache..."
NPM_CACHE="$HOME/.npm"
NPM_EXTERNAL="$EXTERNAL_DRIVE/npm-cache"
move_to_external "$NPM_CACHE" "$NPM_EXTERNAL" "npm cache"

# --- Homebrew cache ---
echo ""
echo ">> Moving Homebrew cache..."
BREW_CACHE="$HOME/Library/Caches/Homebrew"
BREW_EXTERNAL="$EXTERNAL_DRIVE/homebrew-cache"
mkdir -p "$(dirname "$BREW_CACHE")"
move_to_external "$BREW_CACHE" "$BREW_EXTERNAL" "Homebrew cache"

# --- Docker data ---
echo ""
echo ">> Configuring Docker data directory..."
DOCKER_EXTERNAL="$EXTERNAL_DRIVE/docker-data"
DOCKER_SETTINGS="$HOME/Library/Group Containers/group.com.docker/settings-store.json"

if [[ -f "$DOCKER_SETTINGS" ]]; then
    mkdir -p "$DOCKER_EXTERNAL"

    # Check if already configured
    if grep -q "$DOCKER_EXTERNAL" "$DOCKER_SETTINGS" 2>/dev/null; then
        echo "   Docker: already using external drive."
    else
        echo "   Docker: updating data directory..."
        echo "   NOTE: Docker Desktop needs to be restarted for this to take effect."
        echo ""
        echo "   To change Docker's data location:"
        echo "   1. Open Docker Desktop -> Settings -> Resources -> Disk image location"
        echo "   2. Change to: $DOCKER_EXTERNAL"
        echo "   3. Click 'Apply & Restart'"
        echo ""
        echo "   (Docker doesn't support automatic migration via CLI)"
    fi
else
    echo "   Docker settings not found. Is Docker Desktop installed?"
    echo "   After installing Docker, change disk image location to:"
    echo "   $DOCKER_EXTERNAL"
fi

# --- Show results ---
echo ""
echo ">> Updated SSD usage:"
df -h / | tail -1 | awk '{print "   Used: " $3 " / " $2 " (" $5 " full)"}'

echo ""
echo ">> External drive usage:"
df -h "$EXTERNAL_DRIVE" | tail -1 | awk '{print "   Used: " $3 " / " $2 " (" $5 " full)"}'

echo ""
echo ">> What's on the external drive:"
ls -1 "$EXTERNAL_DRIVE" 2>/dev/null | while read -r dir; do
    echo "   $dir/"
done

echo ""
echo "============================================"
echo "  Done! Heavy stuff moved to external drive."
echo "  Your SSD thanks you."
echo "============================================"
