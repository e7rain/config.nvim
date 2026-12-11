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
			version = vim.version.range("^20.0.0"),
		},
	})

	require("codecompanion").setup({
		ignore_warnings = true,
		skills = {
			["VTEX IO"] = {
				description = "VTEX IO services and development",
				skills = {
					"vtex-io-service-runtime",
					"vtex-io-http-routes",
					"vtex-io-graphql",
				},
			},
		},
		mcp = require("custom.codecompanion.mcps"),
		interactions = {
			chat = {
				adapter = {
					name = "copilot",
					model = "auto",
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
		adapters = {
			http = {
				subq = function()
					return require("codecompanion.adapters").extend("openai", {
						name = "subq",
						formatted_name = "SubQ Savant",
						url = "https://api.subq.ai/v1/responses",
						env = {
							api_key = "SUBQ_API_KEY",
						},
						schema = {
							model = {
								default = "subq-savant-1.4",
								choices = {
									["subq-savant-1.4"] = {
										formatted_name = "SubQ Savant",
										meta = { context_window = 1048576 },
										opts = { can_reason = true, can_use_tools = true },
									},
								},
							},
						},
					})
				end,
			},
		},
	})

	require("custom.codecompanion.fidget-spinner"):init()
	vim.cmd([[cab cc CodeCompanion]])
end)
