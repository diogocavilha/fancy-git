#!/usr/bin/env bash
#
# fancy-git test runner.
# Sources all project modules and runs every test_*.sh file.

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TESTS_DIR="$PROJECT_ROOT/tests"
EXIT_CODE=0

cleanup() {
    rm -f "${FGT_CONFIG_FILE:-}" 2>/dev/null
    rm -f "${FGT_FAKE_HOME:-/dev/null}/.fancy-git" 2>/dev/null
    rmdir "${FGT_FAKE_HOME:-}" 2>/dev/null
    rm -rf "${FGT_TEST_REPO:-}" 2>/dev/null
}

trap 'cleanup' EXIT
trap 'cleanup; exit 1' INT TERM

# Source test helpers
# shellcheck source=helper.sh
. "$TESTS_DIR/helper.sh"

echo ""
echo "  fancy-git test suite"
echo "  ========================================="

# ── Environment setup ──────────────────────────────────

# Create a fake HOME so ~/.fancy-git/ resolves to project root
FGT_FAKE_HOME=$(mktemp -d)
ln -s "$PROJECT_ROOT" "$FGT_FAKE_HOME/.fancy-git"
export HOME="$FGT_FAKE_HOME"

# Override config path with a temporary file (don't touch the project's real config)
FGT_CONFIG_FILE=$(mktemp)
cp "$PROJECT_ROOT/app_config_sample" "$FGT_CONFIG_FILE"
# Remove the fresh_file marker used during install migration
sed -i '/fresh_file/d' "$FGT_CONFIG_FILE"
export FANCYGIT_CONFIG_FILE="$FGT_CONFIG_FILE"

# ── Source all project modules ─────────────────────────

# shellcheck source=../version.sh
. "$PROJECT_ROOT/version.sh"
# shellcheck source=../modules/settings-manager.sh
. "$PROJECT_ROOT/modules/settings-manager.sh"
# shellcheck source=../modules/git-manager.sh
. "$PROJECT_ROOT/modules/git-manager.sh"
# shellcheck source=../modules/update-manager.sh
. "$PROJECT_ROOT/modules/update-manager.sh"
# shellcheck source=../modules/app-manager.sh
. "$PROJECT_ROOT/modules/app-manager.sh"
# shellcheck source=../theme-functions.sh
. "$PROJECT_ROOT/theme-functions.sh"

# Re-apply override after sourcing (modules may reset it)
export FANCYGIT_CONFIG_FILE="$FGT_CONFIG_FILE"

# ── Run tests ──────────────────────────────────────────

for test_file in "$TESTS_DIR"/test_*.sh; do
    # shellcheck source=/dev/null
    . "$test_file"
done

# ── Summary ────────────────────────────────────────────

fgt_summary
EXIT_CODE=$?
exit "$EXIT_CODE"
