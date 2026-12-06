local opt = vim.opt

-- UI
opt.termguicolors = true
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.showmode = false
opt.laststatus = 3
opt.showtabline = 2
opt.pumheight = 10
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.linebreak = true

-- Indentation
opt.expandtab = true
opt.shiftwidth = 2
opt.softtabstop = 2
opt.tabstop = 2
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true

-- Splits
opt.splitbelow = true
opt.splitright = true

-- Behavior
opt.clipboard = "unnamedplus"
opt.mouse = "a"
opt.completeopt = { "menuone", "noselect" }
opt.timeoutlen = 300
opt.updatetime = 300
opt.whichwrap:append("<>[]hl")
opt.shortmess:append("c")
opt.iskeyword:append("-")
opt.formatoptions:remove({ "c", "r", "o" })

-- Files
opt.swapfile = false
opt.writebackup = false
opt.undofile = true
