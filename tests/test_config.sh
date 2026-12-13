#!/usr/bin/env bash
#
# Tests for modules/settings-manager.sh functions.

fgt_header "fancygit_config_get"

# Read existing key
result=$(fancygit_config_get "theme" "default")
fgt_assert_eq "default" "$result" "reads existing 'theme' key"

result=$(fancygit_config_get "show_time" "false")
fgt_assert_eq "true" "$result" "reads existing 'show_time' key"

# Read missing key returns default
result=$(fancygit_config_get "nonexistent_key" "fallback")
fgt_assert_eq "fallback" "$result" "returns default for missing key"

# Read missing key without explicit default
result=$(fancygit_config_get "another_missing" "")
fgt_assert_eq "" "$result" "returns empty for missing key with empty default"

# Read missing key creates the entry
result=$(fancygit_config_get "auto_created" "auto_value")
fgt_assert_eq "auto_value" "$result" "auto-creates config entry with default"

fgt_header "fancygit_config_is"

# Matching value
fancygit_config_is "theme" "default"
fgt_assert_success "returns 0 when value matches" fancygit_config_is "theme" "default"

# Non-matching value
fancygit_config_is "theme" "human"
fgt_assert_failure "returns 1 when value differs" fancygit_config_is "theme" "human"

fgt_header "fancygit_config_save"

# Update existing key
fancygit_config_save "theme" "human"
result=$(fancygit_config_get "theme" "default")
fgt_assert_eq "human" "$result" "updates existing key"

# Create new key
fancygit_config_save "custom_key" "custom_value"
result=$(fancygit_config_get "custom_key" "")
fgt_assert_eq "custom_value" "$result" "creates and saves new key"

fgt_header "fancygit_config_show"

result=$(fancygit_config_show)
fgt_assert_contains "$result" "theme" "output contains config keys"
fgt_assert_contains "$result" "color_scheme" "output contains color_scheme"

fgt_header "fancygit_config_reset"

fancygit_config_reset
result=$(fancygit_config_get "theme" "")
fgt_assert_eq "default" "$result" "resets theme to default"
result=$(fancygit_config_get "show_time" "")
fgt_assert_eq "true" "$result" "resets show_time to default"
result=$(fancygit_config_get "show_full_path" "")
fgt_assert_eq "true" "$result" "resets show_full_path to default"
# fresh_file should be removed
if grep -q "fresh_file" "$FANCYGIT_CONFIG_FILE" 2>/dev/null; then
    fgt_failed "fresh_file marker still present after reset"
else
    fgt_passed "removes fresh_file marker after reset"
fi
