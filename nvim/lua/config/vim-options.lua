vim.opt.expandtab = true
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.g.markdown_recommended_style = 0

vim.g.mapleader = " "
vim.g.background = "dark"
vim.opt.termguicolors = true

vim.opt.swapfile = false


vim.keymap.set("n", "<leader>h", "<Cmd>nohlsearch<CR>", { silent = true, desc = "Clear search highlight" })

vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.clipboard = "unnamedplus"

vim.opt.wrap = false
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "tex", "markdown" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.breakindent = true
		vim.opt_local.showbreak = "↳ "
	end,
})

vim.keymap.set({ "n", "v" }, "j", function()
  return vim.v.count == 0 and "gj" or "j"
end, { expr = true, silent = true })

vim.keymap.set({ "n", "v" }, "k", function()
  return vim.v.count == 0 and "gk" or "k"
end, { expr = true, silent = true })

vim.opt.cursorline = true
vim.opt.cursorcolumn = true

vim.opt.autoread = true

