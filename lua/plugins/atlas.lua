---@module 'lazy.types'
---@type LazySpec
return {
	'emrearmagan/atlas.nvim',
	desc = 'Review pull requests and manage issues across GitHub, GitLab, Bitbucket and Jira directly in Neovim.',
	enabled = true,

	dependencies = {
		'esmuellert/codediff.nvim',
	},

	cmd = { 'Atlas' },

	-- See Configuration below
	---@module 'atlas'
	---@type AtlasConfig
	opts = {},
}
