-- Server defaults come from nvim-lspconfig; only overrides are listed here.
-- Keymaps: see the LSP section in keymaps.lua.

vim.diagnostic.config({
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = "✖",
            [vim.diagnostic.severity.WARN] = "⚠",
            [vim.diagnostic.severity.INFO] = "ℹ",
            [vim.diagnostic.severity.HINT] = "💡",
        },
    },
    -- Show the diagnostic in a float after jumping with [d / ]d
    jump = {
        on_jump = function(diagnostic, bufnr)
            if diagnostic then
                vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
            end
        end,
    },
})

vim.lsp.config("ts_ls", {
    init_options = {
        preferences = { importModuleSpecifierPreference = "non-relative" },
    },
})

vim.lsp.config("rust_analyzer", {
    settings = {
        ["rust-analyzer"] = {
            check = { command = "clippy" },
        },
    },
})

vim.lsp.config("pyright", {
    settings = {
        python = { analysis = { typeCheckingMode = "off" } },
    },
})

vim.lsp.config("gopls", {
    settings = {
        gopls = { staticcheck = true, gofumpt = true, usePlaceholders = true },
    },
})

vim.lsp.enable({ "ts_ls", "svelte", "metals", "rust_analyzer", "pyright", "gopls" })
