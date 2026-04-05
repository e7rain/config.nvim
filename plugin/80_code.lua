Config.on_event("BufRead~package.json", function()
	vim.pack.add({
		{ src = "https://www.github.com/vuki656/MunifTanjim/nui.nvim" },
		{ src = "https://www.github.com/vuki656/package-info.nvim" },
	})

	require("package-info").setup({})
end)
