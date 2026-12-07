---@module 'lazy.types'
---@type LazySpec
return {
	'bojackduy/nvim-herdr-navigation',
	desc = 'vim-tmux-navigator style ctrl+h/j/k/l navigation between Neovim splits and Herdr panes',
	enabled = true,
	submodules = false,
	cond = function()
		return vim.env.HERDR_PANE_ID ~= nil
	end,
	event = 'VeryLazy',

	init = function(plugin)
		vim.opt.rtp:prepend(plugin.dir .. '/nvim-herdr-navigation')
	end,

	config = function()
		vim.schedule(function()
			require('herdr-navigation').setup({
				keybindings = {
					left = '<C-h>',
					down = '<C-j>',
					up = '<C-k>',
					right = '<C-l>',
				},
			})
		end)
	end,
}
