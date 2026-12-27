local log = {}

log._log_level = vim.log.levels.INFO

---@param t table
---@return boolean
local function has_tostring(t)
	local mt = getmetatable(t)
	return mt ~= nil and mt.__tostring ~= nil
end

---@param msg string
---@return any[]
local function message_args(msg, ...)
	local args = { ... }
	local num_directives = select(2, string.gsub(msg, '%%', '')) - 2 * select(2, string.gsub(msg, '%%%%', ''))

	-- Some elements might be nil, so we can't use 'ipairs'.
	local out = {}
	for i = 1, #args do
		local v = args[i]
		if v == nil then
			out[i] = tostring(v)
		elseif type(v) == 'table' and not has_tostring(v) then
			out[i] = vim.inspect(v)
		else
			out[i] = v
		end
	end

	-- If were short formatting args relative to the number of directives, add "nil" strings on.
	if #out < num_directives then
		for i = #out + 1, num_directives do
			out[i] = 'nil'
		end
	end

	return out
end

---@param level integer
log.set_level = function(level)
	log._log_level = level
end

--- Log a message.
---
---@param msg any
---@param level integer|?
log.log = function(msg, level, ...)
	if level == nil or log._log_level == nil or level >= log._log_level then
		msg = string.format(tostring(msg), unpack(message_args(msg, ...)))
		if vim.in_fast_event() then
			vim.schedule(function()
				vim.notify(msg, level, { title = 'Obsidian.nvim' })
			end)
		else
			vim.notify(msg, level, { title = 'Obsidian.nvim' })
		end
	end
end

---Log a message only once.
---
---@param msg any
---@param level integer|?
log.log_once = function(msg, level, ...)
	if level == nil or log._log_level == nil or level >= log._log_level then
		msg = string.format(tostring(msg), unpack(message_args(msg, ...)))
		if vim.in_fast_event() then
			vim.schedule(function()
				vim.notify_once(msg, level, { title = 'Obsidian.nvim' })
			end)
		else
			vim.notify_once(msg, level, { title = 'Obsidian.nvim' })
		end
	end
end

---@param msg string
log.debug = function(msg, ...)
	log.log(msg, vim.log.levels.DEBUG, ...)
end

---@param msg string
log.warn_once = function(msg, ...)
	log.log_once(msg, vim.log.levels.WARN, ...)
end

-- NOTE: UTIL
local util = {}

---Count the indentation of a line.
---@param str string
---@return integer
util.count_indent = function(str)
	local indent = 0
	for i = 1, #str do
		local c = string.sub(str, i, i)
		-- space or tab both count as 1 indent
		if c == ' ' or c == '	' then
			indent = indent + 1
		else
			break
		end
	end
	return indent
end

---Check if a string is a valid URL.
---@param s string
---@return boolean
util.is_url = function(s)
	local search = require('obsidian.search')

	if
		string.match(vim.trim(s), '^' .. search.Patterns['NakedUrl'] .. '$')
		or string.match(vim.trim(s), '^' .. search.Patterns['FileUrl'] .. '$')
		or string.match(vim.trim(s), '^' .. search.Patterns['MailtoUrl'] .. '$')
	then
		return true
	else
		return false
	end
end

---Iterate over all matches of 'pattern' in 's'. 'gfind' is to 'find' as 'gsub' is to 'sub'.
---@param s string
---@param pattern string
---@param init integer|?
---@param plain boolean|?
util.gfind = function(s, pattern, init, plain)
	init = init and init or 1

	return function()
		if init < #s then
			local m_start, m_end = string.find(s, pattern, init, plain)
			if m_start ~= nil and m_end ~= nil then
				init = m_end + 1
				return m_start, m_end
			end
		end
		return nil
	end
end

util.BLOCK_PATTERN = '%^[%w%d][%w%d-]*'

