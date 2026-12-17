local M = {}

local cache = {} -- [index_path] = { mtime = number, root = string, files = { ... } }

local function current_file()
	return vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p")
end

local function full_path(root, name)
	return vim.fn.fnamemodify(root .. "/" .. name, ":p")
end

local function read_index(index_path)
	local mtime = vim.fn.getftime(index_path)
	local item = cache[index_path]
	if item and item.mtime == mtime then
		return item
	end

	local files = {}
	for _, line in ipairs(vim.fn.readfile(index_path)) do
		local name = vim.trim(line)
		if name ~= "" and not name:match("^#") then
			table.insert(files, name)
		end
	end

	item = {
		mtime = mtime,
		root = vim.fn.fnamemodify(index_path, ":h"),
		files = files,
	}
	cache[index_path] = item
	return item
end

function M.load()
	local file = current_file()
	local start_dir = file ~= "" and vim.fn.fnamemodify(file, ":h") or vim.fn.getcwd()
	local index_path = vim.fs.find("index", { path = start_dir, upward = true, type = "file" })[1]
	if not index_path then
		return nil
	end
	return read_index(index_path)
end

function M.all_files()
	local data = M.load()
	if not data then
		return {}
	end

	local result = {}
	for _, name in ipairs(data.files) do
		table.insert(result, full_path(data.root, name))
	end
	return result
end

function M.prev_file()
	local data = M.load()
	if not data then
		return nil
	end

	local current = current_file()
	for i, name in ipairs(data.files) do
		if full_path(data.root, name) == current then
			local target = data.files[i - 1]
			return target and full_path(data.root, target) or nil
		end
	end
end

function M.next_file()
	local data = M.load()
	if not data then
		return nil
	end

	local current = current_file()
	for i, name in ipairs(data.files) do
		if full_path(data.root, name) == current then
			local target = data.files[i + 1]
			return target and full_path(data.root, target) or nil
		end
	end
end

return M
