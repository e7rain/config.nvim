local add = vim.pack.add
local now, now_if_args, later = Config.now, Config.now_if_args, Config.later

Config.on_filetype("lua", function()
	add({
		{ src = "https://www.github.com/folke/lazydev.nvim" },
	})

	require("lazydev").setup({
		library = {
			-- Load luvit types when the `vim.uv` word is found
			{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
		},
	})
end)

-- Tree-sitter ================================================================

-- Tree-sitter is a tool for fast incremental parsing. It converts text into
-- a hierarchical structure (called tree) that can be used to implement advanced
-- and/or more precise actions: syntax highlighting, textobjects, indent, etc.
--
-- Tree-sitter support is built into Neovim (see `:h treesitter`). However, it
-- requires two extra pieces that don't come with Neovim directly:
-- - Language parsers: programs that convert text into trees. Some are built-in
--   (like for Lua), 'nvim-treesitter' provides many others.
--   NOTE: It requires third party software to build and install parsers.
--   See the link for more info in "Requirements" section of the MiniMax README.
-- - Query files: definitions of how to extract information from trees in
--   a useful manner (see `:h treesitter-query`). 'nvim-treesitter' also provides
--   these, while 'nvim-treesitter-textobjects' provides the ones for Neovim
--   textobjects (see `:h text-objects`, `:h MiniAi.gen_spec.treesitter()`).
--
-- Add these plugins now if file (and not 'mini.starter') is shown after startup.
--
-- Troubleshooting:
-- - Run `:checkhealth vim.treesitter nvim-treesitter` to see potential issues.
-- - In case of errors related to queries for Neovim bundled parsers (like `lua`,
--   `vimdoc`, `markdown`, etc.), manually install them via 'nvim-treesitter'
--   with `:TSInstall <language>`. Be sure to have necessary system dependencies
--   (see MiniMax README section for software requirements).
now_if_args(function()
	-- Define hook to update tree-sitter parsers after plugin is updated
	local ts_update = function()
		vim.cmd("TSUpdate")
	end
	Config.on_packchanged("nvim-treesitter", { "update" }, ts_update, ":TSUpdate")

	add({
		"https://github.com/nvim-treesitter/nvim-treesitter",
		"https://github.com/nvim-treesitter/nvim-treesitter-textobjects",
		"https://github.com/MeanderingProgrammer/treesitter-modules.nvim",
	})

	-- Define languages which will have parsers installed and auto enabled
	-- After changing this, restart Neovim once to install necessary parsers. Wait
	-- for the installation to finish before opening a file for added language(s).
	local languages = {
		"bash",
		"bicep",
		"c",
		"c_sharp",
		"css",
		"cmake",
		"diff",
		"dockerfile",
		"dockerfile",
		"git_config",
		"gitcommit",
		"gitignore",
		"go",
		"gomod",
		"gosum",
		"gowork",
		"graphql",
		"html",
		"http",
		"hurl",
		"javascript",
		"json",
		"json5",
		-- 'jsonc',
		"lua",
		"luadoc",
		"make",
		"markdown",
		"markdown_inline",
		"printf",
		"python",
		"query",
		"regex",
		"rust",
		"sql",
		"ssh_config",
		"terraform",
		"tmux",
		"toml",
		"tsx",
		"typescript",
		"vim",
		"vimdoc",
		"xml",
		"yaml",
	}
	local isnt_installed = function(lang)
		return #vim.api.nvim_get_runtime_file("parser/" .. lang .. ".*", false) == 0
	end
	local to_install = vim.tbl_filter(isnt_installed, languages)
	if #to_install > 0 then
		require("nvim-treesitter").install(to_install)
	end

	-- Enable tree-sitter after opening a file for a target language
	local filetypes = {}
	for _, lang in ipairs(languages) do
		for _, ft in ipairs(vim.treesitter.language.get_filetypes(lang)) do
			table.insert(filetypes, ft)
		end
	end
	local ts_start = function(ev)
		vim.treesitter.start(ev.buf)
	end
	Config.new_autocmd("FileType", filetypes, ts_start, "Start tree-sitter")

	require("treesitter-modules").setup({
		ensure_installed = languages,
		fold = { enable = true },
		highlight = { enable = true },
		indent = { enable = true },
		incremental_selection = {
			enable = true,
			keymaps = {
				init_selection = "<cr>",
				node_incremental = "<cr>",
				scope_incremental = false,
				node_decremental = "<bs>",
			},
		},
	})
end)

later(function()
	add({
		{
			src = "https://www.github.com/folke/lazydev.nvim",
		},
		{
			src = "https://www.github.com/mgalliou/blink-cmp-tmux",
		},
		{
			src = "https://www.github.com/rafamadriz/friendly-snippets",
		},
		{
			src = "https://www.github.com/L3MON4D3/LuaSnip",
			version = vim.version.range("v2.*"),
		},
		{
			src = "https://www.github.com/saghen/blink.cmp",
			version = vim.version.range("1.*"),
		},
	})

	Config.on_packchanged("luasnip", { "update", "install" }, function(ev)
		vim.notify("Building LuaSnip", vim.log.levels.INFO)
		local obj = vim.system({ "make", "install_jsregexp" }, { cwd = ev.path }):wait()
		if obj.code == 0 then
			vim.notify("Building LuaSnip done", vim.log.levels.INFO)
		else
			vim.notify("Building LuaSnip failed", vim.log.levels.ERROR)
		end
	end, "Update LuaSnip")

	Config.on_packchanged("blink.cmp", { "update", "install" }, function(ev)
		vim.notify("Building blink.cmp", vim.log.levels.INFO)
		local obj = vim.system({ "cargo", "build", "--release" }, { cwd = ev.path }):wait()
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
			-- enabled = true,
			keymap = { preset = "inherit" },
			-- completion = { menu = { auto_show = true } },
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
			preset = "default",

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
			documentation = { auto_show = false, auto_show_delay_ms = 500 },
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
		{ src = "https://github.com/j-hui/fidget.nvim" },
		{ src = "https://github.com/b0o/SchemaStore.nvim" },
		{ src = "https://github.com/yioneko/nvim-vtsls" },
		{ src = "https://github.com/seblyng/roslyn.nvim" },
		{ src = "https://github.com/mason-org/mason.nvim" },
		{ src = "https://github.com/saghen/blink.cmp" },
		{ src = "https://github.com/neovim/nvim-lspconfig" },
	})

	require("fidget").setup({})
	require("mason").setup({
		registries = {
			"github:mason-org/mason-registry",
			"github:Crashdummyy/mason-registry",
		},
	})
	require("roslyn").setup({})

	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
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

			map("grn", require("custom.renamer").renamer, "[R]e[n]ame")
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
				local highlight_augroup = vim.api.nvim_create_augroup("kickstart-lsp-highlight", { clear = false })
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
					group = vim.api.nvim_create_augroup("kickstart-lsp-detach", { clear = true }),
					callback = function(event2)
						vim.lsp.buf.clear_references()
						vim.api.nvim_clear_autocmds({ group = "kickstart-lsp-highlight", buffer = event2.buf })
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

	-- LSP servers and clients are able to communicate to each other what features they support.
	--  By default, Neovim doesn't support everything that is in the LSP specification.
	--  When you add blink.cmp, luasnip, etc. Neovim now has *more* capabilities.
	--  So, we create new capabilities with blink.cmp, and then broadcast that to the servers.
	local capabilities = vim.lsp.protocol.make_client_capabilities()

	capabilities = vim.tbl_deep_extend("force", capabilities, require("blink.cmp").get_lsp_capabilities({}, false))

	-- disable semanticTokens
	local on_init = function(client, _)
		if client.supports_method("textDocument/semanticTokens") then
			client.server_capabilities.semanticTokensProvider = nil
		end
	end

	-- capabilities = vim.tbl_deep_extend('force', capabilities, {
	--   textDocument = {
	--     foldingRange = {
	--       dynamicRegistration = false,
	--       lineFoldingOnly = true,
	--     },
	--   },
	-- })

	-- Enable the following language servers
	--  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
	--
	--  Add any additional override configuration in the following tables. Available keys are:
	--  - cmd (table): Override the default command used to start the server
	--  - filetypes (table): Override the default list of associated filetypes for the server
	--  - capabilities (table): Override fields in capabilities. Can be used to disable certain LSP features.
	--  - settings (table): Override the default settings passed when initializing the server.
	--        For example, to see the options for `lua_ls`, you could go to: https://luals.github.io/wiki/settings/
	vim.lsp.config("*", { capabilities = capabilities, on_init = on_init })

	vim.lsp.config("lua_ls", {
		on_init = function(client)
			if client.workspace_folders then
				local path = client.workspace_folders[1].name
				if
					path ~= vim.fn.stdpath("config")
					and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
				then
					return
				end
			end

			client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
				runtime = {
					version = "LuaJIT",
					path = { "lua/?.lua", "lua/?/init.lua" },
				},
				workspace = {
					checkThirdParty = false,
					-- NOTE: this is a lot slower and will cause issues when working on your own configuration.
					--  See https://github.com/neovim/nvim-lspconfig/issues/3189
					library = vim.tbl_extend("force", vim.api.nvim_get_runtime_file("", true), {
						"${3rd}/luv/library",
						"${3rd}/busted/library",
					}),
				},
			})
		end,
		settings = {
			Lua = {},
		},
	})

	-- rust
	vim.lsp.config("rust_analyzer", {
		settings = {
			["rust-analyzer"] = {
				cargo = {
					allFeatures = true,
				},
				procMacro = {
					enable = true,
				},
				diagnostics = {
					disabled = { "unresolved-proc-macro" },
				},
			},
		},
	})

	-- go
	vim.lsp.config("gopls", {
		settings = {
			gopls = {
				analyses = {
					ST1003 = true,
					fieldalignment = false,
					fillreturns = true,
					nilness = true,
					nonewvars = true,
					shadow = true,
					undeclaredname = true,
					unreachable = true,
					unusedparams = true,
					unusedwrite = true,
					useany = true,
				},
				codelenses = {
					gc_details = true, -- Show a code lens toggling the display of gc's choices.
					generate = true, -- show the `go generate` lens.
					regenerate_cgo = true,
					test = true,
					tidy = true,
					upgrade_dependency = true,
					vendor = true,
				},
				hints = {
					assignVariableTypes = true,
					compositeLiteralFields = true,
					compositeLiteralTypes = true,
					constantValues = true,
					functionTypeParameters = true,
					parameterNames = true,
					rangeVariableTypes = true,
				},
				buildFlags = { "-tags", "integration" },
				completeUnimported = true,
				diagnosticsDelay = "500ms",
				gofumpt = true,
				matcher = "Fuzzy",
				semanticTokens = true,
				staticcheck = true,
				symbolMatcher = "fuzzy",
				usePlaceholders = true,
			},
		},
	})

	-- json
	vim.lsp.config("jsonls", {
		on_new_config = function(config)
			if not config.settings.json.schemas then
				config.settings.json.schemas = {}
			end
			vim.list_extend(config.settings.json.schemas, require("schemastore").json.schemas())
		end,
		settings = { json = { validate = { enable = true } } },
	})

	-- yaml
	vim.lsp.config("yamlls", {
		settings = {
			yaml = {
				schemaStore = {
					-- You must disable built-in schemaStore support if you want to use
					-- this plugin and its advanced options like `ignore`.
					enable = true,
				},
				schemas = require("schemastore").yaml.schemas(),
			},
		},
	})

	require("lspconfig.configs").vtsls = require("vtsls").lspconfig

	-- typescript
	vim.lsp.config("vtsls", {
		settings = {
			typescript = {
				updateImportsOnFileMove = { enabled = "always" },
				inlayHints = {
					parameterNames = { enabled = "all" },
					parameterTypes = { enabled = true },
					variableTypes = { enabled = true },
					propertyDeclarationTypes = { enabled = true },
					functionLikeReturnTypes = { enabled = true },
					enumMemberValues = { enabled = true },
				},
			},
			javascript = {
				updateImportsOnFileMove = { enabled = "always" },
				inlayHints = {
					parameterNames = { enabled = "literals" },
					parameterTypes = { enabled = true },
					variableTypes = { enabled = true },
					propertyDeclarationTypes = { enabled = true },
					functionLikeReturnTypes = { enabled = true },
					enumMemberValues = { enabled = true },
				},
			},
			vtsls = {
				enableMoveToFileCodeAction = true,
			},
		},
	})

	-- eslint
	vim.lsp.config("eslint", {
		settings = {
			workingDirectories = { mode = "auto" },
			useFlatConfig = false, -- WARNING: Error with projen projects config old format https://github.com/projen/projen/issues/3950
			format = { enable = true },
		},
	})

	-- c and c++
	vim.lsp.config("clangd", {
		capabilities = vim.tbl_extend("force", capabilities, {
			offsetEncoding = { "utf-8", "utf-16" },
			textDocument = {
				completion = {
					editsNearCursor = true,
				},
			},
		}),
	})

	-- python
	vim.lsp.config("pyrefly", {
		cmd = { "pyrefly", "lsp" },
	})

	vim.lsp.config("roslyn", {
		settings = {
			["csharp|inlay_hints"] = {
				csharp_enable_inlay_hints_for_implicit_object_creation = true,
				csharp_enable_inlay_hints_for_implicit_variable_types = true,
			},
			["csharp|code_lens"] = {
				dotnet_enable_references_code_lens = true,
			},
		},
	})

	-- html
	vim.lsp.config("html", {
		filetypes = { "blade", "php", "html" },
	})

	-- graphql
	vim.lsp.config("graphql", {
		settings = {
			graphql = {
				validate = true,
				validateAll = true,
				lint = true,
				completion = true,
				completionType = "schema",
				schema = {
					[".graphql"] = "graphql-config-raw",
					[".graphqlconfig"] = "graphql-config",
					[".gql"] = "graphql-config-raw",
					[".gqlconfig"] = "graphql-config",
				},
				-- experimental: Enable experimental features
				experimental = {
					-- Enable experimental schema validation
					schemaValidation = true,
					-- Enable experimental fragment autocompletion
					fragmentAutocompletion = true,
					-- Enable experimental query autocompletion
					queryAutocompletion = true,
					-- Enable experimental validation for queries
					queryValidation = true,
				},
				extensions = {
					[".graphql"] = "graphql",
					[".graphqlconfig"] = "json",
					[".gql"] = "graphql",
					[".gqlconfig"] = "json",
				},
			},
		},
	})

	vim.lsp.config("emmet-language-server", {
		cmd = { "emmet-language-server", "--stdio" },
		filetypes = {
			"astro",
			"css",
			"eruby",
			"html",
			"htmlangular",
			"htmldjango",
			"javascriptreact",
			"less",
			"pug",
			"sass",
			"blade",
			"php",
			"scss",
			"svelte",
			"templ",
			"typescriptreact",
			"vue",
		},
		root_markers = { ".git" },
	})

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
	add({ "https://github.com/stevearc/conform.nvim" })

	-- See also:
	-- - `:h Conform`
	-- - `:h conform-options`
	-- - `:h conform-formatters`
	require("conform").setup({
		notify_on_error = false,
		format_on_save = function(bufnr)
			-- Disable "format_on_save lsp_fallback" for languages that don't
			-- have a well standardized coding style. You can add additional
			-- languages here or re-enable it for the disabled ones.
			if vim.g.disable_autoformat then
				return nil
			else
				return {
					timeout_ms = 5000,
					lsp_format = "fallback",
				}
			end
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
			blade = { "blade-formatter" },
			php = { "php_cs_fixer" },
			xml = { "xmlformat" },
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
