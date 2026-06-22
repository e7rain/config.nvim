local add = vim.pack.add
local now, later, gh = Config.now, Config.later, Config.gh

vim.cmd.colorscheme("catppuccin")

now(function()
	vim.pack.add({ gh("54L1M/Oshen.nvim") })
	require("oshen").setup()
end)
