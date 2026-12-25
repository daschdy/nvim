vim.g.mapleader        = " "

-- options
vim.opt.number         = true
vim.opt.relativenumber = true
vim.opt.tabstop        = 4
vim.opt.shiftwidth     = 4
vim.opt.expandtab      = true

vim.opt.ignorecase     = true
vim.opt.smartcase      = true

vim.opt.wrap           = false
vim.opt.cursorline     = false
vim.opt.winborder      = "rounded"

vim.opt.signcolumn     = "yes"
vim.opt.undofile       = true
vim.opt.updatetime     = 250
vim.opt.scrolloff      = 8
vim.opt.splitright     = true
vim.opt.splitbelow     = true

vim.opt.completeopt:append({ "menuone", "noselect", "popup" })

-- plugins
vim.pack.add({
    { src = "https://github.com/neovim/nvim-lspconfig" },
    { src = "https://github.com/nvim-mini/mini.icons" },
    { src = "https://github.com/nvim-mini/mini.pick" },
    { src = "https://github.com/nvim-mini/mini.extra" },
    { src = "https://github.com/nvim-mini/mini.align" },
    { src = "https://github.com/lewis6991/gitsigns.nvim" },
    { src = "https://github.com/mason-org/mason.nvim" },
    { src = "https://github.com/bjarneo/pixel.nvim" },
})

-- local plugin in development: Apple Notes as Markdown (:AppleNotes)
vim.opt.rtp:prepend(vim.fn.expand("~/Developer/my_plugins/apple-notes.nvim"))

-- appearance
vim.opt.termguicolors = true
vim.cmd.colorscheme("pixel")
for _, g in ipairs({ "Normal", "NormalNC", "NormalFloat", "SignColumn", "EndOfBuffer" }) do
    vim.api.nvim_set_hl(0, g, { bg = "none" })
end
-- vim.o.list = true
-- vim.o.list = true vim.o.listchars = "tab:» ,lead:•,trail:•"

-- background of the message/LSP progress box
vim.api.nvim_set_hl(0, "MsgBox", { bg = "#2c2e33" })
vim.api.nvim_set_hl(0, "MsgBoxBorder", { fg = "#6c7086", bg = "#2c2e33" })
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("my.msg-window", { clear = true }),
    pattern = "msg",
    callback = function()
        vim.opt_local.winhighlight:append({ NormalFloat = "MsgBox", FloatBorder = "MsgBoxBorder" })
    end,
})

-- notification: built-in ui2 (experimental) replaces the message area/cmdline
require("vim._core.ui2").enable({
    msg = {
        -- ephemeral floating window for messages and progress, like fidget
        targets = { default = "msg" },
    },
})

-- highlighting (parsers + queries live in ~/.local/share/nvim/site/{parser,queries})
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("my.treesitter", { clear = true }),
    callback = function(args)
        pcall(vim.treesitter.start, args.buf)
    end,
})

-- highlight when yanking
vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight when yanking (copying) text",
    group = vim.api.nvim_create_augroup("my.highlight-yank", { clear = true }),
    callback = function()
        vim.hl.hl_op()
    end,
})

-- lsp
vim.lsp.config("lua_ls", {
    settings = {
        Lua = {
            runtime = { version = "LuaJIT" },
            workspace = {
                checkThirdParty = false,
                library = { vim.env.VIMRUNTIME },
            },
        },
    }
})

require("mason").setup()

vim.diagnostic.config({ virtual_text = true })

vim.lsp.enable({ "lua_ls", "pyright", "ruff", "clangd", "ts_ls" })

-- completion: built-in as-you-type completion; "o" asks the LSP via omnifunc
vim.o.autocomplete = true
vim.opt.complete:prepend("o")

vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("my.lsp", { clear = true }),
    callback = function(args)
        local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
        if client.name == "ruff" then
            -- pyright provides hover for Python; avoid a second hover result
            client.server_capabilities.hoverProvider = false
        end
        if client:supports_method("textDocument/completion") then
            -- no autotrigger: 'autocomplete' opens the menu; this handles snippets/edits on accept
            vim.lsp.completion.enable(true, client.id, args.buf)
        end
    end,
})

-- show LSP progress (e.g. lua_ls indexing) as native progress messages
vim.api.nvim_create_autocmd("LspProgress", {
    group = vim.api.nvim_create_augroup("my.lsp-progress", { clear = true }),
    callback = function(ev)
        local value = ev.data.params.value
        vim.api.nvim_echo({ { value.message or "done" } }, false, {
            id = "lsp." .. ev.data.params.token,
            kind = "progress",
            source = "vim.lsp",
            title = value.title,
            status = value.kind ~= "end" and "running" or "success",
            percent = value.percentage,
        })
    end,
})

-- git
require("gitsigns").setup({
    signs = {
        add = { text = "+" },
        change = { text = "~" },
        delete = { text = "_" },
        topdelete = { text = "‾" },
        changedelete = { text = "~" },
    },
})

