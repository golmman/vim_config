local M = {}
local map = vim.keymap.set

vim.g.mapleader = ","

-- Windows
map("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Move to bottom window" })
map("n", "<C-k>", "<C-w>k", { desc = "Move to top window" })
map("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })
map("i", "<C-h>", "<Esc><C-w>h", { desc = "Move to left window" })
map("i", "<C-j>", "<Esc><C-w>j", { desc = "Move to bottom window" })
map("i", "<C-k>", "<Esc><C-w>k", { desc = "Move to top window" })
map("i", "<C-l>", "<Esc><C-w>l", { desc = "Move to right window" })
map("n", "<leader>=", "<cmd>resize +5<CR>", { desc = "Increase window height" })
map("n", "<leader>-", "<cmd>resize -5<CR>", { desc = "Decrease window height" })
map("n", "<leader>>", "<cmd>vertical resize +5<CR>", { desc = "Increase window width" })
map("n", "<leader><", "<cmd>vertical resize -5<CR>", { desc = "Decrease window width" })
map("n", "<leader>sv", "<cmd>vsplit<CR>", { desc = "Vertical split" })
map("n", "<leader>sh", "<cmd>split<CR>", { desc = "Horizontal split" })

-- IDE splits (see functions.lua)
map("n", "<F3>", function() ToggleIde("vertical") end, { desc = "Toggle vertical IDE split" })
map("n", "<F4>", function() ToggleIde("traditional") end, { desc = "Toggle traditional IDE split" })
map("n", "<F5>", function() ToggleIde("agent") end, { desc = "Toggle agent IDE split" })
map("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle file explorer" })

-- Terminal
map("n", "<leader>t", "<cmd>vsplit term://bash<CR>", { desc = "Vertical terminal" })
map("n", "<leader>T", "<cmd>split term://bash<CR>", { desc = "Horizontal terminal" })
map("t", "<C-h>", "<C-\\><C-N><C-w>h", { desc = "Move to left window" })
map("t", "<C-j>", "<C-\\><C-N><C-w>j", { desc = "Move to bottom window" })
map("t", "<C-k>", "<C-\\><C-N><C-w>k", { desc = "Move to top window" })
map("t", "<C-l>", "<C-\\><C-N><C-w>l", { desc = "Move to right window" })
map("t", "<C-[>", "<C-\\><C-N>", { desc = "Exit terminal mode" })
map("t", "<Esc>", "<C-\\><C-N>", { desc = "Exit terminal mode" })
map("t", "<A-k>", "<Up>", { desc = "History up" })
map("t", "<A-j>", "<Down>", { desc = "History down" })

-- Buffers (<A-h>/<A-l> only cycle from file buffers, not nvim-tree or terminals)
map("n", "<A-h>", function()
    if vim.bo.buflisted then vim.cmd.bprevious() end
end, { desc = "Previous buffer" })
map("n", "<A-l>", function()
    if vim.bo.buflisted then vim.cmd.bnext() end
end, { desc = "Next buffer" })
map("n", "<A-p>", DeleteCurrentBuffer, { desc = "Delete current buffer" })
map("n", "<A-o>", CloseHiddenBuffers, { desc = "Close hidden buffers" })
map("n", "<A-space>", ToggleModifiable, { desc = "Toggle modifiable" })
map("n", "<leader>l", ":ls<CR>:b ", { desc = "List and switch buffer" })
map("n", "<leader>QQ", "<cmd>qa<CR>", { desc = "Quit all" })

-- Delete without yanking; <leader> variants cut into the system clipboard
for _, key in ipairs({ "x", "c", "C", "d", "D" }) do
    map({ "n", "x" }, key, '"_' .. key, { desc = "Delete (no register)" })
    map({ "n", "x" }, "<leader>" .. key, '"+' .. key, { desc = "Cut to clipboard" })
end
map("x", "p", "pgvy", { desc = "Paste (keep register)" })

