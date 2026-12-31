---@module 'lazy.types'
---@type LazySpec
return {
	{
		'nvim-treesitter/nvim-treesitter',
		opts = function(_, opts)
			vim.list_extend(opts.languages, { 'tsx' })
		end,
	},
	{
		'williamboman/mason.nvim',
		opts = function(_, opts)
			vim.list_extend(opts.ensure_installed, { 'oxfmt', 'oxlint', 'prettier' })
		end,
	},
	{
		'neovim/nvim-lspconfig',
		opts = function(_, opts)
			opts.servers.oxfmt = {}
			opts.servers.oxlint = {}
		end,
	},
	{
		'stevearc/conform.nvim',
		opts = function(_, opts)
			opts.formatters_by_ft.javascriptreact = { 'prettier' }
			opts.formatters_by_ft.typescriptreact = { 'prettier' }
		end,
	},
	{
		'windwp/nvim-ts-autotag',
		enabled = true,
		desc = 'Use treesitter to auto close and auto rename html tag',

		ft = { 'javascriptreact', 'typescriptreact' },
		opts = { opts = { enable_close_on_slash = true } },
	},
	{
		'folke/ts-comments.nvim',
		desc = 'Tiny plugin to enhance Neovim\'s native comments',

		event = 'VeryLazy',
		config = true,
	},
	{
		'axelvc/template-string.nvim',
		desc = 'Neovim plugin to automatic change normal string to template string in JS like languages',

		event = 'InsertEnter',

		opts = {
			remove_template_string = true,
		},
	},
}
