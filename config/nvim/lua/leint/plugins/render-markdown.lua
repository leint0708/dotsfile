return {
	"MeanderingProgrammer/render-markdown.nvim",
	cmd = { "RenderMarkdown" },
	ft = { "markdown" },
	dependencies = {
		"nvim-treesitter/nvim-treesitter",
		"nvim-mini/mini.icons",
	},
	---@module "render-markdown"
	---@type render.md.UserConfig
	opts = {
		render_modes = true,
		anti_conceal = {
			enabled = true,
		},
		completions = {
			blink = { enabled = true },
		},
		heading = {
			sign = false,
			icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
		},
		code = {
			sign = false,
			width = "block",
			right_pad = 1,
		},
		checkbox = {
			enabled = true,
		},
		pipe_table = {
			preset = "round",
		},
		latex = {
			enabled = false,
		},
	},
}
