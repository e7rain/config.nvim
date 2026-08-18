local add = vim.pack.add
local now, gh = Config.now, Config.gh

now(function()
	-- GitHub Copilot
	add({
		{ src = gh("zbirenbaum/copilot.lua") },
		-- { src = gh("carlos-algms/agentic.nvim") },
	})

	-- require("agentic").setup({
	-- 	provider = "copilot-acp",
	-- })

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
		{ src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
		{ src = gh("j-hui/fidget.nvim") },
		{
			src = gh("olimorris/codecompanion.nvim"),
			version = vim.version.range("^19.0.0"),
		},
	})

	require("codecompanion").setup({
		ignore_warnings = true,
		mcp = require("custom.codecompanion.mcps"),
		rules = {
			vtex = {
				description = "VTEX skilled rules",
				files = {
					"~/Workspace/rules/vtex/skills/**/*.md",
				},
			},
			skills_for_my_project = {
				description = "Skilled rules for my project",
				files = {
					".agents/**/*.md",
				},
			},
		},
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
