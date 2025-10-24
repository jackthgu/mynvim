return {
	{
		"akinsho/toggleterm.nvim",
		version = "*",
		opts = {
			shade_terminals = true,
			size = 12,
			direction = "horizontal",
			open_mapping = [[<C-`>]],
			persist_mode = false, -- 터미널 모드 유지하지 않음
			start_in_insert = true, -- 터미널 열 때 insert 모드
			insert_mappings = false, -- insert 모드에서 open_mapping 비활성화
			terminal_mappings = false, -- terminal 모드에서 open_mapping 비활성화
		},
		keys = {
			-- 오른쪽 AI 터미널(수직) 열기
			{
				"<leader>at",
				function()
					require("utils.ui").open_right("term")
				end,
				desc = "AI Terminal (Right)",
			},

			-- Claude Code (ACP)
			{
				"<leader>aC",
				function()
					require("utils.ui").open_right("term")
					require("utils.ui").send_to_ai_term("npx @zed-industries/claude-code-acp")
				end,
				desc = "Claude Code (ACP)",
			},

			-- Gemini CLI (ACP)
			{
				"<leader>aG",
				function()
					require("utils.ui").open_right("term")
					require("utils.ui").send_to_ai_term("gemini --experimental-acp")
				end,
				desc = "Gemini CLI (ACP)",
			},

			-- LLM CLI / aider
			{
				"<leader>aL",
				function()
					require("utils.ui").open_right("term")
					require("utils.ui").send_to_ai_term("llm chat")
				end,
				desc = "LLM CLI chat",
			},

			{
				"<leader>aA",
				function()
					require("utils.ui").open_right("term")
					require("utils.ui").send_to_ai_term("aider")
				end,
				desc = "aider",
			},
		},
	},
}
