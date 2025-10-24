-- lua/plugins/layout.lua
return {
	{
		"folke/edgy.nvim",
		event = "VeryLazy",

		-- Edgy가 권장하는 전역 옵션 적용
		-- (글로벌 상태줄 / splitkeep) + WSL 클립보드 가드
		-- refs: Edgy README (laststatus, splitkeep) & Neovim docs
		-- https://github.com/folke/edgy.nvim
		init = function()
			vim.opt.laststatus = 3
			vim.opt.splitkeep = "screen"

			-- WSL 환경에서만 win32yank 브릿지
			if vim.fn.has("wsl") == 1 then
				vim.g.clipboard = {
					name = "win32yank-wsl",
					copy = { ["+"] = "win32yank.exe -i --crlf", ["*"] = "win32yank.exe -i --crlf" },
					paste = { ["+"] = "win32yank.exe -o --lf", ["*"] = "win32yank.exe -o --lf" },
					cache_enabled = 0,
				}
			end
		end,

		opts = {
			left = {},
			top = {},
			bottom = {},

			-- 우측 에지바: 터미널들 (97-101)
			right = {
				{
					ft = "toggleterm",
					filter = function(buf, win)
						if not buf or buf == 0 then
							return false
						end
						local num = vim.b[buf].toggle_number
						return num and num >= 97 and num <= 101
					end,
					size = { width = 0.22 },
					title = function(buf)
						if not buf or buf == 0 then
							return "Terminal"
						end
						local num = vim.b[buf].toggle_number
						local names = {
							[97] = "Terminal 1",
							[98] = "Terminal 2",
							[99] = "Terminal 3",
							[100] = "Terminal 4",
							[101] = "Terminal 5",
						}
						return names[num] or ("Terminal " .. (num or "?"))
					end,
				},
			},

			options = {},

			animate = { enabled = false },
			exit_when_last = true,
			close_when_all_hidden = true,

			-- 에지바 로컬 키
			keys = {
				["]a"] = function(win)
					win:next({ visible = true, focus = true })
				end,
				["[a"] = function(win)
					win:prev({ visible = true, focus = true })
				end,
			},
		},

		config = function(_, opts)
			require("edgy").setup(opts)
		end,
	},
}
