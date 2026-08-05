-- ┌─────────────────────────┐
-- │ Plugins outside of MINI │
-- └─────────────────────────┘
--
-- This file contains installation and configuration of plugins outside of MINI.
-- They significantly improve user experience in a way not yet possible with MINI.
-- These are mostly plugins that provide programming language specific behavior.
--
-- Use this file to install and configure other such plugins.

-- Make concise helpers for installing/adding plugins in two stages
local add = vim.pack.add
local now, later, gh = Config.now, Config.later, Config.gh

later(function()
	add({
		{ src = gh("folke/todo-comments.nvim") },
		{ src = gh("NMAC427/guess-indent.nvim") },
		{ -- Useful plugin to show you pending keybinds.
			src = gh("folke/which-key.nvim"),
		},
	})

	require("todo-comments").setup({
		signs = false,
	})

	require("guess-indent").setup({})
	require("which-key").setup({
		-- delay between pressing a key and opening which-key (milliseconds)
		-- this setting is independent of vim.o.timeoutlen
		preset = "helix",
		delay = 0,
		icons = {
			-- set icon mappings to true if you have a Nerd Font
			mappings = vim.g.have_nerd_font,
			-- If you are using a Nerd Font: set icons.keys to an empty table which will use the
			-- default which-key.nvim defined Nerd Font icons, otherwise define a string table
			keys = vim.g.have_nerd_font and {} or {
				Up = "<Up> ",
				Down = "<Down> ",
				Left = "<Left> ",
				Right = "<Right> ",
				C = "<C-…> ",
				M = "<M-…> ",
				D = "<D-…> ",
				S = "<S-…> ",
				CR = "<CR> ",
				Esc = "<Esc> ",
				ScrollWheelDown = "<ScrollWheelDown> ",
				ScrollWheelUp = "<ScrollWheelUp> ",
				NL = "<NL> ",
				BS = "<BS> ",
				Space = "<Space> ",
				Tab = "<Tab> ",
				F1 = "<F1>",
				F2 = "<F2>",
				F3 = "<F3>",
				F4 = "<F4>",
				F5 = "<F5>",
				F6 = "<F6>",
				F7 = "<F7>",
				F8 = "<F8>",
				F9 = "<F9>",
				F10 = "<F10>",
				F11 = "<F11>",
				F12 = "<F12>",
			},
		},

		-- Document existing key chains
		spec = {
			{ "<leader>s", group = "[S]earch" },
			{ "<leader>t", group = "[T]oggle" },
			{ "<leader>h", group = "Git [H]unk", mode = { "n", "v" } },
			{ "<leader>l", group = "[L]SP actions", mode = { "n", "v" } },
			{ "<leader>d", group = "[D]ebugger", mode = { "n" } },
		},
	})
end)

later(function()
	add({
		{ src = gh("MagicDuck/grug-far.nvim") },
	})

	require("grug-far").setup({})
end)

now(function()
	add({
		{ src = gh("OXY2DEV/markview.nvim") },
	})
	require("markview").setup({
		preview = {
			filetypes = { "markdown", "codecompanion" },
			ignore_buftypes = {},
			icon_provider = "mini",
			map_gx = false,
		},
	})
end)

Config.on_event("BufReadPre", function()
	add({
		{ src = gh("catgoose/nvim-colorizer.lua") },
	})

	require("colorizer").setup({
		user_default_options = {
			names = true,
			xterm = true,
			-- virtualtext_inline = true,
			mode = "virtualtext",
			tailwind = true,
		},
	})
end)

-- Smart splits

later(function()
	add({
		{ src = gh("mrjones2014/smart-splits.nvim") },
	})

	require("smart-splits").setup({
		ignored_buftypes = {
			"nofile",
			"prompt",
		},
		ignored_filetypes = { "NvimTree" },
		default_amount = 3,
		at_edge = "wrap",
		float_win_behavior = "previous",
		move_cursor_same_row = false,
		cursor_follows_swapped_bufs = false,
		resize_mode = {
			quit_key = "<ESC>",
			resize_keys = { "h", "j", "k", "l" },
			silent = false,
			hooks = {
				on_enter = nil,
				on_leave = nil,
			},
		},
		ignored_events = {
			"BufEnter",
			"WinEnter",
		},
		multiplexer_integration = "tmux",
		disable_multiplexer_nav_when_zoomed = true,
		kitty_password = nil,
		log_level = "info",
	})
end)

later(function()
	add({ gh("hat0uma/csvview.nvim") })
	require("csvview").setup({
		view = {
			display_mode = "border",
		},
		keymaps = {
			textobject_field_inner = { "iw", mode = { "o", "x" } },
			textobject_field_outer = { "aw", mode = { "o", "x" } },
			jump_next_field_end = { "l", mode = { "n", "v" } },
			jump_prev_field_end = { "h", mode = { "n", "v" } },
			jump_next_row = { "j", mode = { "n", "v" } },
			jump_prev_row = { "k", mode = { "n", "v" } },
		},
	})
end)