-- picker
require("mini.icons").setup()
local pick = require("mini.pick")
pick.setup({
    window = {
        -- full-width bottom panel, similar to telescope's ivy theme
        config = function()
            return { width = vim.o.columns, height = math.floor(vim.o.lines * 0.4) }
        end,
    },
})
-- use the picker for vim.ui.select prompts (e.g. code actions)
vim.ui.select = pick.ui_select
local extra = require("mini.extra")
extra.setup()

-- align Text
require("mini.align").setup()

-- keymaps: general
vim.keymap.set("n", "<leader>r", "<cmd>source %<CR>")
vim.keymap.set("n", "<leader>R", "<cmd>restart<CR>")
vim.keymap.set("n", "<leader>up", "<cmd>packupdate<CR>")
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- keymaps: system clipboard
vim.keymap.set({ "n", "v" }, "<leader>y", '"+y')
vim.keymap.set("n", "<leader>yy", '"+yy')
vim.keymap.set({ "n", "v" }, "<leader>x", '"+d')
vim.keymap.set("n", "<leader>xx", '"+dd')

-- keymaps: apple notes (save with :w, force with :w!)
vim.keymap.set("n", "<leader>nf", "<cmd>AppleNotes<CR>", { desc = "Find Apple note" })
vim.keymap.set("n", "<leader>nn", "<cmd>AppleNotes new<CR>", { desc = "New Apple note" })
vim.keymap.set("n", "<leader>nr", function()
    -- only in note buffers: :e! elsewhere would silently discard changes to files
    if not vim.b.apple_notes then
        return vim.notify("not an Apple Notes buffer", vim.log.levels.WARN)
    end
    vim.cmd("edit!")
end, { desc = "Reload Apple note" })

-- keymaps: files and buffers
vim.keymap.set("n", "<leader>f", function()
    pick.builtin.cli({ command = { "rg", "--files", "--hidden", "-g", "!.git" } }, {
        source = {
            name = "Files",
            show = function(buf, items, query)
                pick.default_show(buf, items, query, { show_icons = true })
            end,
        },
    })
end, { desc = "Find files" })
vim.keymap.set("n", "<leader>sg", pick.builtin.grep_live, { desc = "Live grep" })
vim.keymap.set("n", "<leader>sh", pick.builtin.help, { desc = "Search help" })
vim.keymap.set("n", "<leader>so", extra.pickers.oldfiles, { desc = "Recent files" })
vim.keymap.set("n", "<leader>sd", extra.pickers.diagnostic, { desc = "Diagnostics" })
vim.keymap.set("n", "<leader>ss", function()
    extra.pickers.lsp({ scope = "document_symbol" })
end, { desc = "Document symbols" })
vim.keymap.set("n", "<leader>sk", extra.pickers.keymaps, { desc = "Keymaps" })
vim.keymap.set("n", "<leader>bb", pick.builtin.buffers, { desc = "List buffers" })
-- built-in "dir" browser (read-only; netrw is no longer loaded by default)
vim.keymap.set("n", "<leader>e", "<cmd>edit %:p:h<CR>", { desc = "Browse file's directory" })
vim.keymap.set("n", "-", "<Plug>(nvim-dir-up)", { desc = "Open parent directory" })

-- close every saved file buffer except the current one, keeping unsaved ones open
-- (acwrite: buffers saved by a plugin instead of to disk, e.g. Apple Notes)
vim.keymap.set("n", "<leader>bd", function()
    local current = vim.api.nvim_get_current_buf()
    local closed = 0
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        local bt = vim.bo[buf].buftype
        if buf ~= current and vim.bo[buf].buflisted and (bt == "" or bt == "acwrite") and not vim.bo[buf].modified then
            if pcall(vim.api.nvim_buf_delete, buf, {}) then
                closed = closed + 1
            end
        end
    end
    vim.notify(("Closed %d saved buffer(s)"):format(closed))
end, { desc = "Close saved buffers" })

-- keymaps: windows
vim.keymap.set("n", "<leader>bh", "<C-w>h", { desc = "Move to left window" })
vim.keymap.set("n", "<leader>bj", "<C-w>j", { desc = "Move to below window" })
vim.keymap.set("n", "<leader>bk", "<C-w>k", { desc = "Move to above window" })
vim.keymap.set("n", "<leader>bl", "<C-w>l", { desc = "Move to right window" })

-- keymaps: lsp and diagnostics
vim.keymap.set("n", "<leader>gd", vim.lsp.buf.definition)
vim.keymap.set("n", "<leader>gr", function()
    extra.pickers.lsp({ scope = "references" })
end, { desc = "References" })
vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action)
vim.keymap.set("n", "<leader>cr", vim.lsp.buf.rename)
vim.keymap.set("n", "<leader>cf", vim.lsp.buf.format)
vim.keymap.set("n", "<leader>dn", function()
    vim.diagnostic.jump({ count = 1, float = true })
end)
vim.keymap.set("n", "<leader>dp", function()
    vim.diagnostic.jump({ count = -1, float = true })
end)
vim.keymap.set("n", "<leader>df", vim.diagnostic.open_float)
vim.keymap.set("n", "<leader>dl", vim.diagnostic.setloclist)

