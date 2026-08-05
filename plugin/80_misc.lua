local add = vim.pack.add
local gh, now = Config.gh, Config.now

now(function()
	add({
		{ src = gh("aklt/plantuml-syntax") },
		{ src = gh("charlesnicholson/plantuml.nvim") },
	})
	require("plantuml").setup({
		use_docker = true, -- Enable Docker PlantUML server
		docker_image = "plantuml/plantuml-server:jetty", -- Docker image
		docker_port = 8080, -- Host port for container
		docker_remove_on_stop = false, -- Keep container after stopping
	})
end)
