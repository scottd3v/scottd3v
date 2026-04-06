#!/bin/bash
set -euo pipefail

echo "============================================"
echo "  03 - Dev Tools + Apps"
echo "  Your daily drivers"
echo "============================================"
echo ""

# --- Cask apps ---
echo ">> Installing apps via Homebrew..."

CASKS=(
    visual-studio-code
    docker
    obsidian
    slack
    discord
)

for cask in "${CASKS[@]}"; do
    if brew list --cask "$cask" &>/dev/null; then
        echo "   $cask already installed, skipping."
    else
        echo "   Installing $cask..."
        brew install --cask "$cask"
    fi
done

# --- GitHub CLI ---
echo ""
echo ">> Installing GitHub CLI..."
if command -v gh &>/dev/null; then
    echo "   gh already installed."
else
    brew install gh
    echo "   GitHub CLI installed."
fi

# --- Claude Code ---
echo ""
echo ">> Installing Claude Code..."
# Load nvm if available
export NVM_DIR="$HOME/.nvm"
[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"

if command -v claude &>/dev/null; then
    echo "   Claude Code already installed."
else
    npm install -g @anthropic-ai/claude-code
    echo "   Claude Code installed!"
fi

# --- Git config ---
echo ""
echo ">> Configuring Git..."
CURRENT_NAME=$(git config --global user.name 2>/dev/null || echo "")
CURRENT_EMAIL=$(git config --global user.email 2>/dev/null || echo "")

if [[ -z "$CURRENT_NAME" ]]; then
    echo -n "   Your name for Git commits: "
    read -r GIT_NAME
    git config --global user.name "$GIT_NAME"
else
    echo "   Git name already set: $CURRENT_NAME"
fi

if [[ -z "$CURRENT_EMAIL" ]]; then
    echo -n "   Your email for Git commits: "
    read -r GIT_EMAIL
    git config --global user.email "$GIT_EMAIL"
else
    echo "   Git email already set: $CURRENT_EMAIL"
fi

git config --global init.defaultBranch main
git config --global credential.helper osxkeychain
git config --global pull.rebase false
echo "   Default branch: main | Credential helper: macOS keychain"

# --- SSH key ---
echo ""
echo ">> Setting up SSH key..."
SSH_KEY="$HOME/.ssh/id_ed25519"
if [[ -f "$SSH_KEY" ]]; then
    echo "   SSH key already exists."
else
    echo "   Generating new ed25519 SSH key..."
    mkdir -p ~/.ssh
    ssh-keygen -t ed25519 -C "$(git config --global user.email)" -f "$SSH_KEY" -N ""
    echo "   SSH key generated!"
fi

# Start ssh-agent and add key
eval "$(ssh-agent -s)" > /dev/null 2>&1

# Create SSH config for macOS keychain integration
if ! grep -q "AddKeysToAgent" ~/.ssh/config 2>/dev/null; then
    cat >> ~/.ssh/config << 'EOF'
Host *
  AddKeysToAgent yes
  UseKeychain yes
  IdentityFile ~/.ssh/id_ed25519
EOF
fi

ssh-add --apple-use-keychain "$SSH_KEY" 2>/dev/null || ssh-add "$SSH_KEY"

echo ""
echo "   ┌─────────────────────────────────────────────┐"
echo "   │  Copy this SSH key and add it to GitHub:     │"
echo "   │  github.com/settings/ssh/new                 │"
echo "   └─────────────────────────────────────────────┘"
echo ""
cat "${SSH_KEY}.pub"
echo ""

# --- VS Code extensions ---
echo ""
echo ">> Installing VS Code extensions..."
if command -v code &>/dev/null; then
    EXTENSIONS=(
        ms-python.python
        dbaeumer.vscode-eslint
        esbenp.prettier-vscode
        ms-azuretools.vscode-docker
    )
    for ext in "${EXTENSIONS[@]}"; do
        code --install-extension "$ext" --force 2>/dev/null || true
    done
    echo "   Installed: Python, ESLint, Prettier, Docker"
else
    echo "   VS Code CLI not found. Open VS Code once, then run:"
    echo "   Shell Command: Install 'code' command in PATH"
fi

echo ""
echo "============================================"
echo "  Done! Dev tools and apps installed."
echo "============================================"
