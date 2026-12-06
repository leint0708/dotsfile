local function ordinal(n)
	local mod100 = n % 100
	if mod100 >= 11 and mod100 <= 13 then
		return n .. "th"
	end
	local suffixes = { [1] = "st", [2] = "nd", [3] = "rd" }
	return n .. (suffixes[n % 10] or "th")
end

return {
	"ThePrimeagen/harpoon",
	branch = "harpoon2",
	event = "VeryLazy",
	dependencies = { "nvim-lua/plenary.nvim" },
	config = function()
		local harpoon = require("harpoon")
		harpoon:setup({
			settings = {
				save_on_toggle = true,
				sync_on_ui_close = true,
			},
		})

		harpoon:extend({
			ADD = function(cx)
				if not cx.item then
					return
				end
				local name = vim.fn.fnamemodify(cx.item.value, ":t")
				Snacks.notifier.notify(
					string.format("%s is pinned as %s files !", name, ordinal(cx.idx)),
					vim.log.levels.INFO,
					{ title = "Harpoon" }
				)
			end,
			REMOVE = function(cx)
				if not cx.item then
					return
				end
				local name = vim.fn.fnamemodify(cx.item.value, ":t")
				Snacks.notifier.notify(
					string.format("%s is unpinned !", name),
					vim.log.levels.WARN,
					{ title = "Harpoon" }
				)
			end,
		})
	end,
}
