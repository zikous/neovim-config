-- Options
vim.g.mapleader = " "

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
-- stops the extra cursors that flash while moving
vim.o.termsync = false

vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]])

-- Plugins
vim.pack.add({
    -- Appearance
    "https://github.com/navarasu/onedark.nvim",
    "https://github.com/nvim-tree/nvim-web-devicons",
    "https://github.com/nvim-lualine/lualine.nvim",
    -- Navigation
    "https://github.com/folke/snacks.nvim",
    "https://codeberg.org/andyg/leap.nvim",
    -- Git
    "https://github.com/lewis6991/gitsigns.nvim",
    -- Language
    "https://github.com/nvim-treesitter/nvim-treesitter",
    "https://github.com/neovim/nvim-lspconfig",
    "https://github.com/mfussenegger/nvim-jdtls",
    "https://github.com/mfussenegger/nvim-dap",
    "https://github.com/linux-cultist/venv-selector.nvim",
    "https://github.com/rachartier/tiny-inline-diagnostic.nvim",
    "https://github.com/folke/noice.nvim",
    "https://github.com/MunifTanjim/nui.nvim",
    "https://github.com/stevearc/conform.nvim",
    -- Files
    "https://github.com/diogo464/hotreload.nvim",
    -- Completion
    "https://github.com/saghen/blink.lib",
    "https://github.com/saghen/blink.cmp",
    "https://github.com/xzbdmw/colorful-menu.nvim",
    "https://github.com/windwp/nvim-autopairs",
})

-- Theme
local onedark = require("onedark")
onedark.setup({
    style = "darker",
    transparent = true,
    highlights = {
        NormalFloat = { bg = "none" },
        FloatBorder = { bg = "none" },
        Pmenu = { bg = "none" },
        GitSignsAddPreview = { bg = "#022800" },
        GitSignsDeletePreview = { bg = "#3d0100" },
        GitSignsChange = { fg = "$yellow" },
        SnacksPickerGitStatusUntracked = { fg = "$green" },
        -- jdtls sends public/private/class as modifier tokens, which onedark leaves unstyled
        ["@lsp.type.modifier"] = { fg = "$purple" },
    },
})
onedark.load()

-- Status line
local function gitsigns_diff()
    local gs = vim.b.gitsigns_status_dict
    if gs then
        return { added = gs.added, modified = gs.changed, removed = gs.removed }
    end
end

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

-- Picker, explorer and lazygit
local snacks = require("snacks")
local show_all = { hidden = true, ignored = true, exclude = { ".git" } }

snacks.setup({
    explorer = { enabled = true },
    styles = { lazygit = { border = true } },
    picker = {
        toggles = { hidden = false, ignored = false },
        -- git status is shown with file name colors, not icons
        icons = {
            git = {
                staged = "",
                added = "",
                deleted = "",
                ignored = "",
                modified = "",
                renamed = "",
                unmerged = "",
                untracked = "",
            },
        },
        sources = {
            files = show_all,
            grep = show_all,
            explorer = vim.tbl_extend("error", show_all, {
                git_status_open = true,
                layout = { hidden = { "input" } },
            }),
        },
    },
})

-- snacks passes full paths, but devicons only knows dotfiles like .gitignore by name
local icon = snacks.util.icon
snacks.util.icon = function(name, ...)
    return icon(vim.fs.basename(name), ...)
end

vim.keymap.set("n", "<leader>ff", snacks.picker.files)
vim.keymap.set("n", "<leader>fg", snacks.picker.grep)
vim.keymap.set("n", "<leader>fb", snacks.picker.buffers)
vim.keymap.set("n", "<leader>fl", snacks.picker.lines)
vim.keymap.set("n", "<leader>fd", snacks.picker.diagnostics)
vim.keymap.set("n", "<leader>fe", snacks.explorer.open)
vim.keymap.set("n", "gd", snacks.picker.lsp_definitions)

-- Leap
vim.keymap.set({ "n", "x", "o" }, "s", "<Plug>(leap)")
vim.keymap.set("n", "S", "<Plug>(leap-from-window)")

-- Git
local gitsigns = require("gitsigns")
gitsigns.setup({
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
vim.keymap.set("n", "<leader>lg", snacks.lazygit.open)

-- Treesitter
require("nvim-treesitter").install({
    "rust",
    "lua",
    "python",
    "c",
    "cpp",
    "java",
    "xml",
    "bash",
    "typescript",
    "javascript",
    "html",
    "vim",
    "regex",
    "markdown",
    "markdown_inline",
})

vim.api.nvim_create_autocmd("FileType", {
    callback = function()
        pcall(vim.treesitter.start)
    end,
})

-- Python venv (must be set up before the LSP)
require("venv-selector").setup()
vim.keymap.set("n", "<leader>pv", "<cmd>VenvSelect<CR>")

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
    "jdtls",
})

-- nvim-jdtls registers the client commands jdtls needs (code action dialogs, workspace edits)
require("jdtls")

-- jdtls needs a newer Java than the JAVA_HOME of the shell
vim.lsp.config("jdtls", {
    cmd_env = { JAVA_HOME = vim.env.HOMEBREW_PREFIX .. "/opt/openjdk" },
})

-- jdtls lists some code actions twice (quickassist and source.*), so show each title once
local code_action = vim.lsp.buf.code_action
vim.lsp.buf.code_action = function(opts)
    local seen = {}
    code_action(vim.tbl_extend("keep", opts or {}, {
        filter = function(action)
            local first = not seen[action.title]
            seen[action.title] = true
            return first
        end,
    }))
end

-- Hover docs
-- (noice only renders LSP documentation; blink.cmp owns completion and
-- signature help, lualine owns LSP status, and the cmdline, messages and
-- notifications stay native)
require("noice").setup({
    lsp = {
        signature = { enabled = false },
        progress = { enabled = false },
        message = { enabled = false },
    },
    notify = { enabled = false },
    cmdline = { enabled = false },
    messages = { enabled = false },
    popupmenu = { enabled = false },
    presets = { lsp_doc_border = true },
    views = {
        hover = { close = { keys = { "q", "<Esc>" } } },
    },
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

require("tiny-inline-diagnostic").setup({ transparent_bg = true })

vim.keymap.set("n", "<leader>dn", function()
    vim.diagnostic.jump({ count = 1 })
end)
vim.keymap.set("n", "<leader>dp", function()
    vim.diagnostic.jump({ count = -1 })
end)

-- Formatting
local conform = require("conform")
conform.setup({
    default_format_opts = { lsp_format = "fallback" },
    formatters_by_ft = {
        python = { "ruff_format" },
        java = { "google-java-format" },
        javascript = { "prettier" },
        typescript = { "prettier" },
        html = { "prettier" },
    },
    formatters = {
        -- --aosp = 4-space indent instead of google-java-format's default 2
        ["google-java-format"] = { prepend_args = { "--aosp" } },
    },
})

vim.keymap.set("n", "<leader>fm", conform.format)

-- Completion
local blink = require("blink.cmp")
local colorful_menu = require("colorful-menu")
blink.build():pwait()

blink.setup({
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
})

require("nvim-autopairs").setup()

-- Reload buffers when their files change on disk
require("hotreload").setup()
