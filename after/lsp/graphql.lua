return {
	settings = {
		graphql = {
			validate = true,
			validateAll = true,
			lint = true,
			completion = true,
			completionType = "schema",
			schema = {
				[".graphql"] = "graphql-config-raw",
				[".graphqlconfig"] = "graphql-config",
				[".gql"] = "graphql-config-raw",
				[".gqlconfig"] = "graphql-config",
			},
			-- experimental: Enable experimental features
			experimental = {
				-- Enable experimental schema validation
				schemaValidation = true,
				-- Enable experimental fragment autocompletion
				fragmentAutocompletion = true,
				-- Enable experimental query autocompletion
				queryAutocompletion = true,
				-- Enable experimental validation for queries
				queryValidation = true,
			},
			extensions = {
				[".graphql"] = "graphql",
				[".graphqlconfig"] = "json",
				[".gql"] = "graphql",
				[".gqlconfig"] = "json",
			},
		},
	},
}
