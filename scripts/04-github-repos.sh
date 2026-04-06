#!/bin/bash
set -euo pipefail

echo "============================================"
echo "  04 - GitHub Repos"
echo "  Cloning your private repos"
echo "============================================"
echo ""

PROJECTS_DIR="$HOME/Developer"

# --- Authenticate with GitHub ---
echo ">> Checking GitHub CLI authentication..."
if gh auth status &>/dev/null; then
    echo "   Already authenticated with GitHub."
else
    echo "   Opening browser to log in to GitHub..."
    gh auth login --web --git-protocol ssh
fi

# --- Create projects directory ---
echo ""
echo ">> Setting up $PROJECTS_DIR..."
mkdir -p "$PROJECTS_DIR"

# --- Clone private repos ---
echo ""
echo ">> Finding your private repos..."
REPOS=$(gh repo list --visibility private --json nameWithOwner --jq '.[].nameWithOwner' --limit 100)

if [[ -z "$REPOS" ]]; then
    echo "   No private repos found."
else
    CLONED=0
    SKIPPED=0

    while IFS= read -r repo; do
        REPO_NAME=$(basename "$repo")
        REPO_DIR="$PROJECTS_DIR/$REPO_NAME"

        if [[ -d "$REPO_DIR" ]]; then
            echo "   Skipping $REPO_NAME (already exists)"
            ((SKIPPED++))
        else
            echo "   Cloning $repo..."
            gh repo clone "$repo" "$REPO_DIR" -- --recurse-submodules
            ((CLONED++))
        fi
    done <<< "$REPOS"

    echo ""
    echo "   ┌─────────────────────────────────────┐"
    echo "   │  Summary                             │"
    echo "   │  Cloned:  $CLONED repos                       │"
    echo "   │  Skipped: $SKIPPED repos (already existed)    │"
    echo "   │  Location: ~/Developer/              │"
    echo "   └─────────────────────────────────────┘"
fi

echo ""
echo ">> Your repos in $PROJECTS_DIR:"
ls -1 "$PROJECTS_DIR" 2>/dev/null || echo "   (empty)"

echo ""
echo "============================================"
echo "  Done! Private repos cloned to ~/Developer"
echo "============================================"
