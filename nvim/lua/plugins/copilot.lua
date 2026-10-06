return {
	"github/copilot.vim",

	cond = function()
		if vim.g.vscode then
			return false
		end

		local plugin_disabled = os.getenv("COPILOT_VIM_DISABLED")
		if not plugin_disabled then
			return true
		else
			return false
		end
	end,
	config = function()
		-- Use the Nix-installed language server (nix/home/packages.nix). Left unset,
		-- copilot.vim falls back to `npx @github/copilot-language-server` and
		-- queries npm on every start. No --stdio: copilot.vim appends it itself.
		vim.g.copilot_command = "copilot-language-server"

		vim.g.copilot_no_tab_map = true
		vim.api.nvim_set_keymap(
			"i",
			"<C-K>",
			'copilot#Accept("<CR>")',
			{ expr = true, replace_keycodes = false, silent = true }
		)
		vim.keymap.set("i", "<C-L>", "<Plug>(copilot-accept-word)")
		vim.keymap.set("i", "<C-]>", "<Plug>(copilot-dismiss)")
	end,
}
