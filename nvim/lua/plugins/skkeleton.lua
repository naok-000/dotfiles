return {
	{
		"vim-skk/skkeleton",
		dependencies = { "vim-denops/denops.vim" },
		config = function()
			local skk_dir = vim.fn.expand("~/.local/skk")

			-- Mirrors the list in nix/modules/dev/skk.nix, which converts every
			-- dictionary to UTF-8. The encoding stays explicit: skkeleton's
			-- encoding.detect misreads JIS3_4 as "UNICODE".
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
					-- DDSKK's user dictionary, read-only here; its new words appear
					-- on the next start.
					dictionary("skk-jisyo.utf8"),
				},
				completionRankFile = skk_dir .. "/rank.json",
				eggLikeNewline = true,
				markerHenkan = "",
				markerHenkanSelect = "",
				-- Separate from DDSKK's: see nix/modules/dev/skk.nix.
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

			vim.api.nvim_set_keymap("i", "<C-j>", "<Plug>(skkeleton-enable)", { noremap = true })
			vim.api.nvim_set_keymap("c", "<C-j>", "<Plug>(skkeleton-enable)", { noremap = true })
			vim.api.nvim_set_keymap("t", "<C-j>", "<Plug>(skkeleton-enable)", { noremap = true })
		end,
	},
}
