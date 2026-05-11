return {
	servers = {
		["aws-pricing"] = {
			cmd = { "uvx", "awslabs.aws-pricing-mcp-server@latest" },
			env = {
				FASTMCP_LOG_LEVEL = "ERROR",
				AWS_PROFILE = "itglobers",
				AWS_REGION = "us-east-1",
			},
		},
		["aws-cost-explorer"] = {
			cmd = { "uvx", "awslabs.cost-explorer-mcp-server@latest" },
			env = {
				FASTMCP_LOG_LEVEL = "ERROR",
			},
		},
		["aws-iac"] = {
			cmd = { "uvx", "awslabs.aws-iac-mcp-server@latest" },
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
		["sequential-thinking"] = {
			cmd = { "npx", "-y", "@modelcontextprotocol/server-sequential-thinking" },
		},
		["tavily-mcp"] = {
			cmd = { "npx", "-y", "tavily-mcp@latest" },
		},
	},
	-- opts = {
	-- 	default_servers = { "sequential-thinking" },
	-- },
}
