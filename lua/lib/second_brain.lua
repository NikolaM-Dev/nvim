---@class nkl.lib.second_brain
local M = {}

local logger = require('lib.logger'):new('Second Brain Lib')

---Resolve the `SECOND_BRAIN_PATH/src` path from the environment.
---Returns `nil` when the environment variable is not set.
---@return string|nil
function M.get_second_brain_path()
	local base = os.getenv('SECOND_BRAIN_PATH')
	if not base or base == '' then
		return nil
	end

	return base .. '/src'
end

---Verify if the cwd is the second brain `src` path.
---This is safe: it returns `false` when `SECOND_BRAIN_PATH` is not set.
---@return boolean
function M.is_second_brain_path()
	local second_brain_path = M.get_second_brain_path()
	if not second_brain_path then
		return false
	end

	local cwd = vim.fn.getcwd()
	return cwd == second_brain_path
end

---Verify if the current file is a note in my second brain
---@return boolean
function M.is_second_brain_note()
	return vim.bo.filetype == 'markdown' and M.is_second_brain_path()
end

---Create an autocmd to format Markdown headings to title-case but only if in my second brain
function M.create_format_headings_autocmd()
	vim.api.nvim_create_autocmd('BufWritePre', {
		desc = '󰁨  Format Markdown headings to title-case',
		group = nkl.conf.augroup('format_markdown_headings_to_title_case'),
		pattern = '*.md',

		callback = function()
			if not M.is_second_brain_note() then
				return
			end

			local bufnr = vim.api.nvim_get_current_buf()
			local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)

			for i, line in ipairs(lines) do
				lines[i] = line:gsub(' ', ' '):gsub('‘', '\''):gsub('’', '\''):gsub('“', '"'):gsub('”', '"')
				-- :gsub('...', '…')

				if line:match('^#+%s') then
					local hashes, title = line:match('^(#+)%s*(.*)$')
					if title and title ~= '' then
						local formatted = nkl.string.title_case(title)
						lines[i] = hashes .. ' ' .. formatted
					end
				end
			end

			vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
		end,
	})
end

---Open a picker to move the current buffer's file into another directory inside the cwd.
---Prompts with directories discovered via `fd` and moves the file into the chosen directory,
---creating the target directory when needed. The moved file is opened and the previous
---buffer is deleted.
---
---Notes:
---  - Exits early when there is no file associated with the buffer.
---  - If `fd` is not available the directory list will be empty and the command is a no-op.
---  - The function will create the destination directory with `vim.fn.mkdir` and perform
---    the file move with `vim.fn.rename`.
function M.move_note()
	local logger = nkl.logger:new('󰗚  Second Brain Lib')

	---Using the command `fd` returns a list with the directories in the cwd
	---@return string[]
	local function get_dirs()
		if vim.fn.executable('fd') == 0 then
			logger:error('fd not found')
			return {}
		end

		return vim.fn.systemlist('fd -td')
	end

	local dirs = get_dirs()
	if vim.tbl_isempty(dirs) then
		return
	end

	---@type snacks.picker.Item[]
	local items = {}
	for _, dir in ipairs(dirs) do
		table.insert(items, { text = './' .. dir, value = dir })
	end

	require('snacks').picker.pick({
		layout = 'select',
		title = ' 󰪹 Move current file to another directory ',
		items = items,

		confirm = function(picker, item)
			picker:close()
			if not item then
				return
			end

			local prev_buf = vim.api.nvim_get_current_buf()
			local buf = vim.api.nvim_buf_get_name(prev_buf)
			if buf == '' then
				logger:error('No file in buffer')
				return
			end

			local cwd = vim.fn.getcwd()
			local dir = item.value
			local filename = vim.fn.fnamemodify(buf, ':t')
			local target = vim.fn.resolve(table.concat({ cwd, '/', dir, '/', filename }))

			vim.fn.mkdir(dir, 'p')
			vim.fn.rename(buf, target)
			vim.cmd.edit(vim.fn.fnameescape(target))
			if vim.api.nvim_buf_is_valid(prev_buf) then
				vim.api.nvim_buf_delete(prev_buf, { force = true })
			end

			logger:info(string.format('%s moved successfully', vim.fn.fnamemodify(buf, ':t:r')))
		end,

		format = function(item)
			return {
				{ item.text, 'Normal' },
			}
		end,
	})
end

