return {
	chat = {

		completion_provider = "blink",
		keymaps = {
			close = false,
			stop = {
				modes = {
					n = "<C-c>",
				},
				callback = "keymaps.stop",
				description = "Stop Request",
			},
		},
	},
	cli = {
		agent = "opencode",
		agents = {
			opencode = {
				cmd = "opencode",
				args = {},
				description = "Opencode cli",
				provider = "terminal",
			},
		},
	},
}
