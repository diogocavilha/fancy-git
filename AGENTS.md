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
- `theme-functions.sh` — notification area, venv, time formatting
- `alias_functions/*.sh` — individual files for `ga`, `gd`, `gg`, `gs` etc. (sourced via `aliases`)

## Themes
- `themes/default.sh` — color blocks with separators
- `themes/human.sh` — text-based
- `themes/simple.sh` — minimalist

Switch via `fancygit theme <name>` or edit `~/.fancy-git/app_config` key `theme`.

## Testing / Linting
- **No test framework.**
- **ShellCheck** is the only linter (runs in CI via `ludeeus/action-shellcheck`).
  ```bash
  shellcheck *.sh alias_functions/*.sh modules/*.sh
  ```

## Versioning
- Version in `version.sh`: `export FANCYGIT_VERSION="7.6.1"`
- Update both `version.sh` and `CHANGELOG.md` when releasing.

## Config quirks
- Config lives at `~/.fancy-git/app_config` (gitignored). `app_config_sample` is the template.
- Reset to defaults: `fancygit --reset`
- Color schemes live in `color_schemes/`, applied by name in config as `color_scheme:<name>`.
- Separator style set via `separator:` key in config (default `\ue0b0`).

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
