#!/usr/bin/env bash
set -euo pipefail

HOME_DIR="${HOME}"
NVIM_CONFIG_DIR="$HOME_DIR/.config/nvim"
DEVTOOLS_NVIM_DIR="$HOME_DIR/.config/devtools/config/nvim"

echo "Installing nvim configuration..."

# Check if neovim is installed, install if not
if ! command -v nvim &> /dev/null; then
    echo "Neovim not found. Installing neovim..."

    sudo apt-get update --quiet
    sudo apt-get install --yes neovim

    echo "Neovim installed successfully!"
fi

# Backup existing nvim config if it exists
if [ -f "$NVIM_CONFIG_DIR/init.vim" ] || [ -f "$NVIM_CONFIG_DIR/init.lua" ]; then
    backup_dir="$NVIM_CONFIG_DIR.backup.$(date +%s)"
    cp --recursive "$NVIM_CONFIG_DIR" "$backup_dir"
    echo "Backed up existing nvim config to $backup_dir"
fi

# Point ~/.config/nvim/init.vim at the source-controlled config
mkdir --parents "$NVIM_CONFIG_DIR"
ln --symbolic --force "$DEVTOOLS_NVIM_DIR/init.vim" "$NVIM_CONFIG_DIR/init.vim"
echo "Linked ~/.config/nvim/init.vim -> devtools/config/nvim/init.vim"

# Install vim-plug if not already present
PLUG_PATH="$HOME_DIR/.local/share/nvim/site/autoload/plug.vim"
if [ ! -f "$PLUG_PATH" ]; then
    echo "Installing vim-plug..."
    curl --fail --location --silent --show-error --create-dirs \
        --output "$PLUG_PATH" \
        https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
    echo "vim-plug installed"
fi

# Install all plugins non-interactively
echo "Installing nvim plugins (this may take a moment)..."
nvim --headless +PlugInstall +qall
echo "Nvim plugins installed"

echo "Nvim configuration complete!"
