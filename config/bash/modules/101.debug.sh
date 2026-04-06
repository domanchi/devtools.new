function log_debug_message() {
    # Usage: log_debug_message <message>

    if [[ ! -z "$DEVTOOLS_DEBUG" ]]; then
        echo "[debug] $1"
    fi
}

log_debug_message "DEVTOOLS DEBUG MODE ENABLED"
