# dotfiles

My dotfiles, managed by [chezmoi](https://www.chezmoi.io/).

## Setup

Once `chezmoi` and `git` are installed, initialize from this repository. Choose
the host type when prompted:

| Host type | Machine | OS |
| --- | --- | --- |
| `desktop` | Minisforum PC | Arch Linux |
| `laptop` | Framework 16 | CachyOS |
| `work` | Work MacBook | macOS |
| `wsl` | WSL setup | Arch Linux |

```sh
chezmoi init nollidnosnhoj/dotfiles
chezmoi --no-pager diff
```

The choice is saved as `.hostType` and reused on later initialization. On an
existing installation, run `chezmoi init` once to choose a host type. The
`desktop` and `laptop` types enable Linux desktop configuration; `wsl` enables
WSL-specific configuration, and `work` selects your work Git identity.
The distro ID remains detected from the actual OS.

If the age key is not already installed, chezmoi will prompt for the encrypted
bootstrap key's passphrase when reading the source state.

When you're ready, run `chezmoi apply`. Treat this as deployment, not validation:
it can install and upgrade system and AUR packages, install developer tools
through mise, and change desktop defaults. These actions are not limited to the
first apply; changed `run_onchange` scripts can trigger them again.

## Package configuration

- Native package lists live in `.chezmoi.yaml.tmpl`: Arch Linux and CachyOS share
  `.packages.arch`, while macOS uses `.packages.darwin`.
- On Arch Linux and CachyOS, `run_onchange_before_` scripts set up missing
  CachyOS and Chaotic-AUR repositories before package installation. Existing
  repositories are left alone. The upstream CachyOS installer selects repositories
  for the CPU, installs CachyOS's `pacman`, and performs a system upgrade;
  x86-64-v3 or newer is required for a new CachyOS repository setup.
- Developer tools and runtimes live in `dot_config/mise/config.toml`. Changing
  this file retriggers `mise install` on the next apply.

CachyOS keeps its own `linux-cachyos` ID and shares Arch Linux's desktop
configuration. Templates check `.hostType` directly: `desktop` and `laptop`
enable desktop features on Arch-based Linux, while `wsl` enables WSL features.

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
