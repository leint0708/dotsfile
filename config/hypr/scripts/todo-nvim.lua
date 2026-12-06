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
vim.opt.pumheight = 8
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.clipboard = "unnamedplus"
vim.opt.mouse = "a"

-- Load lightweight editing plugins directly from lazy.nvim's directory (zero startup bloat)
local lazy_dir = vim.fn.stdpath("data") .. "/lazy"
local plugin_names = {
  "blink.cmp",
  "friendly-snippets",
  "lspkind.nvim",
  "nvim-autopairs",
  "mini.surround",
}
for _, name in ipairs(plugin_names) do
  local path = lazy_dir .. "/" .. name
  if vim.fn.isdirectory(path) == 1 then
    vim.opt.rtp:prepend(path)
  end
end

-- Active theme palette (synced with ~/.config/hypr/theme.lua) & minimal markdown highlighting
vim.cmd("syntax off")
local function apply_theme()
  local ok, t = pcall(dofile, vim.fn.expand("~/.config/hypr/theme.lua"))
  if not ok or type(t) ~= "table" then
    t = {
      bg0_h = "#1d2021", bg0 = "#282828", bg1 = "#3c3836", bg2 = "#504945",
      fg0 = "#fbf1c7", fg1 = "#ebdbb2", fg4 = "#a89984", gray = "#928374",
      green = "#b8bb26", blue = "#83a598", aqua = "#8ec07c",
      accent = "#fe8019", accent2 = "#fabd2f",
    }
  end
  local hl = vim.api.nvim_set_hl
  hl(0, "Normal",         { fg = t.fg1, bg = t.bg0 })
  hl(0, "NormalFloat",    { fg = t.fg1, bg = t.bg0_h })
  hl(0, "FloatBorder",    { fg = t.bg2, bg = t.bg0_h })
  hl(0, "CursorLine",     { bg = t.bg1 })
  hl(0, "Visual",         { bg = t.bg2 })
  hl(0, "Search",         { fg = t.bg0_h, bg = t.accent2, bold = true })
  hl(0, "EndOfBuffer",    { fg = t.bg0, bg = t.bg0 })
  hl(0, "Pmenu",          { fg = t.fg1, bg = t.bg0_h })
  hl(0, "PmenuSel",       { fg = t.fg0 or t.fg1, bg = t.bg2, bold = true })
  hl(0, "PmenuSbar",      { bg = t.bg1 })
  hl(0, "PmenuThumb",     { bg = t.bg2 })
  hl(0, "TodoHeading",    { fg = t.accent2, bold = true })
  hl(0, "TodoBoxOpen",    { fg = t.accent, bold = true })
  hl(0, "TodoBoxDone",    { fg = t.green, bold = true })
  hl(0, "TodoDoneLine",   { fg = t.gray, strikethrough = true })
  hl(0, "TodoCode",       { fg = t.aqua })

  -- blink.cmp completion popup highlights (synced with active theme)
  hl(0, "BlinkCmpMenu",             { fg = t.fg1, bg = t.bg0_h })
  hl(0, "BlinkCmpMenuBorder",       { fg = t.bg2, bg = t.bg0_h })
  hl(0, "BlinkCmpMenuSelection",    { fg = t.fg0 or t.fg1, bg = t.bg2, bold = true })
  hl(0, "BlinkCmpScrollBarThumb",   { bg = t.bg2 })
  hl(0, "BlinkCmpScrollBarGutter",  { bg = t.bg1 })
  hl(0, "BlinkCmpLabel",            { fg = t.fg1 })
  hl(0, "BlinkCmpLabelMatch",       { fg = t.accent, bold = true })
  hl(0, "BlinkCmpLabelDeprecated",  { fg = t.gray, strikethrough = true })
  hl(0, "BlinkCmpLabelDetail",      { fg = t.gray })
  hl(0, "BlinkCmpLabelDescription", { fg = t.gray })
  hl(0, "BlinkCmpSource",           { fg = t.gray })
  hl(0, "BlinkCmpGhostText",        { fg = t.gray })
  hl(0, "BlinkCmpDoc",              { fg = t.fg1, bg = t.bg0_h })
  hl(0, "BlinkCmpDocBorder",        { fg = t.bg2, bg = t.bg0_h })
  hl(0, "BlinkCmpDocSeparator",     { fg = t.bg2, bg = t.bg0_h })
  hl(0, "BlinkCmpKind",             { fg = t.accent2 })
  hl(0, "BlinkCmpKindSnippet",      { fg = t.accent })
  hl(0, "BlinkCmpKindText",         { fg = t.fg4 or t.fg1 })
  hl(0, "BlinkCmpKindFile",         { fg = t.blue or t.aqua })
  hl(0, "BlinkCmpKindFolder",       { fg = t.accent2 })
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

