# dotfiles

My dotfiles, managed by [chezmoi](https://www.chezmoi.io/).

## Setup

Once `chezmoi` and `git` are installed, initialize from this repository. On Linux,
answer the desktop-environment prompt to match the machine:

```sh
chezmoi init nollidnosnhoj/dotfiles
chezmoi --no-pager diff
```

If the age key is not already installed, chezmoi will prompt for the encrypted
bootstrap key's passphrase when reading the source state.

When you're ready, run `chezmoi apply`. Treat this as deployment, not validation:
it can install and upgrade system and AUR packages, install developer tools
through mise, and change desktop defaults. These actions are not limited to the
first apply; changed `run_onchange` scripts can trigger them again.

## Package configuration

- Native package lists live in `.chezmoi.yaml.tmpl`: Arch Linux and CachyOS share
  `.packages.arch`, while macOS uses `.packages.darwin`.
- Developer tools and runtimes live in `dot_config/mise/config.toml`. Changing
  this file retriggers `mise install` on the next apply.

CachyOS keeps its own `linux-cachyos` ID and shares Arch Linux's desktop
configuration when the machine is configured with `desktop=true`.

Before removing native packages replaced by mise tools, install the replacements
and verify them in a new shell. See [the migration checklist](TODO-package-migration.md).

## Preview focused changes

Preview one managed file using its destination path:

```sh
chezmoi --no-pager diff ~/.config/fish/config.fish
```

From this repository, render a source template without deploying it:

```sh
chezmoi execute-template --file dot_config/fish/config.fish.tmpl
```

Templates use Go template syntax. Rendering checks only the current host's
conditions, and some output also depends on commands available in `PATH`.

## Capture live configuration changes

Run `dotfiles-sync` to copy changes from already-managed files in your home
directory back into this repository:

```sh
dotfiles-sync --dry-run --verbose # Preview changes
dotfiles-sync                   # Update all managed, non-template files
dotfiles-sync ~/.config/fish     # Update only a specific directory
```

The script wraps `chezmoi re-add`: it preserves encryption, skips templates,
and does not import untracked files, apply configuration, or commit changes.
Review the resulting Git diff before committing. Edit `.tmpl` files in this
repository manually when their live configuration changes. To track a new file,
use `chezmoi add <path>` explicitly rather than importing entire configuration
directories (which may contain secrets or application state).

Before the script is installed, use `chezmoi re-add` directly, or install only
the script with `chezmoi apply ~/.local/bin/dotfiles-sync`.
