local add = vim.pack.add
local now_if_args, later, on_filetype, on_packchanged, gh =
	Config.now_if_args, Config.later, Config.on_filetype, Config.on_packchanged, Config.gh

on_filetype("lua", function()
	add({ { src = gh("folke/lazydev.nvim") } })

	require("lazydev").setup({
		library = {
			{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
		},
	})
end)

later(function()
	add({
		{ src = gh("rachartier/tiny-inline-diagnostic.nvim") },
	})

	require("tiny-inline-diagnostic").setup({
		preset = "ghost",
	})
	vim.diagnostic.config({ virtual_text = false }) -- Disable Neovim's default virtual text diagnostics
end)

later(function()
	-- stylua ignore start
	add({
		{ src = gh("folke/lazydev.nvim") },
		{ src = gh("mgalliou/blink-cmp-tmux") },
		{ src = gh("rafamadriz/friendly-snippets") },
		{ src = gh("L3MON4D3/LuaSnip"), version = vim.version.range("v2.*") },
		{ src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
	})
	-- stylua ignore end

	on_packchanged("luasnip", { "update", "install" }, function(ev)
		vim.notify("Building LuaSnip", vim.log.levels.INFO)
		local obj = vim.system({ "make", "install_jsregexp" }, { cwd = ev.data.path }):wait()
		if obj.code == 0 then
			vim.notify("Building LuaSnip done", vim.log.levels.INFO)
		else
			vim.notify("Building LuaSnip failed", vim.log.levels.ERROR)
		end
	end, "Update LuaSnip")

	on_packchanged("blink.cmp", { "update", "install" }, function(ev)
		vim.notify("Building blink.cmp", vim.log.levels.INFO)
		local obj = vim.system({ "cargo", "build", "--release" }, { cwd = ev.data.path }):wait()
		if obj.code == 0 then
			vim.notify("Building blink.cmp done", vim.log.levels.INFO)
		else
			vim.notify("Building blink.cmp failed", vim.log.levels.ERROR)
		end
	end, "Update blink.cmp")

	require("luasnip.loaders.from_vscode").lazy_load()
	require("luasnip").setup({})
	require("blink.cmp").setup({
		cmdline = {
			enabled = true,
			keymap = { preset = "inherit" },
			completion = { menu = { auto_show = true } },
		},
		keymap = {
			-- 'default' (recommended) for mappings similar to built-in completions
			--   <c-y> to accept ([y]es) the completion.
			--    This will auto-import if your LSP supports it.
			--    This will expand snippets if the LSP sent a snippet.
			-- 'super-tab' for tab to accept
			-- 'enter' for enter to accept
			-- 'none' for no mappings
			--
			-- For an understanding of why the 'default' preset is recommended,
			-- you will need to read `:help ins-completion`
			--
			-- No, but seriously. Please read `:help ins-completion`, it is really good!
			--
			-- All presets have the following mappings:
			-- <tab>/<s-tab>: move to right/left of your snippet expansion
			-- <c-space>: Open menu or open docs if already open
			-- <c-n>/<c-p> or <up>/<down>: Select next/previous item
			-- <c-e>: Hide menu
			-- <c-k>: Toggle signature help
			--
			-- See :h blink-cmp-config-keymap for defining your own keymap
			preset = "super-tab",

			["<c-y>"] = { "select_and_accept", "fallback" },

			-- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
			--    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
		},

		appearance = {
			-- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
			-- Adjusts spacing to ensure icons are aligned
			nerd_font_variant = "mono",
		},

		completion = {
			-- By default, you may press `<c-space>` to show the documentation.
			-- Optionally, set `auto_show = true` to show the documentation after a delay.
			documentation = { auto_show = true, auto_show_delay_ms = 500 },
			menu = {
				draw = {
					components = {
						kind_icon = {
							text = function(ctx)
								local kind_icon, _, _ = require("mini.icons").get("lsp", ctx.kind)
								return kind_icon
							end,
							highlight = function(ctx)
								local _, hl, _ = require("mini.icons").get("lsp", ctx.kind)
								return hl
							end,
						},
						kind = {
							highlight = function(ctx)
								local _, hl, _ = require("mini.icons").get("lsp", ctx.kind)
								return hl
							end,
						},
					},
				},
			},
		},

		sources = {
			default = {
				"lsp",
				"path",
				"snippets",
				"buffer",
				"lazydev",
				"tmux",
			},
			providers = {
				lsp = { score_offset = 10 },
				path = { score_offset = 9 },
				-- snippets = { score_offset = 9, min_keyword_length = 2 },
				snippets = { score_offset = 11 },
				buffer = { score_offset = 7 },
				lazydev = { module = "lazydev.integrations.blink", score_offset = 6 },
				tmux = {
					module = "blink-cmp-tmux",
					name = "tmux",
					score_offset = 5,
				},
			},
		},
		snippets = { preset = "luasnip" },

		-- Blink.cmp includes an optional, recommended rust fuzzy matcher,
		-- which automatically downloads a prebuilt binary when enabled.
		--
		-- By default, we use the Lua implementation instead, but you may enable
		-- the rust implementation via `'prefer_rust_with_warning'`
		--
		-- See :h blink-cmp-config-fuzzy for more information
		fuzzy = {
			implementation = "prefer_rust",

			sorts = {
				"score", -- Primary sort: by fuzzy matching score
				"sort_text", -- Secondary sort: by sortText field if scores are equal
				"label", -- Tertiary sort: by label if still tied
			},
		},

		-- Shows a signature help window while you type arguments for a function
		signature = { enabled = true },
	})
end)

-- Language servers ===========================================================

-- Language Server Protocol (LSP) is a set of conventions that power creation of
-- language specific tools. It requires two parts:
-- - Server - program that performs language specific computations.
-- - Client - program that asks server for computations and shows results.
--
-- Here Neovim itself is a client (see `:h vim.lsp`). Language servers need to
-- be installed separately based on your OS, CLI tools, and preferences.
-- See note about 'mason.nvim' at the bottom of the file.
--
-- Neovim's team collects commonly used configurations for most language servers
-- inside 'neovim/nvim-lspconfig' plugin.
--
-- Add it now if file (and not 'mini.starter') is shown after startup.
now_if_args(function()
	add({
		{ src = gh("j-hui/fidget.nvim") },
		{ src = gh("b0o/SchemaStore.nvim") },
		{ src = gh("yioneko/nvim-vtsls") },
		{ src = gh("seblyng/roslyn.nvim") },
		{ src = gh("mason-org/mason.nvim") },
		{ src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
		{ src = gh("neovim/nvim-lspconfig") },
	})

	require("fidget").setup({})
	require("mason").setup({
		registries = {
			"github:mason-org/mason-registry",
			"github:Crashdummyy/mason-registry",
		},
	})
	require("roslyn").setup({
		-- extensions = {
		-- 	razor = { enabled = false },
		-- },
	})

	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
		callback = function(event)
			-- NOTE: Remember that Lua is a real programming language, and as such it is possible
			-- to define small helper and utility functions so you don't have to repeat yourself.
			--
			-- In this case, we create a function that lets us more easily define mappings specific
			-- for LSP related items. It sets the mode, buffer and description for us each time.
			local map = function(keys, func, desc, mode)
				mode = mode or "n"
				vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
			end

			map("grn", vim.lsp.buf.rename, "[R]e[n]ame")
			map("gra", vim.lsp.buf.code_action, "[G]oto Code [A]ction", { "n", "x" })
			map("gri", "<Cmd>Pick lsp scope='implementation'<CR>", "[G]oto [I]mplementation")
			map("grr", "<Cmd>Pick lsp scope='references'<CR>", "[G]oto [R]eferences")
			map("gd", vim.lsp.buf.definition, "[G]oto [D]efinition")
			map("grd", "<Cmd>Pick lsp scope='definition'<CR>", "[G]oto [D]efinition")
			map("grD", "<Cmd>Pick lsp scope='declaration'<CR>", "[G]oto [D]eclaration")

			-- The following two autocommands are used to highlight references of the
			-- word under your cursor when your cursor rests there for a little while.
			--    See `:help CursorHold` for information about when this is executed
			--
			-- When you move your cursor, the highlights will be cleared (the second autocommand).
			local client = vim.lsp.get_client_by_id(event.data.client_id)
			if client and client:supports_method("textDocument/documentHighlight", event.buf) then
				local highlight_augroup = vim.api.nvim_create_augroup("lsp-highlight", { clear = false })
				vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
					buffer = event.buf,
					group = highlight_augroup,
					callback = vim.lsp.buf.document_highlight,
				})

				vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
					buffer = event.buf,
					group = highlight_augroup,
					callback = vim.lsp.buf.clear_references,
				})

				vim.api.nvim_create_autocmd("LspDetach", {
					group = vim.api.nvim_create_augroup("lsp-detach", { clear = true }),
					callback = function(event2)
						vim.lsp.buf.clear_references()
						vim.api.nvim_clear_autocmds({ group = "lsp-highlight", buffer = event2.buf })
					end,
				})
			end

			-- The following code creates a keymap to toggle inlay hints in your
			-- code, if the language server you are using supports them
			--
			-- This may be unwanted, since they displace some of your code
			if client and client:supports_method("textDocument/inlayHint", event.buf) then
				map("<leader>th", function()
					vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
				end, "[T]oggle Inlay [H]ints")
			end
		end,
		desc = "Attach",
	})

	local capabilities = require("custom.lsp").capabilities

	-- disable semanticTokens
	-- local on_init = function(client, _)
	-- 	if client.supports_method("textDocument/semanticTokens") then
	-- 	  client.server_capabilities.semanticTokensProvider = nil
	-- 	end
	-- end

	-- vim.lsp.config("*", { capabilities = capabilities, on_init = on_init })
	vim.lsp.config("*", { capabilities = capabilities })

	vim.lsp.enable({
		"lua_ls",
		"rust_analyzer",
		"gopls",
		"jsonls",
		"yamlls",
		"vtsls",
		"eslint",
		"clangd",
		"pyrefly",
		"tailwindcss",
		"emmet-language-server",
		"graphql",
		"html",
		"cssls",
		"roslyn",
		"phpactor",
	})
