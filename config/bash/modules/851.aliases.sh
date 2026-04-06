# Quick Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'

# Default options (because, why wouldn't you?)
alias cp='rsync --progress'     # for progress bar
alias du='du --human-readable'

# Workflow
alias gs='git status'
alias ga='git diff --staged --name-only --diff-filter=ARM --relative | xargs git add'

alias ff='fastfetch'

# Adding aliases for newly installed, improved utilities
# Source: https://rhodesmill.org/brandon/2009/commands-with-comma/
if command -v batcat &>/dev/null; then
    alias ,cat="batcat --paging=never"
fi

if command -v difftastic &>/dev/null; then
    alias ,diff="difftastic "
fi
