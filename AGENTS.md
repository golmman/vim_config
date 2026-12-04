# AGENTS.md

## Project Overview

This repository is a personal **Neovim configuration** written in Lua. It is not
an application or library — the artifacts are config files that get copied to
`~/.config/nvim/` on the user's machine and loaded by Neovim at startup.

- **Entry point:** `init.lua` (just a chain of `require(...)` calls)
- **Plugin manager:** [lazy.nvim](https://github.com/folke/lazy.nvim) (auto-bootstraps into `stdpath("data") .. "/lazy/lazy.nvim"`)
- **Neovim version:** the user runs **0.12.x**; the config requires **>= 0.12**
  (`vim.lsp.config`/`vim.lsp.enable`, `nvim_ui_send`, nvim-treesitter `main` branch)
- **Colorscheme:** `onedark.vim`

The user's goals for this config:

1. **Concise** — no features beyond what the user asked for.
2. **Idiomatic** — prefer Neovim/plugin defaults and simple solutions over clever workarounds.
3. **Readable / extendable / maintainable** — the user wants to make small changes themselves.
4. **Feature-complete** — behaves the same as (or better than) the old vimscript config.

Prefer removing complexity over adding it. If there is no simple solution, say
so and let the user decide.

## Repository Layout

```
.
├── init.lua              # requires the modules below in order
├── install.sh            # end-user installer (downloads from GitHub `main`)
├── lua/
│   ├── options.lua       # vim.opt / vim.g settings
│   ├── functions.lua     # Global helpers: ToggleIde(split), SetIdeLayout(),
│   │                     #   DeleteCurrentBuffer(), CloseHiddenBuffers(), ToggleModifiable()
│   ├── keymaps.lua       # All keymaps; returns M with plugin keymaps for plugins.lua
│   ├── plugins.lua       # lazy.nvim spec list
│   ├── lsp.lua           # Diagnostics config + vim.lsp.config overrides + vim.lsp.enable
│   ├── autocmds.lua      # Filetypes/indent, colors, auto-save, buffer cleanup…
│   └── todo_sync.lua     # Git sync for the user's todo repo (dormant, see Gotchas)
├── prompts/notes.md      # Prompts the user gave previous AI agents. Context, not requirements.
├── README.md             # User-facing docs: install, requirements, key bindings
└── LICENSE               # MIT
```

Load order: `options` → `functions` → `keymaps` → `plugins` → `lsp` →
`autocmds` → `todo_sync`. `keymaps.lua` passes the global functions from
`functions.lua` directly to `vim.keymap.set`, and `plugins.lua` consumes
`M.cmp_mapping`, `M.expand_region` and `M.nvim_tree_on_attach` from
`keymaps.lua`. `autocmds.lua` runs after the colorscheme is applied, so it
calls `set_highlights()` once directly and again on every `ColorScheme`.

## Setup Commands

There is no build step. To test local changes without touching your own config,
use a sandbox with separate XDG directories:

```bash
mkdir -p /tmp/nv/config && ln -sfn "$PWD" /tmp/nv/config/nvim
export XDG_CONFIG_HOME=/tmp/nv/config XDG_DATA_HOME=/tmp/nv/data \
       XDG_STATE_HOME=/tmp/nv/state XDG_CACHE_HOME=/tmp/nv/cache
nvim --headless "+Lazy! sync" +qa   # install plugins
```

Tree-sitter parsers are built asynchronously on startup by
`require("nvim-treesitter").install({...})` and need the `tree-sitter` CLI
(>= 0.26.1) plus a C compiler. In a headless script, wait for them with
`require("nvim-treesitter").install({...}):wait(300000)`.

**Do not run `install.sh` to test local changes**: it downloads `main` from
GitHub and overwrites `~/.config/nvim/`.

## Testing Instructions

There is no test suite. Verify with headless Neovim in the sandbox above:

1. Startup is clean: `nvim --headless "+lua print('ok')" +qa` prints only `ok`.
2. `:checkhealth` has no new errors. `vim.deprecated` must report
   "No deprecated functions detected".
3. Exercise what you touched from a Lua script run via
   `nvim --headless -c "luafile test.lua" somefile`. Use `vim.defer_fn` to let
   plugins load, `vim.api.nvim_feedkeys(vim.keycode("<F4>"), "x", false)` to
   press keys, and write results to a file before `:qa!`. Useful probes:
   - **Tabline:** inspect `vim.o.tabline` (lualine writes the rendered string;
     the active buffer uses `lualine_a_buffers_active`).
   - **Statusline:** `vim.api.nvim_eval_statusline(vim.o.statusline, {}).str`
   - **Layout:** window sizes from `nvim_tabpage_list_wins(0)` after toggling
     F3/F4/F5 and after changing `vim.o.columns`/`vim.o.lines` +
     `doautocmd VimResized`.
   - **Treesitter:** `vim.treesitter.highlighter.active[bufnr] ~= nil`
4. Things that need a real terminal (`UIEnter`, focus events, escape sequences)
   can be checked by running `nvim` in a pty (e.g. Python's `pty.fork()`) and
   inspecting the bytes it writes.
5. Missing language servers print a "Spawning language server … failed" error
   when a matching file is opened. That is expected in a sandbox.

## Code Style

- **Lua, 4-space indent, double-quoted strings.** Match the surrounding file.
- **Don't restate defaults.** Before adding an option, plugin setting or keymap,
  check that it isn't already Neovim's or the plugin's default (see
  `:h lsp-defaults`, `:h diagnostic-defaults`, `:h default-mappings`).
- **Filetypes:** detection overrides go in `vim.filetype.add` and indentation
  overrides in the `FileType` autocmd at the top of `autocmds.lua`. Neovim's
  ftplugins already handle Python, Rust (4 spaces) and Go (tabs); only add
  entries that differ from them.
- **Plugin specs** go in the single `require("lazy").setup({...})` call in
  `plugins.lua`. Use lazy-loading triggers (`event`, `cmd`, `ft`, `keys`) when
  they work, but nvim-treesitter must not be lazy-loaded. nvim-tree and lualine
  load at startup.
- **nvim-treesitter is on its `main` branch.** The old `master`-style options
  (`ensure_installed`, `highlight = { enable = true }`, `indent`) do nothing
  there. Parsers are installed with `require("nvim-treesitter").install()`, and
  highlighting is started by a `FileType` autocmd calling `vim.treesitter.start()`.
- **Keymaps** belong in `keymaps.lua` and use `vim.keymap.set` with a
  `desc`. Pass functions directly instead of `":lua Foo()<CR>"` strings.
  - Use mode `"x"` (visual), not `"v"`. `"v"` also maps select mode, which
    breaks typing over snippet placeholders.
  - `<leader>c`, `<leader>d`, `<leader>x` (and `C`, `D`) are clipboard
    operators, and `<leader>t` opens a terminal. Never add mappings that
    start with these prefixes; they would shadow the operator or add a
    timeout delay.
  - LSP uses Neovim's default keymaps (`grr`, `gra`, `grn`, `gri`, `K`,
    `[d`, `]d`, `<C-w>d`…). Don't map plain `gr`, which shadows them.
