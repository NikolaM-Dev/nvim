---@module 'lazy.types'
---@type LazySpec
return {
	'dmtrkovalenko/fff.nvim',

	build = function()
		-- No more need to cargo build!!!!
		require('fff.download').download_binary()
	end,
	lazy = false,
	opts = {
		lazy_sync = false,
		wrap_around = true,
		max_threads = 16,
		grep = {
			trim_whitespace = true,
		},
		debug = {
			-- enabled = true,
			show_scores = true,
		},
		preview = {
			chunk_size = 4096,
		},
		layout = {
			prompt_position = 'top',
			-- preview_size = 0.4, -- 40% of the window width
		},
		logging = {
			enabled = true,
			log_level = 'debug',
		},
	},
	keys = {
		{
			'<leader>ff',
			function()
				require('fff').find_files()
			end,
			desc = 'Find files',
		},
		{
			'<leader>sg',
			function()
				require('fff').live_grep()
			end,
			desc = 'Find files',
		},
		{
			'<leader>sw',
			function()
				require('fff').live_grep_under_cursor()
			end,
			mode = { 'n', 'x' },
			desc = 'Search current word / selection',
		},
	},
}