---Rename the current Markdown note to match its first-level heading and update references.
---
---Finds the first-level heading (a line starting with `# `) and renames the file to `<Title>.md` in the same directory when they differ.
---If available, updates references across the workspace using `rg` and `sd`, and finally triggers `ZkIndex` to force re-indexing.
---
---Notes:
---  - Exits early if buffer has no file, file is not a second-brain note, or the target filename already exists.
---  - `rg` and `sd` are optional; the references update step is skipped if they're unavailable.
function M.rename_note()
	local logger = nkl.logger:new('󰗚  Second Brain Lib')

	-- current buffer and file
	local buf = vim.api.nvim_get_current_buf()
	local buf_name = vim.api.nvim_buf_get_name(buf)
	if buf_name == '' then
		logger:error('No file in buffer')
		return
	end

	if not M.is_second_brain_note() then
		logger:error('Not a second brain note')
		return
	end

	local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
	local current_title
	for _, line in ipairs(lines) do
		local t = line:match('^#%s*(.+)')
		if t and t ~= '' then
			current_title = t
			break
		end
	end

	if not current_title then
		logger:error('Title not found')
		return
	end

	local filename_noext = vim.fn.fnamemodify(buf_name, ':t:r')
	if current_title == filename_noext then
		logger:info('Filename already matches title; nothing to do')
		return
	end

	local new_path = vim.fn.fnamemodify(buf_name, ':p:h') .. '/' .. current_title .. '.md'
	if vim.fn.filereadable(new_path) == 1 then
		logger:error('Target file already exists: ' .. new_path)
		return
	end

	-- open moved file and cleanup
	vim.fn.mkdir(vim.fn.fnamemodify(new_path, ':h'), 'p')
	vim.fn.rename(buf_name, new_path)
	vim.cmd.edit(vim.fn.fnameescape(new_path))
	if vim.api.nvim_buf_is_valid(buf) then
		vim.api.nvim_buf_delete(buf, { force = true })
	end

	logger:info(string.format('%s renamed to %s', filename_noext, current_title))

	-- verify commands
	if vim.fn.executable('sd') == 0 then
		logger:warn('`sd` not available; skipping references update')
		return
	end

	if vim.fn.executable('rg') == 0 then
		logger:warn('`rg` not available; skipping references update')
		return
	end

	---@param title string
	local function wikilink_format(title)
		return string.format('[[%s]]', title)
	end

	-- update references
	local cmd = string.format(
		'rg -lF --hidden --no-ignore-vcs %q | xargs -d "\n" sd -F %q %q',
		wikilink_format(filename_noext),
		wikilink_format(filename_noext),
		wikilink_format(current_title)
	)

	local out = vim.fn.system(cmd)
	if vim.v.shell_error ~= 0 then
		logger:error('References update failed: ' .. out)
		return
	end

	-- force zk indexing
	require('zk').index({}, function() end)
	logger:info('References updated')
end

---`get_title` returns the title for the note
---
---Notes:
---	1. If the title isn't provided it will return nil
---@param prompt string
---@return string|nil title
local function get_title(prompt)
	local title = vim.fn.input({ prompt = prompt, completion = 'buffer', default = nil })
	if nkl.string.is_empty(title) then
		return nil
	end

	return nkl.string.title_case(title)
end

---@class nkl.second_brain.create_note_opts
---@field dir string
---@field prompt string
---@field template string

-- TODO: Docs
---@param template string
---@return nkl.second_brain.create_note_opts|nil
local function create_note_opts(template)
	---@type table<string, nkl.second_brain.create_note_opts>
	local opts = {
		ai = { dir = 'AI', prompt = '🤖 AI | Enter Title: ', template = 'ai-note.md' },
		fn = { dir = 'Inbox', prompt = '💡FN | Enter Title: ', template = 'fleeting-note.md' },
		ln = { dir = 'Sources', prompt = '🎭 LN | Enter Title: ', template = 'literature-note.md' },
		pj = { dir = 'Projects', prompt = '🎯 PJ | Enter Title: ', template = 'project.md' },
		pn = { dir = 'Zettelkasten', prompt = '🏆 PN | Enter Title: ', template = 'permanent-note.md' },
	}

	return opts[template] or nil
end

function M.create_note()
	local logger = nkl.logger:new('󰗚  Second Brain Lib')
	---@type snacks.picker.Item[]
	local items = {}
	for _, template in ipairs({ 'ai', 'fn', 'ln', 'pn', 'pj' }) do
		table.insert(items, { text = template, value = template })
	end

	require('snacks').picker.pick({
		layout = 'select',
		title = '  Create new note ',
		items = items,

		confirm = function(picker, item)
			picker:close()
			if not item then
				return
			end

			---@type string
			local template = item.value
			local opts = create_note_opts(template)
			if opts == nil then
				logger:error('Template opts not defined')
				return
			end

			local title = get_title(opts.prompt)
			if not title then
				logger:error('Title is required')
				return
			end

			-- Prefix the title using the template
			if template ~= 'pn' then
				title = template:upper() .. ' ' .. title
			end

			require('zk').new({ dir = opts.dir, template = opts.template, title = title })
			logger:info(string.format('%s created successfully', title))
		end,

		format = function(item)
			return {
				{ item.text, 'Normal' },
			}
		end,
	})
end

