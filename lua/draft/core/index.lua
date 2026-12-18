local utils = require("draft.utils")
local M = {}

local cache = {} -- [index_path] = { mtime = number, root = string, files = { ... } }

local function find_file_index(file_path)
	local current_dir = utils.get_file_dir(file_path)
	local matches = vim.fs.find("index", {
		path = current_dir,
		upward = true,
		type = "file",
	})

	return matches[1]
end

local function full_path(root, name)
	return vim.fn.fnamemodify(root .. "/" .. name, ":p")
end

local function read_index(index_path)
	local mtime = vim.fn.getftime(index_path)
	local index = cache[index_path]
	if index and index.mtime == mtime then
		return index
	end

	local files = {}
	for _, line in ipairs(vim.fn.readfile(index_path)) do
		local name = vim.trim(line)
		if name ~= "" and not name:match("^#") then
			table.insert(files, name)
		end
	end

	index = {
		mtime = mtime,
		root = vim.fn.fnamemodify(index_path, ":h"),
		files = files,
	}
	cache[index_path] = index
	return index
end

function M.all_files(file_path)
	local index_path = find_file_index(file_path)
	local index = read_index(index_path)
	if not index then
		return {}
	end

	local paths = {}
	for _, name in ipairs(index.files) do
		table.insert(paths, full_path(index.root, name))
	end

	return paths
end

function M.prev_file_name(file_path)
	local index_path = find_file_index(file_path)
	local index = read_index(index_path)
	if not index then
		return nil
	end

	for i, name in ipairs(index.files) do
		if full_path(index.root, name) == file_path then
			return index.files[i - 1]
		end
	end
end

function M.next_file_name(file_path)
	local index_path = find_file_index(file_path)
	local index = read_index(index_path)
	if not index then
		return nil
	end

	for i, name in ipairs(index.files) do
		if full_path(index.root, name) == file_path then
			return index.files[i + 1]
		end
	end
end

function M.prev_file(file_path)
	local index_path = find_file_index(file_path)
	local index = read_index(index_path)
	if not index then
		return nil
	end

	for i, name in ipairs(index.files) do
		if full_path(index.root, name) == file_path then
			local target = index.files[i - 1]
			return target and full_path(index.root, target) or nil
		end
	end
end

function M.next_file(file_path)
	local index_path = find_file_index(file_path)
	local index = read_index(index_path)
	if not index then
		return nil
	end

	for i, name in ipairs(index.files) do
		if full_path(index.root, name) == file_path then
			local target = index.files[i + 1]
			return target and full_path(index.root, target) or nil
		end
	end
end

return M
