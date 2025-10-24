return {
	-- 파일 트리
	{
		"nvim-neo-tree/neo-tree.nvim",
		cmd = "Neotree",
		dependencies = { "nvim-lua/plenary.nvim", "nvim-tree/nvim-web-devicons", "MunifTanjim/nui.nvim" },
		opts = {
			window = { width = 28 },
			filesystem = {
				follow_current_file = { enabled = true },
				hijack_netrw_behavior = "open_default",
				filtered_items = { hide_dotfiles = false, hide_gitignored = true },
			},
		},
		keys = {
			{ "<leader>e", "<cmd>Neotree toggle<cr>", desc = "Explorer" },
			{ "<leader>E", "<cmd>Neotree reveal<cr>", desc = "Explorer (reveal current file)" },
		},
	},

	-- Telescope + fzf-native
	{
		"nvim-telescope/telescope.nvim",
		cmd = "Telescope",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
		},
		config = function()
			local telescope = require("telescope")
			telescope.setup({
				defaults = {
					mappings = { i = { ["<C-k>"] = "move_selection_previous", ["<C-j>"] = "move_selection_next" } },
					file_ignore_patterns = { ".git/", "build/", "node_modules/" },
				},
				pickers = { find_files = { hidden = true } },
			})
			pcall(telescope.load_extension, "fzf")

			local map = vim.keymap.set
			map("n", "<leader>ff", "<cmd>Telescope find_files<cr>", { desc = "Find Files" })
			map("n", "<leader>fg", "<cmd>Telescope live_grep<cr>", { desc = "Live Grep" })
			map("n", "<leader>fb", "<cmd>Telescope buffers<cr>", { desc = "Buffers" })
			map("n", "<leader>fh", "<cmd>Telescope help_tags<cr>", { desc = "Help" })
			map("n", "<leader>fs", "<cmd>Telescope lsp_document_symbols<cr>", { desc = "Doc Symbols" })
			map("n", "<leader>fS", "<cmd>Telescope lsp_workspace_symbols<cr>", { desc = "WS Symbols" })
		end,
	},

	-- 프로젝트 루트/목록
	{
		"ahmedkhalf/project.nvim",
		event = "VeryLazy",
		opts = {
			detection_methods = { "lsp", "pattern" },
			patterns = {
				".git",
				"CMakeLists.txt",
				"Makefile",
				"compile_commands.json",
				"pyproject.toml",
				"package.json",
			},
			silent_chdir = true,
		},
		config = function(_, opts)
			require("project_nvim").setup(opts)
			require("telescope").load_extension("projects")
			vim.keymap.set("n", "<leader>pp", "<cmd>Telescope projects<cr>", { desc = "Projects" })
		end,
	},

	-- 진단/리스트
	{
		"folke/trouble.nvim",
		cmd = { "Trouble" },
		opts = { use_diagnostic_signs = true },
		keys = {
			{ "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (workspace)" },
			{ "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Diagnostics (buffer)" },
			{ "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix" },
			{ "<leader>xl", "<cmd>Trouble loclist toggle<cr>", desc = "Loclist" },
		},
	},

	-- TODO/FIXME 등 주석 탐색
	{ "folke/todo-comments.nvim", event = "VeryLazy", opts = {} },
}
