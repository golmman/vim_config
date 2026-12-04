local keys = require("keymaps")

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    vim.fn.system({
        "git", "clone", "--filter=blob:none", "--branch=stable",
        "https://github.com/folke/lazy.nvim.git", lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    {
        "joshdick/onedark.vim",
        priority = 1000,
        config = function()
            vim.cmd.colorscheme("onedark")
        end,
    },

    -- Server definitions for vim.lsp.enable() in lsp.lua
    "neovim/nvim-lspconfig",

    {
        "nvim-treesitter/nvim-treesitter",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            -- Parsers for c, lua, markdown, query, vim and vimdoc ship with Neovim
            require("nvim-treesitter").install({
                "bash", "css", "dockerfile", "go", "graphql", "hcl", "html", "hurl",
                "javascript", "json", "python", "rust", "scala", "svelte", "terraform",
                "toml", "tsx", "typescript", "yaml",
            })
            -- Highlight every filetype that has a parser, except for large files
            vim.api.nvim_create_autocmd("FileType", {
                callback = function(args)
                    local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(args.buf))
                    if not (stat and stat.size > 100 * 1024) then
                        pcall(vim.treesitter.start, args.buf)
                    end
                end,
            })
        end,
    },

    {
        "nvim-telescope/telescope.nvim",
        cmd = "Telescope",
        dependencies = {
            "nvim-lua/plenary.nvim",
            { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
        },
        config = function()
            require("telescope").setup({
                defaults = {
                    sorting_strategy = "ascending",
                    path_display = { shorten = { len = 1 } },
                },
            })
            require("telescope").load_extension("fzf")
        end,
    },

    {
        "hrsh7th/nvim-cmp",
        event = { "InsertEnter", "CmdlineEnter" },
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
            "hrsh7th/cmp-cmdline",
        },
        config = function()
            local cmp = require("cmp")
            -- \k matches umlauts too, the default pattern does not
            local buffer_source = { name = "buffer", option = { keyword_pattern = [[\k\+]] } }

            cmp.setup({
                mapping = keys.cmp_mapping(cmp),
                sources = { { name = "nvim_lsp" }, buffer_source, { name = "path" } },
            })
            cmp.setup.cmdline({ "/", "?" }, {
                mapping = cmp.mapping.preset.cmdline(),
                sources = { buffer_source },
            })
            cmp.setup.cmdline(":", {
                mapping = cmp.mapping.preset.cmdline(),
                sources = { { name = "path" }, { name = "cmdline" } },
            })
        end,
    },

    {
        "nvim-tree/nvim-tree.lua",
        version = "*",
        lazy = false,
        config = function()
            local api = require("nvim-tree.api")

            -- Natural sort ("file2" before "file10"), directories first
            local function natural_key(name)
                return name:lower():gsub("%d+", function(digits)
                    return ("0"):rep(20 - #digits) .. digits
                end)
            end

            require("nvim-tree").setup({
                on_attach = function(bufnr)
                    keys.nvim_tree_on_attach(api, bufnr)
                end,
                sort = {
                    sorter = function(nodes)
                        table.sort(nodes, function(a, b)
                            if (a.type == "directory") ~= (b.type == "directory") then
                                return a.type == "directory"
                            end
                            return natural_key(a.name) < natural_key(b.name)
                        end)
                    end,
                },
                view = { width = vim.g.nvim_tree_width },
                renderer = {
                    group_empty = true,
                    add_trailing = true,
                    highlight_opened_files = "all",
                    icons = { show = { file = false, folder = false, folder_arrow = false, git = false } },
                },
                actions = {
                    open_file = {
                        resize_window = false,
                        window_picker = { enable = false },
                    },
                },
                hijack_directories = { enable = false },
                update_focused_file = { enable = true },
                git = { ignore = false },
            })
        end,
    },

    {
        "terryma/vim-expand-region",
        keys = keys.expand_region,
        init = function()
            -- 1 = expand recursively; "iw" is 0 because it would also select braces
            vim.g.expand_region_text_objects = {
                iw = 0,
                ["i'"] = 1, ['i"'] = 1, ["i`"] = 1, ["i>"] = 1, ["i]"] = 1, ["i}"] = 1, ["i)"] = 1, it = 1,
                ["a'"] = 1, ['a"'] = 1, ["a`"] = 1, ["a>"] = 1, ["a]"] = 1, ["a}"] = 1, ["a)"] = 1, at = 1,
            }
        end,
    },

    {
        "stevearc/conform.nvim",
        event = "BufWritePre",
        cmd = "ConformInfo",
        opts = {
            format_on_save = { lsp_format = "fallback" },
            formatters_by_ft = {
                css = { "prettier" },
                html = { "prettier" },
                javascript = { "prettier" },
                json = { "prettier" },
                markdown = { "prettier" },
                python = { "black" },
                rust = { "rustfmt" },
                scala = { "scalafmt" },
                svelte = { "prettier" },
                terraform = { "terraform_fmt" },
                typescript = { "prettier" },
                yaml = { "prettier" },
            },
        },
    },

    {
        "nvim-lualine/lualine.nvim",
        config = function()
            -- lualine always highlights the current buffer in the tabline and
            -- appends a "ghost" tab if it is unlisted (terminal, nvim-tree).
            -- Highlight the last focused file buffer instead.
            local last_file_buf = vim.api.nvim_get_current_buf()
            vim.api.nvim_create_autocmd("BufLeave", {
                callback = function(args)
                    if vim.bo[args.buf].buflisted then
                        last_file_buf = args.buf
                    end
                end,
            })
            require("lualine.components.buffers.buffer").is_current = function(self)
                local current = vim.api.nvim_get_current_buf()
                return self.bufnr == (vim.bo[current].buflisted and current or last_file_buf)
            end

            -- Prefix the parent directory when two buffers share a file name
            local function disambiguate(name, context)
                local count = 0
                for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
                    if vim.fn.fnamemodify(info.name, ":t") == name then
                        count = count + 1
                    end
                end
                local parent = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(context.bufnr), ":h:t")
                if count < 2 or parent == "" or parent == "." then
                    return name
                end
                return parent .. "/" .. name
            end

            require("lualine").setup({
                options = {
                    icons_enabled = false,
                    theme = "onedark",
                    component_separators = "",
                    section_separators = "",
                    globalstatus = true,
                    ignore_focus = { "NvimTree" },
                },
                sections = {
                    lualine_c = { { "filename", path = 1 } },
                },
                tabline = {
                    lualine_a = { {
                        "buffers",
                        mode = 2,
                        max_length = function() return vim.o.columns end,
                        fmt = disambiguate,
                        buffers_color = {
                            active = "lualine_b_normal",
                            inactive = "lualine_b_inactive",
                        },
                        symbols = { modified = " +", alternate_file = "", directory = "" },
                    } },
                    lualine_z = { "tabs" },
                },
            })
        end,
    },

    { "golmman/hurl_vim", ft = "hurl" },
}, {
    change_detection = { notify = false },
    install = { colorscheme = { "onedark" } },
})
