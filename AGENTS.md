# Repository guidance

## Source vs. live configuration
- This is chezmoi's source state, not an application. Edit files here: `dot_config/` maps to `~/.config/`, and `dot_local/` to `~/.local/`. `executable_` and `private_` are chezmoi attributes; `.tmpl` files use Go templates, despite VS Code's Handlebars association.
- Treat `chezmoi apply` as deployment, not validation: `.chezmoiscripts/run_onchange_*` can bootstrap package managers, install packages, upgrade the system, and change desktop defaults. Apply only when requested, scoped to intended targets.
- To capture existing live changes, `dotfiles-sync --dry-run --verbose` previews and `dotfiles-sync ~/.config/<tool>` scopes the capture. It wraps `chezmoi re-add`, preserving encryption and skipping templates and untracked files. Edit templates here; use `chezmoi add <path>` explicitly for new files, not whole config directories. See `README.md`.
- Source-state reads can run `.decrypt-private-key.sh`, which prompts for a passphrase if `~/.config/chezmoi/key.txt` is missing. Keep the identity outside Git; `key.txt.age` is the encrypted bootstrap key.
- `.chezmoiignore` uses destination paths, not source attribute names. Keep repository-only documentation listed there, as `README.md` and `AGENTS.md` are, so it is not deployed into `$HOME`.

## Host and package boundaries
- `.chezmoi.yaml.tmpl` defines host data and native package lists. Initialization prompts for a saved `hostType` (`desktop`, `laptop`, `work`, or `wsl`); templates use it directly rather than separate desktop/WSL flags. `osid` remains auto-detected from the OS.
- Use `eq .osid "linux-arch" "linux-cachyos"` for shared Arch Linux/CachyOS conditions. Most desktop configuration also requires `hostType` to be `desktop` or `laptop`; check both template guards and `.chezmoiignore`.
- Developer tools are managed in `dot_config/mise/config.toml`; native packages are in `.chezmoi.yaml.tmpl`. The mise install hook hashes that TOML, so tool-list edits retrigger installation on apply. Before removing migrated native packages, install and verify their mise replacements in a new shell (`TODO-package-migration.md`).
- The OpenCode configuration under `dot_config/opencode/` is deployed user configuration, not a root project config.

## Focused verification
- There is no root build/lint/test pipeline or CI. Preview a destination with `chezmoi --no-pager diff ~/.config/<tool>/<file>`; render a source template with `chezmoi execute-template --file dot_config/<tool>/<file>.tmpl`.
- Rendering here only checks the current host branch. Some templates and ignore rules use `lookPath`, so output also depends on installed commands/PATH. Syntax-check rendered shell scripts, not raw Go templates, without executing them.
