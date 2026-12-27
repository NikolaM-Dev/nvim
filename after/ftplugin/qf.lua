local bmap = nkl.key.bmap

vim.wo.winfixbuf = true -- Avoid opening other buffers in the quickfix window

-- Remove qf items
vim.api.nvim_buf_create_user_command(0, 'RemoveQfItems', function(opts)
	local winid = vim.api.nvim_get_current_win()
	local is_loclist = vim.fn.win_gettype(winid) == 'loclist'
	local what = { items = 0, title = 0 }
	local list = is_loclist and vim.fn.getloclist(0, what) or vim.fn.getqflist(what)

	if #list.items > 0 then
		local row, col = unpack(vim.api.nvim_win_get_cursor(0))
		for pos = opts.line2, opts.line1, -1 do
			table.remove(list.items, pos)
		end
		if is_loclist then
			vim.fn.setloclist(0, {}, 'r', { items = list.items, title = list.title })
		else
			vim.fn.setqflist({}, 'r', { items = list.items, title = list.title })
		end
		vim.api.nvim_win_set_cursor(0, { row > vim.fn.line('$') and vim.fn.line('$') or row, col })
	end
end, { range = true, desc = '󰴩 Remove QF Items' })

bmap('n', 'dd', '<cmd>RemoveQfItems<cr>', { desc = '󰴩 Remove Current QF Item' })
bmap('x', 'd', ':RemoveQfItems<CR>', { desc = '󰴩 Remove Selected QF Items' })

bmap('n', 'grn', function()
	local is_loc_list = vim.fn.getloclist(0, { winid = 0 }).winid == 0
	if is_loc_list then
		vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(':cdo s//g<left><left>', true, false, true), 'n', false)
	else
		vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(':ldo s//gc<left><left>', true, false, true), 'n', false)
	end
end, { desc = ' Rename' })

bmap('n', '<C-q>', '<cmd>cclose<cr>', { desc = ' Quit' })
bmap('n', '<leader>xq', '<cmd>cclose<cr>', { desc = ' Quit' })
