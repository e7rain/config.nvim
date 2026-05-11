local add = vim.pack.add
local now, later, gh = Config.now, Config.later, Config.gh

-- now(function()
-- 	vim.pack.add({ gh("vague-theme/vague.nvim") })
-- 	require("vague").setup({
-- 		transparent = false, -- enable transparent background
-- 		italic = true, -- enable italic text
-- 		bold = true, -- enable bold text
-- 	})
--
-- 	vim.cmd.colorscheme("vague")
-- end)

now(function()
	vim.pack.add({ gh("54L1M/Oshen.nvim") })
	require("oshen").setup({
		transparent = false, -- enable transparent background
	})

	vim.cmd.colorscheme("Oshen")
end)

now(function()
	add({ { src = gh("yonatanperel/lake-dweller.nvim") } })

	-- require("lake-dweller").setup({
	-- 	variant = "ocean-dweller", -- "lake-dweller", "pond-dweller", or "ocean-dweller"
	-- 	transparent = false, -- enable transparent background
	-- 	italics = true, -- enable italic text
	-- 	-- float_background = true, -- distinct background for floating windows
	-- })

	-- vim.cmd("colorscheme lake-dweller")
end)

now(function()
	add({
		{ src = gh("oskarnurm/koda.nvim") },
	})

	require("koda").setup({
		styles = {
			comments = { italic = true },
		},
	})

	-- vim.cmd("colorscheme koda-dark")
end)