-- Movement
map({ "n", "x" }, "j", "v:count ? 'j' : 'gj'", { expr = true, desc = "Down (wrapped lines)" })
map({ "n", "x" }, "k", "v:count ? 'k' : 'gk'", { expr = true, desc = "Up (wrapped lines)" })
map("n", "0", "^", { desc = "First non-blank" })
map("n", "$", "g_", { desc = "Last non-blank" })
map("n", "<A-j>", "Mj<C-e>", { desc = "Scroll down (cursor static)" })
map("n", "<A-k>", "Mk<C-y>", { desc = "Scroll up (cursor static)" })
map("c", "<C-p>", "<Up>", { desc = "History up" })
map("c", "<C-n>", "<Down>", { desc = "History down" })
map("i", "<C-a>", "<Home>", { desc = "Start of line" })
map("i", "<C-e>", "<End>", { desc = "End of line" })

-- Editing
map("n", "<Enter>", "o<Esc>", { desc = "Insert blank line" })
map("n", "<BS>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })
map("n", "zz", "za", { desc = "Toggle fold" })
map("n", "m", "<cmd>syntax sync fromstart<CR>", { desc = "Refresh syntax" })
map("n", "<A-f>", function()
    require("conform").format({ lsp_format = "fallback" })
end, { desc = "Format file" })

local linters = {
    javascript = "cd %:h; npx eslint %:t",
    python = "cd %:h; python3 -m flake8 %:t",
    rust = "cargo clippy -- -W clippy::all",
    sh = "shellcheck %",
    terraform = "cd %:h; terraform validate -no-color",
}
map("n", "<A-c>", function()
    local cmd = linters[vim.bo.filetype]
    if cmd then vim.cmd("!" .. cmd) end
end, { desc = "Run linter" })

-- Telescope
map("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { desc = "Find files" })
map("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { desc = "Live grep" })
map("n", "<leader>fb", "<cmd>Telescope buffers<CR>", { desc = "Buffers" })
map("n", "<leader>fh", "<cmd>Telescope help_tags<CR>", { desc = "Help tags" })

-- LSP: Neovim's defaults cover the rest (K, gra, grn, grr, gri, grt, [d, ]d, <C-w>d, i_<C-s>)
map("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
map("n", "gD", vim.lsp.buf.declaration, { desc = "Go to declaration" })
map("i", "<A-s>", vim.lsp.buf.signature_help, { desc = "Signature help" })
map("n", "<leader>ql", vim.diagnostic.setloclist, { desc = "Diagnostics to location list" })

-- Plugin keymaps, consumed by plugins.lua

M.expand_region = {
    { "<A-,>", "<Plug>(expand_region_shrink)", mode = { "n", "x" }, desc = "Shrink selection" },
    { "<A-.>", "<Plug>(expand_region_expand)", mode = { "n", "x" }, desc = "Expand selection" },
}

M.cmp_mapping = function(cmp)
    local function if_visible(action)
        return cmp.mapping(function(fallback)
            if cmp.visible() then action() else fallback() end
        end, { "i", "s" })
    end
    return cmp.mapping.preset.insert({
        -- Only confirm an explicitly selected item; otherwise <CR> is a newline
        ["<CR>"] = cmp.mapping(function(fallback)
            if cmp.visible() and cmp.get_active_entry() then
                cmp.confirm({ select = false })
            else
                fallback()
            end
        end, { "i", "s" }),
        ["<Tab>"] = if_visible(cmp.select_next_item),
        ["<S-Tab>"] = if_visible(cmp.select_prev_item),
        ["<C-b>"] = cmp.mapping.scroll_docs(-4),
        ["<C-f>"] = cmp.mapping.scroll_docs(4),
    })
end

-- Open files without leaving the tree
M.nvim_tree_on_attach = function(api, bufnr)
    api.config.mappings.default_on_attach(bufnr)
    local function open_and_stay()
        api.node.open.edit()
        api.tree.focus()
    end
    local opts = { buffer = bufnr, nowait = true, desc = "Open and stay in tree" }
    map("n", "<CR>", open_and_stay, opts)
    map("n", "o", open_and_stay, opts)
end

return M
