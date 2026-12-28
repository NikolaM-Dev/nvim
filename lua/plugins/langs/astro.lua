---@module 'lazy.types'
---@type LazySpec
return {
	{
		'nvim-treesitter/nvim-treesitter',
		opts = function(_, opts)
			vim.list_extend(opts.languages, { 'astro' })
		end,
	},
	{
		'williamboman/mason.nvim',
		opts = function(_, opts)
			vim.list_extend(
				opts.ensure_installed,
				{ 'astro-language-server', 'oxfmt', 'prettier', 'ember-language-server' }
			)
		end,
	},
	{
		'neovim/nvim-lspconfig',
		opts = function(_, opts)
			opts.servers.astro = {
				before_init = function(_, config)
					local util = require('lspconfig.util')
					local tsdk = util.get_typescript_server_path(config.root_dir)
					if tsdk == '' then
						tsdk = vim.fn.stdpath('data')
							.. '/mason/packages/astro-language-server/node_modules/typescript/lib'
					end
					config.init_options = config.init_options or {}
					config.init_options.typescript = config.init_options.typescript or {}
					config.init_options.typescript.tsdk = tsdk
				end,
			}
			opts.servers.oxfmt = {}
			opts.servers.oxlint = {}
			opts.servers.emmet_language_server = {}
		end,
	},
	{
		'stevearc/conform.nvim',
		opts = function(_, opts)
			local util = require('conform.util')
			opts.formatters['vp_fmt'] = {
				command = util.from_node_modules('vp'),
				args = { 'fmt', '--stdin-filepath', '$FILENAME' },
				stdin = true,
				cwd = util.root_file({
					'.oxfmtrc.json',
					'.oxfmtrc.jsonc',
					'oxfmt.config.ts',
					'vite.config.ts',
					'vite.config.js',
				}),
			}

			opts.formatters_by_ft.astro = { 'prettier', 'vp_fmt', 'oxfmt', stop_after_first = true }
		end,
	},
	{
		'windwp/nvim-ts-autotag',
		lazy = false,
		config = function()
			require('nvim-ts-autotag').setup({
				opts = {
					-- Defaults
					enable_close = true, -- Auto close tags
					enable_rename = true, -- Auto rename pairs of tags
					enable_close_on_slash = true, -- Auto close on trailing </
				},
			})
		end,
	},
	{
		'NikolaM-Dev/cmp-emmet_nvim',
		dir = '~/w/p/nvim/cmp-emmet_nvim',
		enabled = true,
		desc = 'nvim-cmp source for emmet',

		build = 'npm run release',
		ft = { 'astro' },
	},
	{
		'saghen/blink.cmp',

		---@module 'blink.cmp'
		---@type blink.cmp.Config
		opts = {
			sources = {
				per_filetype = {
					astro = { inherit_defaults = true, 'emmet' },
				},
			},
		},
	},
}
