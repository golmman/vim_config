-- nvim-tree replaces netrw
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.nvim_tree_width = 30

vim.g.markdown_folding = 1

-- UI
vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.signcolumn = "yes"
vim.opt.colorcolumn = "80"
vim.opt.cursorline = true
vim.opt.scrolloff = 2
vim.opt.title = true
vim.opt.titlestring = "nvim | %f"
vim.opt.list = true
vim.opt.listchars = { trail = "·", extends = ">", precedes = "<", tab = "▸ " }
vim.opt.concealcursor = "n"
vim.opt.showmatch = true
vim.opt.matchtime = 2
vim.opt.winhighlight = "Normal:ActiveWindow,NormalNC:InactiveWindow"

vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.smoothscroll = true

vim.opt.mouse = ""
vim.opt.clipboard = "unnamedplus"
vim.opt.completeopt = { "menuone", "noselect" }

-- Search
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true

-- Short updatetime drives the CursorHold auto-save in autocmds.lua
vim.opt.updatetime = 200
vim.opt.swapfile = false

-- Folding: zo/zc to open/close, zz to toggle
vim.opt.foldmethod = "indent"
vim.opt.foldlevelstart = 20

vim.opt.splitbelow = true
vim.opt.splitright = true

-- Indentation (per-filetype overrides live in autocmds.lua)
vim.opt.expandtab = true
vim.opt.shiftwidth = 0
vim.opt.softtabstop = 4
vim.opt.tabstop = 4