function M.toggle_status_tag()
	local status_tags = {
		'status/pending',
		'status/wait',
		'status/polish',
		'status/connections',
		'status/arrange',
	}

	local bufnr = vim.api.nvim_get_current_buf()
	print(bufnr)
	local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)

	-- Find front matter boundaries (lines between the --- markers)
	local front_start, front_end = nil, nil
	for i, line in ipairs(lines) do
		if line == '---' then
			if not front_start then
				front_start = i
			else
				front_end = i
				break
			end
		end
	end

	if not front_start or not front_end then
		logger:error('No YAML front matter found')
		return
	end

	-- Scan front matter for a status tag
	for i = front_start, front_end do
		for j, tag in ipairs(status_tags) do
			local pattern = vim.pesc(tag)
			if lines[i]:find(pattern) then
				-- Cycle to next status
				local next = status_tags[(j % #status_tags) + 1]
				lines[i] = lines[i]:gsub(pattern, next)
				vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
				logger:info('Toggled status: ' .. tag .. ' → ' .. next)
				return
			end
		end
	end

	-- No status tag found — insert one after front_start (typically after the opening ---)
	table.insert(lines, front_start + 1, 'tags: [' .. status_tags[1] .. ']')
	vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
	logger:info('Added status tag: ' .. status_tags[1])
end

--          ╭─────────────────────────────────────────────────────────╮
--          │                         Journal                         │
--          ╰─────────────────────────────────────────────────────────╯

---Constants
local JOURNAL_SESSION = ' second brain'
local JOURNAL_DIR = 'Journal/daily'

---Get the journal path, returning nil if second brain is not configured
---@return string|nil
local function get_journal_path()
	local second_brain = M.get_second_brain_path()
	if not second_brain then
		return nil
	end

	return string.format('%s/%s', second_brain, JOURNAL_DIR)
end

---Open a journal file, handling both local and remote (tmux) cases
---@param filename string The full path to the journal file
local function open_journal_file(filename)
	local journal_path = get_journal_path()
	if not journal_path then
		return
	end

	local full_path = string.format('%s/%s', journal_path, filename)

	if M.is_second_brain_path() then
		vim.cmd.edit(full_path)
	elseif nkl.tmux.is_running() then
		vim.fn.jobstart(
			string.format(
				'tmux send-keys -t %q :edit %s C-m && tmux switch-client -t %q',
				JOURNAL_SESSION,
				vim.fn.fnameescape(full_path),
				JOURNAL_SESSION
			),
			{ detach = true }
		)
	else
		vim.cmd.edit(full_path)
	end
end

function M.journal_goto_yesterday()
	local yesterday = os.date('%Y-%m-%d', os.time() - 86400)
	open_journal_file(string.format('%s.md', yesterday))
end

function M.journal_goto_today()
	local today = os.date('%Y-%m-%d', os.time())
	open_journal_file(string.format('%s.md', today))
end

---Jump to a markdown section heading, centering the cursor.
---Warns when the pattern is not found instead of failing silently.
---@param pattern string Vim search pattern (e.g. '^## 🚧 In Progress')
local function goto_section(pattern)
	if vim.fn.search(pattern, 'wz') == 0 then
		logger:warn('Section not found: ' .. pattern)
		return
	end
	vim.cmd.normal('zz')
end

function M.journal_goto_agenda()
	goto_section('🎒 Backlog')
end

function M.journal_goto_archive()
	goto_section('🗃️ Archive')
end

function M.journal_goto_questions()
	goto_section('## 🤔 Questions')
end
function M.projects_goto_notes()
	goto_section('# 📚 Notes')
end

function M.goto_refile()
	vim.cmd.edit(M.get_second_brain_path() .. '/Inbox/Refile.md')
end

local EXPLORE_BACKLOG_PATH = 'Projects/PJ Explore Backlog.md'

---Open the PJ Explore Backlog file, handling both local and remote (tmux) cases.
function M.goto_explore_backlog()
	local second_brain = M.get_second_brain_path()
	if not second_brain then
		return
	end

	local full_path = string.format('%s/%s', second_brain, EXPLORE_BACKLOG_PATH)

	if M.is_second_brain_path() then
		vim.cmd.edit(vim.fn.fnameescape(full_path))
	elseif nkl.tmux.is_running() then
		vim.fn.jobstart(
			string.format(
				'tmux send-keys -t %q :edit %s C-m && tmux switch-client -t %q',
				JOURNAL_SESSION,
				vim.fn.fnameescape(full_path),
				JOURNAL_SESSION
			),
			{ detach = true }
		)
	else
		vim.cmd.edit(vim.fn.fnameescape(full_path))
	end
end

---Ensure the PJ Explore Backlog file is open, then jump to a section in it.
---@param pattern string Vim search pattern for the section heading
local function explore_goto_section(pattern)
	local bufname = vim.api.nvim_buf_get_name(0)
	if not bufname:match('PJ Explore Backlog%.md$') then
		M.goto_explore_backlog()
		-- `edit` is synchronous locally, so the buffer is ready for search.
		-- In the tmux-remote case the file opens in the other session; nothing to search here.
		if not vim.api.nvim_buf_get_name(0):match('PJ Explore Backlog%.md$') then
			return
		end
	end

	goto_section(pattern)
end

function M.explore_goto_in_progress()
	explore_goto_section('^## 🚧 In Progress')
end

function M.explore_goto_next()
	explore_goto_section('^## 🔮 Next')
end

return M
