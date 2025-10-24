-- lua/plugins/lsp.lua
return {
	-- Mason
	{ "williamboman/mason.nvim", build = ":MasonUpdate", config = true },

	-- Mason-LSPConfig 브릿지
	{ "williamboman/mason-lspconfig.nvim", config = true },

	-- nvim-cmp capability 연동
	{ "hrsh7th/cmp-nvim-lsp", lazy = true },

	-- LSP (단일화)
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = {
			"williamboman/mason.nvim",
			"williamboman/mason-lspconfig.nvim",
			"hrsh7th/cmp-nvim-lsp",
		},
		config = function()
			local mason = require("mason")
			mason.setup()

			local mlsp = require("mason-lspconfig")
			-- mason-lspconfig는 Neovim 0.11의 :h vim.lsp.config / :h vim.lsp.enable과 함께 동작
			-- Copilot LSP는 mason 레지스트리에서 'copilot-language-server'로 제공
			mlsp.setup({
				ensure_installed = {
					-- Copilot LSP (Sidekick NES용)
					"copilot",
					-- 일반 서버
					"clangd",
					"lua_ls",
					"basedpyright",
					"ruff",
					"cmake",
					"vtsls",
					"html",
					"cssls",
					"eslint",
					"jsonls",
					"yamlls",
					"bashls",
					"gopls",
					"rust_analyzer",
				},
				automatic_installation = true,
			})

			local capabilities = require("cmp_nvim_lsp").default_capabilities()
			capabilities.offsetEncoding = { "utf-16" }

			local function on_attach(_, bufnr)
				local map = function(mode, lhs, rhs, desc)
					vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
				end
				map("n", "gd", vim.lsp.buf.definition, "Go to Definition")
				map("n", "gr", "<cmd>Trouble lsp_references toggle<cr>", "References (Trouble)")
				map("n", "gR", vim.lsp.buf.references, "References (Telescope)")
				map("n", "gD", vim.lsp.buf.declaration, "Go to Declaration")
				map("n", "gi", vim.lsp.buf.implementation, "Go to Implementation")
				map("n", "K", vim.lsp.buf.hover, "Hover")
				map("n", "<leader>rn", vim.lsp.buf.rename, "Rename")
				map("n", "<leader>ca", vim.lsp.buf.code_action, "Code Action")
				map("n", "[d", vim.diagnostic.goto_prev, "Prev Diagnostic")
				map("n", "]d", vim.diagnostic.goto_next, "Next Diagnostic")
				map("n", "<leader>f", function()
					vim.lsp.buf.format({ async = true })
				end, "Format")
			end

			-- ▶ Neovim 0.11+ (신규 API) / 그 미만 호환
			if vim.lsp.config and vim.lsp.enable then
				-- 기본값 일괄
				vim.lsp.config("*", { capabilities = capabilities, on_attach = on_attach })

				-- 개별 서버
				vim.lsp.config("copilot", {}) -- Sidekick NES용
				vim.lsp.config("clangd", {
					cmd = {
						"clangd",
						"--background-index",
						"--clang-tidy",
						"--completion-style=detailed",
						"--header-insertion=iwyu",
					},
				})
				vim.lsp.config(
					"lua_ls",
					{
						settings = {
							Lua = {
								workspace = { checkThirdParty = false },
								diagnostics = { globals = { "vim" } },
								format = { enable = true },
							},
						},
					}
				)
				vim.lsp.config(
					"basedpyright",
					{
						settings = {
							basedpyright = {
								analysis = {
									typeCheckingMode = "standard",
									diagnosticMode = "workspace", -- Analyze entire project
								},
							},
						},
					}
				)
				vim.lsp.config("ruff", { init_options = { settings = { args = {} } } })
				vim.lsp.config(
					"vtsls",
					{
						settings = {
							typescript = {
								inlayHints = {
									parameterNames = { enabled = "literals" },
									variableTypes = { enabled = true },
								},
							},
						},
					}
				)
				for _, name in ipairs({
					"html",
					"cssls",
					"eslint",
					"jsonls",
					"yamlls",
					"cmake",
					"bashls",
					"gopls",
					"rust_analyzer",
				}) do
					vim.lsp.config(name, {})
				end

				-- 활성화
				vim.lsp.enable({
					"copilot",
					"clangd",
					"lua_ls",
					"basedpyright",
					"ruff",
					"cmake",
					"vtsls",
					"html",
					"cssls",
					"eslint",
					"jsonls",
					"yamlls",
					"bashls",
					"gopls",
					"rust_analyzer",
				})
			else
				-- 0.10 이하: lspconfig 직접
				local lspconfig = require("lspconfig")
				local servers = {
					"clangd",
					"lua_ls",
					"basedpyright",
					"ruff",
					"cmake",
					"vtsls",
					"html",
					"cssls",
					"eslint",
					"jsonls",
					"yamlls",
					"bashls",
					"gopls",
					"rust_analyzer",
					-- (구버전에선 copilot을 별도로 구성하거나 sidekick의 NES를 비활성화하십시오)
				}
				for _, s in ipairs(servers) do
					if lspconfig[s] then
						lspconfig[s].setup({ capabilities = capabilities, on_attach = on_attach })
					end
				end
			end
		end,
	},
}