local search = {}
search.Patterns = {
	-- Tags
	TagCharsOptional = '[A-Za-z0-9_/-]*',
	TagCharsRequired = '[A-Za-z]+[A-Za-z0-9_/-]*[A-Za-z0-9]+', -- assumes tag is at least 2 chars
	Tag = '#[A-Za-z]+[A-Za-z0-9_/-]*[A-Za-z0-9]+',

	-- Miscellaneous
	Highlight = '==[^=]+==', -- ==text==

	-- References
	WikiWithAlias = '%[%[[^][%|]+%|[^%]]+%]%]', -- [[xxx|yyy]]
	Wiki = '%[%[[^][%|]+%]%]', -- [[xxx]]
	Markdown = '%[[^][]+%]%([^%)]+%)', -- [yyy](xxx)
	NakedUrl = 'https?://[a-zA-Z0-9._-@]+[a-zA-Z0-9._#/=&?:+%%-@]+[a-zA-Z0-9/]', -- https://xyz.com
	FileUrl = 'file:/[/{2}]?.*', -- file:///
	MailtoUrl = 'mailto:.*', -- mailto:emailaddress
	BlockID = util.BLOCK_PATTERN .. '$', -- ^hello-world
}

---@type table<obsidian.search.RefTypes, { ignore_if_escape_prefix: boolean|? }>
search.PatternConfig = {
	Tag = { ignore_if_escape_prefix = true },
}

