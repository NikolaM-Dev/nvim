---@module 'lazy.types'
---@type LazySpec
return {
	{
		'nvim-treesitter/nvim-treesitter',
		opts = function(_, opts)
			vim.list_extend(opts.languages, { 'json5' })
		end,
	},
	{
		'williamboman/mason.nvim',
		opts = function(_, opts)
			vim.list_extend(opts.ensure_installed, { 'json-lsp', 'prettier' })
		end,
	},
	{
		'neovim/nvim-lspconfig',
		opts = function(_, opts)
			opts.servers.jsonls = {
				filetypes = { 'json', 'jsonc' },

				before_init = function(_, new_config)
					new_config.settings.json.schemas = new_config.settings.json.schemas or {}
					vim.list_extend(
						new_config.settings.json.schemas,
						require('schemastore').json.schemas({
							extra = {
								{
									description = 'tasks.json',
									fileMatch = 'tasks.json',
									name = 'tasks.json',
									-- url = string.format('file://%s/schemas/tasks.json', vim.fn.stdpath('config')),
									url = 'https://raw.githubusercontent.com/wraith13/vscode-schemas/refs/heads/master/en/latest/schemas/tasks.json',
								},
								{
									description = 'launch.json',
									fileMatch = 'launch.json',
									name = 'launch.json',
									-- url = string.format('file://%s/schemas/launch.json', vim.fn.stdpath('config')),
									url = 'https://raw.githubusercontent.com/wraith13/vscode-schemas/refs/heads/master/en/latest/schemas/launch.json',
								},
							},
						})
					)
				end,

				settings = {
					json = {
						format = { enable = true },
						validate = { enable = true },
					},
				},
			}
		end,
	},
	{
		'stevearc/conform.nvim',
		opts = function(_, opts)
			opts.formatters_by_ft.json = { 'prettier' }
			opts.formatters_by_ft.jsonc = { 'prettier' }
			opts.formatters_by_ft.json5 = { 'prettier' }
		end,
	},

	{
		'b0o/SchemaStore.nvim',
		enabled = true,
		desc = 'A Neovim plugin that provides the SchemaStore catalog for use with jsonls and yamlls.',
	},
}
