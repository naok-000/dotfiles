return {
	{
		"vim-skk/skkeleton",
		dependencies = { "vim-denops/denops.vim" },
		config = function()
			local skk_dir = vim.fn.expand("~/.local/skk")

			-- 全辞書 UTF-8．上流は EUC だが，JIS X 0213 を含む辞書
			-- （JIS3_4 など．① ❶ ㋐ はここにある）は euc-jis-2004 で，
			-- skkeleton はこれを復号できない．nix/modules/dev/skk.nix が
			-- ビルド時に変換している．
			--
			-- エンコーディングは省略せず明示する．省略すると skkeleton は
			-- encoding.detect に委ねるが，これは JIS3_4 系を "UNICODE" と
			-- 誤判定するなど当てにならない．
			local function dictionary(name)
				return { skk_dir .. "/" .. name, "utf-8" }
			end

			local skkeleton_config = {
				globalDictionaries = {
					dictionary("SKK-JISYO.L"),
					dictionary("SKK-JISYO.itaiji"),
					dictionary("SKK-JISYO.itaiji.JIS3_4"),
					dictionary("SKK-JISYO.JIS2"),
					dictionary("SKK-JISYO.JIS2004"),
					dictionary("SKK-JISYO.JIS3_4"),
					dictionary("SKK-JISYO.law"),
					dictionary("SKK-JISYO.mazegaki"),
					dictionary("SKK-JISYO.geo"),
					dictionary("SKK-JISYO.station"),
					dictionary("SKK-JISYO.zipcode"),
					dictionary("SKK-JISYO.office.zipcode"),
					dictionary("SKK-JISYO.china_taiwan"),
					dictionary("SKK-JISYO.okinawa"),
					dictionary("SKK-JISYO.edict"),
					dictionary("SKK-JISYO.propernoun"),
					dictionary("SKK-JISYO.jinmei"),
					dictionary("SKK-JISYO.fullname"),
					dictionary("SKK-JISYO.assoc"),
					-- ddskk のユーザ辞書．読み取り専用の検索対象として登録して
					-- おくことで，Emacs で登録した語をここでも変換できる．
					-- 反映は次回起動時．
					dictionary("skk-jisyo.utf8"),
				},
				completionRankFile = skk_dir .. "/rank.json",
				eggLikeNewline = true,
				markerHenkan = "",
				markerHenkanSelect = "",
				-- ddskk とは別ファイル．両者とも確定のたびにユーザ辞書を丸ごと
				-- 書き換える（skkeleton は immediatelyDictionaryRW，ddskk は
				-- skk-save-jisyo-instantly）ので，共有すると後に保存した側が
				-- 相手の登録語を黙って捨てる．詳細は nix/modules/dev/skk.nix．
				userDictionary = skk_dir .. "/skk-jisyo.skkeleton.utf8",
			}

			vim.fn["skkeleton#config"](skkeleton_config)

			vim.api.nvim_create_augroup("skkeleton_user_config", { clear = true })
			vim.api.nvim_create_autocmd("User", {
				group = "skkeleton_user_config",
				pattern = "skkeleton-initialize-pre",
				callback = function()
					vim.fn["skkeleton#register_kanatable"]("rom", {
						[","] = { "，", "" },
						["."] = { "．", "" },
						["("] = { "（", "" },
						[")"] = { "）", "" },
					})
				end,
			})

			-- keybindings
			vim.api.nvim_set_keymap("i", "<C-j>", "<Plug>(skkeleton-enable)", { noremap = true })
			vim.api.nvim_set_keymap("c", "<C-j>", "<Plug>(skkeleton-enable)", { noremap = true })
			vim.api.nvim_set_keymap("t", "<C-j>", "<Plug>(skkeleton-enable)", { noremap = true })
		end,
	},
}
