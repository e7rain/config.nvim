local add = vim.pack.add
local gh, on_filetype = Config.gh, Config.on_filetype

on_filetype("puml", function()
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
