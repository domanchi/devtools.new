function rmb() {
    # Usage: rmb <$branchNameHint>
    #
    # This function enables easy git branch removal.
    #
    # If input is provided, it will perform a fuzzy match on the available, local branches,
    # and try to find a branch to delete. It is an error if the hint does not result in any
    # matches. If the hint provides multiple matches, it will display the `fzf` interface, with
    # the provided hint as an initial seed for narrowing down branch names.
    #
    # If no input is provided, it will show the `fzf --multi` interface, with no initial seed.    
    local branches
    local selected
    
    if [[ -n "$1" ]]; then
        # Get branches matching the hint
        branches=$(git branch --list "*$1*" | cut --characters 3-)
        if [[ -z "$branches" ]]; then
            echo "Error: No branches match '$1'" >&2
            return 1
        fi
        
        local branch_count=$(echo "$branches" | wc --lines)
        if [[ $branch_count -eq 1 ]]; then
            selected="$branches"
        else
            selected=$(echo "$branches" | fzf --height=40% --reverse --query "$1")
        fi
    else
        # Show fzf with multiple selection
        selected=$(git branch --list | cut --characters 3- | fzf --height=40% --reverse --multi)
    fi
    
    if [[ -z "$selected" ]]; then
        echo "No branch selected" >&2
        return 1
    fi
    
    # Prompt for confirmation
    echo "About to delete the following branch(es):"
    echo "$selected" | sed 's/^/  - /'
    echo ""
    read -p "Continue? (y/n) " confirmation
    
    if [[ "$confirmation" != "y" ]]; then
        echo "Cancelled" >&2
        return 1
    fi
    
    # Delete selected branches
    # NOTE: --force is required because we can't track squashed commits.
    echo "$selected" | xargs --verbose git branch --delete --force
}