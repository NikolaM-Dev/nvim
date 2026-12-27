---@class nkl.lib.formatters
local M = {}

local package_dependency_fields = {
	'dependencies',
	'devDependencies',
	'peerDependencies',
	'optionalDependencies',
}

local function find_upward(names, start)
	return vim.fs.find(names, { path = start, upward = true })[1]
end

local function buffer_dir(bufnr)
	local name = vim.api.nvim_buf_get_name(bufnr or 0)

	if name ~= '' then
		return vim.fs.dirname(name)
	end

	return vim.fn.getcwd()
end

local function package_has_dependency(package_json, package_name)
	local lines = vim.fn.readfile(package_json)
	local ok, data = pcall(vim.json.decode, table.concat(lines, '\n'))

	if not ok or type(data) ~= 'table' then
		return false
	end

	for _, field in ipairs(package_dependency_fields) do
		local deps = data[field]

		if type(deps) == 'table' and deps[package_name] then
			return true
		end
	end

	return false
end

---@class nkl.lib.formatters.PackageFormatterOpts
---@field package? string Package name to look for. Defaults to formatter.
---@field config_files? string[] Config files that should enable the formatter when found.

---Create a conform formatter callback that only enables a formatter for projects using a package.
---@param formatter string
---@param opts? nkl.lib.formatters.PackageFormatterOpts
---@return fun(bufnr: integer): string[]
function M.by_package(formatter, opts)
	opts = opts or {}

	local package_name = opts.package or formatter
	local config_files = opts.config_files or {}

	return function(bufnr)
		local start = buffer_dir(bufnr)

		if #config_files > 0 and find_upward(config_files, start) then
			return { formatter }
		end

		local package_json = find_upward('package.json', start)

		if package_json and package_has_dependency(package_json, package_name) then
			return { formatter }
		end

		return {}
	end
end

---Set one package-aware formatter callback for multiple filetypes.
---@param formatters_by_ft table<string, string[]|function>
---@param filetypes string[]
---@param formatter string
---@param opts? nkl.lib.formatters.PackageFormatterOpts
function M.set_by_package(formatters_by_ft, filetypes, formatter, opts)
	local formatter_callback = M.by_package(formatter, opts)

	for _, filetype in ipairs(filetypes) do
		formatters_by_ft[filetype] = formatter_callback
	end
end

return M
