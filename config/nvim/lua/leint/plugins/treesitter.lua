return {
	"nvim-treesitter/nvim-treesitter",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		local parsers = {
			"lua",
			"javascript",
			"html",
			"css",
			"cpp",
			"c",
			"regex",
			"bash",
			"yaml",
		}

		require("nvim-treesitter").setup()
		require("nvim-treesitter").install(parsers)

		vim.api.nvim_create_autocmd("FileType", {
			pattern = parsers,
			callback = function()
				pcall(vim.treesitter.start)
			end,
			desc = "Enable treesitter highlighting",
		})
	end,
}
