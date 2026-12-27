---@module 'lazy.types'
---@type LazySpec
return {
	'stevearc/oil.nvim',
	desc = 'Neovim file explorer: edit your filesystem like a buffer',
	enabled = true,

	lazy = false,
	keys = {
		{ '-', '<cmd>Oil <cr>', desc = 'Open Oil' },
		{ '<leader>-', '<cmd>Oil .<cr>', desc = 'Open Oil (cwd)' },
	},

	---@module 'oil'
	---@type oil.SetupOpts
	opts = {
		delete_to_trash = true,
		prompt_save_on_select_new_entry = false,
		skip_confirm_for_simple_edits = true,
		watch_for_changes = true,

		float = {
			max_width = 0.35,
			padding = 0,
			override = function(conf)
				-- NOTE: Takes the whole width when the screen is small
				if vim.o.columns <= 95 then
					conf.width = vim.o.columns
					conf.border = 'none'
				end

				return conf
			end,
		},

		keymaps = {
			['<C-h>'] = false, -- disable horizontal split
			['<C-l>'] = false, -- disable refresh
			['<leader><C-v>'] = { 'actions.select', opts = { vertical = true } },
			['<leader><C-x>'] = { 'actions.select', opts = { horizontal = true } },
			['gr'] = 'actions.refresh',
			['<C-s>'] = {
				callback = function()
					require('oil').save()
				end,
				desc = '[S]ave all changes',
				mode = { 'i', 'n', 'v' },
			},
		},

		view_options = {
			is_hidden_file = function(filename)
				local filters = {
					-- common
					'^.git$',
					'^node_modules$',
					-- '^dist$', '^.obsidian$',

					-- executables
					'*.out', -- c executables

					-- debug
					'DAP *',
					'[dap-repl-*',
					'vgcore.*', -- valgrind c memcheck
				}
				for _, pattern in ipairs(filters) do
					if vim.fn.match(filename, pattern) ~= -1 then
						return true
					end
				end

				return false
			end,

			is_always_hidden = function(name)
				return name == '..'
			end,

			sort = {
				---@see `:help oil-columns` to see which columns are sortable
				{ 'type', 'desc' },
				{ 'name', 'asc' },
			},
		},

		win_options = {
			winbar = ' %#OilDir#󰝰 %#OilFile#%{v:lua.custom_oil_winbar()}',
		},
	},

	---@param opts oil.SetupOpts
	config = function(_, opts)
		function _G.custom_oil_winbar()
			local path = vim.fn.expand('%')
			path = path:gsub('oil://', '')

			return vim.fn.fnamemodify(path, ':.')
		end

		-- From https://github.com/chrisgrieser/.config/blob/main/nvim/lua/config/autocmds.lua
		local function close_buffers()
			local closedBuffers = {}
			local allBufs = vim.fn.getbufinfo({ buflisted = 1 })

			vim.iter(allBufs):each(function(buf)
				if not vim.api.nvim_buf_is_valid(buf.bufnr) then
					return
				end

				local stillExists = vim.uv.fs_stat(buf.name) ~= nil
				local specialBuffer = vim.bo[buf.bufnr].buftype ~= ''
				local newBuffer = buf.name == ''

				if stillExists or specialBuffer or newBuffer then
					return
				end

				table.insert(closedBuffers, vim.fs.basename(buf.name))
				vim.api.nvim_buf_delete(buf.bufnr, { force = false })
			end)
			if #closedBuffers == 0 then
				return
			end

			if #closedBuffers == 1 then
				vim.notify(closedBuffers[1], nil, { title = 'Buffer closed', icon = '  ' })
			else
				local text = '- ' .. table.concat(closedBuffers, '\n- ')
				vim.notify(text, nil, { title = 'Buffers closed', icon = '󰅗' })
			end

			-- If ending up in empty buffer, re-open the first oldfile that exists
			vim.defer_fn(function()
				if vim.api.nvim_buf_get_name(0) ~= '' then
					return
				end

				for _, file in ipairs(vim.v.oldfiles) do
					if vim.uv.fs_stat(file) and vim.fs.basename(file) ~= 'COMMIT_EDITMSG' then
						vim.cmd.edit(file)
						return
					end
				end
			end, 1)
		end

		require('oil').setup(opts)

		vim.api.nvim_create_autocmd('User', {
			desc = 'Close non-existing buffers after Oil saves filesystem changes',
			group = nkl.conf.augroup('close_non-existing_buffers_after_oil_save'),
			pattern = 'OilActionsPost',
			callback = function(args)
				if args.data and args.data.err then
					return
				end

				close_buffers()
			end,
		})
	end,
}
