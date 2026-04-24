local now, gh = Config.now, Config.gh
local add = vim.pack.add

now(function()
	add({
		{ src = gh("nvim-lua/plenary.nvim") },
		{ src = gh("nvim-neotest/nvim-nio") },
	})
end)
