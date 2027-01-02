---@module 'lazy.types'
---@type LazySpec
return {
	{
		'nvim-treesitter/nvim-treesitter',
		opts = function(_, opts)
			vim.list_extend(opts.languages, { 'markdown', 'markdown_inline' })
		end,
	},
	{
		'williamboman/mason.nvim',
		opts = function(_, opts)
			vim.list_extend(opts.ensure_installed, { 'marksman', 'prettier' })
		end,
	},
	{
		'neovim/nvim-lspconfig',
		opts = function(_, opts)
			-- opts.servers.marksman = {}
		end,
	},
	{
		'stevearc/conform.nvim',
		opts = function(_, opts)
			-- Always format markdown with prettier-sb:
			-- prefer project-local `node_modules/.bin/prettier`
			-- (in second-brain this *is* the prettier-sb fork),
			-- fallback to the global `prettier-sb` binary.
			opts.formatters['prettier-sb'] = {
				inherit = 'prettier',
				command = require('conform.util').find_executable({ 'node_modules/.bin/prettier' }, 'prettier-sb'),
				-- append_args = { '--prose-wrap', 'always' },
			}

			opts.formatters_by_ft.markdown = { 'prettier-sb' }
		end,
	},
	{
		'tadmccorkle/markdown.nvim',
		desc = 'Configurable tools for working with Markdown in Neovim.',
		enabled = false,

		ft = { 'markdown' },

		opts = {
			mappings = {
				inline_surround_toggle = 'sa', -- (string|boolean) toggle inline style
				inline_surround_toggle_line = 'yss', -- (string|boolean) line-wise toggle inline style
				link_add = false,
				go_curr_heading = false,
			},
		},
	},

	{
		'Gelio/cmp-natdat',
		desc = 'nvim-cmp source to autocomplete natural dates and turm them into ISO dates',
		enabled = true,
		config = true,
	},

	{
		'saghen/blink.cmp',

		---@module 'blink-cmp'
		---@type blink.cmp.Config
		opts = {
			sources = {
				per_filetype = {
					markdown = { inherit_defaults = true, 'natdat' },
					text = { inherit_defaults = true, 'natdat' },
				},
				providers = {
					natdat = { name = 'natdat', module = 'blink.compat.source' },
				},
			},
		},
	},
}
