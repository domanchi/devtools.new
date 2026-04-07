#!/bin/bash

interactive_diff() {
    local file="$1"
    local file_status

    # Determine file status and show the appropriate diff.
    if git ls-files --error-unmatch "$file" >/dev/null 2>&1; then
        # File is tracked.
        if [[ ! -e "$file" ]]; then
            file_status="deleted"
            git diff HEAD -- "$file"
        elif ! git diff --cached --quiet -- "$file" 2>/dev/null; then
            # Check for unstaged changes on top of staged; if none, skip silently.
            if git diff --quiet "$file"; then
                return
            fi
            file_status="modified"
            git diff "$file"
        else
            # Check for unstaged changes; if none, skip silently.
            if git diff --quiet "$file"; then
                return
            fi
            file_status="modified"
            git diff "$file"
        fi
    else
        # File is untracked.
        if [[ ! -e "$file" ]]; then
            echo "Warning: '$file' does not exist and is not tracked. Skipping."
            return
        fi
        file_status="untracked"
        git diff --no-index /dev/null "$file"
    fi

    # Build prompt based on file status.
    local prompt
    case "$file_status" in
        modified)  prompt="\n[$file] modified — Add? [Y]es, [N]o, [R]evert (discard changes): ";;
        deleted)   prompt="\n[$file] deleted — Add? [Y]es, [N]o, [R]evert (restore): ";;
        untracked) prompt="\n[$file] untracked — Add? [Y]es, [N]o: ";;
    esac

    while true; do
        echo -ne "$prompt"

        # Read explicitly from user input.
        read cmd < /dev/tty
        case $cmd in
            [Yy]) git add "$file"; break;;
            [Nn]) break;;
            [Rr])
                case "$file_status" in
                    modified|deleted) git checkout -- "$file"; break;;
                    untracked)        echo "Unknown action.";;
                esac
                ;;
            *) echo "Unknown action.";;
        esac
    done
}

# Parse flags from arguments.
include_untracked=false
arguments=$(getopt --alternative --options '' --longoptions 'all' --name 'git check' -- "$@") || exit 1
eval set -- "$arguments"
while true; do
    case "$1" in
        --all) include_untracked=true; shift;;
        --) shift; break;;
    esac
done
args=("$@")

#
# First, get the set of files/folders. to process.
#

if [[ ${#args[@]} -gt 0 ]]; then
    # Explicit arguments provided.
    # Files are always shown directly; directories use tracked-only logic (see below).
    files=("${args[@]}")
else
    # No arguments: follow staged→tracked precedence for the entire repository.
    #   1. Staged files that also have unstaged changes, if any are present.
    #   2. Otherwise, tracked modified files.
    #   3. With --all, also include untracked files.
    #
    # NOTE: This intentionally differs from `git check .` -- no-args reflects what is
    # about to be committed, while an explicit directory reflects what has changed.

    # Start with staged files that also have unstaged changes.
    mapfile -t staged_files < <(git diff --cached --name-only --relative --diff-filter=AMD)
    files=()
    for f in "${staged_files[@]}"; do
        if ! git diff --quiet -- "$f" 2>/dev/null; then
            files+=("$f")
        fi
    done

    # Build list of additional commands based on state and flags.
    extra_cmds=()
    if [[ ${#files[@]} -eq 0 ]]; then
        # No staged files; include tracked modified files.
        extra_cmds+=("git diff --name-only --relative --diff-filter=AMD")
    fi
    if [[ "$include_untracked" == true ]]; then
        extra_cmds+=("git ls-files --others --exclude-standard")
    fi

    # Run each additional command and merge results into files.
    for cmd in "${extra_cmds[@]}"; do
        while IFS= read -r f; do
            [[ -n "$f" ]] && files+=("$f")
        done < <($cmd)
    done
    if [[ ${#extra_cmds[@]} -gt 0 ]]; then
        mapfile -t files < <(printf "%s\n" "${files[@]}" | sort --unique)
    fi

    # Filter to only include files prefixed with $GIT_PREFIX.
    #
    # NOTE: This environment variable is set by the git alias tooling to represent
    # the current directory of the invocation. We need to change the directory into
    # this value, otherwise, it would assume we're running the script from git root.
    filtered_files=()
    for file in "${files[@]}"; do
        if [[ -n "$GIT_PREFIX" && "$file" == "$GIT_PREFIX"* ]] || [[ -z "$GIT_PREFIX" ]]; then
            # Strip $GIT_PREFIX from the file path, because the next section re-adds it back.
            filtered_files+=("${file#"$GIT_PREFIX"}")
        fi
    done
    files=("${filtered_files[@]}")
fi

#
# Then, run `interactive_diff` on the files selected.
#

for file in "${files[@]}"; do
    # NOTE: This environment variable is set by the git alias tooling to represent
    # the current directory of the invocation. We need to change the directory into
    # this value, otherwise, it would assume we're running the script from git root.
    if [[ -n "$GIT_PREFIX" ]]; then
        file="$GIT_PREFIX/$file"
    fi

    # If a directory is passed in, show all tracked modified files within it.
    #
    # Staging state is ignored -- use `git check` (no args) for staged-first behaviour.
    # In that branch, explicit files are calculated, so this directory branch is not
    # expected to run.
    if [[ -d "$file" ]]; then
        dir_files=()

        # All tracked modified files (staged and unstaged) under this directory.
        mapfile -t dir_files < <(
            { git diff --name-only --diff-filter=AMD -- "$file"
              git diff --cached --name-only --diff-filter=AMD -- "$file"
            } | sort --unique
        )

        # Include untracked files if explicitly requested.
        # Explicitly requesting means either to:
        #   - use `--all` in the query
        #   - reference a directory that has no tracked files
        if [[ "$include_untracked" == true || ${#dir_files[@]} -eq 0 ]]; then
            while IFS= read -r untracked; do
                [[ -n "$untracked" ]] && dir_files+=("$untracked")
            done < <(git ls-files --others --exclude-standard "$file" --full-name)
            mapfile -t dir_files < <(printf "%s\n" "${dir_files[@]}" | sort --unique)
        fi

        # Process each file in the directory tree.
        for subfile in "${dir_files[@]}"; do
            interactive_diff "$subfile"
        done

        continue
    fi

    interactive_diff "$file"
done
