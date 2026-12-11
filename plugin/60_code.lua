local nmap = function(lhs, rhs, desc)
	vim.keymap.set("n", lhs, rhs, { silent = true, noremap = true, buffer = true, desc = desc })
end
local add = vim.pack.add
local gh, on_event = Config.gh, Config.on_event

on_event("BufRead~package.json", function()
	add({
		{ src = gh("MunifTanjim/nui.nvim") },
		{ src = gh("vuki656/package-info.nvim") },
	})

	require("package-info").setup({
		-- autostart = false,
		package_manager = "pnpm",
	})

	-- nmap("<leader>nt", "<cmd>lua require('package-info').toggle()<cr>", "Toggle package info")
	-- nmap("<leader>ni", "<cmd>lua require('package-info').install()<cr>", "Install package")
	-- nmap("<leader>nd", "<cmd>lua require('package-info').delete()<cr>", "Delete package")
	-- nmap("<leader>np", "<cmd>lua require('package-info').change_version()<cr>", "Change package version")
end)
