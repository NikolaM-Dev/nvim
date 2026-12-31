local dmap, map = nkl.key.dmap, nkl.key.map
local logger = nkl.logger:new('Keymaps')

map('n', '<C-q>', function()
	-- Closes diffview
	local current_buf = vim.api.nvim_get_current_buf()
	local filetype = vim.bo[current_buf].filetype

	if filetype == 'DiffviewFiles' or filetype == 'DiffviewFileHistory' then
		vim.cmd('DiffviewClose')
		logger:info('Successfully closed Diffview tab')
		return
	end

	if vim.wo.diff then
		for _, buf in ipairs(vim.api.nvim_list_bufs()) do
			-- Closes diffview
			if vim.bo[buf].filetype == 'DiffviewFiles' or vim.bo[buf].filetype == 'DiffviewFileHistory' then
				vim.cmd('DiffviewClose')
				logger:info('Successfully closed Diffview tab')
				return
			end

			-- Closes gitsigns diffthis
			if vim.bo[buf].buftype == 'acwrite' and vim.api.nvim_buf_is_valid(buf) then
				-- NOTE: diffoff before deleting the buffer is required for second-brain notes
				if nkl.second_brain.is_second_brain_note() then
					vim.cmd('diffoff')
				end

				local ok, err = pcall(vim.api.nvim_buf_delete, buf, { force = true })
				if not ok then
					logger:warn('Failed to close buffer: ' .. tostring(err))
				end
				logger:info('Successfully closed diffthis')
				return
			end
		end
	end

	vim.cmd('quit')

end, { desc = ' Quit' })

-- TODO: :silent mkspell! %, to generate spell files

dmap({ 'i', 's' }, '<C-s>', { desc = 'Delete to use <C-s> to save in insert mode' })
dmap({ 'n' }, '[d', { desc = 'Delete to use to jump to the previous diagnostic' })
dmap({ 'n' }, ']d', { desc = 'Delete to use to jump to the next diagnostic' })
dmap({ 'n' }, 'grr', { desc = 'Delete default references keymap to use a picker based' })

-- Readline
map('i', '<C-k>', '<esc>cc', { desc = 'Delete whole line' })

map('v', '??', 'y:h <C-R>"<cr>"', { desc = 'Show vim help' })
map('v', '?/', 'y:/ <C-R>"<cr>"', { desc = 'Search across the buffer' })

map('n', 'J', 'mzJ`z', { desc = 'Join lines keeping the cursor in it\'s position' })
map('n', '<leader>xq', '<cmd>copen<cr>', { desc = 'Open [Q]uickfix' })

-- TODO: Add `count` support
map('n', 'p', function()
	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	vim.cmd('normal! p')

	-- Only move down if the pasted register was linewise
	if vim.fn.getregtype() == 'V' then
		local new_row = math.min(vim.api.nvim_buf_line_count(0), row + 1)
		vim.api.nvim_win_set_cursor(0, { new_row, col })
	end
end, { desc = 'Paste and stay near original position (linewise only)' })

map('n', 'P', function()
	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	vim.cmd('normal! P')

	-- Only move down if the pasted register was linewise
	if vim.fn.getregtype() == 'V' then
		local new_row = math.min(vim.api.nvim_buf_line_count(0), row)
		vim.api.nvim_win_set_cursor(0, { new_row, col })
	end
end, { desc = 'Paste and stay near original position (linewise only)' })

