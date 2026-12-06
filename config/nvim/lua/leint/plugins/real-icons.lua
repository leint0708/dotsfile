return {
	"Mirsmog/real-icons.nvim",
	build = ":RealIcons install",
	opts = {
		integrations = {
			lualine = true,
			snacks_picker = true,
		},
	},
}
