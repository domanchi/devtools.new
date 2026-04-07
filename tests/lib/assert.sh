#!/usr/bin/env bash
# Assertion helper library for devtools test scripts.
#
# Usage:
#   source "$(dirname "${BASH_SOURCE[0]}")/lib/assert.sh"
#
# An EXIT trap is registered automatically. When the test script exits, a
# results summary is printed and the process exits with a non-zero code if any
# assertion failed.

_ASSERT_PASS=0
_ASSERT_FAIL=0

_GREEN='\033[0;32m'
_RED='\033[0;31m'
_NC='\033[0m'

function _assert_pass() {
    local msg="$1"
    _ASSERT_PASS=$((_ASSERT_PASS + 1))
    echo -e "  ${_GREEN}✓${_NC} $msg"
}

function _assert_fail() {
    local msg="$1"
    _ASSERT_FAIL=$((_ASSERT_FAIL + 1))
    echo -e "  ${_RED}✗${_NC} $msg"
}

# assert_file_exists <path>
function assert_file_exists() {
    local path="$1"
    if [[ -f "$path" ]]; then
        _assert_pass "file exists: $path"
    else
        _assert_fail "expected file to exist: $path"
    fi
}

# assert_dir_exists <path>
function assert_dir_exists() {
    local path="$1"
    if [[ -d "$path" ]]; then
        _assert_pass "directory exists: $path"
    else
        _assert_fail "expected directory to exist: $path"
    fi
}

# assert_symlink_to <link> <target>
function assert_symlink_to() {
    local link="$1"
    local target="$2"
    if [[ ! -L "$link" ]]; then
        _assert_fail "expected symlink at: $link (not found)"
    elif [[ "$(readlink "$link")" == "$target" ]]; then
        _assert_pass "symlink $link -> $target"
    else
        _assert_fail "expected $link -> $target (got $(readlink "$link"))"
    fi
}

# assert_command_exists <command>
function assert_command_exists() {
    local cmd="$1"
    if command -v "$cmd" &>/dev/null; then
        _assert_pass "command exists: $cmd"
    else
        _assert_fail "expected command to exist: $cmd"
    fi
}

# assert_file_contains <path> <pattern>
# Pattern is passed to grep; use plain strings or basic regex.
function assert_file_contains() {
    local file="$1"
    local pattern="$2"
    if grep --quiet "$pattern" "$file" 2>/dev/null; then
        _assert_pass "file '$file' contains: $pattern"
    else
        _assert_fail "file '$file' missing: $pattern"
    fi
}

function _assert_summarize() {
    local total=$((_ASSERT_PASS + _ASSERT_FAIL))
    echo ""
    if [[ $_ASSERT_FAIL -eq 0 ]]; then
        echo -e "${_GREEN}Passed: $_ASSERT_PASS/$total${_NC}"
    else
        echo -e "${_RED}Failed: $_ASSERT_FAIL/$total${_NC}"
        # Preserve the original exit code if the script itself errored; only
        # force exit 1 when the script itself would have exited 0.
        [[ "${_ORIGINAL_EXIT_CODE:-0}" -eq 0 ]] && exit 1
    fi
}

# Capture the script's own exit code before the summary trap fires.
trap 'export _ORIGINAL_EXIT_CODE=$?' EXIT
trap '_assert_summarize' EXIT