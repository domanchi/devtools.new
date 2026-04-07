#!/usr/bin/env bash
set -euo pipefail

HOME_DIR="${HOME}"

echo "Installing vim configuration..."

# Backup existing vimrc if it exists
if [ -f "$HOME_DIR/.vimrc" ]; then
    cp "$HOME_DIR/.vimrc" "$HOME_DIR/.vimrc.backup.$(date +%s)"
    echo "Backed up existing .vimrc"
fi

# Use nvim's init.vim as .vimrc — both editors share the same config
ln --symbolic --force "$HOME_DIR/.config/devtools/config/nvim/init.vim" "$HOME_DIR/.vimrc"
echo "Linked ~/.vimrc -> devtools/config/nvim/init.vim"

echo "Vim configuration complete!"
