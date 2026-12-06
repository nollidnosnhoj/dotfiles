# Neovim configuration

This is a Kickstart-based configuration for Neovim 0.12+. Edit the chezmoi
source here (`dot_config/nvim/`), which deploys to `~/.config/nvim/`. Follow the
[repository guidance](../../AGENTS.md) for previewing and applying changes.
`README.md` and `doc/kickstart.txt` are upstream references; `init.lua` shows
what this configuration actually loads.

## Where to make changes

- **Options, keymaps, and UI:** Use the matching section in `init.lua`. Both
  leader keys are set to Space before plugins load. Give new mappings a `desc`,
  check for collisions in the relevant mode, and keep plugin- or LSP-specific
  mappings in their setup or attach callbacks.
- **Plugins:** Use built-in `vim.pack.add` before requiring and configuring a
  plugin. Declare its dependencies before setup and put any install/update
  build step in the existing `PackChanged` hook. Follow the existing
  executable guards for optional native builds.
- **Optional and custom plugins:** Section 10 has commented-out
  `kickstart.plugins.*` examples. Put personal plugin modules in
  `lua/custom/plugins/` and require them explicitly in section 10 when load
  order matters. The opt-in `require 'custom.plugins'` loader is disabled by
  default and loads modules in unspecified order.
- **Language support:** Add LSP servers to section 6's `servers` table. Mason
  installs them and the config enables them with `vim.lsp.config` and
  `vim.lsp.enable`. Add standalone tools to the extra Mason `ensure_installed`
  list. Set formatter selection and format-on-save separately in Conform
  (section 7). Section 9 uses `nvim-treesitter`'s `main` API and installs
  supported parsers on `FileType` when needed.

## Verify changes

Match the surrounding Lua style. From the repository root, use the source
StyLua config explicitly and check only the Lua files you changed:

```sh
stylua --check --config-path dot_config/nvim/dot_stylua.toml dot_config/nvim/init.lua
```

For a syntax-only check when StyLua is unavailable, use
`luajit -e 'assert(loadfile("dot_config/nvim/init.lua"))'` (substitute the changed
file). This compiles Lua without running plugin setup.

For a runtime check, copy `init.lua`, `lua/`, and `doc/` to `nvim/` under a
temporary `XDG_CONFIG_HOME`. Launch with `NVIM_APPNAME=nvim` and temporary
`XDG_DATA_HOME`, `XDG_STATE_HOME`, and `XDG_CACHE_HOME` as well. Startup can
download plugins and tools, build native extensions, and install parsers.
`nvim -u dot_config/nvim/init.lua` alone still uses the regular Neovim paths.
Check `:messages` and `:checkhealth kickstart`, then exercise the changed
feature in a relevant buffer.
