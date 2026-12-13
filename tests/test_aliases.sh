#!/usr/bin/env bash
#
# Tests that alias files source without errors.

fgt_header "alias functions source without errors"

# Each alias function script should source cleanly (syntax valid)
for alias_file in "$PROJECT_ROOT"/alias_functions/*.sh; do
    filename=$(basename "$alias_file")
    if bash -n "$alias_file" 2>/dev/null; then
        fgt_passed "$filename: valid syntax"
    else
        fgt_failed "$filename: syntax error"
    fi
done

fgt_header "alias function behavior"

# gs.sh: sources settings-manager and leaves git_use_clear variable
fgt_save_cwd
fgt_create_repo
export git_use_clear=""
# shellcheck source=/dev/null
. "$PROJECT_ROOT/alias_functions/gs.sh"
fgt_assert_not_empty "${git_use_clear:-}" "gs.sh sets git_use_clear from config"
fgt_destroy_repo
fgt_restore_cwd

# gpl.sh: sources random_messages.sh and defines 'run' function
fgt_save_cwd
# shellcheck source=/dev/null
. "$PROJECT_ROOT/alias_functions/gpl.sh"
if declare -f run >/dev/null 2>&1; then
    fgt_passed "gpl.sh defines 'run' function"
else
    fgt_failed "gpl.sh does not define 'run' function"
fi
fgt_restore_cwd

# pve.sh: runs as standalone script, prints venv name
fgt_save_cwd
result=$(sh "$PROJECT_ROOT/alias_functions/pve.sh" 2>&1)
fgt_assert_contains "$result" "Python virtual environment" "pve.sh outputs venv info"
fgt_restore_cwd
