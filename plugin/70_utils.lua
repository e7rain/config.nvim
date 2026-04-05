Config.later(function()
	vim.pack.add({
		{ src = "https://www.github.com/mistweaverco/kulala.nvim" },
	})

	require("kulala").setup({
		disable_news_popup = true,
		debug = 0,

		lsp = {
			-- enable/disable built-in LSP server
			enable = false,

			--enable/disable/customize  LSP keymaps
			---@type boolean|table
			keymaps = false, -- disabled by default, as Kulala relies on default Neovim LSP keymaps

			-- enable/disable/customize HTTP formatter
			formatter = {
				sort = { -- enable/disable alphabetical sorting in request body
					metadata = false,
					variables = false,
					commands = false,
					json = false,
				},
			},

			on_attach = nil, -- function called when Kulala LSP attaches to the buffer
		},
		ui = {
			-- default_view = 'headers_body',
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
		global_keymaps = false,
		kulala_keymaps = {
    -- stylua: ignore start
      ['Show headers'] = { 'H', function() require('kulala.ui').show_headers() end, },
      ['Show body'] = { 'B', function() require('kulala.ui').show_body() end, },
      ['Show headers and body'] = { 'A', function() require('kulala.ui').show_headers_body() end, },
      ['Show verbose'] = { 'L', function() require('kulala.ui').show_verbose() end, },
      ['Show script output'] = { 'O', function() require('kulala.ui').show_script_output() end, },
      ['Show stats'] = { 'S', function() require('kulala.ui').show_stats() end, },
      ['Show report'] = { 'R', function() require('kulala.ui').show_report() end, },
      ['Show filter'] = { 'F', function() require('kulala.ui').toggle_filter() end, },
			-- stylua: ignore end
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
			-- wh
		},
		bigfile = {
			enabled = true,
			notify = true, -- show notification when big file detected
			size = 1.5 * 1024 * 1024, -- 1.5MB
			line_length = 1000, -- average line length (useful for minified files)
			-- Enable or disable features when big file detected
			---@param ctx {buf: number, ft:string}
			setup = function(ctx)
				vim.api.nvim_create_autocmd({ "LspAttach" }, {
					buffer = buf,
					callback = function(args)
						vim.schedule(function()
							vim.lsp.buf_detach_client(buf, args.data.client_id)
						end)
					end,
				})

				if vim.fn.exists(":NoMatchParen") ~= 0 then
					vim.cmd([[NoMatchParen]])
				end
				Snacks.util.wo(0, { foldmethod = "manual", statuscolumn = "", conceallevel = 0 })
				vim.b.minianimate_disable = true
				vim.schedule(function()
					if vim.api.nvim_buf_is_valid(ctx.buf) then
						vim.bo[ctx.buf].syntax = ctx.ft
					end
				end)
			end,
		},
		lazygit = { enabled = true },
		notifier = {
			enabled = true,
			timeout = 3000,
		},
		toggle = {
			enabled = true,
		},
		statuscolumn = {
			enabled = true,
			left = { "mark", "sign" }, -- priority of signs on the left (high to low)
			right = { "fold", "git" }, -- priority of signs on the right (high to low)
			folds = {
				open = true, -- show open fold icons
				git_hl = false, -- use Git Signs hl for fold icons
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

	-- Create some toggle mappings
	Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
	Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
	Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>uL")
	-- Snacks.toggle.diagnostics():map '<leader>ud'
	Snacks.toggle.line_number():map("<leader>ul")
	Snacks.toggle
		.option("conceallevel", { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2 })
		:map("<leader>uc")
	Snacks.toggle.treesitter():map("<leader>uT")
	Snacks.toggle.option("background", { off = "light", on = "dark", name = "Dark Background" }):map("<leader>ub")
	Snacks.toggle.inlay_hints():map("<leader>uh")
	Snacks.toggle.indent():map("<leader>ug")
	Snacks.toggle.dim():map("<leader>uD")
	Snacks.toggle.zoom():map("<leader>uZ")
	Snacks.toggle.zen():map("<leader>uz")
	Snacks.toggle({
		name = "Autoformat",
		get = function()
			return vim.g.disable_autoformat == false
		end,
		set = function()
			vim.g.disable_autoformat = not vim.g.disable_autoformat
		end,
	}):map("<leader>uf")

	-- Nvim Dap View
	Snacks.toggle({
		name = " Debug view toggle",
		get = function()
			return false
		end,
		set = function()
			vim.cmd("DapViewToggle")
		end,
	}):map("<leader>ud")
end)
