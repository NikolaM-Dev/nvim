_G.nkl = require('lib')

if vim.g.vscode then
	_G.nkl = require('lib')
	require('vs_code')
else
	require('config')
end

vim.api.nvim_create_autocmd('FileType', {
	pattern = { 'javascriptreact', 'typescriptreact', 'jsx', 'tsx' },
	callback = function()
		vim.api.nvim_set_hl(0, 'ConditionalTsxHighlight', { link = '@keyword.conditional.tsx' })

		-- Only match "Show" right after < or </ (component names)
		vim.fn.matchadd('ConditionalTsxHighlight', [[\<Match\>]])
		vim.fn.matchadd('ConditionalTsxHighlight', [[\<Show\>]])
		vim.fn.matchadd('ConditionalTsxHighlight', [[\<Switch\>]])
	end,
})
