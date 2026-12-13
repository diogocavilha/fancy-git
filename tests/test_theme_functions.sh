#!/usr/bin/env bash
#
# Tests for theme-functions.sh utilities.

# ─── fancygit_theme_get_path_sign ────────────────────────

fgt_header "fancygit_theme_get_path_sign"

result=$(fancygit_theme_get_path_sign)
fgt_assert_eq "\\w" "$result" "returns \\w for full path (default)"
# Temporarily save, change, test, restore
fancygit_config_save "show_full_path" "false"
result=$(fancygit_theme_get_path_sign)
fgt_assert_eq "\\W" "$result" "returns \\W for basename path"
fancygit_config_save "show_full_path" "true"

# ─── fancygit_theme_get_time ─────────────────────────────

fgt_header "fancygit_theme_get_time"

# Time is enabled by default in config
result=$(fancygit_theme_get_time)
fgt_assert_not_empty "$result" "returns non-empty when show_time=true"
fgt_assert_contains "$result" "[" "output starts with '['"

fancygit_config_save "show_time" "false"
result=$(fancygit_theme_get_time)
fgt_assert_eq "" "$result" "returns empty when show_time=false"

# Restore
fancygit_config_save "show_time" "true"

# ─── fancygit_theme_get_double_line ──────────────────────

fgt_header "fancygit_theme_get_double_line"

result=$(fancygit_theme_get_double_line)
fgt_assert_eq "" "$result" "returns empty when double_line=false"

fancygit_config_save "double_line" "true"
result=$(fancygit_theme_get_double_line)
fgt_assert_not_empty "$result" "returns non-empty when double_line=true"

fancygit_config_save "double_line" "false"

# ─── fancygit_theme_get_venv_name ────────────────────────

fgt_header "fancygit_theme_get_venv_name"

# No virtual environment active
result=$(fancygit_theme_get_venv_name)
fgt_assert_eq "" "$result" "returns empty when no venv active"

# ─── __has_conda_env ─────────────────────────────────────

fgt_header "__has_conda_env"

# No conda env active
save_conda="${CONDA_DEFAULT_ENV:-}"
unset CONDA_DEFAULT_ENV
__has_conda_env
fgt_assert_failure "returns 1 when CONDA_DEFAULT_ENV is unset" __has_conda_env

CONDA_DEFAULT_ENV="base"
__has_conda_env
fgt_assert_failure "returns 1 when CONDA_DEFAULT_ENV='base'" __has_conda_env

CONDA_DEFAULT_ENV="myenv"
__has_conda_env
fgt_assert_success "returns 0 when CONDA_DEFAULT_ENV='myenv'" __has_conda_env

# Restore
if [[ -n "$save_conda" ]]; then
    export CONDA_DEFAULT_ENV="$save_conda"
else
    unset CONDA_DEFAULT_ENV
fi

# ─── __fancygit_get_venv_icon ────────────────────────────

fgt_header "__fancygit_get_venv_icon"

save_virtual_env="${VIRTUAL_ENV:-}"
unset VIRTUAL_ENV

# No venv, no conda
result=$(__fancygit_get_venv_icon)
fgt_assert_eq "" "$result" "returns empty when no venv or conda"

# With VIRTUAL_ENV set
VIRTUAL_ENV="/some/venv"
result=$(__fancygit_get_venv_icon)
fgt_assert_not_empty "$result" "returns non-empty when VIRTUAL_ENV is set"

# Restore
if [[ -n "$save_virtual_env" ]]; then
    export VIRTUAL_ENV="$save_virtual_env"
else
    unset VIRTUAL_ENV
fi

# ─── fancygit_theme_set ──────────────────────────────────

fgt_header "fancygit_theme_set"

# Save current theme
save_theme=$(fancygit_config_get "theme" "default")

# Switch to human theme
fancygit_theme_set "human" "false"
fancygit_config_is "theme" "human"
fgt_assert_success "switches to human theme" fancygit_config_is "theme" "human"

# Verify color_scheme was also set
fancygit_config_is "color_scheme" "human_human"
fgt_assert_success "sets corresponding color scheme" fancygit_config_is "color_scheme" "human_human"

# Verify rich notification was set to false
fancygit_config_is "show_rich_notification" "false"
fgt_assert_success "sets show_rich_notification=false for human theme" fancygit_config_is "show_rich_notification" "false"

# Switch back to default
fancygit_theme_set "default" "true"
fancygit_config_is "theme" "default"
fgt_assert_success "switches back to default theme" fancygit_config_is "theme" "default"

# ─── fancygit_theme_color_scheme_set ─────────────────────

fgt_header "fancygit_theme_color_scheme_set"

# Switch to a matching color scheme for current theme (default)
fancygit_theme_color_scheme_set "default_dracula"
fancygit_config_is "color_scheme" "default_dracula"
fgt_assert_success "sets matching color scheme for current theme" fancygit_config_is "color_scheme" "default_dracula"

# Try to set a non-matching scheme (human scheme on default theme)
result=$(fancygit_theme_color_scheme_set "human_human" 2>&1 || true)
fgt_assert_contains "$result" "not supported" "shows warning for unsupported color scheme"

# Restore original color scheme
fancygit_config_save "color_scheme" "default_default"

# Restore original theme
fancygit_config_save "theme" "$save_theme"
fancygit_config_save "show_rich_notification" "true"
