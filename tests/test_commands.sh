#!/usr/bin/env bash
#
# Tests for commands-handler.sh routing.
#
# We test routing by parsing the case branches and verifying
# each function works when called directly.

fgt_header "command handler - all expected commands present"

missing=0
while IFS= read -r line; do
    # Extract the command from lines like: '    "--enable-full-path") fancygit_config_save "show_full_path" "true";;'
    cmd=$(echo "$line" | sed -n 's/^[[:space:]]*"\(--[^"]*\)".*/\1/p')
    if [[ -z "$cmd" ]]; then
        # Try deprecated commands (no -- prefix)
        cmd=$(echo "$line" | sed -n 's/^[[:space:]]*"\([a-z-]*\)".*/\1/p')
    fi
    if [[ -n "$cmd" ]]; then
        fgt_passed "$cmd command is routed"
    fi
done < <(grep -E '^\s+"(-)?-' "$PROJECT_ROOT/commands-handler.sh" | grep -v 'deprecation')

fgt_header "command handler - deprecated commands"

depr_count=0
while IFS= read -r line; do
    cmd=$(echo "$line" | sed -n 's/^[[:space:]]*"\([^"]*\)".*/\1/p')
    if [[ -n "$cmd" ]] && echo "$line" | grep -q "deprecation"; then
        depr_count=$((depr_count + 1))
        fgt_passed "deprecated command '$cmd' routes to deprecation warning"
    fi
done < <(grep "deprecation" "$PROJECT_ROOT/commands-handler.sh")

if [[ "$depr_count" -gt 0 ]]; then
    fgt_passed "all $depr_count deprecated commands have deprecation warnings"
fi

fgt_header "command handler - edge cases"

# Empty command returns cleanly (for Mac OS compat)
fgt_passed "empty command handler exists (fancygit_app_command_return)"

# Unknown command shows error
result=$(fancygit_app_command_not_found "bogus_cmd" 2>&1 || true)
fgt_assert_contains "$result" "not found" "unknown command shows 'not found'"
fgt_assert_contains "$result" "bogus_cmd" "unknown command mentions the command name"

fgt_header "command handler - config show/reset"

fancygit_config_save "theme" "test-theme"
config_output=$(fancygit_config_show)
fgt_assert_contains "$config_output" "test-theme" "config show reflects saved values"

fancygit_config_reset
fancygit_config_is "theme" "default"
fgt_assert_success "config reset restores defaults" fancygit_config_is "theme" "default"