--- Find all matches of a pattern
---
---@param s string
---@param pattern_names obsidian.search.RefTypes[]
---
---@return { [1]: integer, [2]: integer, [3]: obsidian.search.RefTypes }[]
search.find_matches = function(s, pattern_names)
	-- First find all inline code blocks so we can skip reference matches inside of those.
	local inline_code_blocks = {}
	for m_start, m_end in util.gfind(s, '`[^`]*`') do
		inline_code_blocks[#inline_code_blocks + 1] = { m_start, m_end }
	end

	local matches = {}
	for _, pattern_name in ipairs(pattern_names) do
		local pattern = search.Patterns[pattern_name]
		local pattern_cfg = search.PatternConfig[pattern_name]
		local search_start = 1
		while search_start < #s do
			local m_start, m_end = string.find(s, pattern, search_start)
			if m_start ~= nil and m_end ~= nil then
				-- Check if we're inside a code block.
				local inside_code_block = false
				for _, code_block_boundary in ipairs(inline_code_blocks) do
					if code_block_boundary[1] < m_start and m_end < code_block_boundary[2] then
						inside_code_block = true
						break
					end
				end

				if not inside_code_block then
					-- Check if this match overlaps with any others (e.g. a naked URL match would be contained in
					-- a markdown URL).
					local overlap = false
					for _, match in ipairs(matches) do
						if
							(match[1] <= m_start and m_start <= match[2]) or (match[1] <= m_end and m_end <= match[2])
						then
							overlap = true
							break
						end
					end

					-- Check if we should skip to an escape sequence before the pattern.
					local skip_due_to_escape = false
					if
						pattern_cfg ~= nil
						and pattern_cfg.ignore_if_escape_prefix
						and string.sub(s, m_start - 1, m_start - 1) == [[\]]
					then
						skip_due_to_escape = true
					end

					if not overlap and not skip_due_to_escape then
						matches[#matches + 1] = { m_start, m_end, pattern_name }
					end
				end

				search_start = m_end
			else
				break
			end
		end
	end

	-- Sort results by position.
	table.sort(matches, function(a, b)
		return a[1] < b[1]
	end)

	return matches
end

--- Find refs and URLs.
---@param s string the string to search
---@param opts? { exclude: obsidian.search.RefTypes[] }
---
---@return { [1]: integer, [2]: integer, [3]: obsidian.search.RefTypes }[]
search.find_refs = function(s, opts)
	opts = opts and opts or {}

	local exclude_lookup = { ['Highlight'] = true }
	local pattern_names = {}

	for _, ref_type in ipairs(opts.exclude or {}) do
		exclude_lookup[ref_type] = true
	end

	---@type obsidian.search.RefTypes[]
	local parse_patterns = {
		'WikiWithAlias',
		'Wiki',
		'Markdown',
		'NakedUrl',
		'FileUrl',
		'MailtoUrl',
		'Tag',
		'BlockID',
		'Highlight',
	}

	for _, ref_type in ipairs(parse_patterns) do
		if not exclude_lookup[ref_type] then
			pattern_names[#pattern_names + 1] = ref_type
		end
	end

	return search.find_matches(s, pattern_names)
end

local iter = vim.iter

---@class nkl.lib.markdown_tags
local M = {}

local NAMESPACE = 'ObsidianUI'

---@param ui_opts obsidian.config.UIOpts
local function install_hl_groups(ui_opts)
	for group_name, opts in pairs(ui_opts.hl_groups) do
		vim.api.nvim_set_hl(0, group_name, opts)
	end
end

-- We cache marks locally to help avoid redrawing marks when its not necessary. The main reason
-- we need to do this is because the conceal char we get back from `nvim_buf_get_extmarks()` gets mangled.
-- For example, "󰄱" is turned into "1\1\15".
-- TODO: if we knew how to un-mangle the conceal char we wouldn't need the cache.

M._buf_mark_cache = vim.defaulttable()

---@param bufnr integer
---@param ns_id integer
---@param mark_id integer
---@return ExtMark|?
local function cache_get(bufnr, ns_id, mark_id)
	local buf_ns_cache = M._buf_mark_cache[bufnr][ns_id]
	return buf_ns_cache[mark_id]
end

---@param bufnr integer
---@param ns_id integer
---@param mark ExtMark
---@return ExtMark|?
local function cache_set(bufnr, ns_id, mark)
	assert(mark.id ~= nil, '')
	M._buf_mark_cache[bufnr][ns_id][mark.id] = mark
end

---@param bufnr integer
---@param ns_id integer
---@param mark_id integer
local function cache_evict(bufnr, ns_id, mark_id)
	M._buf_mark_cache[bufnr][ns_id][mark_id] = nil
end

---@param bufnr integer
---@param ns_id integer
local function cache_clear(bufnr, ns_id)
	M._buf_mark_cache[bufnr][ns_id] = {}
end

---@class ExtMark
---@field id integer|? ID of the mark, only set for marks that are actually materialized in the buffer.
---@field row integer 0-based row index to place the mark.
---@field col integer 0-based col index to place the mark.
---@field opts ExtMarkOpts Optional parameters passed directly to `nvim_buf_set_extmark()`.
local ExtMark = {}
ExtMark.__index = ExtMark

ExtMark.__eq = function(a, b)
	return a.row == b.row and a.col == b.col and a.opts == b.opts
end

M.ExtMark = ExtMark

---@class ExtMarkOpts
---@field end_row integer
---@field end_col integer
---@field conceal string|?
---@field hl_group string|?
---@field spell boolean|?
local ExtMarkOpts = {}
ExtMarkOpts.__index = ExtMarkOpts

ExtMarkOpts.__eq = function(a, b)
	local a_fields = a:to_tbl()
	local b_fields = b:to_tbl()
	return vim.deep_equal(a_fields, b_fields)
end

M.ExtMarkOpts = ExtMarkOpts

---@param data table
---@return ExtMarkOpts
ExtMarkOpts.from_tbl = function(data)
	local self = {}
	self.end_row = data.end_row
	self.end_col = data.end_col
	self.conceal = data.conceal
	self.hl_group = data.hl_group
	self.spell = data.spell
	return setmetatable(self, ExtMarkOpts)
end

---@param self ExtMarkOpts
---@return table
ExtMarkOpts.to_tbl = function(self)
	return {
		end_row = self.end_row,
		end_col = self.end_col,
		conceal = self.conceal,
		hl_group = self.hl_group,
		spell = self.spell,
	}
end

---@param id integer|?
---@param row integer
---@param col integer
---@param opts ExtMarkOpts
---@return ExtMark
ExtMark.new = function(id, row, col, opts)
	local self = {}
	self.id = id
	self.row = row
	self.col = col
	self.opts = opts
	return setmetatable(self, ExtMark)
end

---Materialize the ExtMark if needed. After calling this the 'id' will be set if it wasn't already.
---@param self ExtMark
---@param bufnr integer
---@param ns_id integer
---@return ExtMark
ExtMark.materialize = function(self, bufnr, ns_id)
	if self.id == nil then
		self.id = vim.api.nvim_buf_set_extmark(bufnr, ns_id, self.row, self.col, self.opts:to_tbl())
	end
	cache_set(bufnr, ns_id, self)
	return self
end

---@param self ExtMark
---@param bufnr integer
---@param ns_id integer
---@return boolean
ExtMark.clear = function(self, bufnr, ns_id)
	if self.id ~= nil then
		cache_evict(bufnr, ns_id, self.id)
		return vim.api.nvim_buf_del_extmark(bufnr, ns_id, self.id)
	else
		return false
	end
end

---Collect all existing (materialized) marks within a region.
---@param bufnr integer
---@param ns_id integer
---@param region_start integer|integer[]|?
---@param region_end integer|integer[]|?
---@return ExtMark[]
ExtMark.collect = function(bufnr, ns_id, region_start, region_end)
	region_start = region_start and region_start or 0
	region_end = region_end and region_end or -1
	local marks = {}
	for data in iter(vim.api.nvim_buf_get_extmarks(bufnr, ns_id, region_start, region_end, { details = true })) do
		local mark = ExtMark.new(data[1], data[2], data[3], ExtMarkOpts.from_tbl(data[4]))
		-- NOTE: since the conceal char we get back from `nvim_buf_get_extmarks()` is mangled, e.g.
		-- "󰄱" is turned into "1\1\15", we used the cached version.
		local cached_mark = cache_get(bufnr, ns_id, mark.id)
		if cached_mark ~= nil then
			mark.opts.conceal = cached_mark.opts.conceal
		end
		cache_set(bufnr, ns_id, mark)
		marks[#marks + 1] = mark
	end
	return marks
end

---Clear all existing (materialized) marks with a line region.
---@param bufnr integer
---@param ns_id integer
---@param line_start integer
---@param line_end integer
ExtMark.clear_range = function(bufnr, ns_id, line_start, line_end)
	return vim.api.nvim_buf_clear_namespace(bufnr, ns_id, line_start, line_end)
end

---Clear all existing (materialized) marks on a line.
---@param bufnr integer
---@param ns_id integer
---@param line integer
ExtMark.clear_line = function(bufnr, ns_id, line)
	return ExtMark.clear_range(bufnr, ns_id, line, line + 1)
end

---@param marks ExtMark[]
---@param lnum integer
---@param ui_opts obsidian.config.UIOpts
---@return ExtMark[]
local function get_line_ref_extmarks(marks, line, lnum, ui_opts)
	local matches = search.find_refs(line, { exclude = { 'FileUrl' } })
	for _, match in ipairs(matches) do
		local m_start, m_end, m_type = unpack(match)
		if m_type == 'Tag' then
			-- A tag is like '#tag'
			marks[#marks + 1] = ExtMark.new(
				nil,
				lnum,
				m_start - 1,
				ExtMarkOpts.from_tbl({
					end_row = lnum,
					end_col = m_end,
					hl_group = ui_opts.tags.hl_group,
					spell = false,
				})
			)
		end
	end

	return marks
end

---@param lnum integer
---@param ui_opts obsidian.config.UIOpts
---@return ExtMark[]
local get_line_marks = function(line, lnum, ui_opts)
	local marks = {}
	get_line_ref_extmarks(marks, line, lnum, ui_opts)

	return marks
end

---@param bufnr integer
---@param ui_opts obsidian.config.UIOpts
local function update_extmarks(bufnr, ns_id, ui_opts)
	local start_time = vim.uv.hrtime()
	local n_marks_added = 0
	local n_marks_cleared = 0

	-- Collect all current marks, grouped by line.
	local cur_marks_by_line = vim.defaulttable()
	for mark in iter(ExtMark.collect(bufnr, ns_id)) do
		local cur_line_marks = cur_marks_by_line[mark.row]
		cur_line_marks[#cur_line_marks + 1] = mark
	end

	-- Iterate over lines (skipping code blocks) and update marks.
	local inside_code_block = false
	local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, true)
	for i, line in ipairs(lines) do
		local lnum = i - 1
		local cur_line_marks = cur_marks_by_line[lnum]

		local function clear_line()
			ExtMark.clear_line(bufnr, ns_id, lnum)
			n_marks_cleared = n_marks_cleared + #cur_line_marks
			for mark in iter(cur_line_marks) do
				cache_evict(bufnr, ns_id, mark.id)
			end
		end

		-- Check if inside a code block or at code block boundary. If not, update marks.
		if string.match(line, '^%s*```[^`]*$') then
			inside_code_block = not inside_code_block
			-- Remove any existing marks here on the boundary of a code block.
			clear_line()
		elseif not inside_code_block then
			-- Get all marks that should be materialized.
			-- Some of these might already be materialized, which we'll check below and avoid re-drawing
			-- if that's the case.
			local new_line_marks = get_line_marks(line, lnum, ui_opts)
			if #new_line_marks > 0 then
				-- Materialize new marks.
				for mark in iter(new_line_marks) do
					if not vim.list_contains(cur_line_marks, mark) then
						mark:materialize(bufnr, ns_id)
						n_marks_added = n_marks_added + 1
					end
				end

				-- Clear old marks.
				for mark in iter(cur_line_marks) do
					if not vim.list_contains(new_line_marks, mark) then
						mark:clear(bufnr, ns_id)
						n_marks_cleared = n_marks_cleared + 1
					end
				end
			else
				-- Remove any existing marks here since there are no new marks.
				clear_line()
			end
		else
			-- Remove any existing marks here since we're inside a code block.
			clear_line()
		end
	end

	local runtime = math.floor((vim.uv.hrtime() - start_time) / 1000000)
	log.debug('Added %d new marks, cleared %d old marks in %dms', n_marks_added, n_marks_cleared, runtime)
end

---@param ui_opts obsidian.config.UIOpts
---@param bufnr integer|?
---@return boolean
local function should_update(ui_opts, bufnr)
	if ui_opts.enable == false then
		return false
	end

	bufnr = bufnr or 0

	if not vim.endswith(vim.api.nvim_buf_get_name(bufnr), '.md') then
		return false
	end

	if ui_opts.max_file_length ~= nil and vim.fn.line('$') > ui_opts.max_file_length then
		return false
	end

	return true
end

---@param ui_opts obsidian.config.UIOpts
---@param throttle boolean
---@return function
local function get_extmarks_autocmd_callback(ui_opts, throttle)
	local ns_id = vim.api.nvim_create_namespace(NAMESPACE)

	local callback = function(ev)
		if not should_update(ui_opts, ev.bufnr) then
			return
		end
		update_extmarks(ev.buf, ns_id, ui_opts)
	end

	if throttle then
		return require('obsidian.async').throttle(callback, ui_opts.update_debounce)
	else
		return callback
	end
end

---Manually update extmarks.
---
---@param bufnr integer|?
M.update = function(bufnr)
	bufnr = bufnr or 0
	local ui_opts = Obsidian.opts.ui
	if not should_update(ui_opts, bufnr) then
		return
	end
	local ns_id = vim.api.nvim_create_namespace(NAMESPACE)
	update_extmarks(bufnr, ns_id, ui_opts)
end

---@param workspace obsidian.Workspace
---@param ui_opts obsidian.config.UIOpts
M.setup = function(ui_opts)
	local workspace = {
		name = 'second-brain.md',
		root = nkl.second_brain.get_second_brain_path(),
	}

	local group = vim.api.nvim_create_augroup('ObsidianUI' .. workspace.name, { clear = true })

	install_hl_groups(ui_opts)

	local pattern = tostring(workspace.root) .. '/**.md'

	vim.api.nvim_create_autocmd({ 'BufEnter' }, {
		group = group,
		pattern = pattern,
		callback = function()
			local conceallevel = vim.opt_local.conceallevel:get()

			if (conceallevel < 1 or conceallevel > 2) and not ui_opts.ignore_conceal_warn then
				log.warn_once(
					'Obsidian additional syntax features require \'conceallevel\' to be set to 1 or 2, '
						.. 'but you have \'conceallevel\' set to \'%s\'.\n'
						.. 'See https://github.com/epwalsh/obsidian.nvim/issues/286 for more details.\n'
						.. 'If you don\'t want Obsidian\'s additional UI features, you can disable them and suppress '
						.. 'this warning by setting \'ui.enable = false\' in your Obsidian nvim config.',
					conceallevel
				)
			end

			-- delete the autocommand
			return true
		end,
	})

	vim.api.nvim_create_autocmd({ 'BufEnter' }, {
		group = group,
		pattern = pattern,
		callback = get_extmarks_autocmd_callback(ui_opts, false),
	})

	vim.api.nvim_create_autocmd({ 'BufEnter', 'TextChanged', 'TextChangedI', 'TextChangedP' }, {
		group = group,
		pattern = pattern,
		callback = get_extmarks_autocmd_callback(ui_opts, true),
	})

	vim.api.nvim_create_autocmd({ 'BufUnload' }, {
		group = group,
		pattern = pattern,
		callback = function(ev)
			local ns_id = vim.api.nvim_create_namespace(NAMESPACE)
			cache_clear(ev.buf, ns_id)
		end,
	})
end

return M