-- Auto-continue `- [ ] ` tasks on Enter at end of a task line
-- Uses nvim_feedkeys(..., "in") instead of nvim_buf_set_lines so it works safely
-- inside blink.cmp's expr=true keymap callback (avoids E565 textlock error).
local function continue_todo_on_enter()
  local line = vim.api.nvim_get_current_line()
  local _, col = unpack(vim.api.nvim_win_get_cursor(0))
  if col == #line then
    local indent, text = line:match("^(%s*)%-%s*%[[ xX]%]%s*(.*)$")
    if indent then
      local prefix = vim.bo.autoindent and "" or indent
      local keys = text == "" and "<C-u>" or ("<CR>" .. prefix .. "- [ ] ")
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), "in", false)
      return true
    end
  end
  return false
end

-- Autopairs (brackets, quotes, backticks)
local ok_ap, autopairs = pcall(require, "nvim-autopairs")
if ok_ap then
  autopairs.setup({
    check_ts = false,
    enable_check_bracket_line = false,
    enable_moveright = true,
    map_bs = true,
    map_cr = true,
  })
end

-- Surround editing (sa / sd / sr)
local ok_ms, mini_surround = pcall(require, "mini.surround")
if ok_ms then
  mini_surround.setup()
end

-- blink.cmp completion (markdown snippets, paths, buffer words)
local ok_lk, lspkind = pcall(require, "lspkind")
if ok_lk then
  lspkind.init({
    mode = "symbol_text",
    symbol_map = {
      File = " ",
      Folder = "󰉋 ",
      Snippet = " ",
      Text = " ",
    },
  })
end

local ok_blink, blink = pcall(require, "blink.cmp")
if ok_blink then
  blink.setup({
    cmdline = { enabled = false },
    keymap = {
      preset = "default",
      ["<C-k>"] = { "select_prev", "fallback" },
      ["<C-j>"] = { "select_next", "fallback" },
      ["<CR>"] = { "select_and_accept", continue_todo_on_enter, "fallback" },
      ["<Tab>"] = { "snippet_forward", "fallback" },
      ["<S-Tab>"] = { "snippet_backward", "fallback" },
    },
    fuzzy = {
      implementation = "prefer_rust_with_warning",
    },
    completion = {
      list = {
        selection = {
          preselect = true,
          auto_insert = false,
        },
      },
      menu = {
        border = "single",
        max_height = 8,
        draw = {
          columns = { { "kind_icon" }, { "label", "label_description", gap = 1 } },
          components = {
            kind_icon = {
              text = function(ctx)
                if ok_lk and lspkind.symbol_map[ctx.kind] then
                  return lspkind.symbol_map[ctx.kind]
                end
                return ctx.kind_icon
              end,
            },
          },
        },
      },
      documentation = {
        auto_show = true,
        auto_show_delay_ms = 250,
        window = { border = "single" },
      },
    },
    sources = {
      default = { "snippets", "path", "buffer" },
      providers = {
        snippets = { min_keyword_length = 2 },
        buffer = { min_keyword_length = 3 },
      },
    },
  })
else
  vim.keymap.set("i", "<CR>", function()
    if not continue_todo_on_enter() then
      return "\r"
    end
    return ""
  end, { expr = true, silent = true })
end

-- Normal mode `o` / `O` on a task line immediately starts a new `- [ ] ` task
local function open_todo_line(above)
  local row = vim.api.nvim_win_get_cursor(0)[1]
  local line = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1] or ""
  local indent = line:match("^(%s*)%-%s*%[[ xX]%]")
  if indent then
    local insert_at = above and (row - 1) or row
    local new_line = indent .. "- [ ] "
    vim.api.nvim_buf_set_lines(0, insert_at, insert_at, false, { new_line })
    vim.api.nvim_win_set_cursor(0, { insert_at + 1, #new_line })
    vim.cmd("startinsert!")
  else
    vim.api.nvim_feedkeys(above and "O" or "o", "n", false)
  end
end

vim.keymap.set("n", "o", function() open_todo_line(false) end, { silent = true, desc = "New todo below" })
vim.keymap.set("n", "O", function() open_todo_line(true) end, { silent = true, desc = "New todo above" })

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
