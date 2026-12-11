local gh, later, on_packchanged = Config.gh, Config.later, Config.on_packchanged
local add = vim.pack.add

later(function()
	add({
		{ src = gh("antoinemadec/FixCursorHold.nvim") },
		{ src = gh("nvim-neotest/neotest") },
		{ src = gh("nvim-neotest/neotest-jest") },
		{ src = gh("nsidorenco/neotest-vstest") },
		{ src = gh("fredrikaverpil/neotest-golang") },
	})

	on_packchanged("neotest-golang", { "install" }, function()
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
	---@diagnostic disable-next-line: missing-fields
	require("neotest").setup({
		floating = {
			-- border = 'solid',
			max_height = 0.7,
			max_width = 0.7,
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
