return {
	servers = {
		["aws-mcp"] = {
			["cmd"] = {
				"uvx",
				"--python",
				"3.13",
				"--override",
				"/home/ender/.config/uv/mcp-proxy-overrides.txt",
				"mcp-proxy-for-aws-cli@latest",
				"https://aws-mcp.us-east-1.api.aws/mcp",
			},
			["env"] = {
				AWS_MCP_PROXY_PROFILES = "itglobers cbt integrations",
			},
		},
		["aws-pricing"] = {
			cmd = { "uvx", "awslabs.aws-pricing-mcp-server@latest" },
			env = {
				FASTMCP_LOG_LEVEL = "ERROR",
			},
		},
		["aws-billing-cost-management"] = {
			cmd = { "uvx", "awslabs.billing-cost-management-mcp-server@latest" },
			env = {
				FASTMCP_LOG_LEVEL = "ERROR",
			},
		},
		["aws-documentation"] = {
			cmd = { "uvx", "awslabs.aws-documentation-mcp-server@latest" },
			env = {
				FASTMCP_LOG_LEVEL = "ERROR",
				AWS_DOCUMENTATION_PARTITION = "aws",
				MCP_USER_AGENT = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36",
			},
		},
		["vtex-developer"] = {
			cmd = { "npx", "-y", "@vtex/developer-mcp" },
		},
		["shopify-dev-mcp"] = {
			cmd = { "npx", "-y", "@shopify/dev-mcp@latest" },
		},
		["azure"] = {
			cmd = {
				"npx",
				"-y",
				"@azure/mcp@latest",
				"server",
				"start",
			},
			["tools"] = {
				"*",
			},
		},
	},
	-- opts = {
	-- 	default_servers = { "sequential-thinking" },
	-- },
}
