local capabilities = require("custom.lsp").capabilities

return {
	capabilities = vim.tbl_extend("force", capabilities, {
		offsetEncoding = { "utf-8", "utf-16" },
		textDocument = {
			completion = {
				editsNearCursor = true,
			},
		},
	}),
}
