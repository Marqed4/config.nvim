-- Keep workspace root anchored to the folder you launched Vim in
vim.g.root_spec = { "cwd" }

-- Turn off IDE-style auto-formatting and smooth scroll animations
vim.g.autoformat = false
vim.g.snacks_animate = false

local opt = vim.opt

-- Classic Vim editing feel
opt.number = true
opt.relativenumber = false      -- Standard line numbers instead of relative jumps
opt.cursorline = false          -- Remove highlighted cursor line
opt.wrap = true                 -- Wrap long lines like standard Vim
opt.scrolloff = 5
opt.mouse = "a"

-- Classic Vim indentation (4 spaces, or change to tabs if preferred)
opt.tabstop = 4
opt.softtabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.autoindent = true

-- Classic Vim UI & buffers
opt.showmode = true             -- Show - INSERT - / - VISUAL - at the bottom
opt.laststatus = 2              -- Per-window statusline instead of one global bar
opt.list = false                -- Hide invisible whitespace characters (tabs/trailing dots)
opt.conceallevel = 0            -- Always show raw markdown/JSON syntax characters
opt.signcolumn = "yes"           -- Always show the gutter so breakpoints have a place to appear
opt.fillchars = { eob = "~" }   -- Restore classic Vim tildes (~) on empty lines

-- Go Home for Go Home Keybind
vim.cmd("source $VIMRUNTIME/menu.vim")
vim.opt.wildmenu = true
vim.opt.wildcharm = vim.api.nvim_replace_termcodes("<C-z>", true, true, true):byte()

