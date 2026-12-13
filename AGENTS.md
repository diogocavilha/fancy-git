# fancy-git — agent instructions

## Project
Bash prompt customizer showing git status (branch, stashes, staged/changed/untracked, unpushed). Pure Bash, no build system, no dependencies.

## Entry points
- `prompt.sh` — sourced by user's `.bashrc` (must be last line in `.bashrc`)
- `commands-handler.sh` — CLI router for `fancygit <command>` (~50 commands)
- `~/.fancy-git/app_config` — runtime config (key:value flat file), managed by `modules/settings-manager.sh`

## Architecture
```
prompt.sh → sources modules/*.sh → fancygit_theme_handler() → sources themes/*.sh → sets PS1 via PROMPT_COMMAND
```

- `modules/git-manager.sh` — wraps git (branch, diff, stash, status, unpushed)
- `modules/settings-manager.sh` — reads/writes `~/.fancy-git/app_config`
- `modules/update-manager.sh` — async tag comparison for updater
- `modules/app-manager.sh` — install/uninstall/update lifecycle
- `theme-functions.sh` — notification area, venv, time formatting
- `alias_functions/*.sh` — individual files for `ga`, `gd`, `gg`, `gs` etc. (sourced via `aliases`)

## Themes
- `themes/default.sh` — color blocks with separators
- `themes/human.sh` — text-based
- `themes/simple.sh` — minimalist

Switch via `fancygit theme <name>` or edit `~/.fancy-git/app_config` key `theme`.

## Color schemes
Color scheme files live in `color_schemes/` and follow the naming convention `{theme}_{scheme}`.

Examples: `default_dracula`, `default_superman`, `default_light`, `human_dracula`, `simple_simple`.

Applied via config key `color_scheme:<name>` (e.g. `color_scheme:default_dracula`).

Switch via `fancygit color-scheme <name>`.

## Testing / Linting

### Linting
**ShellCheck** runs in CI via `ludeeus/action-shellcheck`. Run locally with:
```bash
shellcheck *.sh alias_functions/*.sh modules/*.sh
```

### Test suite
The project has a custom Bash test framework under `tests/`.

Run all tests:
```bash
bash tests/run.sh
```

Test files:
- `tests/test_aliases.sh`
- `tests/test_app_manager.sh`
- `tests/test_color_schemes.sh`
- `tests/test_commands.sh`
- `tests/test_config.sh`
- `tests/test_git_functions.sh`
- `tests/test_simple_theme.sh`
- `tests/test_theme_functions.sh`

Helper API (`tests/helper.sh`):
- `fgt_header "group name"` — prints a group label
- `fgt_assert_eq expected actual msg` — equality check
- `fgt_assert_neq unexpected actual msg` — inequality check
- `fgt_assert_contains haystack needle msg` — substring check
- `fgt_assert_success msg cmd [args...]` — asserts exit 0
- `fgt_assert_failure msg cmd [args...]` — asserts non-zero exit
- `fgt_assert_empty actual msg` — asserts empty string
- `fgt_assert_not_empty actual msg` — asserts non-empty string
- `fgt_create_repo` / `fgt_destroy_repo` — temp git repo for tests
- `fgt_create_temp_dir` / `fgt_destroy_temp_dir` — temp dir (non-git)
- `fgt_save_cwd` / `fgt_restore_cwd` — save and restore working directory

Environment: `FANCYGIT_CONFIG_FILE` overrides the default config path (used by the runner to isolate tests from the real `~/.fancy-git/app_config`).

Always run `bash tests/run.sh` and `shellcheck` before considering a change complete.

## Versioning
- Version in `version.sh`: `export FANCYGIT_VERSION="7.7.0"`
- Update both `version.sh` and `CHANGELOG.md` when releasing.

## Config keys
All keys live in `~/.fancy-git/app_config` (key:value, one per line). `app_config_sample` is the template.

| Key | Default | Description |
|-----|---------|-------------|
| `theme` | `default` | Active theme (`default`, `human`, `simple`) |
| `color_scheme` | `default_default` | Active color scheme (`{theme}_{scheme}`) |
| `show_time` | `true` | Show clock in prompt |
| `time_format` | `%H:%M:%S` | `date` format string for the clock |
| `show_user_at_machine` | `true` | Show `user@host` segment |
| `show_full_path` | `true` | Show full path vs. basename only |
| `show_rich_notification` | `true` | Show git status icons |
| `double_line` | `false` | Two-line prompt |
| `separator` | `` | Powerline separator glyph |
| `ps2` | `➜` | Secondary prompt (continuation lines) |
| `user_name` | *(empty)* | Override displayed username |
| `host_name` | *(empty)* | Override displayed hostname |
| `bold_prompt` | `false` | Bold text in prompt |
| `show_host_prompt` | `false` | Show host segment |
| `show_user_symbol_prompt` | `false` | Show user symbol (`$`/`#`) segment |
| `show_k8s_info` | `false` | Show Kubernetes context and namespace (requires `kubectl`) |

Reset all to defaults: `fancygit --reset`

## macOS notes
- `grep` and `sed` are BSD variants — `brew install grep gnu-sed`, then add `/usr/local/opt/grep/libexec/gnubin` early in `PATH`.

## Install
- `install.sh` — copies repo to `~/.fancy-git/` and adds sourcing line to `.bashrc`.
- Also available via `curl https://raw.githubusercontent.com/diogocavilha/fancy-git/master/install.sh | sh`.

## Release process
Releases are made via a merge into `master` followed by creating a tag on GitHub (no local tag creation/push).
1. Bump version in `version.sh`
2. Add entries to `CHANGELOG.md`
3. Commit changes on the working branch
4. Merge the branch into `master`
5. Push `master`
6. Create the release tag on GitHub

## Agent rules
- Before implementing any change, present a plan covering: understanding, proposed changes, expected result, and current vs. new flow. Wait for explicit approval before editing files.
- Do not edit files during planning — read-only exploration only.
- Run `bash tests/run.sh` and `shellcheck` after every change. Fix failures before reporting the task as complete.
- When a mid-implementation assumption proves wrong (unexpected file structure, hidden dependency, failing test), stop, update the plan, and ask for approval of the delta.
