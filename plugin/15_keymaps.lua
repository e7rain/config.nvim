-- ┌─────────────────┐
-- │ Custom mappings │
-- └─────────────────┘
--
-- This file contains definitions of custom general and Leader mappings.

-- General mappings ===========================================================

-- Use this section to add custom general mappings. See `:h vim.keymap.set()`.

-- An example helper to create a Normal mode mapping
local nmap = function(lhs, rhs, desc)
	-- See `:h vim.keymap.set()`
	vim.keymap.set("n", lhs, rhs, { desc = desc })
end
-- Paste linewise before/after current line

-- Usage: `yiw` to yank a word and `]p` to put it on the next line.
nmap("[p", '<Cmd>exe "iput! " . v:register<CR>', "Paste Above")
nmap("]p", '<Cmd>exe "iput "  . v:register<CR>', "Paste Below")

-- stylua: ignore start
-- The next part (until `-- stylua: ignore end`) is aligned manually for easier
-- reading. Consider preserving this or remove `-- stylua` lines to autoformat.

-- Leader mappings ============================================================


-- Helpers for a more concise `<Leader>` mappings.
-- Most of the mappings use `<Cmd>...<CR>` string as a right hand side (RHS) in
-- an attempt to be more concise yet descriptive. See `:h <Cmd>`.
-- This approach also doesn't require the underlying commands/functions to exist
-- during mapping creation: a "lazy loading" approach to improve startup time.
local nmap_leader = function(suffix, rhs, desc)
  vim.keymap.set('n', '<Leader>' .. suffix, rhs, { desc = desc })
end
local xmap_leader = function(suffix, rhs, desc)
  vim.keymap.set('x', '<Leader>' .. suffix, rhs, { desc = desc })
end

nmap_leader('c', '<Cmd>lua MiniBufremove.delete()<CR>',         'Delete buffer')
nmap_leader('bD', '<Cmd>lua MiniBufremove.delete(0, true)<CR>',  'Delete buffer!')


local explorer_open = function()
  local MiniFiles = require 'mini.files'
  local buf_name = vim.api.nvim_buf_get_name(0)
  local path = vim.fn.filereadable(buf_name) == 1 and buf_name or vim.fn.getcwd()
  MiniFiles.open(path)
  MiniFiles.reveal_cwd()
end

local utils = require('custom.utils')

nmap('-', explorer_open, 'Directory')

-- f is for 'Fuzzy Find'. Common usage:
-- - `<Leader>ff` - find files; for best performance requires `ripgrep`
-- - `<Leader>fg` - find inside files; requires `ripgrep`
-- - `<Leader>fh` - find help tag
-- - `<Leader>fr` - resume latest picker
-- - `<Leader>fv` - all visited paths; requires 'mini.visits'
--
-- All these use 'mini.pick'. See `:h MiniPick-overview` for an overview.
local pick_added_hunks_buf = '<Cmd>Pick git_hunks path="%" scope="staged"<CR>'
local pick_workspace_symbols_live = '<Cmd>Pick lsp scope="workspace_symbol_live"<CR>'

local PickBuffers = function()
  local wipeout_cur = function()
    vim.api.nvim_buf_delete(MiniPick.get_picker_matches().current.bufnr, {})
  end
  local buffer_mappings = { wipeout = { char = '<C-d>', func = wipeout_cur } }
  MiniPick.builtin.buffers(local_opts, { mappings = buffer_mappings })
  MiniPick.refresh()
end

nmap_leader('f/', '<Cmd>Pick history scope="/"<CR>',            '"/" history')
nmap_leader('f:', '<Cmd>Pick history scope=":"<CR>',            '":" history')
nmap_leader('fa', '<Cmd>Pick git_hunks scope="staged"<CR>',     'Added hunks (all)')
nmap_leader('fA', pick_added_hunks_buf,                         'Added hunks (buf)')
nmap_leader('<leader>', PickBuffers,                      'Buffers')
nmap_leader('fc', '<Cmd>Pick git_commits<CR>',                  'Commits (all)')
nmap_leader('fC', '<Cmd>Pick git_commits path="%"<CR>',         'Commits (buf)')
nmap_leader('fd', '<Cmd>Pick diagnostic scope="all"<CR>',       'Diagnostic workspace')
nmap_leader('fD', '<Cmd>Pick diagnostic scope="current"<CR>',   'Diagnostic buffer')
nmap_leader('ff', '<Cmd>Pick files<CR>',                        'Files')
nmap_leader('fg', '<Cmd>Pick grep_live<CR>',                    'Grep live')
nmap_leader('fG', '<Cmd>Pick grep pattern="<cword>"<CR>',       'Grep current word')
nmap_leader('fh', '<Cmd>Pick help<CR>',                         'Help tags')
nmap_leader('fH', '<Cmd>Pick hl_groups<CR>',                    'Highlight groups')
nmap_leader('fl', '<Cmd>Pick buf_lines scope="all"<CR>',        'Lines (all)')
nmap_leader('fL', '<Cmd>Pick buf_lines scope="current"<CR>',    'Lines (buf)')
nmap_leader('fn', function ()
  MiniNotify.show_history()
end,                    'Notifications')
nmap_leader('fm', '<Cmd>Pick git_hunks<CR>',                    'Modified hunks (all)')
nmap_leader('fM', '<Cmd>Pick git_hunks path="%"<CR>',           'Modified hunks (buf)')
nmap_leader('fr', '<Cmd>Pick resume<CR>',                       'Resume')
nmap_leader('fR', '<Cmd>Pick lsp scope="references"<CR>',       'References (LSP)')
nmap_leader('fs', pick_workspace_symbols_live,                  'Symbols workspace (live)')
nmap_leader('fS', '<Cmd>Pick lsp scope="document_symbol"<CR>',  'Symbols document')

