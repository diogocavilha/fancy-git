#!/usr/bin/env bash
#
# Tests for modules/git-manager.sh functions.

# ─── fancygit_git_get_branch ─────────────────────────────

fgt_header "fancygit_git_get_branch"

fgt_save_cwd
fgt_create_repo
result=$(fancygit_git_get_branch)
fgt_assert_eq "master" "$result" "returns 'master' in default git repo"
fgt_destroy_repo

fgt_create_temp_dir
result=$(fancygit_git_get_branch)
fgt_assert_eq "" "$result" "returns empty outside git repo"
fgt_destroy_temp_dir
fgt_restore_cwd

# ─── fancygit_git_get_tag ────────────────────────────────

fgt_header "fancygit_git_get_tag"

fgt_save_cwd
fgt_create_repo

# No tag yet
result=$(fancygit_git_get_tag)
fgt_assert_eq "" "$result" "returns empty when no tag exists"

# With tag
git tag v1.0.0
result=$(fancygit_git_get_tag)
fgt_assert_eq "HEAD v1.0.0" "$result" "returns 'HEAD <tagname>' when tagged"
fgt_destroy_repo

fgt_create_temp_dir
result=$(fancygit_git_get_tag)
fgt_assert_eq "" "$result" "returns empty outside git repo"
fgt_destroy_temp_dir
fgt_restore_cwd

# ─── fancygit_git_get_status ─────────────────────────────

fgt_header "fancygit_git_get_status"

fgt_save_cwd
fgt_create_repo

# Clean repo
result=$(fancygit_git_get_status)
fgt_assert_eq "" "$result" "returns empty for clean repo"

# Dirty repo
echo "changed" >> file.txt
result=$(fancygit_git_get_status)
fgt_assert_not_empty "$result" "returns non-empty for dirty repo"
fgt_assert_contains "$result" "M" "output contains 'M' for modified file"
fgt_destroy_repo

fgt_create_temp_dir
result=$(fancygit_git_get_status)
fgt_assert_eq "" "$result" "returns empty outside git repo"
fgt_destroy_temp_dir
fgt_restore_cwd

# ─── fancygit_git_get_staged_files ───────────────────────

fgt_header "fancygit_git_get_staged_files"

fgt_save_cwd
fgt_create_repo

# No staged files
result=$(fancygit_git_get_staged_files)
fgt_assert_eq "" "$result" "returns empty when nothing staged"

# With staged files
echo "staged" > staged.txt
git add staged.txt
result=$(fancygit_git_get_staged_files)
fgt_assert_not_empty "$result" "returns non-empty with staged files"
fgt_assert_contains "$result" "staged.txt" "output contains staged filename"
fgt_destroy_repo
fgt_restore_cwd

# ─── fancygit_git_get_untracked_files ────────────────────

fgt_header "fancygit_git_get_untracked_files"

fgt_save_cwd
fgt_create_repo

# No untracked files
result=$(fancygit_git_get_untracked_files)
fgt_assert_eq "" "$result" "returns empty when no untracked files"

# With untracked files
echo "untracked" > new_file.txt
result=$(fancygit_git_get_untracked_files)
fgt_assert_not_empty "$result" "returns non-empty with untracked files"
fgt_assert_contains "$result" "new_file.txt" "output contains untracked filename"
fgt_destroy_repo
fgt_restore_cwd

# ─── fancygit_git_get_changed_files ──────────────────────

fgt_header "fancygit_git_get_changed_files"

fgt_save_cwd
fgt_create_repo

# No changes
result=$(fancygit_git_get_changed_files)
fgt_assert_eq "" "$result" "returns empty when nothing changed"

# With changes
echo "modified" >> file.txt
result=$(fancygit_git_get_changed_files)
fgt_assert_not_empty "$result" "returns non-empty with changed files"
fgt_assert_contains "$result" "file.txt" "output contains changed filename"
fgt_destroy_repo
fgt_restore_cwd

# ─── fancygit_git_get_stash ──────────────────────────────

fgt_header "fancygit_git_get_stash"

fgt_save_cwd
fgt_create_repo

# No stashes
result=$(fancygit_git_get_stash)
fgt_assert_eq "" "$result" "returns empty when no stashes"

