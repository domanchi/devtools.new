# Reset CDPATH, so we start from a known state.
export CDPATH="."

# Only apply $CDPATH to explicit `cd` operations (denoted by comma-prefix)
cdpath="$CDPATH"
if [[ -d "$HOME/Documents" ]]; then
    cdpath+=":$HOME/Documents/gitlab:$HOME/Documents/github"
fi

alias ,cd="CDPATH=$cdpath cd"
