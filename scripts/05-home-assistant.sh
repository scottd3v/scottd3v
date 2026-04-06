#!/bin/bash
set -euo pipefail

echo "============================================"
echo "  05 - Home Assistant"
echo "  Smart home brain on Docker"
echo "============================================"
echo ""

EXTERNAL_DRIVE="/Volumes/SreedMacMini-External"
HA_DIR="$EXTERNAL_DRIVE/homeassistant"
CONTAINER_NAME="homeassistant"

# --- Check external drive ---
echo ">> Checking external drive..."
if [[ ! -d "$EXTERNAL_DRIVE" ]]; then
    echo "   ERROR: External drive not found at $EXTERNAL_DRIVE"
    echo "   Please plug in your external drive and try again."
    exit 1
fi
echo "   External drive found at $EXTERNAL_DRIVE"

# --- Check Docker ---
echo ""
echo ">> Checking Docker..."
if ! command -v docker &>/dev/null; then
    echo "   ERROR: Docker not installed. Run 03-dev-tools.sh first."
    exit 1
fi

if ! docker info &>/dev/null; then
    echo "   Docker is installed but not running."
    echo "   Starting Docker Desktop..."
    open -a Docker
    echo "   Waiting for Docker to start (this can take a minute)..."
    while ! docker info &>/dev/null; do
        sleep 2
    done
    echo "   Docker is running!"
else
    echo "   Docker is running."
fi

# --- Create HA directory ---
echo ""
echo ">> Setting up Home Assistant directory..."
mkdir -p "$HA_DIR"
echo "   Directory: $HA_DIR"

# --- Run Home Assistant ---
echo ""
echo ">> Setting up Home Assistant container..."
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    echo "   Container already exists. Checking status..."
    if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        echo "   Home Assistant is already running!"
    else
        echo "   Starting existing container..."
        docker start "$CONTAINER_NAME"
    fi
else
    echo "   Pulling Home Assistant image..."
    docker pull ghcr.io/home-assistant/home-assistant:stable

    echo "   Creating and starting container..."
    docker run -d \
        --name "$CONTAINER_NAME" \
        --restart=always \
        --network=host \
        -v "$HA_DIR:/config" \
        -e TZ="$(readlink /etc/localtime 2>/dev/null | sed 's|.*/zoneinfo/||' || echo 'America/New_York')" \
        ghcr.io/home-assistant/home-assistant:stable
fi

echo ""
echo "   ┌─────────────────────────────────────────────┐"
echo "   │                                             │"
echo "   │  Home Assistant is running!                 │"
echo "   │                                             │"
echo "   │  Open: http://localhost:8123                │"
echo "   │  Data: $HA_DIR  │"
echo "   │                                             │"
echo "   │  First time? It takes a minute to start.    │"
echo "   │  Refresh the page if it doesn't load yet.   │"
echo "   │                                             │"
echo "   └─────────────────────────────────────────────┘"

echo ""
echo "============================================"
echo "  Done! Home Assistant is ready."
echo "============================================"
