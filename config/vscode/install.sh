#!/usr/bin/env bash
set -euo pipefail

DEVTOOLS_VSCODE_DIR="$HOME/.config/devtools/config/vscode"

echo "Installing VS Code configuration..."

# Known config locations per install method:
#   apt / official .deb  -> ~/.config/Code/User/
#   flatpak              -> ~/.var/app/com.visualstudio.code/config/Code/User/
declare -A VSCODE_CONFIG_DIRS=(
    ["native"]="$HOME/.config/Code/User"
    ["flatpak"]="$HOME/.var/app/com.visualstudio.code/config/Code/User"
)

declare -A VSCODE_DETECTED=(
    ["native"]="false"
    ["flatpak"]="false"
)

if command -v code &>/dev/null; then
    VSCODE_DETECTED["native"]="true"
fi

if flatpak list 2>/dev/null | grep --quiet "com.visualstudio.code"; then
    VSCODE_DETECTED["flatpak"]="true"
fi

# Link a single item from the devtools repo into a VS Code User/ directory.
# Files: replaced in-place via --force.
# Directories: if target is a real (non-symlink) directory it may contain files
# VS Code already created, so we warn and skip rather than silently overwrite.
link_item() {
    local item="$1"
    local target="$2"
    local name
    name="$(basename "$item")"

    if [[ -d "$target" ]] && [[ ! -L "$target" ]]; then
        echo "WARNING: $target is a real directory — move its contents into" \
             "devtools/config/vscode/$name and re-run to track them in source control."
        return
    fi

    ln --symbolic --force "$item" "$target"
    echo "Linked $target -> devtools/config/vscode/$name"
}

linked_count=0

for method in "${!VSCODE_CONFIG_DIRS[@]}"; do
    config_dir="${VSCODE_CONFIG_DIRS[$method]}"

    if [[ "${VSCODE_DETECTED[$method]}" == "true" ]] || [[ -d "$config_dir" ]]; then
        mkdir --parents "$config_dir"

        for item in "$DEVTOOLS_VSCODE_DIR"/*; do
            name="$(basename "$item")"
            [[ "$name" == "install.sh" ]] && continue

            link_item "$item" "$config_dir/$name"
        done

        linked_count=$((linked_count + 1))
    fi
done

if [[ "$linked_count" -eq 0 ]]; then
    echo "No VS Code installation found. Skipping configuration."
else
    echo "VS Code configuration complete! (linked $linked_count install method(s))"
fi
