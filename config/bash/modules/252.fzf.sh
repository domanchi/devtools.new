# NOTE: We assume that FZF is installed to ~/.fzf, to be portable across all systems.
if [[ -d ~/.fzf/shell ]]; then
    source ~/.fzf/shell/key-bindings.bash
    source ~/.fzf/shell/completion.bash
    
    # Add ~/.fzf/bin to PATH if it exists and isn't already in PATH
    if [[ ":$PATH:" != *":$HOME/.fzf/bin:"* ]]; then
        export PATH="$HOME/.fzf/bin:$PATH"
    fi
fi

# This allows for Ctrl + P to edit a file in vim.
# Use tab to indicate multiple files to load.
#
# -x executes the command immediately, as compared to the latter,
# which inserts text / moves the cursor.
bind -x '"\C-p": $XDG_CONFIG_HOME/devtools/bash/scripts/fzf.sh'

# NOTE: Assumes ripgrep as a dependency (more likely to install rg than fzf)
if command -v rg &>/dev/null; then
    export FZF_DEFAULT_COMMAND="rg . --files --no-ignore --hidden -g '!{.git,node_modules,venv,.tox,.idea}/*' -g '!*.pyc' 2>/dev/null"
fi
