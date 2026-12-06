local M = {}

local lualine_reloader = nil
local signal_registered = false

local fallback = {
	name = "gruvbox",
	nvim_colorscheme = "gruvbox",
	bg0_h = "#1d2021",
	bg0 = "#282828",
	bg1 = "#3c3836",
	bg2 = "#504945",
	fg0 = "#fbf1c7",
	fg1 = "#ebdbb2",
	fg4 = "#a89984",
	gray = "#928374",
	red = "#fb4934",
	green = "#b8bb26",
	yellow = "#fabd2f",
	blue = "#83a598",
	purple = "#d3869b",
	aqua = "#8ec07c",
	orange = "#fe8019",
	accent = "#fe8019",
	accent2 = "#fabd2f",
}

function M.load()
	local path = vim.fn.expand("~/.config/hypr/theme.lua")
	local ok, t = pcall(dofile, path)
	if ok and type(t) == "table" then
		return t
	end
	return fallback
end

function M.get_colors()
	local t = M.load()
	return {
		bg = t.bg0 or fallback.bg0,
		bg1 = t.bg1 or fallback.bg1,
		bg2 = t.bg2 or fallback.bg2,
		fg = t.fg1 or fallback.fg1,
		fg4 = t.fg4 or fallback.fg4,
		yellow = t.yellow or fallback.yellow,
		aqua = t.aqua or fallback.aqua,
		blue = t.blue or fallback.blue,
		green = t.green or fallback.green,
		orange = t.orange or fallback.orange,
		purple = t.purple or fallback.purple,
		red = t.red or fallback.red,
	}
end

function M.set_lualine_reloader(fn)
	lualine_reloader = fn
end

function M.apply()
	local t = M.load()
	local scheme = t.nvim_colorscheme or "gruvbox"
	vim.o.background = "dark"
	local ok = pcall(vim.cmd.colorscheme, scheme)
	if not ok then
		pcall(vim.cmd.colorscheme, "gruvbox")
	end
	if lualine_reloader then
		pcall(lualine_reloader)
	end
end

function M.setup_live_reload()
	if signal_registered then
		return
	end
	signal_registered = true
	vim.api.nvim_create_autocmd("Signal", {
		pattern = "SIGUSR1",
		callback = function()
			vim.schedule(M.apply)
		end,
	})
end

return M
