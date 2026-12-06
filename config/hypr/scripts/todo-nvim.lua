-- Minimal zero-UI Neovim config for floating ~/todo-list.md

-- Strip all editor chrome
vim.opt.termguicolors = true
vim.opt.number = false
vim.opt.relativenumber = false
vim.opt.signcolumn = "no"
vim.opt.laststatus = 0
vim.opt.showtabline = 0
vim.opt.ruler = false
vim.opt.showmode = false
vim.opt.showcmd = false
vim.opt.cmdheight = 0
vim.opt.shortmess:append("IWcF")
vim.opt.fillchars = { eob = " " }
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.cursorline = true
vim.opt.scrolloff = 3
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.clipboard = "unnamedplus"
vim.opt.mouse = "a"

-- Active theme palette (synced with ~/.config/hypr/theme.lua) & minimal markdown highlighting
vim.cmd("syntax off")
local function apply_theme()
  local ok, t = pcall(dofile, vim.fn.expand("~/.config/hypr/theme.lua"))
  if not ok or type(t) ~= "table" then
    t = {
      bg0_h = "#1d2021", bg0 = "#282828", bg1 = "#3c3836", bg2 = "#504945",
      fg1 = "#ebdbb2", gray = "#928374", green = "#b8bb26", aqua = "#8ec07c",
      accent = "#fe8019", accent2 = "#fabd2f",
    }
  end
  local hl = vim.api.nvim_set_hl
  hl(0, "Normal",         { fg = t.fg1, bg = t.bg0 })
  hl(0, "NormalFloat",    { fg = t.fg1, bg = t.bg0 })
  hl(0, "CursorLine",     { bg = t.bg1 })
  hl(0, "Visual",         { bg = t.bg2 })
  hl(0, "Search",         { fg = t.bg0_h, bg = t.accent2, bold = true })
  hl(0, "EndOfBuffer",    { fg = t.bg0, bg = t.bg0 })
  hl(0, "TodoHeading",    { fg = t.accent2, bold = true })
  hl(0, "TodoBoxOpen",    { fg = t.accent, bold = true })
  hl(0, "TodoBoxDone",    { fg = t.green, bold = true })
  hl(0, "TodoDoneLine",   { fg = t.gray, strikethrough = true })
  hl(0, "TodoCode",       { fg = t.aqua })
end
apply_theme()

vim.api.nvim_create_autocmd("Signal", {
  pattern = "SIGUSR1",
  callback = function()
    vim.schedule(apply_theme)
  end,
})

local function apply_matches()
  vim.fn.clearmatches()
  vim.fn.matchadd("TodoHeading",  [[^#\+\s.*$]], 20)
  vim.fn.matchadd("TodoDoneLine", [[^\s*-\s\[[xX]\].*$]], 15)
  vim.fn.matchadd("TodoBoxOpen",  [[^\s*-\s\[\s\] ]], 25)
  vim.fn.matchadd("TodoBoxDone",  [[^\s*-\s\[[xX]\] ]], 25)
  vim.fn.matchadd("TodoCode",     [[`[^`]\+`]], 10)
end

vim.api.nvim_create_autocmd({ "BufWinEnter", "VimEnter" }, {
  callback = apply_matches,
})

-- Auto-save silently whenever text changes or focus is lost, and refresh Waybar todo module
local function save_quiet()
  if vim.bo.modified and not vim.bo.readonly and vim.fn.expand("%") ~= "" then
    vim.cmd("silent! write")
    vim.fn.jobstart({ "pkill", "-RTMIN+8", "waybar" }, { detach = true })
  end
end

vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged", "FocusLost", "BufLeave" }, {
  callback = save_quiet,
})

-- Press `x` in Normal mode on a task line to toggle `- [ ]` <-> `- [x]` and auto-save
-- On non-task lines, falls back to standard Vim `x` (delete character)
vim.keymap.set("n", "x", function()
  local row = vim.api.nvim_win_get_cursor(0)[1]
  local line = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1] or ""
  if line:match("^%s*-%s*%[%s%]") then
    local updated = line:gsub("^(%s*-%s*)%[%s%]", "%1[x]", 1)
    vim.api.nvim_buf_set_lines(0, row - 1, row, false, { updated })
    save_quiet()
  elseif line:match("^%s*-%s*%[[xX]%]") then
    local updated = line:gsub("^(%s*-%s*)%[[xX]%]", "%1[ ]", 1)
    vim.api.nvim_buf_set_lines(0, row - 1, row, false, { updated })
    save_quiet()
  else
    vim.cmd("normal! x")
    save_quiet()
  end
end, { silent = true, desc = "Toggle todo checkbox or delete char" })

-- Press `q` in Normal mode to save & close cleanly
vim.keymap.set("n", "q", function()
  save_quiet()
  vim.cmd("qa!")
end, { silent = true, desc = "Save and close todo window" })
