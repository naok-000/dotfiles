-- Keep private vault locations out of the repo.
local vault_path = vim.env.OBSIDIAN_VAULT_PATH

return {
	"epwalsh/obsidian.nvim",
	version = "*",
	enabled = vault_path ~= nil,
	lazy = true,
	ft = "markdown",
	dependencies = {
		"nvim-lua/plenary.nvim",

	},
	opts = {
		workspaces = {
			{
				name = "obsidian",
				path = vault_path,
			},
		},
		notes_subdir = "notes",
		new_notes_location = "notes_subdir",
		note_id_func = function(title)
			local chars = "abcdefghijklmnopqrstuvwxyz0123456789"
			if not vim.g.obsidian_random_seeded then
				math.randomseed(os.time() + math.floor(vim.uv.hrtime() % 1000000))
				vim.g.obsidian_random_seeded = true
			end

			local slug = (title or "note"):lower()
			slug = slug:gsub("%s+", "-"):gsub("[^a-z0-9-]", ""):gsub("%-+", "-"):gsub("^%-", ""):gsub("%-$", "")
			if slug == "" then
				slug = "note"
			end

			local suffix = {}
			for _ = 1, 6 do
				local i = math.random(#chars)
				suffix[#suffix + 1] = chars:sub(i, i)
			end

			return string.format("%s-%s", slug, table.concat(suffix))
		end,
		daily_notes = {
			folder = "notes/daily",
			date_format = "%Y-%m-%d",
			alias_format = "%B %-d, %Y",
			default_tags = { "daily-notes" },
			template = nil,
		},

	},
}
