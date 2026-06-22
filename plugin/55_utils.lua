vim.filetype.add({
	extension = {
		["http"] = "http",
	},
})

local later, now, gh, on_filetype = Config.later, Config.now, Config.gh, Config.on_filetype
local add = vim.pack.add

on_filetype("http", function()
	add({
		{ src = gh("mistweaverco/kulala.nvim") },
	})

	require("kulala").setup({
		ui = {
			display_mode = "float",
			winbar = false,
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
		global_keymaps_prefix = "<leader>r",
		global_keymaps = {
			["Send request <cr>"] = false,
		},
		kulala_keymaps = {
			["Previous tab"] = {
				"<c-[>",
				function()
					require("kulala.ui").show_previous_tab()
				end,
				mode = { "n" },
			},
			["Next tab"] = {
				"<c-]>",
				function()
					require("kulala.ui").show_next_tab()
				end,
				mode = { "n" },
			},
			["Show headers"] = {
				"H",
				function()
					require("kulala.ui").show_headers()
				end,
			},
			["Show body"] = {
				"B",
				function()
					require("kulala.ui").show_body()
				end,
			},
			["Show headers and body"] = {
				"A",
				function()
					require("kulala.ui").show_headers_body()
				end,
			},
			["Show verbose"] = {
				"V",
				function()
					require("kulala.ui").show_verbose()
				end,
			},
			["Show script output"] = {
				"O",
				function()
					require("kulala.ui").show_script_output()
				end,
			},
			["Show stats"] = {
				"S",
				function()
					require("kulala.ui").show_stats()
				end,
			},
			["Show report"] = {
				"R",
				function()
					require("kulala.ui").show_report()
				end,
			},
			["Show filter"] = {
				"F",
				function()
					require("kulala.ui").toggle_filter()
				end,
			},
			["Next response"] = {
				"]",
				function()
					require("kulala.ui").show_next()
				end,
				prefix = false,
			},
			["Previous response"] = {
				"[",
				function()
					require("kulala.ui").show_previous()
				end,
				prefix = false,
			},
			["Jump to response"] = false,
			["Clear responses history"] = {
				"X",
				function()
					require("kulala.ui").clear_responses_history()
				end,
			},
			["Send WS message"] = {
				"<S-CR>",
				function()
					require("kulala.ui.ws_input").on_send_keymap()
				end,
				mode = { "n", "v", "i" },
				desc = "Open WS message input (body view) / send from input overlay",
				prefix = false,
			},
			["Interrupt requests"] = {
				"<C-c>",
				function()
					require("kulala.ui").interrupt_requests()
				end,
				desc = "also: CLose WS connection",
				prefix = false,
			},
			["Show help"] = {
				"?",
				function()
					require("kulala.ui").show_help()
				end,
				prefix = false,
			},
			["Show news"] = {
				"g?",
				function()
					require("kulala.ui").show_news()
				end,
				prefix = false,
			},
			["Toggle split/float"] = {
				"|",
				function()
					require("kulala.ui").toggle_display_mode()
				end,
				prefix = false,
			},
			["Close"] = {
				"q",
				function()
					require("kulala.ui").close_kulala_buffer()
				end,
				prefix = false,
			},
		},
	})
end)

later(function()
	add({
		{ src = gh("folke/trouble.nvim") },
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

now(function()
	add({
		{ src = gh("folke/snacks.nvim") },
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
		bigfile = {
			enabled = true,
		},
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
