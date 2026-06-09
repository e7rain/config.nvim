-- vim.filetype.add({
-- 	extension = {
-- 		["http"] = "http",
-- 	},
-- })
--
Config.later(function()
	vim.pack.add({
		{ src = "https://www.github.com/mistweaverco/kulala.nvim" },
	})

	require("kulala").setup({
		ui = {
			max_response_size = 256000,
			win_opts = {
				wo = {
					foldlevel = 99,
				},
			},
			icons = {
				inlay = {
					loading = "󰔟 ",
					done = "󰞑 ",
					error = " ",
				},
				lualine = "🐼",
				textHighlight = "WarningMsg",
				lineHighlight = "Normal",
			},
		},
	})
end)

Config.later(function()
	vim.pack.add({
		{ src = "https://www.github.com/folke/trouble.nvim" },
	})

	require("trouble").setup({
		close = "q", -- close the list
		cancel = "<esc>", -- cancel the preview and get back to your last window / buffer / cursor
		use_diagnostic_signs = true, -- enabling this will use the signs defined in your lsp client
		picker = {
			actions = require("trouble.sources.snacks").actions,
			win = {
				input = {
					keys = {
						["<c-t>"] = {
							"trouble_open",
							mode = { "n", "i" },
						},
					},
				},
			},
		},
	})
end)

Config.now(function()
	vim.pack.add({
		{ src = "https://www.github.com/folke/snacks.nvim" },
	})

	require("snacks").setup({
		scroll = {
			enabled = true,
			animate = {
				duration = { step = 15, total = 250 },
				easing = "linear",
			},
			-- faster animation when repeating scroll after delay
			animate_repeat = {
				delay = 100, -- delay in ms before using the repeat animation
				duration = { step = 5, total = 50 },
				easing = "linear",
			},
		},
		lazygit = { enabled = true },
		statuscolumn = {
			enabled = true,
			left = { "mark", "sign" }, -- priority of signs on the left (high to low)
			right = { "fold", "git" }, -- priority of signs on the right (high to low)
			folds = {
				open = true, -- show open fold icons
				git_hl = true, -- use Git Signs hl for fold icons
			},
			git = {
				-- patterns to match Git signs
				patterns = { "GitSign", "MiniDiffSign" },
			},
			refresh = 50, -- refresh at most every 50ms
		},
	})
	-- Setup some globals for debugging (lazy-loaded)
	_G.dd = function(...)
		Snacks.debug.inspect(...)
	end
	_G.bt = function()
		Snacks.debug.backtrace()
	end
	vim.print = _G.dd -- Override print to use snacks for `:=` command
end)
