_G.nkl = require('lib')

if vim.g.vscode then
	_G.nkl = require('lib')
	require('vs_code')
else
	require('config')
end
