#!/usr/bin/env bash
# Tests for the 'minimal' profile (bash, vim).

source "$(dirname "${BASH_SOURCE[0]}")/lib/assert.sh"

echo "=== minimal profile ==="

echo ""
echo "--- bash ---"
assert_file_exists "$HOME/.bash_profile"
assert_file_contains "$HOME/.bash_profile" "devtools.new bash config"

echo ""
echo "--- vim ---"
assert_symlink_to "$HOME/.vimrc" "$HOME/.config/devtools/config/nvim/init.vim"

echo ""
echo "--- devtools symlink ---"
assert_symlink_to "$HOME/.config/devtools" "/home/devtools/devtools"
