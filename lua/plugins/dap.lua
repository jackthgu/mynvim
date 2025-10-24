return {
	{ "mfussenegger/nvim-dap", lazy = true },
	{
		"rcarriga/nvim-dap-ui",
		dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
		rocks = false,
		config = function()
			local dap, dapui = require("dap"), require("dapui")
			dapui.setup()
			dap.listeners.before.attach.dapui_config = function()
				dapui.open()
			end
			dap.listeners.before.launch.dapui_config = function()
				dapui.open()
			end
			dap.listeners.before.event_terminated.dapui_config = function()
				dapui.close()
			end
			dap.listeners.before.event_exited.dapui_config = function()
				dapui.close()
			end
			local map = vim.keymap.set
			map("n", "<F5>", dap.continue, { desc = "DAP Continue" })
			map("n", "<F10>", dap.step_over, { desc = "DAP Step Over" })
			map("n", "<F11>", dap.step_into, { desc = "DAP Step Into" })
			map("n", "<S-F11>", dap.step_out, { desc = "DAP Step Out" })
			map("n", "<F9>", dap.toggle_breakpoint, { desc = "DAP Toggle Breakpoint" })
		end,
	},
	{
		"jay-babu/mason-nvim-dap.nvim",
		dependencies = { "williamboman/mason.nvim", "mfussenegger/nvim-dap" },
		opts = {
			automatic_installation = true,
			handlers = {},
			ensure_installed = { "python", "codelldb", "delve" }, -- python, C/C++, Go
		},
	},

	-- Python 확장 (debugpy 필요)
	{
		"mfussenegger/nvim-dap-python",
		ft = "python",
		dependencies = { "mfussenegger/nvim-dap" },
		config = function()
			local ok, dappy = pcall(require, "dap-python")
			if not ok then
				return
			end

			-- 가능한 python(또는 어댑터) 경로를 최대한 안정적으로 탐색
			local function find_python()
				-- 1) 활성 venv/conda
				if vim.env.VIRTUAL_ENV and vim.fn.executable(vim.env.VIRTUAL_ENV .. "/bin/python") == 1 then
					return vim.env.VIRTUAL_ENV .. "/bin/python"
				end
				if vim.env.CONDA_PREFIX and vim.fn.executable(vim.env.CONDA_PREFIX .. "/bin/python") == 1 then
					return vim.env.CONDA_PREFIX .. "/bin/python"
				end
				-- 2) uv 지원 (신규권장)
				if vim.fn.executable("uv") == 1 then
					return "uv" -- README: require('dap-python').setup("uv") 허용
				end
				-- 3) Mason이 설치한 debugpy의 내부 venv
				local ok_mason, registry = pcall(require, "mason-registry")
				if ok_mason and registry.is_installed("debugpy") then
					local pkg = registry.get_package("debugpy")
					local root = pkg:get_install_path()
					local py = root .. "/venv/bin/python"
					if vim.fn.executable(py) == 1 then
						return py
					end
					local adapter = root .. "/venv/bin/debugpy-adapter"
					if vim.fn.executable(adapter) == 1 then
						return adapter
					end
				end
				-- 4) 최종 폴백: 전역 python3
				return vim.g.python3_host_prog or "python3"
			end

			dappy.setup(find_python())

			-- 편의 키 (테스트/선택 디버깅)
			local map = vim.keymap.set
			map("n", "<leader>dn", function()
				dappy.test_method()
			end, { desc = "DAP Python: Test Method" })
			map("n", "<leader>df", function()
				dappy.test_class()
			end, { desc = "DAP Python: Test Class" })
			map("v", "<leader>ds", function()
				dappy.debug_selection()
			end, { desc = "DAP Python: Debug Selection" })
		end,
	},
}
