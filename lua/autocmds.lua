local autocmd = vim.api.nvim_create_autocmd

-- Filetypes
vim.filetype.add({
    extension = { vue = "html" },
    pattern = { [".*%."] = "sh" }, -- file names ending with a dot
})

autocmd("FileType", {
    pattern = {
        "bash", "hcl", "javascript", "json", "lua", "markdown", "sql",
        "terraform", "typescript", "typescriptreact", "vim", "yaml", "zsh",
    },
    callback = function()
        vim.opt_local.shiftwidth = 2
        vim.opt_local.softtabstop = 2
    end,
})

autocmd("FileType", {
    callback = function()
        vim.opt_local.formatoptions:remove({ "c", "o" }) -- no auto comment leaders
    end,
})

autocmd("FileType", {
    pattern = "help",
    callback = function()
        vim.opt_local.number = false
    end,
})

-- Keep terminals out of the buffer list (and therefore out of the tabline)
autocmd("TermOpen", {
    callback = function()
        vim.bo.buflisted = false
    end,
})

autocmd("VimResized", {
    callback = function()
        SetIdeLayout()
    end,
})

-- Colors. ActiveWindow/InactiveWindow are applied via 'winhighlight' (options.lua)
-- and get a dark purple tint while the terminal emulator is unfocused.
local function set_window_colors(focused)
    vim.api.nvim_set_hl(0, "ActiveWindow", { bg = focused and "#000000" or "#1a0d26" })
    vim.api.nvim_set_hl(0, "InactiveWindow", { bg = focused and "#333333" or "#3d2b4d" })
end

local function set_highlights()
    set_window_colors(true)
    vim.api.nvim_set_hl(0, "MatchParen", { bold = true, underline = true })
    vim.api.nvim_set_hl(0, "NvimTreeNormal", { link = "ActiveWindow" })
    vim.api.nvim_set_hl(0, "NvimTreeNormalNC", { link = "InactiveWindow" })
    vim.api.nvim_set_hl(0, "NvimTreeOpenedHL", { bg = "#4a3b0b" })
    vim.api.nvim_set_hl(0, "NvimTreeCursorLine", { bg = "#4a3b0b" })
end

set_highlights()
autocmd("ColorScheme", { callback = set_highlights })
autocmd({ "FocusGained", "FocusLost" }, {
    callback = function(args)
        set_window_colors(args.event == "FocusGained")
    end,
})

-- Cursorline only in the active window (nvim-tree keeps it to mark the selection)
autocmd("WinEnter", {
    callback = function()
        vim.wo.cursorline = true
    end,
})
autocmd("WinLeave", {
    callback = function()
        if vim.bo.filetype ~= "NvimTree" then
            vim.wo.cursorline = false
        end
    end,
})

-- Disable the terminal's alternate scroll mode (DECSET 1007) while Neovim runs,
-- otherwise the scroll wheel is sent as <Up>/<Down> despite mouse="".
autocmd("UIEnter", {
    callback = function()
        vim.api.nvim_ui_send("\27[?1007l")
    end,
})
autocmd("VimLeavePre", {
    callback = function()
        vim.api.nvim_ui_send("\27[?1007h")
    end,
})

-- Jump to the last edit position when opening a file
autocmd("BufReadPost", {
    callback = function(args)
        local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
        if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

-- Vim sometimes loses track of syntax highlighting (see also the "m" keymap)
autocmd("BufEnter", { command = "syntax sync fromstart" })

-- Reload files changed outside of Neovim (e.g. by git)
autocmd({ "FocusGained", "BufEnter" }, { command = "checktime" })

-- Auto-save
autocmd("CursorHold", { command = "silent! wa" })

-- When entering a buffer whose file has been deleted on disk, show the next
-- buffer instead and wipe the stale one. `file_on_disk` tells deleted files
-- apart from new files that simply haven't been saved yet.
local function remember_file_on_disk(buf)
    if vim.uv.fs_stat(vim.api.nvim_buf_get_name(buf)) then
        vim.b[buf].file_on_disk = true
    end
end

-- Buffers from the command line (`nvim a b c`) exist before this file runs
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    remember_file_on_disk(buf)
end

autocmd({ "BufAdd", "BufWritePost" }, {
    callback = function(args)
        remember_file_on_disk(args.buf)
    end,
})

autocmd("BufEnter", {
    callback = function(args)
        local buf = args.buf
        if vim.bo[buf].buftype ~= "" or vim.bo[buf].modified or not vim.b[buf].file_on_disk then return end
        if vim.uv.fs_stat(vim.api.nvim_buf_get_name(buf)) then return end

        -- Buffers can't be wiped while they are being entered
        vim.schedule(function()
            if not vim.api.nvim_buf_is_valid(buf) then return end
            for _, win in ipairs(vim.fn.win_findbuf(buf)) do
                vim.api.nvim_win_call(win, function()
                    vim.cmd("silent! bnext")
                    if vim.api.nvim_get_current_buf() == buf then
                        vim.cmd("enew")
                    end
                end)
            end
            vim.cmd("silent! bwipeout! " .. buf)
        end)
    end,
})
