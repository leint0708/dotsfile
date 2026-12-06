local keymap = vim.keymap.set
vim.g.mapleader = " "

-- quit
keymap("n", "<leader>q", ":q<CR>", { desc = "Quit" })

-- remove search highlighting
keymap("n", "<Esc>", ":nohlsearch<CR>", { desc = "Clear search highlight" })

-- move cursor in insert mode
keymap("i", "<C-h>", "<Left>", { desc = "Move cursor left" })
keymap("i", "<C-j>", "<Down>", { desc = "Move cursor down" })
keymap("i", "<C-k>", "<Up>", { desc = "Move cursor up" })
keymap("i", "<C-l>", "<Right>", { desc = "Move cursor right" })

-- delete previous word
keymap({ "i", "c" }, "<C-BS>", "<C-w>", { desc = "Delete previous word" })
keymap({ "i", "c" }, "<M-BS>", "<C-w>", { desc = "Delete previous word" })

-- move between windows
keymap("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
keymap("n", "<C-j>", "<C-w>j", { desc = "Move to bottom window" })
keymap("n", "<C-k>", "<C-w>k", { desc = "Move to top window" })
keymap("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })

-- keep cursor in the middle when scrolling
keymap("n", "<C-d>", "<C-d>zz", { desc = "Scroll down (centered)" })
keymap("n", "<C-u>", "<C-u>zz", { desc = "Scroll up (centered)" })

-- indent without losing selection
keymap("v", "<", "<gv", { desc = "Indent left" })
keymap("v", ">", ">gv", { desc = "Indent right" })

-- split
keymap("n", "<leader>sv", ":vsplit<CR>", { desc = "Split vertical" })
keymap("n", "<leader>sh", ":split<CR>", { desc = "Split horizontal" })
keymap("n", "<leader>sx", ":close<CR>", { desc = "Close split" })

-- Lazy
keymap("n", "<leader>L", ":Lazy<CR>", { desc = "Lazy" })

-- buffer
keymap("n", "<TAB>", ":bnext<CR>", { desc = "Next buffer" })
keymap("n", "<S-TAB>", ":bprev<CR>", { desc = "Prev buffer" })
keymap("n", "<leader>bd", function()
	local bufs = vim.fn.getbufinfo({ buflisted = 1 })
	if #bufs == 1 then
		vim.cmd("enew | bd #")
	else
		vim.cmd("bd")
	end
end, { desc = "Close buffer" })

-- Snacks: dashboard
keymap("n", "<leader><ESC>", function()
	Snacks.dashboard()
end, { desc = "Dashboard" })

-- Snacks: explorer
keymap("n", "<leader>e", function()
	Snacks.explorer()
end, { desc = "File Explorer" })

-- Snacks: find
keymap("n", "<leader>fb", function()
	Snacks.picker.buffers()
end, { desc = "Buffers" })
keymap("n", "<leader>fc", function()
	Snacks.picker.files({ cwd = vim.fn.stdpath("config") })
end, { desc = "Find Config File" })
keymap("n", "<leader>ff", function()
	Snacks.picker.files()
end, { desc = "Find Files" })
keymap("n", "<leader>fh", function()
	Snacks.picker({
		title = "Harpoon",
		finder = function()
			local list = require("harpoon"):list()
			local items = {}
			for idx = 1, list:length() do
				local entry = list:get(idx)
				if entry and entry.value and entry.value ~= "" then
					table.insert(items, {
						idx = idx,
						label = tostring(idx),
						text = entry.value,
						file = vim.fn.fnamemodify(entry.value, ":p"),
						pos = entry.context and entry.context.row and { entry.context.row, entry.context.col or 0 }
							or nil,
						harpoon_idx = idx,
						harpoon_item = entry,
					})
				end
			end
			return items
		end,
		format = "file",
		confirm = function(picker, item)
			picker:close()
			if item then
				require("harpoon"):list():select(item.harpoon_idx)
			end
		end,
		actions = {
			harpoon_delete = function(picker, item)
				if not item then
					return
				end
				require("harpoon"):list():remove(item.harpoon_item)
				picker:find({ refresh = true })
			end,
		},
		win = {
			input = {
				keys = {
					["<C-d>"] = { "harpoon_delete", mode = { "n", "i" } },
				},
			},
			list = {
				keys = {
					["dd"] = "harpoon_delete",
					["<C-d>"] = "harpoon_delete",
				},
			},
		},
	})
end, { desc = "Harpoon" })
keymap("n", "<leader>fp", function()
	Snacks.picker.projects()
end, { desc = "Projects" })
keymap("n", "<leader>fr", function()
	Snacks.picker.recent()
end, { desc = "Recent" })

-- Snacks: grep / search
keymap("n", "<leader>sB", function()
	Snacks.picker.grep_buffers()
end, { desc = "Grep Open Buffers" })
keymap("n", "<leader>sg", function()
	Snacks.picker.grep()
end, { desc = "Grep" })
keymap({ "n", "x" }, "<leader>sw", function()
	Snacks.picker.grep_word()
end, { desc = "Visual selection or word" })
keymap("n", "<leader>sk", function()
	Snacks.picker.keymaps()
end, { desc = "Keymap" })
keymap("n", "<leader>sh", function()
	Snacks.picker.help()
end, { desc = "Help" })

-- Snacks: lazygit
keymap("n", "<leader>gg", function()
	Snacks.lazygit()
end, { desc = "Lazygit" })

-- Snacks: terminal
keymap("n", "<leader>tt", function()
	Snacks.terminal.open()
end, { desc = "Terminal" })

-- Comment
keymap("n", "<leader>/", "<Plug>(comment_toggle_linewise_current)", { desc = "Comment" })
keymap("x", "<leader>/", "<Plug>(comment_toggle_linewise_visual)", { desc = "Comment" })

-- Markdown preview
keymap("n", "<leader>mp", "<cmd>RenderMarkdown toggle<CR>", { desc = "Toggle Render Markdown" })

-- Harpoon
keymap("n", "<leader>ha", function()
	require("harpoon"):list():add()
end, { desc = "Pin file" })
keymap("n", "<leader>hd", function()
	require("harpoon"):list():remove()
end, { desc = "Unpin file" })
for i = 1, 5 do
	keymap("n", "<leader>h" .. i, function()
		require("harpoon"):list():select(i)
	end, { desc = "Go to file " .. i })
end
keymap("n", "<leader>hp", function()
	require("harpoon"):list():prev()
end, { desc = "Prev file" })
keymap("n", "<leader>hn", function()
	require("harpoon"):list():next()
end, { desc = "Next file" })

-- Format
keymap({ "n", "v" }, "<leader>lf", function()
	require("conform").format({
		lsp_format = "fallback",
		async = false,
		timeout_ms = 500,
	})
end, { desc = "Format file or range" })

-- LSP
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
	callback = function(ev)
		local sp = require("snacks.picker")
		local function map(mode, lhs, rhs, desc)
			keymap(mode, lhs, rhs, { buffer = ev.buf, silent = true, desc = desc })
		end

		map("n", "<leader>lr", sp.lsp_references, "Show LSP references")
		map("n", "<leader>lD", sp.lsp_declarations, "Go to declaration")
		map("n", "<leader>ld", sp.lsp_definitions, "Show LSP definitions")
		map("n", "<leader>li", sp.lsp_implementations, "Show LSP implementations")
		map("n", "<leader>lt", sp.lsp_type_definitions, "Show LSP type definitions")
		map({ "n", "v" }, "<leader>la", vim.lsp.buf.code_action, "See available code actions")

		map("n", "<leader>da", vim.lsp.buf.rename, "Smart rename")
		map("n", "<leader>dd", sp.diagnostics, "Show buffer diagnostics")
		map("n", "<leader>dl", vim.diagnostic.open_float, "Show line diagnostics")
		map("n", "<leader>dk", function()
			vim.diagnostic.jump({ count = -1, float = true })
		end, "Go to previous diagnostic")
		map("n", "<leader>dj", function()
			vim.diagnostic.jump({ count = 1, float = true })
		end, "Go to next diagnostic")

		map("n", "K", vim.lsp.buf.hover, "Show documentation under cursor")
	end,
})
