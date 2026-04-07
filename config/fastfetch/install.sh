#!/usr/bin/env bash
set -euo pipefail

HOME_DIR="${HOME}"
FASTFETCH_CONFIG_DIR="$HOME_DIR/.config/fastfetch"
DEVTOOLS_FASTFETCH_DIR="$HOME_DIR/.config/devtools/config/fastfetch"

echo "Installing fastfetch configuration..."

# Check if fastfetch is installed, install if not
if ! command -v fastfetch &> /dev/null; then
    echo "Fastfetch not found. Installing fastfetch..."

    sudo add-apt-repository --yes ppa:zhangsongcui3371/fastfetch
    sudo apt-get update --quiet
    sudo apt-get install --yes fastfetch

    echo "Fastfetch installed successfully!"
fi

# Backup existing config if it exists
if [ -f "$FASTFETCH_CONFIG_DIR/config.jsonc" ]; then
    cp "$FASTFETCH_CONFIG_DIR/config.jsonc" "$FASTFETCH_CONFIG_DIR/config.jsonc.backup.$(date +%s)"
    echo "Backed up existing fastfetch config"
fi

# Point ~/.config/fastfetch/config.jsonc at the source-controlled config
mkdir --parents "$FASTFETCH_CONFIG_DIR"
ln --symbolic --force "$DEVTOOLS_FASTFETCH_DIR/config.jsonc" "$FASTFETCH_CONFIG_DIR/config.jsonc"
echo "Linked ~/.config/fastfetch/config.jsonc -> devtools/config/fastfetch/config.jsonc"

echo "Fastfetch configuration complete!"
