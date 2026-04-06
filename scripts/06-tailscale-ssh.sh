#!/bin/bash
set -euo pipefail

echo "============================================"
echo "  06 - Tailscale + SSH"
echo "  Secure networking to your machines"
echo "============================================"
echo ""

# --- Install Tailscale ---
echo ">> Checking for Tailscale..."
if [[ -d "/Applications/Tailscale.app" ]] || brew list --cask tailscale &>/dev/null; then
    echo "   Tailscale already installed."
else
    echo "   Installing Tailscale..."
    brew install --cask tailscale
    echo "   Tailscale installed!"
fi

# --- Start Tailscale ---
echo ""
echo ">> Starting Tailscale..."
open -a Tailscale 2>/dev/null || true
echo "   Tailscale app opened."
echo ""
echo "   ┌─────────────────────────────────────────────┐"
echo "   │  If this is your first time:                 │"
echo "   │  1. Click the Tailscale icon in menu bar     │"
echo "   │  2. Sign in with your account                │"
echo "   │  3. Come back here when you're connected     │"
echo "   └─────────────────────────────────────────────┘"
echo ""
echo -n "   Press Enter once you're logged into Tailscale..."
read -r

# --- Find Ubuntu machine ---
echo ""
echo ">> Looking for your machines on Tailscale..."

# Wait a moment for Tailscale to fully connect
sleep 2

if command -v tailscale &>/dev/null || [[ -f /Applications/Tailscale.app/Contents/MacOS/Tailscale ]]; then
    # Try to use the CLI
    TAILSCALE_CMD="tailscale"
    if ! command -v tailscale &>/dev/null; then
        TAILSCALE_CMD="/Applications/Tailscale.app/Contents/MacOS/Tailscale"
    fi

    echo "   Your Tailscale machines:"
    echo ""
    $TAILSCALE_CMD status 2>/dev/null || echo "   (Could not list machines - Tailscale may still be connecting)"
fi

# --- Set up SSH config ---
echo ""
echo ">> Setting up SSH config for n8n-server..."
echo ""
echo -n "   Enter your Ubuntu machine's Tailscale IP (from the list above): "
read -r UBUNTU_IP

if [[ -z "$UBUNTU_IP" ]]; then
    echo "   Skipping SSH config (no IP provided)."
else
    SSH_USER=""
    echo -n "   SSH username on Ubuntu machine [default: $(whoami)]: "
    read -r SSH_USER
    SSH_USER="${SSH_USER:-$(whoami)}"

    mkdir -p ~/.ssh

    # Add n8n-server to SSH config (if not already there)
    if grep -q "Host n8n-server" ~/.ssh/config 2>/dev/null; then
        echo "   n8n-server already in SSH config. Updating..."
        # Remove existing entry
        sed -i '' '/Host n8n-server/,/^$/d' ~/.ssh/config 2>/dev/null || true
    fi

    cat >> ~/.ssh/config << EOF

Host n8n-server
    HostName $UBUNTU_IP
    User $SSH_USER
    IdentityFile ~/.ssh/id_ed25519
    StrictHostKeyChecking accept-new
EOF

    echo "   SSH config updated!"
    echo ""
    echo "   ┌─────────────────────────────────────────────┐"
    echo "   │  You can now connect with:                   │"
    echo "   │                                             │"
    echo "   │    ssh n8n-server                           │"
    echo "   │                                             │"
    echo "   │  This works from anywhere Tailscale is on.  │"
    echo "   └─────────────────────────────────────────────┘"

    # --- Test connection ---
    echo ""
    echo ">> Testing SSH connection..."
    if ssh -o ConnectTimeout=5 -o BatchMode=yes n8n-server echo "Connection successful!" 2>/dev/null; then
        echo "   SSH connection to n8n-server works!"
    else
        echo "   Could not connect automatically."
        echo "   This is normal if you haven't added your SSH key to Ubuntu yet."
        echo ""
        echo "   To fix: copy your SSH key to Ubuntu:"
        echo "   ssh-copy-id ${SSH_USER}@${UBUNTU_IP}"
    fi
fi

echo ""
echo "============================================"
echo "  Done! Tailscale + SSH configured."
echo "============================================"
