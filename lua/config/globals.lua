vim.uv = vim.uv or vim.loop

vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

vim.g.clipboard = {
	name = 'xsel',
	copy = {
		['+'] = 'xsel --nodetach -i -b',
		['*'] = 'xsel --nodetach -i -p',
	},
	paste = {
		['+'] = 'xsel -o -b',
		['*'] = 'xsel -o -b',
	},
	cache_enabled = 1,
}

vim.g.mapleader = ' '

_G.nkl = require('lib')

---@return boolean
function _G.is_nnp_enabled()
	---@diagnostic disable-next-line: undefined-field
	local nnp = _G.NoNeckPain
	if nnp == nil then
		return false
	end

	return nnp and nnp.state and nnp.state.enabled
end
