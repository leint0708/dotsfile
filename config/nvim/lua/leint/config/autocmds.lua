vim.api.nvim_create_autocmd("BufEnter", {
	callback = function()
		vim.opt_local.formatoptions:remove({ "c", "r", "o" })
	end,
	desc = "Disable auto comment on new line",
})

vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = "*",
	callback = function()
		local view = vim.fn.winsaveview()
		vim.cmd([[silent! keeppatterns %s/\r//ge]])
		vim.fn.winrestview(view)
	end,
	desc = "Strip carriage returns on save",
})

local function restore_ui()
	if vim.bo.buftype ~= "" or vim.bo.filetype == "snacks_dashboard" then
		return
	end
	if vim.o.laststatus == 0 then
		vim.o.laststatus = 3
	end
	if vim.o.showtabline == 0 then
		vim.o.showtabline = 2
	end
	if package.loaded["lualine"] then
		pcall(require("lualine").refresh)
	end
end

vim.api.nvim_create_autocmd("User", {
	pattern = "SnacksDashboardClosed",
	callback = vim.schedule_wrap(restore_ui),
	desc = "Ensure statusline and tabline restore after dashboard closes",
})

vim.api.nvim_create_autocmd("BufEnter", {
	callback = restore_ui,
	desc = "Restore statusline and tabline in normal buffers",
})

-- Guard against plugins leaving eventignore stuck on "all" after an error
vim.on_key(function()
	if vim.o.eventignore == "all" then
		vim.schedule(function()
			if vim.o.eventignore == "all" then
				vim.o.eventignore = ""
				if not vim.g.did_very_lazy then
					vim.g.did_very_lazy = true
					vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
				end
				restore_ui()
			end
		end)
	end
end)
