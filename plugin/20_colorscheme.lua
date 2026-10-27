local add = vim.pack.add
local now, gh = Config.now, Config.gh

now(function()
	add({
		{ src = gh("Aejkatappaja/cendre") },
		{ src = gh("ThorstenRhau/token"), version = vim.version.range("*") },
		{ src = gh("oskarnurm/koda.nvim") },
		{ src = gh("projekt0n/github-nvim-theme") },
	})

	require("github-theme").setup({})

	-- require("cendre").setup({
	-- 	background = "hard",
	-- 	italic_comments = true,
	-- 	-- transparent = true,
	-- 	-- dim_inactive = true,
	-- 	on_highlights = function(hl, c)
	-- 		hl["@string.special.url.kulala_http"] = {
	-- 			bg = c.bg0,
	-- 			fg = c.frost,
	-- 		}
	-- 		hl["@function.method.kulala_http"] = {
	-- 			fg = c.brass,
	-- 			bold = true,
	-- 		}
	-- 		hl.DiffDelete = {
	-- 			bg = c.del,
	-- 			fg = c.gutter,
	-- 		}
	-- 	end,
	-- })

	local token = require("token")

	---@type token.Config
	local config = {
		transparent = false,
		terminal_colors = true,
		plugins = {
			all = true,
		},
	}

	token.setup(config)

	-- vim.o.background = "light"
	-- vim.cmd.colorscheme("minisummer")

	vim.o.background = "dark"
	vim.cmd.colorscheme("github_dark_default")
end)
