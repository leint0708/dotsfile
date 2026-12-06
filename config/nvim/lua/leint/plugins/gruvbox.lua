return {
	"ellisonleao/gruvbox.nvim",
	lazy = false,
	priority = 1000,
	dependencies = {
		{ "folke/tokyonight.nvim", opts = { style = "night" } },
	},
	opts = {},
	config = function(_, opts)
		require("gruvbox").setup(opts)
		local theme = require("leint.config.theme")
		theme.apply()
		theme.setup_live_reload()
	end,
}
