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
			-- require('lib').formatters.set_by_package(
			-- 	opts.formatters_by_ft,
			-- 	{ 'javascriptreact', 'typescriptreact' },
			-- 	'prettier',
			-- 	{ config_files = { '.prettierrc', '.prettierrc.json', '.prettierrc.js', 'prettier.config.js' } }
			-- )

			-- local function use_prettier_if_in_package_json()
			-- 	local has_prettierrc = vim.fn.findfile('.prettierrc', vim.fn.getcwd() .. ';')
			-- 	if has_prettierrc ~= '' and type(has_prettierrc) == 'string' then
			-- 		return { 'prettier' }
			-- 	end
			--
			-- 	local package_json = vim.fn.findfile('package.json', vim.fn.getcwd() .. ';')
			-- 	if package_json ~= '' and type(package_json) == 'string' then
			-- 		local lines = vim.fn.readfile(package_json)
			-- 		if lines then
			-- 			local ok, data = pcall(vim.json.decode, table.concat(lines, '\n'))
			-- 			if ok and type(data) == 'table' then
			-- 				local deps = data.dependencies or {}
			-- 				local devDeps = data.devDependencies or {}
			-- 				if deps['prettier'] or devDeps['prettier'] then
			-- 					return { 'prettier' }
			-- 				end
			-- 			end
			-- 		end
			-- 	end
			--
			-- 	-- vim.notify('Could not find prettier in package.json', vim.log.levels.WARN)
			--
			-- 	return {}
			-- end

			-- opts.formatters_by_ft.javascriptreact = use_prettier_if_in_package_json
			-- opts.formatters_by_ft.typescriptreact = use_prettier_if_in_package_json
			-- opts.formatters_by_ft.javascriptreact = { 'oxfmt' }
			-- opts.formatters_by_ft.typescriptreact = { 'oxfmt' }
			-- opts.formatters = {
			-- 	oxfmt_custom = {
			-- 		command = 'vp', -- use vp cli
			-- 		args = { 'fmt', '--stdin-filepath', '$FILENAME' }, -- provide explicit flags from open buffer into --write
			-- 		stdin = true,
			-- 		-- cwd = vim.fn.getcwd(),
			-- 		-- require_cwd = true,
			-- 	},
			-- }
			--
			-- opts.formatters_by_ft.javascriptreact = { 'oxfmt_custom' }
			-- opts.formatters_by_ft.typescriptreact = { 'oxfmt_custom' }
			-- opts.formatters_by_ft.typescript = { 'oxfmt_custom' }
			-- opts.formatters_by_ft.javascriptreact = { 'oxfmt_custom' }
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