# With a stash
echo "stash_me" > stash_file.txt
git add stash_file.txt
git stash
result=$(fancygit_git_get_stash)
fgt_assert_not_empty "$result" "returns non-empty with stashes"
fgt_assert_contains "$result" "stash" "output contains 'stash'"
fgt_destroy_repo
fgt_restore_cwd

# ─── fancygit_git_is_only_local_branch ───────────────────

fgt_header "fancygit_git_is_only_local_branch"

fgt_save_cwd
fgt_create_repo

# Without a remote, every branch is local-only
fancygit_git_is_only_local_branch "master"
fgt_assert_success "local branch without remote is only_local=true" fancygit_git_is_only_local_branch "master"

git checkout -b feature
fancygit_git_is_only_local_branch "feature"
fgt_assert_success "feature branch without remote is only_local=true" fancygit_git_is_only_local_branch "feature"
fgt_destroy_repo
fgt_restore_cwd

# ─── fancygit_git_is_merged_branch ───────────────────────

fgt_header "fancygit_git_is_merged_branch"

fgt_save_cwd
fgt_create_repo

# master/develop/main always return not-merged (1)
git checkout -b develop
fancygit_git_is_merged_branch
fgt_assert_failure "develop branch returns not-merged (hardcoded skip)" fancygit_git_is_merged_branch

git checkout -b feature
fancygit_git_is_merged_branch
fgt_assert_failure "feature branch returns not-merged (no remote branches)" fancygit_git_is_merged_branch
fgt_destroy_repo
fgt_restore_cwd

# ─── fancygit_git_get_branch_icon ────────────────────────

fgt_header "fancygit_git_get_branch_icon"

fgt_save_cwd
fgt_create_repo

# Without remote, icon should be local branch icon
icon=$(fancygit_git_get_branch_icon "master")
fgt_assert_not_empty "$icon" "returns non-empty icon for local branch"

# Icon is the default local branch icon (by testing it's not empty)
fgt_assert_neq "" "$icon" "icon is not empty for local branch"

# Test with custom icon override
export FANCYGIT_ICON_LOCAL_BRANCH="CUSTOM_LOCAL"
icon=$(fancygit_git_get_branch_icon "master")
fgt_assert_eq "CUSTOM_LOCAL" "$icon" "respects FANCYGIT_ICON_LOCAL_BRANCH override"
unset FANCYGIT_ICON_LOCAL_BRANCH
fgt_destroy_repo
fgt_restore_cwd

# ─── fancygit_git_get_unpushed_commits ───────────────────

fgt_header "fancygit_git_get_unpushed_commits"

fgt_save_cwd
fgt_create_repo

# Without remote, returns empty
result=$(fancygit_git_get_unpushed_commits)
fgt_assert_eq "" "$result" "returns empty when no remote is configured"

# With remote, after pushing everything
FGT_REMOTE=$(mktemp -d)
cd "$FGT_REMOTE" || exit 1
git init --bare
cd "$FGT_TEST_REPO" || exit 1
git remote add origin "$FGT_REMOTE"
git push -u origin master 2>/dev/null
result=$(fancygit_git_get_unpushed_commits)
fgt_assert_eq "" "$result" "returns empty when all commits are pushed"

# With unpushed commits
echo "unpushed" > unpushed.txt
git add unpushed.txt
git commit -m "unpushed commit"
result=$(fancygit_git_get_unpushed_commits)
fgt_assert_not_empty "$result" "returns non-empty with unpushed commits"
fgt_assert_contains "$result" "unpushed commit" "output contains unpushed commit message"
rm -rf "$FGT_REMOTE"
fgt_destroy_repo
fgt_restore_cwd

# ─── fancygit_git_show_suggested_git_config ──────────────

fgt_header "fancygit_git_show_suggested_git_config"

result=$(fancygit_git_show_suggested_git_config)
fgt_assert_contains "$result" "color.ui" "output contains suggested git config commands"
fgt_assert_contains "$result" "color.diff.meta" "output contains color.diff.meta setting"
fgt_assert_contains "$result" "color.status.added" "output contains color.status.added setting"
