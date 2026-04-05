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
local now, now_if_args, later = Config.now, Config.now_if_args, Config.later

now(function()
	add({
		{ src = "https://www.github.com/oskarnurm/koda.nvim" },
	})

	require("koda").setup({
		styles = {
			comments = { italic = true },
		},
	})
	-- vim.cmd 'set background=light'
	vim.cmd("colorscheme koda-light")
end)

later(function()
	add({
		{ src = "https://www.github.com/nvim-lua/plenary.nvim" },
		{ src = "https://www.github.com/folke/todo-comments.nvim" },
		{ src = "https://www.github.com/NMAC427/guess-indent.nvim" },
		{ -- Useful plugin to show you pending keybinds.
			src = "https://www.github.com/folke/which-key.nvim",
		},
	})

	require("todo-comments").setup({
		signs = false,
	})

	require("guess-indent").setup({})
	require("which-key").setup({
		-- delay between pressing a key and opening which-key (milliseconds)
		-- this setting is independent of vim.o.timeoutlen
		-- preset = 'helix',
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
		{ src = "https://github.com/folke/flash.nvim" },
	})

	require("flash").setup({
		modes = {
			char = {
				keys = { "f", "F", "t", "T", [";"] = "'", "," },
			},
		},
	})
end)

later(function()
	add({
		{ src = "https://github.com/MagicDuck/grug-far.nvim" },
	})

	require("grug-far").setup({})
end)

now(function()
	add({
		{ src = "https://www.github.com/OXY2DEV/markview.nvim" },
	})

	require("markview").setup({
		preview = {
			filetypes = { "markdown", "codecompanion" },
			ignore_buftypes = {},
			map_gx = false,
		},
	})
end)

Config.on_event("BufReadPre", function()
	add({
		{ src = "https://www.github.com/catgoose/nvim-colorizer.lua" },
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
		{ src = "https://www.github.com/mrjones2014/smart-splits.nvim" },
	})

	require("smart-splits").setup({
		-- Ignored buffer types (only while resizing)
		ignored_buftypes = {
			"nofile",
			-- 'quickfix',
			"prompt",
		},
		-- Ignored filetypes (only while resizing)
		ignored_filetypes = { "NvimTree" },
		-- the default number of lines/columns to resize by at a time
		default_amount = 3,
		-- Desired behavior when your cursor is at an edge and you
		-- are moving towards that same edge:
		-- 'wrap' => Wrap to opposite side
		-- 'split' => Create a new split in the desired direction
		-- 'stop' => Do nothing
		-- function => You handle the behavior yourself
		-- NOTE: If using a function, the function will be called with
		-- a context object with the following fields:
		-- {
		--    mux = {
		--      type:'tmux'|'wezterm'|'kitty'
		--      current_pane_id():number,
		--      is_in_session(): boolean
		--      current_pane_is_zoomed():boolean,
		--      -- following methods return a boolean to indicate success or failure
		--      current_pane_at_edge(direction:'left'|'right'|'up'|'down'):boolean
		--      next_pane(direction:'left'|'right'|'up'|'down'):boolean
		--      resize_pane(direction:'left'|'right'|'up'|'down'):boolean
		--      split_pane(direction:'left'|'right'|'up'|'down',size:number|nil):boolean
		--    },
		--    direction = 'left'|'right'|'up'|'down',
		--    split(), -- utility function to split current Neovim pane in the current direction
		--    wrap(), -- utility function to wrap to opposite Neovim pane
		-- }
		-- NOTE: `at_edge = 'wrap'` is not supported on Kitty terminal
		-- multiplexer, as there is no way to determine layout via the CLI
		at_edge = "wrap",
		-- Desired behavior when the current window is floating:
		-- 'previous' => Focus previous Vim window and perform action
		-- 'mux' => Always forward action to multiplexer
		float_win_behavior = "previous",
		-- when moving cursor between splits left or right,
		-- place the cursor on the same row of the *screen*
		-- regardless of line numbers. False by default.
		-- Can be overridden via function parameter, see Usage.
		move_cursor_same_row = false,
		-- whether the cursor should follow the buffer when swapping
		-- buffers by default; it can also be controlled by passing
		-- `{ move_cursor = true }` or `{ move_cursor = false }`
		-- when calling the Lua function.
		cursor_follows_swapped_bufs = false,
		-- resize mode options
		resize_mode = {
			-- key to exit persistent resize mode
			quit_key = "<ESC>",
			-- keys to use for moving in resize mode
			-- in order of left, down, up' right
			resize_keys = { "h", "j", "k", "l" },
			-- set to true to silence the notifications
			-- when entering/exiting persistent resize mode
			silent = false,
			-- must be functions, they will be executed when
			-- entering or exiting the resize mode
			hooks = {
				on_enter = nil,
				on_leave = nil,
			},
		},
		-- ignore these autocmd events (via :h eventignore) while processing
		-- smart-splits.nvim computations, which involve visiting different
		-- buffers and windows. These events will be ignored during processing,
		-- and un-ignored on completed. This only applies to resize events,
		-- not cursor movement events.
		ignored_events = {
			"BufEnter",
			"WinEnter",
		},
		-- enable or disable a multiplexer integration;
		-- automatically determined, unless explicitly disabled or set,
		-- by checking the $TERM_PROGRAM environment variable,
		-- and the $KITTY_LISTEN_ON environment variable for Kitty
		multiplexer_integration = "tmux",
		-- disable multiplexer navigation if current multiplexer pane is zoomed
		-- this functionality is only supported on tmux and Wezterm due to kitty
		-- not having a way to check if a pane is zoomed
		disable_multiplexer_nav_when_zoomed = true,
		-- Supply a Kitty remote control password if needed,
		-- or you can also set vim.g.smart_splits_kitty_password
		-- see https://sw.kovidgoyal.net/kitty/conf/#opt-kitty.remote_control_password
		kitty_password = nil,
		-- default logging level, one of: 'trace'|'debug'|'info'|'warn'|'error'|'fatal'
		log_level = "info",
	})
end)
