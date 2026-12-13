#!/usr/bin/env bash
#
# Test utilities for fancy-git test framework.

FGT_PASSED=0
FGT_FAILED=0
FGT_TOTAL=0
export FGT_CURRENT_GROUP=""
FGT_SAVED_PWD=""

# Print a group header
fgt_header() {
    echo ""
    echo "  ── $1 ──"
    FGT_CURRENT_GROUP="$1"
}

# Mark a single test as passed
fgt_passed() {
    FGT_PASSED=$((FGT_PASSED + 1))
    FGT_TOTAL=$((FGT_TOTAL + 1))
    printf "  \xe2\x9c\x93 %s\n" "$1"
}

# Mark a single test as failed
fgt_failed() {
    local msg="$1"
    local detail="${2:-}"
    FGT_FAILED=$((FGT_FAILED + 1))
    FGT_TOTAL=$((FGT_TOTAL + 1))
    printf "  \xe2\x9c\x97 %s\n" "$msg"
    [[ -n "$detail" ]] && echo "    $detail"
}

# Assert equality
fgt_assert_eq() {
    local expected="$1"
    local actual="$2"
    local msg="$3"
    if [[ "$expected" == "$actual" ]]; then
        fgt_passed "$msg"
    else
        fgt_failed "$msg" "expected: '$expected', got: '$actual'"
    fi
}

# Assert inequality
fgt_assert_neq() {
    local unexpected="$1"
    local actual="$2"
    local msg="$3"
    if [[ "$unexpected" != "$actual" ]]; then
        fgt_passed "$msg"
    else
        fgt_failed "$msg" "unexpected value: '$unexpected'"
    fi
}

# Assert substring containment
fgt_assert_contains() {
    local haystack="$1"
    local needle="$2"
    local msg="$3"
    if [[ "$haystack" == *"$needle"* ]]; then
        fgt_passed "$msg"
    else
        fgt_failed "$msg" "'$needle' not found in '$haystack'"
    fi
}

# Assert command returns success (exit 0)
fgt_assert_success() {
    local msg="$1"
    shift
    if "$@"; then
        fgt_passed "$msg"
    else
        fgt_failed "$msg" "command failed (exit code $?)"
    fi
}

# Assert command returns failure (non-zero exit)
fgt_assert_failure() {
    local msg="$1"
    shift
    if ! "$@"; then
        fgt_passed "$msg"
    else
        fgt_failed "$msg" "command succeeded unexpectedly"
    fi
}

# Assert string is empty
fgt_assert_empty() {
    local actual="$1"
    local msg="$2"
    if [[ -z "$actual" ]]; then
        fgt_passed "$msg"
    else
        fgt_failed "$msg" "expected empty string, got: '$actual'"
    fi
}

# Assert string is not empty
fgt_assert_not_empty() {
    local actual="$1"
    local msg="$2"
    if [[ -n "$actual" ]]; then
        fgt_passed "$msg"
    else
        fgt_failed "$msg" "expected non-empty string, got empty"
    fi
}

# Print final summary and return failure count
fgt_summary() {
    echo ""
    echo "  ========================================="
    printf "    Results: %d passed, %d failed, %d total\n" "$FGT_PASSED" "$FGT_FAILED" "$FGT_TOTAL"
    if [[ $FGT_FAILED -eq 0 ]]; then
        echo "    Status: ALL PASSED"
    else
        echo "    Status: SOME TESTS FAILED"
    fi
    echo "  ========================================="
    echo ""
    return "$FGT_FAILED"
}

# Save current working directory
fgt_save_cwd() {
    FGT_SAVED_PWD=$(pwd)
}

# Restore saved working directory
fgt_restore_cwd() {
    cd "$FGT_SAVED_PWD"
}

# Create a temporary git repository for testing
fgt_create_repo() {
    FGT_TEST_REPO=$(mktemp -d)
    cd "$FGT_TEST_REPO" || return 1
    git init
    git config user.email "test@fancy-git.test"
    git config user.name "FancyGit Test"
    echo "initial" > file.txt
    git add file.txt
    git commit -m "initial"
}

# Create a temporary non-git directory
fgt_create_temp_dir() {
    FGT_TEMP_DIR=$(mktemp -d)
    cd "$FGT_TEMP_DIR"
}

# Destroy the temporary test repo
fgt_destroy_repo() {
    cd /
    rm -rf "${FGT_TEST_REPO:-}" 2>/dev/null
    unset FGT_TEST_REPO
}

# Destroy the temporary non-git directory
fgt_destroy_temp_dir() {
    cd /
    rm -rf "${FGT_TEMP_DIR:-}" 2>/dev/null
    unset FGT_TEMP_DIR
}
