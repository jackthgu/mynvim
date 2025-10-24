-- lua/plugins/ai.lua
return {
	-- ✅ Sidekick: Copilot LSP NES + 내장 AI CLI
	{
		"folke/sidekick.nvim",
		-- Neovim 0.11.2 이상에서만 활성 (README 요구사항)
		enabled = vim.fn.has("nvim-0.11.2") == 1,
		event = "VeryLazy",
		opts = {
			-- 필요시 tmux/zellij 세션 유지:
			-- cli = { mux = { backend = "zellij", enabled = true } },
			-- NES/CLI 세부 옵션은 README 참조
		},
		-- README 기반 기본 키맵
		keys = {
			-- NES: 다음 편집 제안으로 점프/적용 (Normal 모드)
			{
				"<tab>",
				function()
					if not require("sidekick").nes_jump_or_apply() then
						return "<Tab>" -- fallback
					end
				end,
				expr = true,
				mode = { "n" },
				desc = "Sidekick: Goto/Apply Next Edit",
			},
			-- AI CLI 토글/선택/포커스/프롬프트
			{ "<leader>a", "", desc = "+ai", mode = { "n", "v" } },
			{
				"<leader>aa",
				function()
					require("sidekick.cli").toggle({ focus = true })
				end,
				desc = "AI CLI Toggle",
			},
			{
				"<leader>as",
				function()
					require("sidekick.cli").select()
				end,
				desc = "Select AI CLI",
			},
			{
				"<leader>at",
				function()
					require("sidekick.cli").send({ msg = "{this}" })
				end,
				mode = { "n", "x" },
				desc = "Send This",
			},
			{
				"<leader>av",
				function()
					require("sidekick.cli").send({ msg = "{selection}" })
				end,
				mode = { "x" },
				desc = "Send Visual",
			},
			{
				"<leader>ap",
				function()
					require("sidekick.cli").prompt()
				end,
				mode = { "n", "x" },
				desc = "Prompt Library",
			},
			{
				"<c-.>",
				function()
					require("sidekick.cli").focus()
				end,
				mode = { "n", "x", "i", "t" },
				desc = "CLI Focus",
			},
			-- 예: Claude 바로 열기
			{
				"<leader>ac",
				function()
					require("sidekick.cli").toggle({ name = "claude", focus = true })
				end,
				desc = "Claude",
			},
		},
	},

	-- ⛔ (중복 제거) Avante / CodeCompanion 등은 제거 권장
	-- sidekick이 NES/CLI를 모두 제공하므로 유지할 이유가 거의 없습니다.
}
