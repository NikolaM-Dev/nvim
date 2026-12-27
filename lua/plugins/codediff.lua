---@module 'lazy.types'
---@type LazySpec
return {
	'esmuellert/codediff.nvim',
	desc = 'Live code review for Neovim with VSCode style diffs',
	enabled = true,

	cmd = { 'CodeDiff' },
	dependencies = { 'MunifTanjim/nui.nvim' },

	keys = {
		{ '<leader>hd', '<cmd>CodeDiff file HEAD<cr>', desc = '  Review current file' },
		{ '<leader>d', '<cmd>CodeDiff<cr>', desc = 'CodeDiff: working tree' },
		{ '<leader>df', '<cmd>CodeDiff<cr>', desc = 'CodeDiff: working tree' },
		{ '<leader>dh', '<cmd>CodeDiff history<cr>', desc = 'CodeDiff: history' },
		-- { '<leader>dm', codediff_main, desc = 'CodeDiff: vs main/master' },
		-- { '<leader>dn', codediff_head_n, desc = 'CodeDiff: vs HEAD~N (prompt)' },
	},

	opts = {
		diff = {
			filler_text = '░',
		},
		explorer = {
			view_mode = 'tree',
			-- Per-file `+12 -4` and group totals `Changes (3 · +42 -8)`. Off
			-- upstream because of the extra git queries; untracked files need
			-- count_untracked to show anything, otherwise new files render blank.
			line_stats = {
				enabled = true,
				count_untracked = true,
			},
		},
	},
}
