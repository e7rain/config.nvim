local now, gh, new_autocmd = Config.now, Config.gh, Config.new_autocmd
local add = vim.pack.add

now(function()
	add({ { src = gh("olexsmir/gopher.nvim") } })

	require("gopher").setup({})

	-- (optional) update the plugin's dependencies on updates
	new_autocmd("PackChanged", "*", function(ev)
		if ev.data.spec.name == "gopher.nvim" and vim.tbl_contains({ "install", "update" }, ev.data.kind) then
			vim.cmd.GoInstallDeps()
		end
	end)
end)
