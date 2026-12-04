-- Global helpers, called from keymaps.lua and autocmds.lua (and usable via :lua)

-- IDE splits: nvim-tree on the left, the code window in the middle and
-- terminal(s) as defined below. Toggled with F3/F4/F5.
local ide_split = nil

local function open_terminal(split_cmd)
    vim.cmd(split_cmd)
    vim.cmd.terminal("bash")
end

local ide_splits = {
    vertical = function()
        open_terminal("vsplit")
    end,
    traditional = function()
        open_terminal("below 15split")
    end,
    agent = function()
        open_terminal("vsplit")
        open_terminal("split")
    end,
}

-- Restore the split proportions, e.g. after the terminal emulator was resized
function SetIdeLayout()
    if not ide_split then
        return
    end
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.bo[buf].filetype == "NvimTree" then
            vim.wo[win].winfixwidth = true
            vim.api.nvim_win_set_width(win, vim.g.nvim_tree_width)
        elseif ide_split == "traditional" and vim.bo[buf].buftype == "terminal" then
            vim.api.nvim_win_set_height(win, 15)
        end
    end
    if ide_split ~= "traditional" then
        vim.cmd("wincmd =")
    end
end

local function open_ide(split)
    vim.opt.titlestring = "nvim | " .. vim.fn.fnamemodify(vim.fn.getcwd(), ":t") .. "/"
    vim.cmd("NvimTreeOpen")
    vim.cmd("wincmd p")
    local code_win = vim.api.nvim_get_current_win()
    ide_splits[split]()
    vim.api.nvim_set_current_win(code_win)
    SetIdeLayout()
end

local function close_ide()
    vim.opt.titlestring = "nvim | %f"
    vim.cmd("NvimTreeClose")
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.bo[buf].buftype == "terminal" then
            vim.api.nvim_buf_delete(buf, { force = true })
        end
    end
end

-- Switching from one split to another closes the old one first
function ToggleIde(split)
    if ide_split then
        close_ide()
    end
    ide_split = ide_split ~= split and split or nil
    if ide_split then
        open_ide(ide_split)
    end
end

function ToggleModifiable()
    vim.bo.modifiable = not vim.bo.modifiable
end

function DeleteCurrentBuffer()
    local buf = vim.api.nvim_get_current_buf()
    vim.cmd.bnext()
    vim.cmd.bdelete(buf)
end

function CloseHiddenBuffers()
    for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
        if info.hidden == 1 then
            vim.cmd("silent! bwipeout " .. info.bufnr)
        end
    end
end
