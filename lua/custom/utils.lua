local bufremove = require("mini.bufremove")
local M = {}

--- @param action '"delete"'|'"wipeout"'
--- @param selection '"all"'|'"current"'|'"others"'|'"left"'|'"right"'
--- @param force boolean
local function remove_buffers(action, selection, force)
	local cur = vim.api.nvim_get_current_buf()

	local valid_actions = { delete = true, wipeout = true }

	if not valid_actions[action] then
		vim.notify("Invalid action: " .. action, vim.log.levels.ERROR)
		return
	end

	local valid_selections = { all = true, current = true, others = true, left = true, right = true }

	if not valid_selections[selection] then
		vim.notify("Invalid selection: " .. selection, vim.log.levels.ERROR)
		return
	end

	local bufs = vim.api.nvim_list_bufs()

	for _, buf in ipairs(bufs) do
		local delete = selection == "all"
			or (selection == "current" and buf == cur)
			or (selection == "others" and buf ~= cur)
			or (selection == "left" and buf < cur)
			or (selection == "right" and buf > cur)

		if vim.fn.buflisted(buf) == 1 and delete then
			bufremove[action](buf, force)
		end
	end
end

M.bufdelete_all = function()
	remove_buffers("delete", "all", false)
end
M.bufdelete_cur = function()
	remove_buffers("delete", "current", false)
end
M.bufdelete_left = function()
	remove_buffers("delete", "left", false)
end
M.bufdelete_others = function()
	remove_buffers("delete", "others", false)
end
M.bufdelete_right = function()
	remove_buffers("delete", "right", false)
end
M.bufwipeout_cur = function()
	remove_buffers("wipeout", "current", false)
end

M.colorscheme_toggle = function()
	local background = vim.o.background
	local new_scheme
	if background == "light" then
		vim.o.background = "dark"
		new_scheme = "token-flint"
	else
		vim.o.background = "light"
		new_scheme = "token-flint"
	end

	vim.cmd("colorscheme " .. new_scheme)
end

return M
