---@module 'lazy.types'
---@type LazySpec
return {
	'georgeguimaraes/review.nvim',
	desc = 'Neovim plugin for code review annotations in codediff.nvim. Add comments to diffs, export as AI-ready markdown. Inspired by tuicr.',
	enabled = false,

	version = '*',
	event = 'VeryLazy',
	dependencies = {
		'esmuellert/codediff.nvim',
		'MunifTanjim/nui.nvim',
	},

	keys = {
		{ '<leader>rr', '<cmd>Review<cr>', desc = 'Review working tree' },
		{ '<leader>rc', '<cmd>Review commits<cr>', desc = 'Review commits' },
		{ '<leader>rb', '<cmd>Review branch<cr>', desc = 'Review branch' },
		{ '<leader>rn', ':Review note<cr>', mode = { 'n', 'v' }, desc = 'Review: note here' },
		{ '<leader>re', '<cmd>Review edit<cr>', desc = 'Review: edit comment' },
		{ '<leader>rd', '<cmd>Review delete<cr>', desc = 'Review: delete comment' },
		{ '<leader>rx', '<cmd>Review export<cr>', desc = 'Review: export' },
	},

	opts = {
		keymaps = {
			readonly_edit = 'E',
		},
	},
}