end)

-- Formatting =================================================================

-- Programs dedicated to text formatting (a.k.a. formatters) are very useful.
-- Neovim has built-in tools for text formatting (see `:h gq` and `:h 'formatprg'`).
-- They can be used to configure external programs, but it might become tedious.
--
-- The 'stevearc/conform.nvim' plugin is a good and maintained solution for easier
-- formatting setup.
later(function()
	-- Disable autoformat-on-save by setting `vim.g.disable_autoformat = true` in your config.
	vim.g.disable_autoformat = false

	-- Toggle autoformat-on-save with `:FormatToggle`. It is enabled by default.
	vim.api.nvim_create_user_command("FormatToggle", function()
		if vim.g.disable_autoformat then
			vim.g.disable_autoformat = false
			vim.notify("Autoformat enabled")
		else
			vim.g.disable_autoformat = true
			vim.notify("Autoformat disabled")
		end
	end, {
		desc = "Toggle autoformat-on-save",
	})

	add({ gh("stevearc/conform.nvim") })

	-- See also:
	-- - `:h Conform`
	-- - `:h conform-options`
	-- - `:h conform-formatters`
	-- local util = require("conform.util")
	require("conform").setup({
		format_on_save = function(bufnr)
			if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
				return
			end
			return {
				timeout_ms = 5000,
				lsp_format = "fallback",
			}
		end,
		formatters_by_ft = {
			go = { "goimports", "gofmt", lsp_format = "last" },
			python = { "black", lsp_format = "last" },
			lua = { "stylua" },
			css = { "eslint", "prettier", stop_after_first = true },
			json = { "jq" },
			html = { "eslint", "prettier", stop_after_first = true },
			typescript = { "eslint", "prettier", stop_after_first = true },
			javascript = { "eslint", "prettier", stop_after_first = true },
			typescriptreact = { "eslint", "prettier", stop_after_first = true },
			javascriptreact = { "eslint", "prettier", stop_after_first = true },
			graphql = { "prettier", stop_after_first = true },
			cs = { "csharpier" },
			sql = { "sqlformat" },
			xml = { "xmlformat" },
			php = { "php_cs_fixer" },
			hurl = { "hurlfmt" },
			-- http = { "kulala-fmt" },
		},
		formatters = {
			csharpier = {
				command = vim.fn.stdpath("data") .. "/mason/bin/csharpier",
				args = { "format", "--write-stdout" },
				stdin = true,
			},
		},
	})

	vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
end)
