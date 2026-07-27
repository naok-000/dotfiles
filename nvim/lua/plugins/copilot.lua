return {
	"github/copilot.vim",

	cond = function()
		-- vscodeでは無効化
		if vim.g.vscode then
			return false
		end

		-- COPILOT_VIM_DISABLED が設定されていない場合にのみプラグインを有効化
		local plugin_disabled = os.getenv("COPILOT_VIM_DISABLED")
		if not plugin_disabled then
			return true
		else
			return false
		end
	end,
	config = function()
		-- nix が入れた language server を直接使う（nix/home/packages.nix）．
		-- 未設定だと copilot.vim は既定の npx 経路に入り，起動のたびに
		-- `npx @github/copilot-language-server` で npm に問い合わせる．
		-- g:copilot_command を立てると s:Command() の npx 分岐が無効になる．
		-- --stdio は付けない．copilot.vim 側が自分で足す．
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
