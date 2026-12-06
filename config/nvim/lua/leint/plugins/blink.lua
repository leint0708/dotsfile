return {
	"saghen/blink.cmp",
	version = "1.*",
	dependencies = {
		"rafamadriz/friendly-snippets",
		"onsails/lspkind.nvim",
	},
	config = function()
		require("lspkind").init({
			mode = "symbol_text",
			symbol_map = {
				Array = " ",
				Boolean = " ",
				Class = " ",
				Color = " ",
				Constant = " ",
				Constructor = " ",
				Enum = " ",
				EnumMember = " ",
				Event = " ",
				Field = " ",
				File = " ",
				Folder = "󰉋 ",
				Function = " ",
				Interface = " ",
				Key = " ",
				Keyword = " ",
				Method = " ",
				Module = " ",
				Namespace = " ",
				Null = "󰟢",
				Number = " ",
				Object = " ",
				Operator = " ",
				Package = " ",
				Property = " ",
				Reference = " ",
				Snippet = " ",
				String = " ",
				Struct = " ",
				Text = " ",
				TypeParameter = " ",
				Unit = " ",
				Value = " ",
				Variable = " ",
				Codeium = "󰚩 ",
				Copilot = " ",
				LazyDev = "b ",
			},
		})

		require("blink.cmp").setup({
			cmdline = {
				keymap = {
					preset = "cmdline",
					["<C-j>"] = { "select_next", "fallback" },
					["<C-k>"] = { "select_prev", "fallback" },
				},
				completion = {
					list = {
						selection = {
							preselect = false,
							auto_insert = true,
						},
					},
					menu = {
						auto_show = true,
					},
				},
			},
			keymap = {
				preset = "default",
				["<C-k>"] = { "select_prev", "fallback" },
				["<C-j>"] = { "select_next", "fallback" },
				["<CR>"] = { "select_and_accept", "fallback" },
			},
			fuzzy = {
				implementation = "prefer_rust_with_warning",
			},
			completion = {
				menu = {
					draw = {
						components = {
							kind_icon = {
								text = function(ctx)
									local icon = require("lspkind").symbol_map[ctx.kind] or ctx.kind_icon
									if ctx.item.source_name == "LSP" then
										local ok, hc = pcall(require, "nvim-highlight-colors")
										if ok then
											local color_item = hc.format(ctx.item.documentation, { kind = ctx.kind })
											if color_item and color_item.abbr ~= "" then
												icon = color_item.abbr
											end
										end
									end
									return icon
								end,
								highlight = function(ctx)
									local hl = "BlinkCmpKind" .. ctx.kind
									if ctx.item.source_name == "LSP" then
										local ok, hc = pcall(require, "nvim-highlight-colors")
										if ok then
											local color_item = hc.format(ctx.item.documentation, { kind = ctx.kind })
											if color_item and color_item.abbr_hl_group then
												hl = color_item.abbr_hl_group
											end
										end
									end
									return hl
								end,
							},
						},
					},
				},
				documentation = { auto_show = true },
			},
			sources = {
				default = { "lsp", "path", "snippets", "buffer" },
			},
		})
	end,
}
