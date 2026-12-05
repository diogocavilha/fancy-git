#!/usr/bin/env bash
#
# Tests for simple theme prompt rendering.

fgt_header "simple theme - host toggle in same session"

# Save config values touched by this test.
save_show_user_at_machine=$(fancygit_config_get "show_user_at_machine" "true")
save_show_host_prompt=$(fancygit_config_get "show_host_prompt" "true")
save_user_name=$(fancygit_config_get "user_name" "\\u")
save_host_name=$(fancygit_config_get "host_name" "\\h")
save_theme=$(fancygit_config_get "theme" "default")
save_color_scheme=$(fancygit_config_get "color_scheme" "default_default")

# Deterministic names for assertions.
fancygit_config_save "show_user_at_machine" "true"
fancygit_config_save "show_host_prompt" "true"
fancygit_config_save "user_name" "alice"
fancygit_config_save "host_name" "myhost"
fancygit_config_save "theme" "simple"
fancygit_config_save "color_scheme" "simple_simple"

# Isola em diretório sem git para evitar dependência de estado do repo.
fgt_save_cwd
fgt_create_temp_dir

# shellcheck source=/dev/null
. "${HOME}/.fancy-git/themes/simple.sh"

fancygit_theme_builder
fgt_assert_contains "$PS1" "alice" "renders user name when host prompt enabled"
fgt_assert_contains "$PS1" "myhost" "renders host name when host prompt enabled"
fgt_assert_contains "$PS1" "@" "renders @ when host prompt enabled"

# Toggle host off in the same session; must update without shell restart.
fancygit_config_save "show_host_prompt" "false"
fancygit_theme_builder
fgt_assert_contains "$PS1" "alice" "keeps user name after host toggle off"
fgt_assert_not_contains() {
    local haystack="$1"
    local needle="$2"
    local msg="$3"
    if [[ "$haystack" != *"$needle"* ]]; then
        fgt_passed "$msg"
    else
        fgt_failed "$msg" "'$needle' unexpectedly found in '$haystack'"
    fi
}

fgt_assert_not_contains "$PS1" "myhost" "hides host name after host toggle off"
fgt_assert_not_contains "$PS1" "@" "hides @ after host toggle off"

# Toggle host back on in the same session.
fancygit_config_save "show_host_prompt" "true"
fancygit_theme_builder
fgt_assert_contains "$PS1" "myhost" "renders host name again after host toggle on"
fgt_assert_contains "$PS1" "@" "renders @ again after host toggle on"

fgt_header "simple theme - no stale user_at_host leak"

# Simula estado onde nenhum bloco de user@host deve ser renderizado.
fancygit_config_save "show_user_at_machine" "false"
fancygit_config_save "show_host_prompt" "true"
fancygit_theme_builder
fgt_assert_not_contains "$PS1" "alice" "does not render user when show_user_at_machine=false and host prompt enabled"
fgt_assert_not_contains "$PS1" "myhost" "does not render host when show_user_at_machine=false and host prompt enabled"

# Após render sem user_at_host, uma chamada seguinte com host desabilitado
# não deve reaproveitar valor global antigo.
fancygit_config_save "show_user_at_machine" "true"
fancygit_config_save "show_host_prompt" "false"
fancygit_theme_builder
fgt_assert_contains "$PS1" "alice" "renders user-only prompt after previous empty state"
fgt_assert_not_contains "$PS1" "myhost" "does not leak previous host after previous empty state"

# Restore environment.
fgt_destroy_temp_dir
fgt_restore_cwd
fancygit_config_save "show_user_at_machine" "$save_show_user_at_machine"
fancygit_config_save "show_host_prompt" "$save_show_host_prompt"
fancygit_config_save "user_name" "$save_user_name"
fancygit_config_save "host_name" "$save_host_name"
fancygit_config_save "theme" "$save_theme"
fancygit_config_save "color_scheme" "$save_color_scheme"