- **LSP servers:** nvim-lspconfig only provides the server definitions.
  Call `vim.lsp.config("name", {...})` only when overriding something, and add
  the server to the single `vim.lsp.enable({...})` list. Don't reintroduce
  `require("lspconfig").<server>.setup{}`.
- **Colors:** custom highlight groups are set in `set_highlights()` in
  `autocmds.lua`, which re-runs on `ColorScheme`. Highlights set anywhere else
  are overwritten when the colorscheme loads.
- **Comments:** sparse, only where intent is non-obvious. Don't restate code.
- **Globals:** helpers in `functions.lua` are intentionally global so the user
  can call them via `:lua`. Keep this pattern for similar utilities, and keep
  internal state (`ide_split`) local.

## Branches

- **`main`** is the working branch. The Lua rewrite was merged into it.
- **`lua-rewrite`** is stale (behind `main`). Don't use it.
- Feature branches off `main` are fine; merges should be reviewed by the user.

## Commit & PR Guidelines

Match the existing log style:

- **Imperative, lowercase, short**, e.g. `optimize autocmds`,
  `add buffer clean up autocmd`, `fix f3 resize bug`.
- One focused change per commit when practical.
- No conventional-commits prefixes (`feat:`, `fix:`, …).
- **Do not push** unless the user asks.

## Gotchas

- **`todo_sync.lua` is dormant.** The `VimEnter` autocmd that activates it is
  commented out at the bottom of the file. If a change to that file is
  requested, also re-enable that autocmd; otherwise leave it alone. It has
  not been ported/tested properly (e.g. `timer_start` is given the name of a
  Lua global, which Vimscript can't call).
- **Auto-save is on.** A `CursorHold` autocmd runs `silent! wa` after
  `updatetime` (200ms) idle in normal mode, which also triggers conform's
  format-on-save. Anything hooked to `BufWritePre`/`BufWritePost` runs often.
- **Tabline (no ghost tabs):** terminals and nvim-tree must not appear in the
  lualine buffer tabline. Two pieces work together. (1) The `TermOpen`
  autocmd in `autocmds.lua` unlists terminal buffers (nvim-tree buffers are
  unlisted by the plugin). (2) lualine always marks the *current* buffer as
  active and appends a "ghost" tab when the current buffer is unlisted, so
  `plugins.lua` overrides `Buffer.is_current` to report the last-left file
  buffer instead. That buffer is tracked on `BufLeave`, not `BufEnter`,
  because `:terminal` buffers are still listed when `BufEnter` fires. lualine's
  `disabled_filetypes.tabline` and buffer `filter` options do **not** affect
  this; previous attempts with them failed (see `prompts/notes.md`).
- **Window colors** come from `winhighlight = "Normal:ActiveWindow,NormalNC:InactiveWindow"`
  (set globally in `options.lua`). nvim-tree uses its own `winhighlight`, so
  `NvimTreeNormal`/`NvimTreeNormalNC` are linked to the same groups. The
  colors switch to a purple tint on `FocusLost`.
- **Mouse:** `mouse = ""` plus DECSET 1007 (alternate scroll) disabled via
  `nvim_ui_send` on `UIEnter`, re-enabled on `VimLeavePre`. Without the latter,
  the scroll wheel keeps sending arrow keys to the terminal.
- **Clipboard** is unified with the system clipboard (`clipboard = "unnamedplus"`).
  Plain `x/c/C/d/D` use the black-hole register; the `<leader>` variants cut
  into `"+`. Keep both.
- **IDE splits** (F3 vertical, F4 traditional, F5 agent) are defined in the
  `ide_splits` table in `functions.lua`. Closing or switching a split deletes
  **all** terminal buffers. `SetIdeLayout()` restores proportions on
  `VimResized`.
- **`init.vim` no longer exists.** Don't recreate it.
