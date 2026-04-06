# Colorful bash
function __prompt_command() {
    # Inspired by https://github.com/demure/dotfiles/blob/master/subbash/prompt
    local EXIT="$?"     # this has to come first
    PS1=''

    # shared bash history in all shells
    history -a
    history -c
    history -r

    # Colors
    local ResetColor='\[\033[m\]'
    local Yellow='\[\033[33;1m\]'
    local Green='\[\033[32m\]'
    local Blue='\[\033[36m\]'
    local GreenBold='\[\e[1;92m\]'
    local RedBold='\[\e[1;91m\]'
    local Magneta='\[\033[35m\]'

    # If in virtualenv, display this.
    if [[ "$VIRTUAL_ENV" ]]; then
        PS1+="(`basename "$VIRTUAL_ENV"`) "
    fi

    # Display current user
    PS1+="$Blue\u$ResetColor"
    PS1+="@"

    # Display current hostname
    PS1+="$Green\h$ResetColor"
    PS1+=":"

    # Display current path
    PS1+="$Yellow\w$ResetColor"
    PS1+=" "

    # Show git branch only if in git repository.
    if command -v git &>/dev/null && git rev-parse --is-inside-work-tree &>/dev/null; then
        # NOTE: symbolic-ref shows the branch name if you're not in detached HEAD.
        #       rev-parse returns the current commit hash in the case of detached HEAD.
        local branch=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)

        PS1+="$Magneta($branch)$ResetColor "
    fi

    # Show different icon on error.
    if [[ "$EXIT" == 0 ]]; then
        PS1+="${GreenBold}✔$ResetColor"
    else
        PS1+="${RedBold}✘$ResetColor"
    fi

    # Display prompt on new line
    PS1+="\n\$ "
}

#
# Conditionally set color.
#

case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

if [[ "$color_prompt" == "yes" ]]; then
    # NOTE: Don't export this, otherwise, it will cause issues with
    # VSCode's terminal on Linux. `export` makes sure that all child shells
    # get this too; by not exporting it, we rely on every child shell to run their
    # own colorization script, lest they use default settings.
    PROMPT_COMMAND=__prompt_command

    export CLICOLOR=1
    export LSCOLORS=ExFxBxDxCxegedabagacad

    # Default options
    alias grep='grep --color'

    # Unfortunately, BSD doesn't support long arguments (wtf).
    # If you need to do converting:
    #   --color          => -G
    #   --human-readable => -h
    #   --ignore         => -I
    # However, if you use this with devtools, GNU should be auto-installed.
    alias ls='`which ls` --color -Fh -I "*.pyc"'
fi

unset color_prompt

alias la='ls -lA'