nmap_leader('ba', utils.bufdelete_all, "Delete All" )
nmap_leader('bd', utils.bufdelete_cur, "Delete" )
nmap_leader('bh', utils.bufdelete_left, "Delete Left" )
nmap_leader('bl', utils.bufdelete_right, "Delete Right" )
nmap_leader('bo', utils.bufdelete_others, "Delete Others" )
nmap_leader('bw', utils.bufwipeout_cur, "Wipeout" )
nmap_leader('bb', PickBuffers,                      'Buffers')

-- g is for 'Git'. Common usage:
-- - `<Leader>gs` - show information at cursor
-- - `<Leader>go` - toggle 'mini.diff' overlay to show in-buffer unstaged changes
-- - `<Leader>gd` - show unstaged changes as a patch in separate tabpage
-- - `<Leader>gL` - show Git log of current file
local git_log_cmd = [[Git log --pretty=format:\%h\ \%as\ │\ \%s --topo-order]]
local git_log_buf_cmd = git_log_cmd .. ' --follow -- %'

nmap_leader('gg', '<Cmd>vertical topleft Git<cr>', 'Fugitive')
nmap_leader('gl', '<Cmd>' .. git_log_cmd .. '<CR>',         'Log')
nmap_leader('gL', '<Cmd>' .. git_log_buf_cmd .. '<CR>',     'Log buffer')
nmap_leader('go', '<Cmd>lua MiniDiff.toggle_overlay()<CR>', 'Toggle overlay')

nmap_leader('ll', '<Cmd>lua vim.lsp.codelens.run()<CR>',        'Lens')
xmap_leader('lf', '<Cmd>lua require("conform").format()<CR>', 'Format selection')

-- m is for 'Map'. Common usage:
-- - `<Leader>mt` - toggle map from 'mini.map' (closed by default)
-- - `<Leader>mf` - focus on the map for fast navigation
-- - `<Leader>ms` - change map's side (if it covers something underneath)
nmap_leader('mf', '<Cmd>lua MiniMap.toggle_focus()<CR>', 'Focus (toggle)')
nmap_leader('mr', '<Cmd>lua MiniMap.refresh()<CR>',      'Refresh')
nmap_leader('ms', '<Cmd>lua MiniMap.toggle_side()<CR>',  'Side (toggle)')
nmap_leader('mt', '<Cmd>lua MiniMap.toggle()<CR>',       'Toggle')

-- o is for 'Other'. Common usage:
-- - `<Leader>oz` - toggle between "zoomed" and regular view of current buffer
nmap_leader('or', '<Cmd>lua MiniMisc.resize_window()<CR>', 'Resize to default width')
nmap_leader('ot', '<Cmd>lua MiniTrailspace.trim()<CR>',    'Trim trailspace')
nmap_leader('oz', '<Cmd>lua MiniMisc.zoom()<CR>',          'Zoom toggle')

-- s is for 'Session'. Common usage:
-- - `<Leader>sn` - start new session
-- - `<Leader>sr` - read previously started session
-- - `<Leader>sd` - delete previously started session
local session_new = 'MiniSessions.write(vim.fn.input("Session name: "))'

nmap_leader('sd', '<Cmd>lua MiniSessions.select("delete")<CR>', 'Delete')
nmap_leader('sn', '<Cmd>lua ' .. session_new .. '<CR>',         'New')
nmap_leader('sr', '<Cmd>lua MiniSessions.select("read")<CR>',   'Read')
nmap_leader('sw', '<Cmd>lua MiniSessions.write()<CR>',          'Write current')


