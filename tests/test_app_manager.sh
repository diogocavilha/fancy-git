#!/usr/bin/env bash
#
# Tests for modules/app-manager.sh functions.

fgt_header "fancygit_app_command_show_version"

result=$(fancygit_app_command_show_version)
fgt_assert_contains "$result" "Fancy Git" "output contains app name"
fgt_assert_contains "$result" "$FANCYGIT_VERSION" "output contains version number"
fgt_assert_contains "$result" "Diogo" "output contains author name"

fgt_header "fancygit_app_command_not_found"

result=$(fancygit_app_command_not_found "testcmd" 2>&1 || true)
fgt_assert_contains "$result" "not found" "output contains 'not found' message"
fgt_assert_contains "$result" "testcmd" "output mentions the unknown command"

fgt_header "fancygit_app_command_deprecation_warning"

result=$(fancygit_app_command_deprecation_warning "--new-command" 2>&1 || true)
fgt_assert_contains "$result" "changed" "output contains deprecation notice"
fgt_assert_contains "$result" "--new-command" "output mentions the replacement command"

fgt_header "fancygit_show_themes"

result=$(fancygit_show_themes 2>&1 || true)
fgt_assert_contains "$result" "themes" "output contains theme header"
fgt_assert_contains "$result" "--theme-default" "output mentions default theme"
fgt_assert_contains "$result" "--theme-human" "output mentions human theme"
fgt_assert_contains "$result" "--theme-simple" "output mentions simple theme"

fgt_header "fancygit_show_color_schemes"

result=$(fancygit_show_color_schemes 2>&1 || true)
fgt_assert_contains "$result" "color schemes" "output contains color scheme header"

result=$(fancygit_show_color_schemes "true" 2>&1 || true)
fgt_assert_contains "$result" "All available" "output contains all schemes header"
fgt_assert_contains "$result" "--color-scheme-default" "all list mentions default scheme"
fgt_assert_contains "$result" "--color-scheme-dracula" "all list mentions dracula scheme"

fgt_header "fancygit_app_command_return"

result=$(fancygit_app_command_return)
fgt_assert_eq "" "$result" "returns cleanly (no output)"
