-- init.lua  --------------------------------------------------------------
-- Leader
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- -----------------------------------------------------------------------
-- Core options (레이아웃/창 안정화 + 품질 옵션)
-- Edgy가 권장하는 전역 상태줄/분할 동작. 창 분할 시 점프/요동을 줄여줍니다.
-- ref: Edgy README (laststatus=3, splitkeep="screen")
vim.opt.laststatus = 3
vim.opt.splitkeep = "screen" -- 'screen'은 분할 시 텍스트 안정화에 유리

-- E36(공간 부족) 완화: 기본 분할/최소폭 조건을 느슨하게(너무 크지 않게 유지)
-- ref: :help windows (E36, winminwidth/winminheight)
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.winminwidth = 1
vim.opt.winminheight = 1

-- UI/편의
vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.cursorline = true
vim.opt.scrolloff = 6
vim.opt.sidescrolloff = 8
vim.opt.wrap = false
vim.opt.updatetime = 250
vim.opt.timeoutlen = 400
vim.opt.completeopt = { "menu", "menuone", "noselect" }
vim.opt.shortmess:append("sI")

vim.opt.clipboard = "unnamedplus"

-- Clipboard
-- - 일반 환경: 시스템 클립보드 연동
-- - WSL: win32yank 브리지 (WSL에서만 활성)
if vim.fn.has("wsl") == 1 then
	vim.g.clipboard = {
		name = "win32yank-wsl",
		copy = { ["+"] = "win32yank.exe -i --crlf", ["*"] = "win32yank.exe -i --crlf" },
		paste = { ["+"] = "win32yank.exe -o --lf", ["*"] = "win32yank.exe -o --lf" },
		cache_enabled = 0,
	}
end

-- -----------------------------------------------------------------------
-- Keymaps (글로벌)
local map = vim.keymap.set

-- 저장/종료/검색 하이라이트 지우기
map({ "n", "x", "i" }, "<C-s>", function()
	vim.cmd.write()
end, { desc = "Save" })
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights", silent = true })

