---@class nkl.lib.selection
local M = {}

---@param bufnr integer
---@param mode "v"|"V"
---@return table {start={row,col}, end={row,col}} using (1, 0) indexing
function M.range_from_selection(bufnr, mode)
	-- TODO: Use `vim.fn.getregionpos()` instead.

	-- [bufnum, lnum, col, off]; both row and column 1-indexed
	local start = vim.fn.getpos('v')
	local end_ = vim.fn.getpos('.')
	local start_row = start[2]
	local start_col = start[3]
	local end_row = end_[2]
	local end_col = end_[3]

	-- A user can start visual selection at the end and move backwards
	-- Normalize the range to start < end
	if start_row == end_row and end_col < start_col then
		end_col, start_col = start_col, end_col --- @type integer, integer
	elseif end_row < start_row then
		start_row, end_row = end_row, start_row --- @type integer, integer
		start_col, end_col = end_col, start_col --- @type integer, integer
	end
	if mode == 'V' then
		start_col = 1
		local lines = vim.api.nvim_buf_get_lines(bufnr, end_row - 1, end_row, true)
		end_col = #lines[1]
	end
	return {
		['start'] = { start_row, start_col - 1 },
		['end'] = { end_row, end_col - 1 },
	}
end

---Return the current text selection or word under the cursor.
---@return string selection
function M.get_selection()
	local mode = vim.api.nvim_get_mode().mode
	if mode == 'n' then
		return vim.fn.expand('<cword>')
	elseif mode == 'v' or mode == 'V' then
		local lines = vim.fn.getregion(vim.fn.getpos('.'), vim.fn.getpos('v'), { type = vim.fn.mode() })
		return table.concat(lines, '\n')
	end

	return ''
end

return M
