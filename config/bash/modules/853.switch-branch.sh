function sb() {
    # Usage: sb <$branchNameHint>
    #
    # This function enables easy git branch switching.
    #
    # If input is provided, it will perform a fuzzy match on the available, local branches,
    # and try to find a branch to switch to. It is an error if the hint does not result in any
    # matches. If the hint provides multiple matches, it will display the `fzf` interface, with
    # the provided hint as an initial seed for narrowing down branch names.
    #
    # If no input is provided, it will show the `fzf` interface, with no initial seed.
    
    local branchNameHint="$1"
    local branches=$(git branch --format='%(refname:short)')
    
    # Terminate early for improved experience.
    local branch_count=$(echo "$branches" | grep -c '^' 2>/dev/null || echo 0)
    if [ "$branch_count" -le 1 ]; then
        echo "No branches to switch to."
        return
    fi

    if [ -z "$branchNameHint" ]; then
        # No hint provided.
        local current_branch
        current_branch=$(git branch --show-current)

        echo -e "\033[1mCurrent Branch\033[0m: \033[43m\033[30m\033[1m $current_branch \033[0m"  
        echo "Please select a branch to switch to:"

        local selected_branch=$(echo "$branches" | fzf --height=40% --reverse)
        if [ -n "$selected_branch" ]; then
            git switch "$selected_branch"
        fi
    else
        # Fuzzy match branches containing the hint (case-insensitive)
        local matches=$(echo "$branches" | grep -i "$branchNameHint")
        local match_count=0
        if [ -n "$matches" ]; then
            match_count=$(echo "$matches" | grep -c '^')
        fi
        
        if [ "$match_count" -eq 0 ]; then
            echo "Error: No branches match '$branchNameHint'" >&2
            return 1
        elif [ "$match_count" -eq 1 ]; then
            # Exactly one match, switch to it
            git switch "$matches"
        else
            # Multiple matches, use fzf with the hint as initial query
            local selected_branch=$(echo "$branches" | fzf --height=40% --reverse --query="$branchNameHint")
            if [ -n "$selected_branch" ]; then
                git switch "$selected_branch"
            fi
        fi
    fi
}