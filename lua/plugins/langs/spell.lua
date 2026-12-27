---@module 'lazy.types'
---@type LazySpec
return {
	{
		'williamboman/mason.nvim',
		opts = function(_, opts)
			vim.list_extend(opts.ensure_installed, { 'codebook' })
		end,
	},
	{
		'neovim/nvim-lspconfig',
		opts = function(_, opts)
			---@type vim.lsp.Config
			opts.servers.codebook = {
				on_attach = function(_client, bufnr)
					---@param which 'local' | 'global'
					local function addToDict(which)
						vim.lsp.buf.code_action({
							filter = function(action)
								if action.command == nil or action.command.command == nil then
									return false
								end

								local cb_actions = {
									['local'] = 'codebook.addWord',
									global = 'codebook.addWordGlobal',
								}

								return action.command.command == cb_actions[which]
							end,
							apply = true,
						})

						nkl.logger:new('CodeBook'):info(('Added to the %s dictionary'):format(which))
					end

					nkl.key.map('n', 'zG', function()
						addToDict('global')
					end, {
						desc = '󰓆 Add to the global dictionary',
						buf = bufnr,
					})

					nkl.key.map('n', 'zg', function()
						addToDict('local')
					end, {
						desc = '󰓆 Add to the local dictionary',
						buf = bufnr,
					})

					nkl.key.map('n', 'z.', function()
						local flag = false
						vim.lsp.buf.code_action({
							filter = function(action)
								if flag then
									return false
								end

								if action.title:find('^Replace with .*') ~= nil then
									flag = true
									return true
								end

								return false
							end,
							apply = true,
						})
					end, {
						desc = '󰓆 Add to dictionary',
						buf = bufnr,
					})
				end,
			}
		end,
	},

	{
		'saghen/blink.cmp',

		dependencies = {
			{
				'Kaiser-Yang/blink-cmp-dictionary',
				lazy = false,
			},
		},

		---@module 'blink-cmp'
		---@type blink.cmp.Config
		opts = {
			sources = {
				per_filetype = {
					markdown = { inherit_defaults = true, 'dictionary' },
					text = { inherit_defaults = true, 'dictionary' },
					-- gitcommit = { inherit_defaults = true, 'dictionary' },
				},
				providers = {
					dictionary = {
						module = 'blink-cmp-dictionary',
						name = 'Dict',
						min_keyword_length = 3,
						max_items = 50,
						opts = {
							dictionary_files = { vim.fn.expand('~/.config/nvim/dictionary/words.txt') },
						},
					},
				},
			},
		},
	},
}
