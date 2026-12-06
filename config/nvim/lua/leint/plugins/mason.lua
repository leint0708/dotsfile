return {
	"mason-org/mason.nvim",
	dependencies = {
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		"mason-org/mason-lspconfig.nvim",
	},
	config = function()
		require("mason").setup({
			ui = {
				border = "solid",
			},
		})

		require("mason-lspconfig").setup()

		require("mason-tool-installer").setup({
			ensure_installed = {
				-- Language servers
				"lua_ls",
				"clangd",
				"html",
				"cssls",
				"emmet_language_server",
				-- Formatters
				"prettier",
				"stylua",
				"clang-format",
			},
		})
	end,
}
