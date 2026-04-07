#!/usr/bin/env bash
set -euo pipefail

HOME_DIR="${HOME}"

echo "Installing tmux configuration..."

# Check if tmux is installed, install if not
if ! command -v tmux &> /dev/null; then
    echo "Tmux not found. Installing tmux..."

    sudo apt-get update --quiet
    sudo apt-get install --yes tmux

    echo "Tmux installed successfully!"
fi

# Backup existing tmux.conf if it exists
if [ -f "$HOME_DIR/.tmux.conf" ]; then
    cp "$HOME_DIR/.tmux.conf" "$HOME_DIR/.tmux.conf.backup.$(date +%s)"
    echo "Backed up existing .tmux.conf"
fi

# Point ~/.tmux.conf at the source-controlled config
ln --symbolic --force "$HOME_DIR/.config/devtools/config/tmux/tmux.conf" "$HOME_DIR/.tmux.conf"
echo "Linked ~/.tmux.conf -> devtools/config/tmux/tmux.conf"

echo "Tmux configuration complete!"
