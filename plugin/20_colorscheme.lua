local add = vim.pack.add
local now, gh = Config.now, Config.gh

now(function()
	add({
		-- { src = gh("54L1M/Oshen.nvim") },
		-- { src = gh("EdenEast/nightfox.nvim") },
		{ src = gh("savq/melange-nvim") },
		{ src = gh("Aejkatappaja/cendre") },
	})

	require("cendre").setup({
		background = "hard", -- "hard" | "medium" | "soft"
		-- italic = false,
	})

	-- require("nightfox").setup({
	-- 	options = {
	-- 		styles = {
	-- 			-- comments = "italic",
	-- 			-- keywords = "bold",
	-- 			-- types = "italic,bold",
	-- 		},
	-- 	},
	-- })

	-- require("oshen").setup({})

	vim.o.background = "dark"
	vim.cmd.colorscheme("cendre")
end)
