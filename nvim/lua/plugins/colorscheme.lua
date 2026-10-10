return {
	{
		"miikanissi/modus-themes.nvim",
		lazy = false,
		priority = 1,
		config = function()
			require("modus-themes").setup({
				style = "modus_operandi",
				variants = { modus_operandi = "tinted" },
			})
			vim.cmd([[colorscheme modus]])
		end,
	},
}
