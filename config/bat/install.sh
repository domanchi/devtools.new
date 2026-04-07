#!/usr/bin/env bash
set -euo pipefail

echo "Installing bat..."

# On Ubuntu/Debian the package is named 'bat' but the binary is installed as
# 'batcat' to avoid conflict with an existing 'bat' utility.
if ! command -v batcat &>/dev/null && ! command -v bat &>/dev/null; then
    sudo apt-get update --quiet
    sudo apt-get install --yes bat
    echo "bat installed successfully!"
fi

# Link bat config
mkdir --parents "$HOME/.config/bat"
ln --symbolic --force "$HOME/.config/devtools/config/bat/config" "$HOME/.config/bat/config"
echo "Linked ~/.config/bat/config -> devtools/config/bat/config"

echo "bat configuration complete!"
