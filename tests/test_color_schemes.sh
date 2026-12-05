#!/usr/bin/env bash
#
# Tests for loading color scheme files.

fgt_header "color scheme loading - default theme"

for scheme in "default_default" "default_batman" "default_cga" "default_dracula" "default_light" "default_neon" "default_robin" "default_superman"; do
    scheme_file="${HOME}/.fancy-git/color_schemes/${scheme}"
    if [[ -f "$scheme_file" ]]; then
        unset FANCYGIT_COLOR_SCHEME_TIME_FOREGROUND
        # shellcheck source=/dev/null
        . "$scheme_file"
        if [[ -n "${FANCYGIT_COLOR_SCHEME_TIME_FOREGROUND:-}" ]]; then
            fgt_passed "$scheme: loaded successfully (TIME_FOREGROUND=${FANCYGIT_COLOR_SCHEME_TIME_FOREGROUND})"
        else
            fgt_failed "$scheme: TIME_FOREGROUND is empty after sourcing"
        fi
    else
        fgt_failed "$scheme: file not found"
    fi
done

fgt_header "color scheme loading - human theme"

for scheme in "human_human" "human_dracula"; do
    scheme_file="${HOME}/.fancy-git/color_schemes/${scheme}"
    if [[ -f "$scheme_file" ]]; then
        unset FANCYGIT_COLOR_SCHEME_TIME_FOREGROUND
        # shellcheck source=/dev/null
        . "$scheme_file"
        if [[ -n "${FANCYGIT_COLOR_SCHEME_TIME_FOREGROUND:-}" ]]; then
            fgt_passed "$scheme: sourced (TIME_FOREGROUND=${FANCYGIT_COLOR_SCHEME_TIME_FOREGROUND})"
        else
            fgt_failed "$scheme: TIME_FOREGROUND is empty after sourcing"
        fi
    else
        fgt_failed "$scheme: file not found"
    fi
done

fgt_header "color scheme loading - simple theme"

scheme_file="${HOME}/.fancy-git/color_schemes/simple_simple"
if [[ -f "$scheme_file" ]]; then
    unset FANCYGIT_COLOR_SCHEME_WORKDIR_FOREGROUND
    # shellcheck source=/dev/null
    . "$scheme_file"
    if [[ -n "${FANCYGIT_COLOR_SCHEME_WORKDIR_FOREGROUND:-}" ]]; then
        fgt_passed "simple_simple: loaded successfully (WORKDIR_FOREGROUND=${FANCYGIT_COLOR_SCHEME_WORKDIR_FOREGROUND})"
    else
        fgt_failed "simple_simple: WORKDIR_FOREGROUND is empty after sourcing"
    fi
else
    fgt_failed "simple_simple: file not found"
fi

fgt_header "color scheme all files exist"

expected_count=11
actual_count=0
for f in "${HOME}/.fancy-git/color_schemes"/*; do
    [[ -f "$f" ]] && actual_count=$((actual_count + 1))
done

if [[ "$actual_count" -eq "$expected_count" ]]; then
    fgt_passed "all $expected_count color scheme files exist"
else
    fgt_failed "expected $expected_count color scheme files, found $actual_count"
fi
