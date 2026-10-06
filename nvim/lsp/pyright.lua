return {
	settings = {
		pyright = {
			disableOrganizeImports = true,
		},
		python = {
			analysis = {
				-- Ruff does the linting; pyright stays for types and navigation only.
				ignore = { "*" },
			},
		},
	},
}
