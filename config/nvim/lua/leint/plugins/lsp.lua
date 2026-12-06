return {
	"neovim/nvim-lspconfig",
	event = { "BufReadPre", "BufNewFile" },
	config = function()
		vim.diagnostic.config({
			float = {
				focusable = true,
				style = "minimal",
				border = "solid",
				source = true,
				header = "",
				prefix = "",
			},
			virtual_text = false,
			virtual_lines = false,
			signs = {
				text = {
					[vim.diagnostic.severity.ERROR] = " ",
					[vim.diagnostic.severity.WARN] = " ",
					[vim.diagnostic.severity.HINT] = " ",
					[vim.diagnostic.severity.INFO] = " ",
				},
			},
			underline = true,
			update_in_insert = true,
			severity_sort = true,
		})

		vim.lsp.inlay_hint.enable(true)

		local capabilities = vim.lsp.protocol.make_client_capabilities()
		local ok, blink = pcall(require, "blink.cmp")
		if ok then
			capabilities = blink.get_lsp_capabilities(capabilities)
		end

		vim.lsp.config("*", {
			capabilities = capabilities,
		})

		vim.lsp.config("lua_ls", {
			settings = {
				Lua = {
					diagnostics = { globals = { "vim", "Snacks" } },
				},
			},
		})
		vim.lsp.config("clangd", {})
		vim.lsp.config("cssls", {})
		vim.lsp.config("html", {})
		vim.lsp.config("emmet_language_server", {})

		vim.lsp.enable({
			"lua_ls",
			"clangd",
			"html",
			"cssls",
			"emmet_language_server",
		})
	end,
}
