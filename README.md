# vim_config

A small Neovim configuration written in Lua.

- [lazy.nvim](https://github.com/folke/lazy.nvim) plugin management
- Built-in LSP (`vim.lsp.config`) for TypeScript, Svelte, Scala, Rust, Python and Go
- Tree-sitter highlighting, Telescope, nvim-tree, nvim-cmp, conform.nvim, lualine
- IDE splits on F3/F4/F5 (file tree + terminals)
- Auto-save, auto-reload, format on save

## Installation

```bash
curl -sSf 'https://raw.githubusercontent.com/golmman/vim_config/main/install.sh' | sh
```

Or copy the files manually:

```bash
mkdir -p ~/.config/nvim
cp -r init.lua lua ~/.config/nvim/
```

Start `nvim`: lazy.nvim installs itself, the plugins and the tree-sitter
parsers. Run `:checkhealth` afterwards.

## Requirements

- Neovim >= 0.12
- `git`, `curl`, `tar`, `make` and a C compiler
- [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md) >= 0.26.1 (builds the parsers; install via your package manager, not npm)
- [ripgrep](https://github.com/BurntSushi/ripgrep) (Telescope live grep)
- Optional: [fd](https://github.com/sharkdp/fd) (faster Telescope file search)
- Per language, as needed:
  - Language servers: `typescript-language-server`, `svelteserver`, `metals`, `rust-analyzer`, `pyright-langserver`, `gopls`
  - Formatters: `prettier`, `black`, `rustfmt`, `scalafmt`, `terraform`
  - Linters (`Alt-c`): `eslint`, `flake8`, `shellcheck`, `cargo clippy`, `terraform validate`

On macOS:

```bash
brew install neovim tree-sitter-cli ripgrep fd
```

## Key bindings

The leader key is `,`. All mappings have descriptions, so `:map <key>` or
`:Telescope keymaps` show what a key does.

| Keys | Action |
| --- | --- |
| `F3` / `F4` / `F5` | Toggle IDE split: vertical / traditional (terminal below) / agent (two terminals) |
| `,e` | Toggle file tree |
| `,t` / `,T` | Terminal in a vertical / horizontal split |
| `Ctrl-h/j/k/l` | Move between windows (also from insert and terminal mode) |
| `,=` `,-` `,>` `,<` | Resize window |
| `Alt-h` / `Alt-l` | Previous / next buffer |
| `Alt-p` / `Alt-o` | Delete current buffer / close hidden buffers |
| `,l` | List buffers and switch |
| `,ff` `,fg` `,fb` `,fh` | Telescope: files, grep, buffers, help |
| `x` `c` `C` `d` `D` | Delete without touching the clipboard |
| `,x` `,c` `,C` `,d` `,D` | Same, but cut into the clipboard |
| `Alt-,` / `Alt-.` | Shrink / expand selection |
| `Alt-f` / `Alt-c` | Format / lint the current file |
| `Alt-j` / `Alt-k` | Scroll with a static cursor |
| `Backspace` | Clear search highlights |
| `Enter` | Insert a blank line |
| `zz` | Toggle fold |
| `gd` / `gD` | Go to definition / declaration |
| `K`, `grr`, `gri`, `grn`, `gra`, `grt` | Hover, references, implementation, rename, code action, type definition (Neovim defaults) |
| `[d` / `]d`, `Ctrl-w d` | Previous / next diagnostic, show diagnostic (Neovim defaults) |
| `Alt-s` (insert) | Signature help |

## Structure

```
~/.config/nvim/
├── init.lua              # Entry point
└── lua/
    ├── options.lua       # Editor options
    ├── functions.lua     # Global helpers (IDE splits, buffer commands)
    ├── keymaps.lua       # All key bindings
    ├── plugins.lua       # Plugin specs and configuration
    ├── lsp.lua           # Language servers and diagnostics
    ├── autocmds.lua      # Autocommands and highlight colors
    └── todo_sync.lua     # Git sync for a todo repository (currently disabled)
```
