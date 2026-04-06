#!/bin/bash
set -euo pipefail

echo "============================================"
echo "  02 - Homebrew + Node + Python"
echo "  Installing the foundation"
echo "============================================"
echo ""

# --- Homebrew ---
echo ">> Checking for Homebrew..."
if command -v brew &>/dev/null; then
    echo "   Homebrew already installed. Updating..."
    brew update
else
    echo "   Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    # Add Homebrew to PATH for Apple Silicon
    if [[ -f /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
        # Add to .zshrc if not already there
        if ! grep -q 'homebrew/bin/brew shellenv' ~/.zshrc 2>/dev/null; then
            echo '' >> ~/.zshrc
            echo '# Homebrew' >> ~/.zshrc
            echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zshrc
        fi
    fi
    echo "   Homebrew installed!"
fi

# --- CLI essentials ---
echo ""
echo ">> Installing CLI essentials..."
brew install git curl wget jq tree htop
echo "   Installed: git, curl, wget, jq, tree, htop"

# --- NVM + Node ---
echo ""
echo ">> Checking for nvm..."
export NVM_DIR="$HOME/.nvm"
if [[ -d "$NVM_DIR" ]]; then
    echo "   nvm already installed."
else
    echo "   Installing nvm..."
    brew install nvm
    mkdir -p "$NVM_DIR"
fi

# Add nvm to .zshrc if not already there
if ! grep -q 'NVM_DIR' ~/.zshrc 2>/dev/null; then
    cat >> ~/.zshrc << 'ZSHRC'

# nvm
export NVM_DIR="$HOME/.nvm"
[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"
[ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"
ZSHRC
fi

# Load nvm for this session
[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"

echo "   Installing Node LTS..."
nvm install --lts
nvm use --lts
nvm alias default node
echo "   Node $(node --version) installed and set as default"

# --- pyenv + Python ---
echo ""
echo ">> Checking for pyenv..."
if command -v pyenv &>/dev/null; then
    echo "   pyenv already installed."
else
    echo "   Installing pyenv..."
    brew install pyenv
fi

# Add pyenv to .zshrc if not already there
if ! grep -q 'pyenv init' ~/.zshrc 2>/dev/null; then
    cat >> ~/.zshrc << 'ZSHRC'

# pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"
ZSHRC
fi

# Load pyenv for this session
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"

echo "   Installing Python 3.12..."
PYTHON_VERSION=$(pyenv install --list | grep -E '^\s+3\.12\.' | tail -1 | tr -d ' ')
if pyenv versions | grep -q "$PYTHON_VERSION"; then
    echo "   Python $PYTHON_VERSION already installed."
else
    pyenv install "$PYTHON_VERSION"
fi
pyenv global "$PYTHON_VERSION"
echo "   Python $(python --version) installed and set as global"

echo ""
echo "============================================"
echo "  Done! Homebrew, Node, and Python ready."
echo "  Restart your terminal or run: source ~/.zshrc"
echo "============================================"
