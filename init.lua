-- General
vim.g.mapleader = " "

-- Options
vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = "yes"
vim.o.winborder = "rounded"
vim.o.fillchars = "eob: "
vim.o.showmode = false
vim.o.scrolloff = 8
vim.o.splitright = true
vim.o.splitbelow = true

vim.o.expandtab = true
vim.o.tabstop = 4
vim.o.shiftwidth = 4

vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.clipboard = "unnamedplus"
vim.o.undofile = true

-- Keymaps
vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]])

-- Plugins
vim.pack.add({
    "https://github.com/navarasu/onedark.nvim",
    "https://github.com/nvim-tree/nvim-web-devicons",
    "https://github.com/nvim-treesitter/nvim-treesitter",
    "https://github.com/nvim-lualine/lualine.nvim",
    "https://github.com/lewis6991/gitsigns.nvim",
    "https://github.com/folke/snacks.nvim",
    "https://github.com/neovim/nvim-lspconfig",
    "https://github.com/rachartier/tiny-inline-diagnostic.nvim",
    "https://github.com/saghen/blink.lib",
    "https://github.com/saghen/blink.cmp",
    "https://github.com/xzbdmw/colorful-menu.nvim",
    "https://github.com/windwp/nvim-autopairs",
    "https://codeberg.org/andyg/leap.nvim",
    "https://github.com/stevearc/conform.nvim",
    "https://github.com/linux-cultist/venv-selector.nvim",
})

-- Theme
require("onedark").setup({
    style = "darker",
    transparent = true,
    highlights = {
        NormalFloat = { bg = "none" },
        FloatBorder = { bg = "none" },
        Pmenu = { bg = "none" },
        GitSignsAddPreview = { bg = "#022800" },
        GitSignsDeletePreview = { bg = "#3d0100" },
        GitSignsAddInline = { bg = "#2f7a40" },
        GitSignsDeleteInline = { bg = "#8a3a48" },
    },
})
require("onedark").load()

-- Git diff counts for the status line, read live from gitsigns
local function gitsigns_diff()
    local gs = vim.b.gitsigns_status_dict
    if gs then
        return { added = gs.added, modified = gs.changed, removed = gs.removed }
    end
end

-- Status line
require("lualine").setup({
    options = {
        section_separators = "",
        component_separators = "",
    },
    sections = {
        lualine_b = { "branch" },
        lualine_c = { { "filename", path = 1 }, { "diff", source = gitsigns_diff } },
        lualine_x = { "diagnostics", "lsp_status" },
        lualine_z = {},
    },
    inactive_sections = { lualine_x = {} },
})

-- Git signs
local gitsigns = require("gitsigns")
gitsigns.setup({
    diff_opts = { internal = false },
    signs = { changedelete = { text = "┃" } },
})

vim.keymap.set("n", "<leader>hn", function()
    gitsigns.nav_hunk("next")
end)
vim.keymap.set("n", "<leader>hp", function()
    gitsigns.nav_hunk("prev")
end)
vim.keymap.set("n", "<leader>hd", gitsigns.preview_hunk)
vim.keymap.set("n", "<leader>hu", gitsigns.reset_hunk)
vim.keymap.set("n", "<leader>hb", function()
    gitsigns.blame_line({ full = true })
end)

-- Snacks: picker, file explorer and lazygit
local snacks = require("snacks")
local icon = snacks.util.icon
snacks.util.icon = function(name, category, opts)
    return icon(category == "file" and vim.fs.basename(name) or name, category, opts)
end

snacks.setup({
    explorer = { enabled = true },
    lazygit = { enabled = true },
    picker = {
        enabled = true,
        sources = {
            explorer = { hidden = true, layout = { hidden = { "input" } } },
            files = { hidden = true },
        },
    },
    styles = { lazygit = { border = true } },
})

vim.keymap.set("n", "<leader>fe", snacks.explorer.open)
vim.keymap.set("n", "<leader>ff", snacks.picker.files)
vim.keymap.set("n", "<leader>fg", snacks.picker.grep)
vim.keymap.set("n", "<leader>fb", snacks.picker.buffers)
vim.keymap.set("n", "<leader>fd", snacks.picker.diagnostics)
vim.keymap.set("n", "gd", snacks.picker.lsp_definitions)
vim.keymap.set("n", "<leader>lg", snacks.lazygit.open)

-- LSP
vim.lsp.config("lua_ls", {
    settings = {
        Lua = {
            diagnostics = { globals = { "vim" } },
        },
    },
})

vim.lsp.enable({
    "lua_ls",
    "rust_analyzer",
    "pyright",
    "clangd",
    "ts_ls",
    "bashls",
})

-- Python venv selector
require("venv-selector").setup()
vim.keymap.set("n", "<leader>pv", "<cmd>VenvSelect<CR>")

-- The cached venv loads before pyright starts, so pass it on attach
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        local python = require("venv-selector").python()
        if python and client.settings and client.settings.python then
            client.settings.python.pythonPath = python
            client:notify("workspace/didChangeConfiguration", { settings = client.settings })
        end
    end,
})

-- Diagnostics
vim.diagnostic.config({
    virtual_text = false,
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = "●",
            [vim.diagnostic.severity.WARN] = "●",
            [vim.diagnostic.severity.INFO] = "●",
            [vim.diagnostic.severity.HINT] = "●",
        },
    },
})

require("tiny-inline-diagnostic").setup({ hi = { background = "Normal" } })

vim.keymap.set("n", "<leader>dn", function()
    vim.diagnostic.jump({ count = 1 })
end)
vim.keymap.set("n", "<leader>dp", function()
    vim.diagnostic.jump({ count = -1 })
end)

-- Completion
local cmp = require("blink.cmp")
local colorful_menu = require("colorful-menu")
cmp.build():pwait()

cmp.setup({
    keymap = {
        ["<CR>"] = { "accept", "fallback" },
        ["<Tab>"] = { "select_next", "fallback" },
        ["<S-Tab>"] = { "select_prev", "fallback" },
        ["<Esc>"] = { "cancel", "fallback" },
    },
    completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
        menu = {
            draw = {
                columns = { { "kind_icon" }, { "label", gap = 1 } },
                components = {
                    label = {
                        text = colorful_menu.blink_components_text,
                        highlight = colorful_menu.blink_components_highlight,
                    },
                },
            },
        },
    },
    signature = { enabled = true },
    sources = {
        default = { "lsp", "path", "snippets", "buffer" },
    },
})

-- Auto pairs
require("nvim-autopairs").setup()

-- Leap
vim.keymap.set({ "n", "x", "o" }, "s", "<Plug>(leap)")
vim.keymap.set("n", "S", "<Plug>(leap-from-window)")

-- Format
require("conform").setup({
    default_format_opts = { lsp_format = "fallback" },
    formatters_by_ft = {
        python = { "ruff_format" },
        javascript = { "prettier" },
        typescript = { "prettier" },
        html = { "prettier" },
    },
})

vim.keymap.set("n", "<leader>fm", require("conform").format)

-- Treesitter
require("nvim-treesitter").install({
    "rust",
    "lua",
    "python",
    "c",
    "cpp",
    "bash",
    "typescript",
    "javascript",
    "html",
})

vim.api.nvim_create_autocmd("FileType", {
    callback = function()
        pcall(vim.treesitter.start)
    end,
})
