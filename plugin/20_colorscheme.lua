local add = vim.pack.add
local now, later, gh = Config.now, Config.later, Config.gh

now(function()
	vim.pack.add({ "https://github.com/vague-theme/vague.nvim" })
	require("vague").setup({
		transparent = false, -- enable transparent background
		italic = true, -- enable italic text
		bold = true, -- enable bold text
	})
	-- vim.cmd.colorscheme("vague")
end)

-- now(function()
-- 	add({ { src = gh("AlexvZyl/nordic.nvim") } })
--
-- 	require("nordic").load()
-- end)

now(function()
	add({ { src = gh("yonatanperel/lake-dweller.nvim") } })

	require("lake-dweller").setup({
		variant = "ocean-dweller", -- "lake-dweller", "pond-dweller", or "ocean-dweller"
		transparent = false, -- enable transparent background
		italics = true, -- enable italic text
		-- float_background = true, -- distinct background for floating windows
	})

	vim.cmd("colorscheme lake-dweller")
end)

-- later(function()
-- 	add({
-- 		{ src = gh("oskarnurm/koda.nvim") },
-- 	})
--
-- 	require("koda").setup({
-- 		styles = {
-- 			comments = { italic = true },
-- 		},
-- 	})
-- end)
