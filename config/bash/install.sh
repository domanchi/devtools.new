#!/usr/bin/env bash
set -euo pipefail

HOME_DIR="${HOME}"

echo "Installing bash configuration..."

# Backup existing bash_profile if it exists
if [ -f "$HOME_DIR/.bash_profile" ]; then
    cp "$HOME_DIR/.bash_profile" "$HOME_DIR/.bash_profile.backup.$(date +%s)"
    echo "Backed up existing .bash_profile"
fi

# Source bash modules in bash_profile
if ! grep -q "# devtools.new bash config" "$HOME_DIR/.bash_profile" 2>/dev/null; then
    cat >> "$HOME_DIR/.bash_profile" << 'EOF'

# devtools.new bash config
if [ -d "$HOME/.config/devtools/config/bash/modules" ]; then
    for module in "$HOME/.config/devtools/config/bash/modules"/*.sh; do
        [ -f "$module" ] && source "$module"
    done
fi
EOF
    echo "Added bash module loading to .bash_profile"
fi

echo "Bash configuration complete!"
