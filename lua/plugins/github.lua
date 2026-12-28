---@module 'lazy.types'
---@type LazySpec
return {
	'projekt0n/github-nvim-theme',
	desc = 'GitHub\'s Neovim themes',
	name = 'github-theme',
	enabled = false,

	lazy = false,
	priority = 1000,

	config = function()
		require('github-theme').setup({
			groups = {
				all = {
					StatusLine = { bg = 'bg1', fg = 'syntax.comment' },
					['@constructor.lua'] = { fg = '#bc8cff' },
					['@string.escape'] = { fg = 'palette.red' },
					['@markup.strong'] = { fg = 'palette.yellow' },
					['@markup.italic'] = { fg = 'palette.green.bright' },
					['ObsidianTag'] = { fg = 'palette.cyan' },
				},
			},

			options = {
				styles = {
					comments = 'italic',
				},
			},
		})

		---@param group string
		---@param properties vim.api.keyset.highlight
		local function h(group, properties)
			vim.api.nvim_set_hl(0, group, properties)
		end

		h('CompileModeError', { link = 'ErrorMsg' })
		h('CompileModeInfo', { link = 'OkMsg' })
		h('@lsp.type.comment.lua', { fg = 'none' })
		h('CompileModeMessageCol', { link = '@variable.member' })
		h('CompileModeMessageRow', { link = 'Type' })
		h('CompileModeWarning', { link = 'WarningMsg' })
		h('fFHintChar', { link = 'Type' })
		h('fFHintNumber', { link = 'EyelinerSecondary' })
		h('@markup.link.label.markdown_inline', { fg = '#c792ea' })

		vim.cmd.colorscheme('github_dark_dimmed')
	end,
}
