#!/usr/bin/env bash
set -euo pipefail

echo "Installing fzf..."

# fzf is installed via its git repository to ~/.fzf for portability.
# The bash module (252.fzf.sh) sources shell integration directly from there.
if [[ -d ~/.fzf ]]; then
    echo "Updating existing fzf installation..."
    git -C ~/.fzf pull --quiet
else
    echo "Cloning fzf repository..."
    git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
fi

# Install only the binary; shell integration is sourced via the bash module.
~/.fzf/install --bin

echo "fzf installation complete!"