-- Legacy config mappings ============================================================

nmap("<Esc>", "<cmd>nohlsearch<CR>")
-- nmap_leader("q", "<cmd>q!<cr>", "Quit window")
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Code Companion mappings ============================================================

vim.keymap.set({ "n", "v" }, "<Leader>ap", "<cmd>CodeCompanionActions<cr>", { noremap = true, silent = true })
vim.keymap.set({ "n" }, "<Leader>aa", "<cmd>CodeCompanionChat Toggle<cr>", { noremap = true, silent = true })

-- Smart split

vim.keymap.set({ "n", "t" }, "<c-left>", "<Cmd> lua require('smart-splits').resize_left()<CR>")
vim.keymap.set({ "n", "t" }, "<c-down>", "<Cmd> lua require('smart-splits').resize_down()<CR>")
vim.keymap.set({ "n", "t" }, "<c-up>", "<Cmd> lua require('smart-splits').resize_up()<CR>")
vim.keymap.set({ "n", "t" }, "<c-right>", "<Cmd> lua require('smart-splits').resize_right()<CR>")

-- moving between splits
vim.keymap.set("n", "<c-h>", "<Cmd>lua require('smart-splits').move_cursor_left()<CR>", { desc = "move left window" })
vim.keymap.set("n", "<c-j>", "<Cmd>lua require('smart-splits').move_cursor_down()<CR>", { desc = "move down window" })
vim.keymap.set("n", "<c-k>", "<Cmd>lua require('smart-splits').move_cursor_up()<CR>", { desc = "move up window" })
vim.keymap.set("n", "<c-l>", "<Cmd>lua require('smart-splits').move_cursor_right()<CR>", { desc = "move right window" })

nmap_leader("xx", "<cmd>Trouble diagnostics toggle filter.buf=0 focus=true<cr>", "Trouble diagnostics")

-- Snack mappings
vim.keymap.set(
	{ "n", "t" },
	"<c-space>",
	'<Cmd>lua require("snacks.terminal").toggle()<CR>',
	{ desc = "Toggle terminal" }
)

nmap_leader("gG", '<Cmd>lua require("snacks.lazygit").open()<CR>', "Lazygit open")

-- DAP mappings
-- stylua: ignore start
nmap_leader("db", "<Cmd>lua require('dap').toggle_breakpoint()<CR>", "toggle breakpoint")
nmap_leader("dc", "<Cmd>lua require('dap').continue()<CR>", "debugging debug")
nmap_leader("dC", "<Cmd>lua require('dap').run_to_cursor()<CR>", "run to cursor")
nmap_leader("dt", "<Cmd>lua require('dap').terminate()<CR>", "debug terminate")
nmap_leader("dr", "<Cmd>DapViewJump repl<CR>", "debug repl toggle")
nmap_leader("du", "<Cmd>lua require('dap-view').toggle()<CR>", "Toggle nvim-dap-view")
nmap_leader("dK", function() require("dap.ui.widgets").hover(nil, { border = "single" }) end, "debug hover")
nmap_leader("ds", function() local widgets = require("dap.ui.widgets") widgets.centered_float(widgets.scopes, { border = "single" }) end, "Window scopes")
nmap_leader("dB", function() require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: ")) end, "breakpoint condition")

-- Neotest mappings

nmap_leader("td", function() require("neotest").run.run({ strategy = "dap" }) end, "Debug test")
nmap_leader("ta", function() require("neotest").run.run(vim.fn.expand("%")) end  , "Run all test file")
nmap_leader("ts", "<Cmd>lua require('neotest').summary.toggle()<CR>"             , "Summary test")
nmap_leader("tt", "<Cmd>lua require('neotest').run.run()<CR>"                    , "Test file")
nmap_leader("tp", "<Cmd>lua require('neotest').output.open()<CR>"                , "Preview test")
nmap_leader("tP", "<Cmd>lua require('neotest').output_panel.toggle()<CR>"        , "Preview all test")
nmap(       "[t", "<Cmd>lua require('neotest').jump.prev()<CR>"                  , "Jump prev test")
nmap(       "]t", "<Cmd>lua require('neotest').jump.next()<CR>"                  , "Jump next test")

nmap_leader('q', vim.diagnostic.setloclist, 'Open diagnostic [Q]uickfix list')


-- toggles
nmap_leader("us", "<Cmd>set spell!<CR>", "Toggle spell check")
nmap_leader("uf", "<Cmd>FormatToggle<CR>", "Toggle format document on save")
nmap_leader("uc", utils.colorscheme_toggle, "Toggle color background")

-- stylua: ignore end
