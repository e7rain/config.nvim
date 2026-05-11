local add = vim.pack.add
local now = Config.now

now(function()
	-- GitHub Copilot
	add({
		{ src = "https://www.github.com/zbirenbaum/copilot.lua" },
	})

	require("copilot").setup({
		suggestion = {
			auto_trigger = true,
			-- debounce = 75,
			keymap = {
				accept = "<C-j>",
				accept_word = false,
				accept_line = false,
				next = "<C-l>",
				prev = false,
				dismiss = "<C-h>",
			},
		},
		should_attach = function(_, _)
			if vim.bo.filetype == "minifiles" then
				return true
			end

			if not vim.bo.buflisted then
				return false
			end

			if vim.bo.buftype ~= "" then
				return false
			end

			return true
		end,
	})

	-- Code Companion and dependencies
	add({
		{ src = "https://www.github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
		{ src = "https://github.com/j-hui/fidget.nvim" },
		{
			src = "https://www.github.com/olimorris/codecompanion.nvim",
			version = vim.version.range("^19.0.0"),
		},
	})

	require("codecompanion").setup({
		ignore_warnings = true,
		mcp = require("custom.codecompanion.mcps"),
		interactions = {
			chat = {
				adapter = {
					name = "deepseek",
					model = "deepseek-v4-flash",
				},
				opts = {
					completion_provider = "blink",
				},
			},
		},
		display = {
			action_palette = {
				provider = "mini_pick",
				opts = {
					show_preset_actions = false,
					show_preset_prompts = false,
					title = "Prompts",
				},
			},
			chat = {
				intro_message = "",
			},
		},
		-- strategies = require("custom.codecompanion.strategies"),
		prompt_library = {
			markdown = {
				dirs = {
					vim.fn.getcwd() .. "/.prompts",
					"~/Workspace/prompts",
				},
			},
		},
		opts = {
			language = "Español",
		},
	})

	require("custom.codecompanion.fidget-spinner"):init()
	vim.cmd([[cab cc CodeCompanion]])
end)
