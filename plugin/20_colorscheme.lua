local add = vim.pack.add
local now, gh = Config.now, Config.gh

now(function()
	add({
		{ src = gh("Aejkatappaja/cendre") },
	})

	require("cendre").setup({
		background = "hard",
		-- transparent = true,
		-- dim_inactive = true,
		on_highlights = function(hl, c)
			hl.DiffDelete = {
				bg = c.del,
				fg = c.gutter,
			}
		end,
	})

	vim.o.background = "dark"
	vim.cmd.colorscheme("cendre")
end)
