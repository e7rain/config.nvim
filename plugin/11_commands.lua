vim.api.nvim_create_user_command("BigFile", function(opts)
	local file = opts.args

	-- buffer nuevo sin nombre
	local buf = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_set_current_buf(buf)

	-- opciones locales del buffer
	vim.bo[buf].syntax = ""
	vim.bo[buf].filetype = ""

	-- abre sin disparar autocomandos (plugins, filetype, syntax)
	vim.cmd("noautocmd vsplit " .. file)
end, { nargs = 1, complete = "file" })
