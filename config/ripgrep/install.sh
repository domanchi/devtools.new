#!/usr/bin/env bash
set -euo pipefail

echo "Installing ripgrep..."

if ! command -v rg &>/dev/null; then
    sudo apt-get update --quiet
    sudo apt-get install --yes ripgrep
    echo "ripgrep installed successfully!"
fi

echo "ripgrep configuration complete!"