-- 창 순환: 사이드바/플로팅/AI 전용 터미널(#97) 등은 건너뛰고 "코드 창만" 순회
-- (utils.ui.next_real_window 사용)
for _, lhs in ipairs({ "<C-w>w", "<C-w><C-w>" }) do
	map("n", lhs, function()
		local ok, ui = pcall(require, "utils.ui")
		if ok and ui.next_real_window then
			ui.next_real_window()
		else
			vim.cmd("wincmd w") -- 폴백
		end
	end, { desc = "Next window (skip sidebars)" })
end

-- -----------------------------------------------------------------------
-- Autocmds
-- Yank 하이라이트
vim.api.nvim_create_autocmd("TextYankPost", {
	callback = function()
		vim.highlight.on_yank({ higroup = "Visual", timeout = 120 })
	end,
})

-- -----------------------------------------------------------------------
-- lazy.nvim Bootstrap
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	spec = { { import = "plugins" } }, -- lua/plugins/*.lua 전부 로드
	rocks = { enabled = false },
	change_detection = { notify = false },
	performance = {
		rtp = {
			disabled_plugins = {
				"gzip",
				"tarPlugin",
				"zipPlugin",
				"getscript",
				"vimballPlugin",
				"2html_plugin",
				"matchit",
			},
		},
	},
})

-- 터미널 모드에서 빠져나오기: jk 연타 (ESC는 터미널 내부 프로그램용으로 남김)
vim.keymap.set("t", "jk", [[<C-\><C-n>]], { desc = "Terminal: Normal Mode" })

local opts = { noremap = true, silent = true }

vim.keymap.set("n", "gt", "<cmd>tabnext<CR>", opts)
vim.keymap.set("n", "gT", "<cmd>tabprevious<CR>", opts)

vim.keymap.set("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
vim.keymap.set("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev buffer" })

-- 탭 열기/닫기
vim.keymap.set("n", "<leader>tn", "<cmd>tabnew<CR>", opts)
vim.keymap.set("n", "<leader>tc", "<cmd>tabclose<CR>", opts)

-- -----------------------------------------------------------------------
-- 터미널 관리

-- 아래쪽 기본 터미널 (horizontal)
vim.keymap.set("n", "<leader>tt", function()
	require("utils.ui").toggle_bottom_term()
end, { desc = "Toggle bottom terminal" })

-- 오른쪽 터미널 관리 (97-101번: AI, Shell, Build, Test, Logs)
-- 소문자: 전환 모드 (하나만 보이기)
vim.keymap.set("n", "<leader>t1", function()
	require("utils.ui").switch_term(97)
end, { desc = "Terminal: AI (switch)" })

vim.keymap.set("n", "<leader>t2", function()
	require("utils.ui").switch_term(98)
end, { desc = "Terminal: Shell (switch)" })

vim.keymap.set("n", "<leader>t3", function()
	require("utils.ui").switch_term(99)
end, { desc = "Terminal: Build (switch)" })

vim.keymap.set("n", "<leader>t4", function()
	require("utils.ui").switch_term(100)
end, { desc = "Terminal: Test (switch)" })

vim.keymap.set("n", "<leader>t5", function()
	require("utils.ui").switch_term(101)
end, { desc = "Terminal: Logs (switch)" })

-- 대문자 (Shift): 분할 모드 (여러 터미널 동시에 열기)
vim.keymap.set("n", "<leader>T1", function()
	require("utils.ui").toggle_term(97)
end, { desc = "Terminal: AI (split)" })

vim.keymap.set("n", "<leader>T2", function()
	require("utils.ui").toggle_term(98)
end, { desc = "Terminal: Shell (split)" })

vim.keymap.set("n", "<leader>T3", function()
	require("utils.ui").toggle_term(99)
end, { desc = "Terminal: Build (split)" })

vim.keymap.set("n", "<leader>T4", function()
	require("utils.ui").toggle_term(100)
end, { desc = "Terminal: Test (split)" })

vim.keymap.set("n", "<leader>T5", function()
	require("utils.ui").toggle_term(101)
end, { desc = "Terminal: Logs (split)" })

-- 터미널 재시작 (응답 없는 터미널 처리)
vim.keymap.set("n", "<leader>tr", function()
	require("utils.ui").restart_current_term()
end, { desc = "Terminal: Restart current" })

-- 터미널 너비 토글 (30% ↔ 50%)
vim.keymap.set("n", "<leader>tw", function()
	require("utils.ui").toggle_term_width()
end, { desc = "Terminal: Toggle width (30% ↔ 50%)" })

vim.keymap.set("n", "<leader>tR1", function()
	require("utils.ui").restart_term(97)
end, { desc = "Terminal: Restart AI" })

vim.keymap.set("n", "<leader>tR2", function()
	require("utils.ui").restart_term(98)
end, { desc = "Terminal: Restart Shell" })

vim.keymap.set("n", "<leader>tR3", function()
	require("utils.ui").restart_term(99)
end, { desc = "Terminal: Restart Build" })

vim.keymap.set("n", "<leader>tR4", function()
	require("utils.ui").restart_term(100)
end, { desc = "Terminal: Restart Test" })

vim.keymap.set("n", "<leader>tR5", function()
	require("utils.ui").restart_term(101)
end, { desc = "Terminal: Restart Logs" })

-- -----------------------------------------------------------------------
-- 버퍼 관리
-- 현재 버퍼 닫기 (창은 유지)
vim.keymap.set("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Close buffer" })
vim.keymap.set("n", "<leader>bD", "<cmd>bdelete!<CR>", { desc = "Close buffer (force)" })

-- 다른 버퍼 모두 닫기
vim.keymap.set("n", "<leader>bo", function()
	local current = vim.api.nvim_get_current_buf()
	local buffers = vim.api.nvim_list_bufs()
	for _, buf in ipairs(buffers) do
		if buf ~= current and vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buflisted then
			vim.api.nvim_buf_delete(buf, { force = false })
		end
	end
end, { desc = "Close other buffers" })

-- 버퍼 픽커 (Telescope로 이동/삭제)
vim.keymap.set("n", "<leader>bb", "<cmd>Telescope buffers<cr>", { desc = "Buffer picker" })

-- -----------------------------------------------------------------------
