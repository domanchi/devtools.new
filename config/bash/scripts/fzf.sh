#!/bin/bash
function vimFZF() {
    local filesToLoad=$(fzf --multi)
    if [[ ! $filesToLoad ]]; then
        return
    fi

    vim $filesToLoad
}

vimFZF
