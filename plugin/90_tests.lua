Config.later(function()
	vim.pack.add({
		{ src = "https://www.github.com/nvim-neotest/nvim-nio" },
		{ src = "https://www.github.com/nvim-lua/plenary.nvim" },
		{ src = "https://www.github.com/antoinemadec/FixCursorHold.nvim" },
		{ src = "https://www.github.com/nvim-treesitter/nvim-treesitter" },
		{ src = "https://www.github.com/nvim-neotest/neotest" },
		{ src = "https://www.github.com/nvim-neotest/neotest-jest" },
		{ src = "https://www.github.com/nsidorenco/neotest-vstest" },
		{ src = "https://www.github.com/fredrikaverpil/neotest-golang" },
	})

	Config.on_packchanged("neotest-golang", { "install" }, function()
		vim.system({ "go", "install", "gotest.tools/gotestsum@latest" }):wait()
	end)

	local neotest_ns = vim.api.nvim_create_namespace("neotest")
	vim.diagnostic.config({
		virtual_text = {
			format = function(diagnostic)
				-- Replace newline and tab characters with space for more compact diagnostics
				local message = diagnostic.message:gsub("\n", " "):gsub("\t", " "):gsub("%s+", " "):gsub("^%s+", "")
				return message
			end,
		},
	}, neotest_ns)
	require("neotest").setup({
		floating = {
			-- border = 'solid',
			max_height = 0.6,
			max_width = 0.6,
			options = {},
		},

		icons = {
			child_indent = "│",
			child_prefix = "├",
			collapsed = "─",
			expanded = "╮",
			failed = "󰚽",
			final_child_indent = " ",
			final_child_prefix = "╰",
			non_collapsible = "─",
			notify = "",
			passed = "",
			running = "󱫭",
			running_animated = { "/", "|", "\\", "-", "/", "|", "\\", "-" },
			skipped = "󰔞",
			unknown = "",
			watching = "",
		},
		adapters = {
			require("neotest-jest")({
				-- jestCommand = "npm test --",
				-- jestConfigFile = "custom.jest.config.ts",
				-- env = { CI = true },
				cwd = function()
					return vim.fn.getcwd()
				end,
			}),
			require("neotest-vstest"),
			require("neotest-golang")({
				runner = "gotestsum",
			}),
		},
		-- status = { virtual_text = true },
		-- output = { open_on_run = true },
		quickfix = {
			enabled = true,
			open = function()
				require("trouble").open({ mode = "quickfix", focus = true })
			end,
		},
	})
end)
