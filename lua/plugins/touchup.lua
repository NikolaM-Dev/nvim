return {
	'noisesfromspace/touchup.nvim',
	enabled = false,
	opts = {},
	config = function()
		require('touchup').setup()
	end,
}