-- TODO: Add indentation
map({ 'i', 'n' }, '<C-/>', function()
	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	local line = vim.api.nvim_get_current_line()
	local cmt = vim.bo.commentstring:gsub('%%s', ''):match('^%s*(.-)%s*$')
	if cmt == '' then
		return
	end

	local indent = line:match('^%s*') or ''
	local rest = line:sub(#indent + 1)
	local inserted = cmt .. ' '
	local pattern = '^' .. vim.pesc(cmt) .. '%s?'

	if rest:find(pattern) then
		-- Uncomment
		line = indent .. rest:gsub(pattern, '', 1)
		if col > #indent then
			local shift = #inserted
			if col >= #indent + shift then
				col = col - shift
			else
				col = #indent
			end
		end
	else
		-- Comment
		line = indent .. inserted .. rest
		if col >= #indent then
			col = col + #inserted
		end
	end

	vim.api.nvim_set_current_line(line)
	vim.api.nvim_win_set_cursor(0, { row, col })
end, { desc = 'Toggle Comment Line' })

map('n', '<leader>li', '<cmd>checkhealth vim.lsp<cr>', { desc = '  LSP Info' })
map('n', '<leader>lr', '<cmd>lsp restart<cr>', { desc = '  LSP Restart' })

map('n', '<leader>sR', '<cmd>restart<cr>', { desc = '󰑓 Restart' })

map('n', '<C-s>', '<cmd>write<cr>', { desc = 'Write buffer' })
map('n', '<leader><C-s>', '<cmd>wall<cr>', { desc = 'Write All changed buffers' })
map({ 'i', 'x' }, '<C-s>', '<esc><cmd>write<cr>', { desc = 'Write buffer' })
map('n', 'ZS', '<cmd>wall | qa<cr>', { desc = 'Write All changed buffers and quits' })
map('n', 'ZX', '<cmd>qa!<cr>', { desc = 'Bails out of everything' })

map('n', '<leader>lg', function()
	if nkl.tmux.is_running() then
		vim.system({ 'tmux', 'new-window', '-c', '#{pane_current_path}', '-n', '   ', 'lazygit' }, { text = true })
	else
		local cwd = vim.fn.getcwd()
		vim.system({ 'wezterm', 'cli', 'spawn', '--cwd', cwd, 'lazygit' }, { text = true })
	end
end, { desc = '  Lazy Git' })

map('n', '<leader>ld', function()
	vim.fn.system('tmux new-window -c "#{pane_current_path}" -n "   " lazydocker')
end, { desc = '[L]azy [D]ocker using Tmux' })

map('v', '<', '<gv', { desc = 'Continuos Indent Left' })
map('v', '>', '>gv', { desc = 'Continuos Indent Right' })

-- map('n', '<C-n>', '<cmd>cnext<cr>', { desc = '[N]ext QFList' })
-- map('n', '<C-p>', '<cmd>cprevious<cr>', { desc = '[P]revious QFList' })

map('i', '<C-q>', '<cmd>x<cr>', { desc = '[Q]uit' })
map('n', '<leader><C-q>', ':wqall<cr>', { desc = 'Write and [Q]uit All Buffers' })
map('n', '<backspace><C-q>', ':qall!<cr>', { desc = '[Q]uit All Buffers Forced' })
map('n', '<leader>ge', '<cmd>edit<cr>', { desc = '󱈖 File Reload' })

map('i', '!', '!<C-g>u', { desc = 'Add undo break after type !' })
map('i', ',', ',<C-g>u', { desc = 'Add undo break after type ,' })
map('i', '-', '-<C-g>u', { desc = 'Add undo break after type -' })
map('i', '.', '.<C-g>u', { desc = 'Add undo break after type .' })
map('i', ';', ';<C-g>u', { desc = 'Add undo break after type ;' })
map('i', '?', '?<C-g>u', { desc = 'Add undo break after type ?' })
map('i', '_', '_<C-g>u', { desc = 'Add undo break after type _' })
map('n', 'o', 'o<C-g>u', { desc = 'Add undo break after type o' })

map('n', 'i', function()
	local _row, col = unpack(vim.api.nvim_win_get_cursor(0))
	local indent = vim.fn.indent('.')
	local line = vim.api.nvim_get_current_line()
	local is_empty_line = col == 0 and indent == 0 and line:match('^%s*$')

	if is_empty_line then
		local key = vim.api.nvim_replace_termcodes('S', true, false, true)
		vim.api.nvim_feedkeys(key, 'n', true)
	else
		vim.cmd('startinsert')
	end
end, { desc = 'Insert in the right indentation' })

map('n', '<C-u>', '<C-u>zz', { desc = 'Scroll up centralized' })
map('n', '<C-d>', '<C-d>zz', { desc = 'Scroll down centralized' })

map('n', 'N', 'Nzzzv', { desc = 'Previous centralized' })
map('n', 'n', 'nzzzv', { desc = 'Next search centralized' })

map('n', '<C-o>', '<C-o>zz', { desc = 'Previous History centralized' })
map('n', '<C-i>', '<C-i>zz', { desc = 'Next History centralized' })

map('n', '*', '*zz', { desc = 'Search forward for the word under the cursor centralized' })
map('n', '#', '#zz', { desc = 'Search backward for the word under the cursor centralized' })
map(
	'n',
	'g*',
	'g*zz',
	{ desc = 'Search forword for the wonrd under the cursor without a whole-word match centralized' }
)
map(
	'n',
	'g#',
	'g#zz',
	{ desc = 'Search forword for the wonrd under the cursor without a whole-word match centralized' }
)

map({ 'i', 'n' }, '<esc>', function()
	if vim.v.hlsearch == 1 then
		vim.cmd('nohlsearch')
	end

	return '<Esc>'
end, { expr = true, desc = '󱊷  Escape and clear hlsearch' })

map('x', '<leader>sl', ':sort<cr>', { desc = '[S]ort [L]ines' })

map({ 'n', 'v', 'o' }, '<C-z>', '<Nop>', { desc = 'Disable <C-z> suspend' })

local use_virtual_lines = true
vim.api.nvim_create_user_command('ToggleUseVirtualLines', function()
	use_virtual_lines = not use_virtual_lines
	local title = 'Options'

	if use_virtual_lines then
		Snacks.notify.info('Virtual Lines Enable', { title = title })
	else
		Snacks.notify.warn('Virtual Lines Disabled', { title = title })
	end
end, {})

map('n', 'j', function()
	if not use_virtual_lines then
		return 'j'
	end

	return vim.v.count > 1 and 'j' or 'gj'
end, { expr = true, desc = 'Go down dwim' })

map('n', 'k', function()
	if not use_virtual_lines then
		return 'k'
	end

	return vim.v.count > 0 and 'k' or 'gk'
end, { expr = true, desc = 'Go up dwim' })

map('n', '<leader>cmx', function()
	local current_filename = vim.fn.expand('%')
	local escaped_filename = vim.fn.shellescape(current_filename)

	local command_output = vim.fn.system('chmod u+x ' .. escaped_filename)
	local exit_code = vim.v.shell_error -- Check the exit code of the last system command

	if exit_code ~= 0 then
		Snacks.notify.error('Failed to change file permissions: ' .. vim.fn.fnamemodify(current_filename, ':t'))
		Snacks.notify.error('Error details: ' .. command_output)

		return
	end

	Snacks.notify.info('File now has user execution permissions: ' .. vim.fn.fnamemodify(current_filename, ':t'))
end, { desc = '[C]h[M]od +[X]' })

map('n', '<leader>fd', function()
	local current_filename = vim.fn.expand('%:p') -- Get full path
	local escaped_filename = vim.fn.shellescape(current_filename)

	if current_filename == '' then
		Snacks.notify.warn('No file in current buffer to delete.')
		return
	end

	Snacks.input({
		prompt = ('Are you sure you want to delete "%s"? [y/N]'):format(vim.fn.fnamemodify(current_filename, ':t')),
	}, function(answer)
		local confirmed_answer = answer:lower()
		if confirmed_answer == 'y' then
			-- Execute gio trash silently and get its exit status
			local command_output = vim.fn.system('gio trash ' .. escaped_filename)
			local exit_code = vim.v.shell_error -- Check the exit code of the last system command

			if exit_code == 0 then
				-- File moved to trash successfully
				Snacks.notify.info('File deleted successfully: ' .. vim.fn.fnamemodify(current_filename, ':t'))
				require('zk').index({}, function() end)

				-- Check if the deleted file's buffer is the current one
				local current_buffer_name = vim.fn.bufname('%')
				if current_filename == current_buffer_name then
					-- If it is, close the buffer
					-- Use 'bd!' to delete the buffer without saving, even if it's the last window.
					-- You might want to adjust this behavior (e.g., :close if you want to keep window)
					vim.cmd('bd!')
					-- If after bd! there are no buffers, open a new empty one
					if vim.fn.bufnr('$') == 0 then
						vim.cmd('enew')
					end
				else
					-- If the deleted file wasn't the current buffer, just reload the buffer list
					-- (This is more for scenarios where you might have multiple open,
					-- and one in the background was deleted by other means).
					-- For a direct deletion of the current file, 'bd!' is usually sufficient.
				end
			else
				-- gio trash failed
				Snacks.notify.error('Failed to delete file: ' .. vim.fn.fnamemodify(current_filename, ':t'))
				Snacks.notify.error('Error details: ' .. command_output) -- Show actual error
			end
		else
			Snacks.notify.notify('File deletion skipped.')
		end
	end)
end, { desc = '[D]elete [File]' })

local function open_project_data_note()
	local cwd = vim.fn.getcwd()
	local note_file = cwd .. '/ROADMAP.md'

	vim.fn.mkdir(vim.fn.fnamemodify(note_file, ':h'), 'p')
	vim.cmd('edit ' .. vim.fn.fnameescape(note_file))
end

map('n', '<leader>pn', open_project_data_note, { desc = '[P]roject [N]ote' })

-- NOTE: To restart plugins
-- map('n', '<leader>rr', function()
-- 	require('lazy.core.loader').reload('modeline.nvim')
-- end, { desc = 'reload' })

-- NOTE: To restart plugins
-- map('n', '<leader>grn', function()
-- 	vim.system(
-- 		{
-- 			'/home/nikola/w/1-projects/sb-renamer.py/second-brain-rename',
-- 			vim.api.nvim_buf_get_name(0),
-- 		},
-- 		{},
-- 		vim.schedule_wrap(
-- 			---@param out vim.SystemCompleted
-- 			function(out)
-- 				local stdout = vim.fn.split(out.stdout, '\n')
--
-- 				if stdout[1] == 'No updates required' then
-- 					return
-- 				end
--
-- 				local new_filename = stdout[#stdout]
-- 				vim.cmd('e ' .. vim.fn.expand('%:p:h') .. '/' .. new_filename)
-- 				vim.cmd('ZkIndex')
-- 				vim.cmd('LspRestart')
-- 				Snacks.bufdelete.other()
-- 			end
-- 		)
-- 	)
-- end, { desc = '[R]ename note' })

-- map('v', 'J', ':m \'>+1<CR>gv=gv', { desc = 'Move Line/s Down' })
-- map('v', 'K', ':m \'<-2<CR>gv=gv', { desc = 'Move Line/s Up' })

map('n', '<leader><leader>x', '<cmd>source %<cr>', { desc = 'e[X]ecute current lua file' })
map('n', '<leader>x', '<cr>.lua<cr>', { desc = 'e[X]ecute current lua line' })
map('v', '<leader>x', ':lua<cr>', { desc = 'e[X]ecute selected lua lines' })

map('n', '<M-b>', '<esc><cmd>b#<cr>', { desc = 'Go to last buffer' })

map('n', 'gX', function()
	vim.ui.open(('https://www.reverso.net/text-translation#sl=eng&tl=spa&text=%s'):format(vim.fn.expand('<cword>')))
end, { desc = '󰊿 Open Current Word Into reverso.net' })

map('x', 'gX', function()
	local lines = vim.fn.getregion(vim.fn.getpos('.'), vim.fn.getpos('v'), { type = vim.fn.mode() })
	vim.ui.open(
		('https://www.reverso.net/text-translation#sl=eng&tl=spa&text=%s'):format(vim.trim(table.concat(lines, ' ')))
	)
	vim.api.nvim_input('<Esc>')
end, { desc = '󰊿 Open Current Selection Into reverso.net' })

map('n', 'gs', function()
	local api = vim.api
	local bufnr = api.nvim_create_buf(false, false)
	vim.bo[bufnr].buftype = 'prompt'
	vim.fn.prompt_setprompt(bufnr, ' ')
	api.nvim_buf_set_extmark(bufnr, api.nvim_create_namespace('WebSearch'), 0, 0, {
		line_hl_group = 'String',
	})
	local width = math.floor(vim.o.columns * 0.5)
	local winid = api.nvim_open_win(bufnr, true, {
		relative = 'editor',
		row = 5,
		width = width,
		height = 5,
		col = math.floor(vim.o.columns / 2) - math.floor(width / 2),
		border = 'rounded',
		title = '  Und*ck ',
		title_pos = 'center',
	})
	vim.cmd.startinsert()
	vim.wo[winid].number = false
	vim.wo[winid].relativenumber = false
	vim.wo[winid].statuscolumn = ''
	vim.wo[winid].lcs = 'trail: '
	vim.wo[winid].wrap = true
	vim.wo[winid].signcolumn = 'no'

	local function close_window_and_buffer()
		api.nvim_win_close(winid, true)
		api.nvim_buf_delete(bufnr, { force = true })
	end

	vim.fn.prompt_setcallback(bufnr, function(text)
		vim.ui.open(('https://unduck.link?q=%s'):format(vim.trim(text)))
		close_window_and_buffer()
	end)

	nkl.key.bmap({ 'n', 'i' }, '<C-q>', function()
		pcall(close_window_and_buffer)
	end, { buffer = bufnr })

	nkl.key.bmap({ 'n' }, '<esc>', function()
		pcall(close_window_and_buffer)
	end, { buffer = bufnr })
end, { desc = ' Search in Und*ck' })

map('n', 'gai', function()
	local api = vim.api
	local bufnr = api.nvim_create_buf(false, false)
	vim.bo[bufnr].buftype = 'prompt'
	vim.fn.prompt_setprompt(bufnr, ' ')
	api.nvim_buf_set_extmark(bufnr, api.nvim_create_namespace('WebSearch'), 0, 0, {
		line_hl_group = 'String',
	})
	local width = math.floor(vim.o.columns * 0.5)
	local winid = api.nvim_open_win(bufnr, true, {
		relative = 'editor',
		row = 5,
		width = width,
		height = 5,
		col = math.floor(vim.o.columns / 2) - math.floor(width / 2),
		border = 'rounded',
		title = '   ChatGPT ',
		title_pos = 'center',
	})
	vim.cmd.startinsert()
	vim.wo[winid].number = false
	vim.wo[winid].relativenumber = false
	vim.wo[winid].statuscolumn = ''
	vim.wo[winid].lcs = 'trail: '
	vim.wo[winid].wrap = true
	vim.wo[winid].signcolumn = 'no'

	local function close_window_and_buffer()
		api.nvim_win_close(winid, true)
		api.nvim_buf_delete(bufnr, { force = true })
	end

	vim.fn.prompt_setcallback(bufnr, function(text)
		vim.ui.open(('https://chat.openai.com?new&q=%s'):format(vim.trim(text)))
		close_window_and_buffer()
	end)

	vim.keymap.set({ 'n', 'i' }, '<C-q>', function()
		pcall(close_window_and_buffer)
	end, { buffer = bufnr })

	vim.keymap.set({ 'n' }, '<esc>', function()
		pcall(close_window_and_buffer)
	end, { buffer = bufnr })
end, { desc = ' Search in ChatGPT' })

map('i', '<S-CR>', '<C-o>o', { desc = 'Insert new line without comments' })

-- map('t', '<esc>', '<C-\\><C-n>', { desc = 'Esc works as normal in terminal mode' })
map('t', '<C-\\><C-\\>', '<C-\\><C-n>', { desc = 'Esc works as normal in terminal mode' })
map({ 't' }, '<M-t>', '<C-\\><C-n><cmd>tabnext<cr>', { desc = 'Go to next tab' })
map({ 'i', 'n' }, '<M-t>', '<esc><cmd>tabnext<cr>', { desc = 'Go to next tab' })

map('n', '<leader>fcc', function()
	local logger = nkl.logger:new('Keymaps')
	local buf = vim.api.nvim_buf_get_name(0)
	if buf == '' then
		logger:error('No file in buffer')
		return
	end

	local absolute_path = vim.fn.fnamemodify(buf, ':p')
	vim.fn.setreg('+', absolute_path)
	logger:info(string.format('%s copied', absolute_path))
end, { desc = '  [F]ile [C]opy Absolute Path' })

map('n', '<M-m>', nkl.second_brain.move_note, { desc = '󰪹 Move current file to another directory' })
map('n', '<M-n>', nkl.second_brain.create_note, { desc = ' Create New Note' })
map('n', '<M-r>', nkl.second_brain.rename_note, { desc = ' Rename note and change it\'s ocurrencies' })
map('n', '<M-t>', nkl.second_brain.toggle_status_tag, { desc = ' Toggle Markdown Status Tag' })
map({ 'n', 'x' }, '<leader>oa', nkl.second_brain.journal_goto_agenda, { desc = '󱎭 Go to Agenda' })
map({ 'n', 'x' }, '<leader>oA', nkl.second_brain.journal_goto_archive, { desc = '󱎭 Go to Archive' })
map({ 'n', 'x' }, '<leader>oe', nkl.second_brain.goto_explore_backlog, { desc = '󱎭 Open Explore Backlog' })
map({ 'n', 'x' }, '<leader>oN', nkl.second_brain.explore_goto_next, { desc = '󱎭 Go to Next' })
map({ 'n', 'x' }, '<leader>op', nkl.second_brain.explore_goto_in_progress, { desc = '󱎭 Go to In Progress' })
map({ 'n', 'x' }, '<leader>oq', nkl.second_brain.journal_goto_questions, { desc = '󱎭 Go to Questions' })
map({ 'n', 'x' }, '<leader>or', nkl.second_brain.goto_refile, { desc = ' Open Refile' })
map({ 'n', 'x' }, '<leader>ot', nkl.second_brain.journal_goto_today, { desc = '󱎭 Open today\'s journal' })
map({ 'n', 'x' }, '<leader>oy', nkl.second_brain.journal_goto_yesterday, { desc = '󱎭 Open yesterday\'s journal' })
map({ 'n', 'x' }, '<leader>on', nkl.second_brain.projects_goto_notes, { desc = '󰪹 Open project notes' })

map('v', '<leader><leader>t', function()
	-- 1. Exit visual mode to update the '< and '> marks
	vim.cmd('noau normal! "vy')
	-- Note: We technically don't need to yank ("vy), but hitting escape
	-- or using 'normal! \27' ensures the visual marks are set.
	-- The cleanest way to update marks without side effects is simply:
	local esc = vim.api.nvim_replace_termcodes('<Esc>', true, false, true)
	vim.api.nvim_feedkeys(esc, 'x', false)

	-- 2. Get the range of the visual selection
	-- '< is the start, '> is the end
	local start_pos = vim.fn.getpos('\'<')
	local end_pos = vim.fn.getpos('\'>')

	-- getpos returns [buf, line, col, off].
	-- API uses 0-indexed rows and columns.
	local s_row = start_pos[2] - 1
	local s_col = start_pos[3] - 1
	local e_row = end_pos[2] - 1
	local e_col = end_pos[3] -- API end_col is exclusive, so we don't subtract 1 here to include the last char

	-- Handle "Line Visual Mode" (V) edge case
	-- If user used 'V', end_col might be weird. We clamp it to the line length.
	if vim.fn.visualmode() == 'V' then
		s_col = 0
		local line_content = vim.api.nvim_buf_get_lines(0, e_row, e_row + 1, false)[1]
		e_col = #line_content
	end

	-- 3. Get the specific text within the selection
	-- This returns a table (array) of strings, one for each line in the selection
	local lines = vim.api.nvim_buf_get_text(0, s_row, s_col, e_row, e_col, {})

	-- This regex grabs all whitespace from the start of the string
	local indent = lines[1]:match('^%s*') or ''

	-- 4. Transform the text
	local new_lines = {}
	for _, line in ipairs(lines) do
		table.insert(new_lines, indent .. nkl.string.title_case(line))
	end

	-- 5. Set the new text back into that exact range
	vim.api.nvim_buf_set_text(0, s_row, s_col, e_row, e_col, new_lines)
end, { desc = 'Title Case Selection' })

local function set_checkbox_state(line, checked)
	local prefix, state, suffix, rest = line:match('^(%s*[-*]%s%[)([ xX])(%]%s*)(.*)$')
	if not prefix then
		return line, false
	end

	local cleaned_rest = rest or ''
	local new_state = checked and 'x' or ' '
	return prefix .. new_state .. suffix .. cleaned_rest, true
end

local function toggle_done_suffix_line(line)
	local suffix = '✅ ' .. vim.fn.strftime('%Y-%m-%d')
	local pattern = '%s*✅ %d%d%d%d%-%d%d%-%d%d%s*$'

	if line:find(pattern) then
		local cleaned = line:gsub(pattern, '', 1)
		cleaned = cleaned:gsub('%s*$', '')
		local updated, touched = set_checkbox_state(cleaned, false)
		return touched and updated or cleaned
	end

	local appended = line:gsub('%s*$', '') .. ' ' .. suffix
	local updated, touched = set_checkbox_state(appended, true)
	return touched and updated or appended
end

local function toggle_done_suffix()
	local line = vim.api.nvim_get_current_line()
	vim.api.nvim_set_current_line(toggle_done_suffix_line(line))
end

local function toggle_done_suffix_range(start_row, end_row)
	local start_line = math.min(start_row, end_row)
	local end_line = math.max(start_row, end_row)
	local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)

	for idx, line in ipairs(lines) do
		lines[idx] = toggle_done_suffix_line(line)
	end

	vim.api.nvim_buf_set_lines(0, start_line - 1, end_line, false, lines)
end

map('n', '<leader>td', toggle_done_suffix, { desc = 'Toggle done suffix with date' })
map('x', '<leader>td', function()
	toggle_done_suffix_range(vim.fn.line('\'<'), vim.fn.line('\'>'))
end, { desc = 'Toggle done suffix with date' })

local function move_completed_to_archive()
	local bufnr = vim.api.nvim_get_current_buf()
	local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)

	-- Remove trailing blank lines
	while #lines > 0 and lines[#lines]:match('^%s*$') do
		table.remove(lines, #lines)
	end

	-- find Archive heading (supports optional emoji prefix like "## 📦 Archive")
	local archive_idx = nil
	for i, line in ipairs(lines) do
		if line:match('^##%s+%S*%s*Archive') then
			archive_idx = i
			break
		end
	end

	-- if Archive not found, append it
	if not archive_idx then
		table.insert(lines, '')
		table.insert(lines, '## Archive')
		archive_idx = #lines
	end

	-- Helper: get indentation level of a line
	local function get_indent(line)
		local spaces = line:match('^(%s*)')
		return spaces and #spaces or 0
	end

	-- Helper: check if a task is completed
	local function is_completed(line)
		return line:match('^%s*%- %[[xX-]%]%s') ~= nil
	end

	-- collect completed tasks before the heading, tracking parent completion
	local completed = {}
	local kept_before = {}
	local parent_stack = {} -- stack of {indent, completed} for parent tasks

	for i = 1, archive_idx - 1 do
		local l = lines[i]
		local indent = get_indent(l)
		local completed_task = is_completed(l)

		-- Pop parents that are no longer ancestors (indent <= parent's indent)
		while #parent_stack > 0 and parent_stack[#parent_stack].indent >= indent do
			table.remove(parent_stack)
		end

		if l:match('^%s*%- %[') then
			-- This is a task item
			local parent_completed = true
			for _, parent in ipairs(parent_stack) do
				if not parent.completed then
					parent_completed = false
					break
				end
			end

			if completed_task and parent_completed then
				-- Only archive if this task and all parents are completed
				table.insert(completed, l)
			else
				table.insert(kept_before, l)
			end

			-- Push this task onto parent stack for potential children
			table.insert(parent_stack, { indent = indent, completed = completed_task })
		else
			-- Not a task, just keep it
			table.insert(kept_before, l)
		end
	end

	-- rebuild
	local final = {}

	-- keep content before Archive
	for _, l in ipairs(kept_before) do
		table.insert(final, l)
	end

	-- Archive heading
	table.insert(final, lines[archive_idx])

	-- always add one blank line immediately after the heading
	table.insert(final, '')

	-- insert completed tasks
	for _, c in ipairs(completed) do
		table.insert(final, c)
	end

	-- append lines after Archive
	for i = archive_idx + 2, #lines do
		table.insert(final, lines[i])
	end

	-- remove trailing blank lines (ensure no final empty line)
	while #final > 0 and final[#final]:match('^%s*$') do
		table.remove(final, #final)
	end

	vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, final)
end

vim.api.nvim_create_user_command('MoveCompletedToArchive', move_completed_to_archive, {})
map('n', '<M-a>', '<cmd>MoveCompletedToArchive<cr>', { desc = ' Move completed task to archive subheading' })

map('n', 'ttwp', function()
	local win = vim.api.nvim_get_current_win()
	local wrap = not vim.wo[win].wrap
	vim.wo[win].wrap = wrap

	if wrap then
		logger:info('Wrap enabled')
	else
		logger:warn('Wrap disabled')
	end
end, { desc = 'Toggle Wrap' })

map('n', 'ttvl', '<cmd>ToggleUseVirtualLines<cr>', { desc = 'Toggle Virtual Lines' })
map('i', '<F7>', '<Nop>', { desc = '  Use F8 to trigger soupwhisper' })
map('i', '<F8>', '<Nop>', { desc = '  Use F8 to trigger soupwhisper' })
map('i', '<C-n>', '<Nop>', { desc = '  Don\'t bother my while typing' })
map('i', '<C-p>', '<Nop>', { desc = '  Don\'t bother my while typing' })

--          ╭─────────────────────────────────────────────────────────╮
--          │                       Write Mode                        │
--          ╰─────────────────────────────────────────────────────────╯

local function is_md_window(winid)
	local buf = vim.api.nvim_win_get_buf(winid)
	local filename = vim.api.nvim_buf_get_name(buf)
	return filename:match('%.md$') ~= nil
end

local function set_write_mode(winid, enabled)
	local show_ui = not enabled
	vim.api.nvim_set_option_value('number', show_ui, { scope = 'local', win = winid })
	vim.api.nvim_set_option_value('relativenumber', show_ui, { scope = 'local', win = winid })
	vim.api.nvim_set_option_value('signcolumn', show_ui and 'yes:2' or 'no', { scope = 'local', win = winid })
end

local function toggle_write_mode()
	local winid = vim.api.nvim_get_current_win()

	if not is_md_window(winid) then
		vim.notify('✋ Write mode only available in .md files', vim.log.levels.WARN)
		return
	end

	local current = vim.w[winid].write_mode_enabled or false
	local next = not current
	vim.w[winid].write_mode_enabled = next

	set_write_mode(winid, next)

	if next then
		vim.notify('✍️  Write mode ENABLED (distraction-free)', vim.log.levels.INFO)
	else
		vim.notify('🖥️  Write mode DISABLED (normal UI)', vim.log.levels.INFO)
	end
end

map('n', 'ttwm', toggle_write_mode)

--          ╭─────────────────────────────────────────────────────────╮
--          │                          tabs                           │
--          ╭─────────────────────────────────────────────────────────╮
--          │                  Quickfix and Loclist                   │
--          ╰─────────────────────────────────────────────────────────╯

local function _has_qf()
	return #vim.fn.getqflist() > 0
end

local function _has_loc()
	return #vim.fn.getloclist(0) > 0
end

-- Return the current index (1‑based) inside the active list.
-- If quickfix is active we read its idx, otherwise the loclist idx.
local function _current_idx()
	if _has_qf() then
		return vim.fn.getqflist({ idx = 0 }).idx -- idx = 0 → give us the table entry
	elseif _has_loc() then
		return vim.fn.getloclist(0, { idx = 0 }).idx
	end
	return nil
end

local function qf_loc_next()
	if _has_qf() then -- QUICKFIX is present
		local count = #vim.fn.getqflist()
		local idx = _current_idx()
		if idx == count then -- already on the last entry -> wrap
			vim.cmd('cfirst')
		else
			vim.cmd('cnext')
		end
	elseif _has_loc() then -- FALLBACK to location list
		local count = #vim.fn.getloclist(0)
		local idx = _current_idx()
		if idx == count then
			vim.cmd('lfirst')
		else
			vim.cmd('lnext')
		end
	else
		vim.notify('No quickfix or location list', vim.log.levels.WARN)
	end
end

local function qf_loc_prev()
	if _has_qf() then
		local idx = _current_idx()
		if idx == 1 then -- at the very first entry -> wrap
			vim.cmd('clast')
		else
			vim.cmd('cprev')
		end
	elseif _has_loc() then
		local idx = _current_idx()
		if idx == 1 then
			vim.cmd('llast')
		else
			vim.cmd('lprev')
		end
	else
		vim.notify('No quickfix or location list', vim.log.levels.WARN)
	end
end

map('n', '<C-n>', qf_loc_next, { desc = ' Next qf/loc entry' })
map('n', '<C-p>', qf_loc_prev, { desc = ' Prev qf/loc entry' })
map('n', '[q', qf_loc_prev, { desc = ' Prev qf/loc entry' })
map('n', ']q', qf_loc_next, { desc = ' Next qf/loc entry' })

--          ╭─────────────────────────────────────────────────────────╮
--          │                         Indent                          │
--          ╰─────────────────────────────────────────────────────────╯
map('v', '>', function()
	vim.cmd('>')
	vim.cmd('normal! gv') -- re‑select the same visual area
end, { desc = '  Shift‑right (same as >) but keep visual selection' })

map('v', '<', function()
	vim.cmd('<')
	vim.cmd('normal! gv')
end, { desc = '  Shift‑left (same as <) but keep visual selection' })

map('n', '>>', '>>', { desc = '  >> works on the current line' })
map('n', '<<', '<<', { desc = '  << works on the current line' })

--          ╭─────────────────────────────────────────────────────────╮
--          │                          Tabs                           │
--          ╰─────────────────────────────────────────────────────────╯
dmap('n', ']t')
dmap('n', '[t')
dmap('n', ']T')
map('n', ']t', '<cmd>tabnext<cr>', { desc = '  Go to next tab' })
map('n', '[t', '<cmd>tabprevious<cr>', { desc = '  Go to previous tab' })
map('n', ']T', '<cmd>tabnew<cr>', { desc = '  Create a new tab' })

--          ╭─────────────────────────────────────────────────────────╮
--          │                        Terminal                         │
--          ╰─────────────────────────────────────────────────────────╯
local esc_sequence = '<C-\\><C-n>'
map('t', '<C-\\>', esc_sequence, { desc = '  Esc works as normal in terminal mode' })
map('t', '<C-u>', esc_sequence .. '<C-u>zz', { desc = '  Back to normal mode and scroll up' })
-- map('t', '<Esc>', esc_sequence, { desc = '  Esc works as normal in terminal mode' })
-- map('t', '<C-d>', esc_sequence .. '<C-d>zz', { desc = '  Back to normal mode and scroll down' })
-- map({ 't' }, '<M-t>', '<C-\\><C-n><cmd>tabnext<cr>', { desc = 'Go to next tab' })
-- map({ 'i', 'n' }, '<M-t>', '<esc><cmd>tabnext<cr>', { desc = 'Go to next tab' })
-- map({ 'n', 't' }, '<tab>1', '<cmd>tabnext 1<cr>', { desc = 'Go to tab 1' })
-- map({ 'n', 't' }, '<tab>2', '<cmd>tabnext 2<cr>', { desc = 'Go to tab 2' })
-- map({ 'n', 't' }, '<tab>3', '<cmd>tabnext 3<cr>', { desc = 'Go to tab 3' })
-- map({ 'n', 't' }, '<tab>4', '<cmd>tabnext 4<cr>', { desc = 'Go to tab 4' })
-- map({ 'n', 't' }, '<tab>n', '<cmd>tabnew<cr>', { desc = 'Create a new tab' })

--          ╭─────────────────────────────────────────────────────────╮
--          │                         Pasting                         │
--          ╰─────────────────────────────────────────────────────────╯
map({ 'n', 'x' }, '<leader>p', '"_dP', { desc = ' Paste without yank' })
-- map({ 'n','x' }, '<leader>x', '"_dP')
-- map({ 'n','x' }, '<leader>c', '"_dP')
