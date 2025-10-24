-- lua/utils/ui.lua
local M = {}

-- 사이드/플로팅/특정 터미널을 건너뛰는 보조 함수
function M.is_aux_win(win)
	local cfg = vim.api.nvim_win_get_config(win)
	if cfg.relative ~= "" then
		return true -- 플로팅 창은 제외
	end
	local buf = vim.api.nvim_win_get_buf(win)
	local ft = vim.bo[buf].filetype

	-- 사이드/도구류: 필요시 여기에 더 추가 가능
	if ft == "neo-tree" or ft == "Outline" or ft == "help" or ft == "qf" or ft == "Trouble" then
		return true
	end
	-- 우측 터미널들 (토글터미널 #97-101)
	if ft == "toggleterm" then
		local toggle_num = vim.b[buf].toggle_number
		if toggle_num and toggle_num >= 97 and toggle_num <= 101 then
			return true
		end
	end
	-- (참고) 과거 Avante/CodeCompanion 사이드바도 여기서 막을 수 있었음
	if ft == "Avante" or ft == "avante" or ft == "codecompanion" then
		return true
	end

	return false
end

-- 다음 "실제 코드 창"으로 이동
function M.next_real_window()
	local wins = vim.api.nvim_list_wins()
	if #wins <= 1 then
		return
	end
	local cur = vim.api.nvim_get_current_win()
	local idx = vim.fn.index(wins, cur)
	for _ = 1, #wins do
		idx = (idx % #wins) + 1
		if not M.is_aux_win(wins[idx]) then
			vim.api.nvim_set_current_win(wins[idx])
			return
		end
	end
end

-- === 멀티 터미널 관리 (97-101번) ===
M._terminals = {}
M._terminal_channels = {}

-- 터미널 이름 매핑
M.terminal_names = {
	[97] = "1",
	[98] = "2",
	[99] = "3",
	[100] = "4",
	[101] = "5",
}

-- 터미널 가져오기 또는 생성
-- direction 옵션: "horizontal" (하단), "vertical" (오른쪽), "float" (플로팅)
-- size: horizontal의 경우 줄 수, vertical의 경우 열 수 (숫자 또는 백분율 0.0-1.0)
function M.get_or_create_term(num)
	if not M._terminals[num] then
		local ok, Terminal = pcall(require, "toggleterm.terminal")
		if not ok then
			vim.notify("toggleterm not found", vim.log.levels.ERROR)
			return nil
		end

		M._terminals[num] = Terminal.Terminal:new({
			cmd = vim.o.shell,
			direction = "vertical", -- horizontal(하단) | vertical(오른쪽) | float(플로팅)
			size = function()
				return math.max(32, math.floor(vim.o.columns * 0.3))
			end, -- 화면 너비의 30%, 최소 32열
			count = num,
			close_on_exit = false,
			display_name = M.terminal_names[num] or ("Term-" .. num),
		})
	end
	return M._terminals[num]
end

-- 특정 터미널 토글 (분할 모드: 여러 터미널 동시에 열기 가능)
function M.toggle_term(num)
	local term = M.get_or_create_term(num)
	if term then
		term:toggle()
		if term.job_id then
			M._terminal_channels[num] = term.job_id
		end
	end
end

-- 특정 터미널로 전환 (전환 모드: 하나만 보이기, 다른 터미널은 숨김)
function M.switch_term(num)
	local term = M.get_or_create_term(num)
	if not term then
		return
	end

	-- 요청한 터미널이 이미 보이는 상태면 → 닫기
	if term:is_open() then
		term:close()
		return
	end

	-- 다른 터미널들은 숨기고 → 이 터미널만 표시
	for term_num = 97, 101 do
		if term_num ~= num and M._terminals[term_num] then
			local other_term = M._terminals[term_num]
			if other_term:is_open() then
				other_term:close() -- 창만 닫음, 프로세스는 유지
			end
		end
	end

	-- 요청한 터미널 열기
	term:open()
	if term.job_id then
		M._terminal_channels[num] = term.job_id
	end
end

-- 특정 터미널에 명령 전송
function M.send_to_term(num, cmdline)
	local term = M.get_or_create_term(num)
	if not term then
		return
	end

	-- 터미널이 닫혀있으면 열기
	if not term:is_open() then
		term:open()
	end

	-- 채널 ID 업데이트
	if term.job_id then
		M._terminal_channels[num] = term.job_id
	end

	-- 명령 전송
	local chan = M._terminal_channels[num]
	if chan then
		vim.fn.chansend(chan, cmdline .. "\r")
	end
end

-- 특정 터미널 재시작 (응답 없는 터미널 처리용)
function M.restart_term(num)
	local term = M._terminals[num]
	if not term then
		vim.notify("Terminal #" .. num .. " not found", vim.log.levels.WARN)
		return
	end

	-- 터미널 닫기 (프로세스 종료)
	if term:is_open() then
		term:shutdown()
	end

	-- 터미널 제거
	M._terminals[num] = nil
	M._terminal_channels[num] = nil

	-- 새 터미널 생성 및 열기
	local new_term = M.get_or_create_term(num)
	if new_term then
		new_term:open()
		vim.notify("Terminal #" .. num .. " restarted", vim.log.levels.INFO)
	end
end

-- 현재 터미널 버퍼의 터미널 번호 가져오기
function M.get_current_term_num()
	local buf = vim.api.nvim_get_current_buf()
	if vim.bo[buf].filetype == "toggleterm" then
		return vim.b[buf].toggle_number
	end
	return nil
end

-- 현재 터미널 재시작 (터미널 창 내에서 실행)
function M.restart_current_term()
	local num = M.get_current_term_num()
	if num then
		M.restart_term(num)
	else
		vim.notify("Not in a terminal buffer", vim.log.levels.WARN)
	end
end

-- 터미널 너비 토글 (30% ↔ 50%)
M._term_width_wide = false

function M.toggle_term_width()
	local current_win = vim.api.nvim_get_current_win()
	local current_buf = vim.api.nvim_win_get_buf(current_win)

	-- 현재 버퍼가 toggleterm인지 확인
	if vim.bo[current_buf].filetype ~= "toggleterm" then
		vim.notify("Not in a terminal window", vim.log.levels.WARN)
		return
	end

	local num = vim.b[current_buf].toggle_number
	if not num or num < 97 or num > 101 then
		vim.notify("Not in a right-side terminal (97-101)", vim.log.levels.WARN)
		return
	end

	-- 너비 토글
	M._term_width_wide = not M._term_width_wide
	local new_width
	if M._term_width_wide then
		new_width = math.floor(vim.o.columns * 0.5) -- 50%
	else
		new_width = math.max(32, math.floor(vim.o.columns * 0.3)) -- 30%
	end

	vim.api.nvim_win_set_width(current_win, new_width)
	vim.notify(string.format("Terminal width: %d%%", M._term_width_wide and 50 or 30), vim.log.levels.INFO)
end

-- 하위 호환성: 기존 AI 터미널 함수들
function M.open_right(mode)
	if mode == "term" then
		M.toggle_term(97) -- AI 터미널
	end
end

function M.open_ai_term_right()
	M.toggle_term(97)
end

function M.send_to_ai_term(cmdline)
	M.send_to_term(97, cmdline)
end

-- 아래쪽 기본 터미널 (네이티브 Neovim 터미널)
M._bottom_term_buf = nil
M._bottom_term_win = nil

function M.toggle_bottom_term()
	-- 터미널 창이 이미 열려있는지 확인
	if M._bottom_term_win and vim.api.nvim_win_is_valid(M._bottom_term_win) then
		-- 열려있으면 닫기
		vim.api.nvim_win_close(M._bottom_term_win, false)
		M._bottom_term_win = nil
		return
	end

	-- 메인 코드 창 찾기
	local main_win = nil
	local wins = vim.api.nvim_list_wins()
	for _, win in ipairs(wins) do
		if not M.is_aux_win(win) then
			local win_config = vim.api.nvim_win_get_config(win)
			if win_config.relative == "" then
				main_win = win
				break
			end
		end
	end

	-- 메인 창으로 이동
	if main_win then
		vim.api.nvim_set_current_win(main_win)
	end

	-- 아래쪽에 split
	vim.cmd("botright 12split")

	-- 터미널 버퍼가 있고 유효하면 재사용
	if M._bottom_term_buf and vim.api.nvim_buf_is_valid(M._bottom_term_buf) then
		vim.api.nvim_win_set_buf(0, M._bottom_term_buf)
	else
		-- 새 터미널 시작
		vim.cmd("terminal")
		M._bottom_term_buf = vim.api.nvim_get_current_buf()
		-- 터미널 버퍼 설정
		vim.bo[M._bottom_term_buf].buflisted = false
	end

	M._bottom_term_win = vim.api.nvim_get_current_win()

	-- 터미널 모드로 진입
	vim.cmd("startinsert")
end

return M
