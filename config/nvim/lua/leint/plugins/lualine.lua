return {
	"nvim-lualine/lualine.nvim",
	config = function()
		local theme = require("leint.config.theme")

		local function setup_lualine()
			local colors = theme.get_colors()

		local mode_color = {
			n = colors.blue,
			i = colors.green,
			v = colors.red,
			["\22"] = colors.blue,
			V = colors.blue,
			c = colors.purple,
			no = colors.red,
			s = colors.orange,
			S = colors.orange,
			["\19"] = colors.orange,
			ic = colors.yellow,
			R = colors.purple,
			Rv = colors.purple,
			cv = colors.red,
			ce = colors.red,
			r = colors.aqua,
			rm = colors.aqua,
			["r?"] = colors.aqua,
			["!"] = colors.red,
			t = colors.red,
		}

		local conditions = {
			buffer_not_empty = function()
				return vim.fn.empty(vim.fn.expand("%:t")) ~= 1
			end,
			hide_in_width = function()
				return vim.fn.winwidth(0) > 80
			end,
		}

		local function current_mode_color()
			return { fg = mode_color[vim.fn.mode()] or colors.blue }
		end

		local function mode_theme(accent)
			return {
				a = { fg = colors.green, bg = colors.bg2, gui = "bold" },
				b = { fg = colors.bg, bg = accent, gui = "bold" },
				c = { fg = colors.fg, bg = colors.bg },
			}
		end

		require("lualine").setup({
			options = {
				globalstatus = true,
				disabled_filetypes = {
					statusline = { "snacks_dashboard" },
					winbar = { "snacks_dashboard" },
				},
				component_separators = "",
				section_separators = { left = "", right = "" },
				ignore_focus = function(win)
					if not vim.api.nvim_win_is_valid(win) then
						return true
					end
					local ok, cfg = pcall(vim.api.nvim_win_get_config, win)
					return (ok and cfg.relative ~= "") or vim.bo.buftype ~= ""
				end,
				theme = {
					normal = mode_theme(colors.blue),
					insert = mode_theme(colors.green),
					visual = mode_theme(colors.red),
					replace = mode_theme(colors.purple),
					command = mode_theme(colors.purple),
					terminal = mode_theme(colors.red),
					inactive = {
						a = { fg = colors.green, bg = colors.bg2, gui = "bold" },
						b = { fg = colors.fg4, bg = colors.bg1 },
						c = { fg = colors.fg, bg = colors.bg },
					},
				},
			},
			sections = {
				lualine_a = {},
				lualine_b = {},
				lualine_c = {
					{
						function()
							return "▊"
						end,
						color = current_mode_color,
						padding = 0,
					},
					{
						"mode",
						icon = "",
						color = function()
							return { fg = mode_color[vim.fn.mode()] or colors.blue, gui = "bold" }
						end,
						padding = { left = 1, right = 0 },
					},
					{
						"filesize",
						cond = conditions.buffer_not_empty,
						color = { fg = colors.fg },
						padding = { left = 1, right = 0 },
					},
					{
						function()
							local ok, integration = pcall(require, "real-icons.integrations.lualine")
							if not ok then
								return ""
							end
							return integration.component({ bg = colors.bg })
						end,
						cond = conditions.buffer_not_empty,
						padding = { left = 1, right = 0 },
						real_icons_lualine = true,
					},
					{
						"filename",
						cond = conditions.buffer_not_empty,
						color = { fg = colors.purple, gui = "bold" },
						padding = { left = 1, right = 0 },
					},
					{
						function()
							return string.format("%d:%d", vim.fn.line("."), vim.fn.col("."))
						end,
						padding = { left = 1, right = 0 },
					},
					{
						"progress",
						color = { fg = colors.fg, gui = "bold" },
						padding = { left = 1, right = 0 },
					},
					{
						"diagnostics",
						sources = { "nvim_diagnostic" },
						symbols = { error = " ", warn = " ", info = " ", hint = "󰌵 " },
						diagnostics_color = {
							error = { fg = colors.red },
							warn = { fg = colors.yellow },
							info = { fg = colors.blue },
							hint = { fg = colors.aqua },
						},
						padding = { left = 1, right = 0 },
					},
					{
						function()
							return "%="
						end,
						padding = 0,
					},
					{
						function()
							local msg = "No Active Lsp"
							local clients = vim.lsp.get_clients({ bufnr = 0 })
							if next(clients) == nil then
								return msg
							end
							local names = {}
							for _, client in ipairs(clients) do
								table.insert(names, client.name)
							end
							return table.concat(names, ", ")
						end,
						icon = " LSP:",
						color = { fg = colors.aqua, gui = "bold" },
						padding = 0,
					},
				},
				lualine_x = {
					{
						"o:encoding",
						fmt = string.upper,
						cond = conditions.hide_in_width,
						color = { fg = colors.green, gui = "bold" },
						padding = { left = 0, right = 1 },
					},
					{
						"fileformat",
						fmt = string.upper,
						icons_enabled = false,
						color = { fg = colors.green, gui = "bold" },
						padding = { left = 0, right = 1 },
					},
					{
						"branch",
						icon = "",
						color = { fg = colors.purple, gui = "bold" },
						padding = { left = 0, right = 1 },
					},
					{
						"diff",
						symbols = { added = " ", modified = "󰝤 ", removed = " " },
						diff_color = {
							added = { fg = colors.green },
							modified = { fg = colors.orange },
							removed = { fg = colors.red },
						},
						cond = conditions.hide_in_width,
						padding = { left = 0, right = 1 },
					},
					{
						function()
							return "▊"
						end,
						color = current_mode_color,
						padding = 0,
					},
				},
				lualine_y = {},
				lualine_z = {},
			},
			tabline = {
				lualine_a = {
					{
						function()
							return ""
						end,
					},
				},
				lualine_b = {
					{
						"buffers",
						mode = 2,
						icons_enabled = false,
						use_mode_colors = true,
						max_length = function()
							return vim.o.columns - 6
						end,
						component_separators = { left = "", right = "" },
						filetype_names = {
							snacks_dashboard = " Dashboard",
							lazy = "󰲋 Lazy",
							snacks_picker_input = " Picker",
							snacks_picker_list = " List",
							snacks_picker_preview = " Preview",
						},
					},
				},
				lualine_c = {},
				lualine_x = {},
				lualine_y = {},
				lualine_z = {},
			},
			inactive_sections = {
				lualine_a = {},
				lualine_b = {},
				lualine_y = {},
				lualine_z = {},
				lualine_c = {},
				lualine_x = {},
			},
		})
		end

		setup_lualine()
		theme.set_lualine_reloader(setup_lualine)
	end,
}
