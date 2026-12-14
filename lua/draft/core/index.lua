local M = {}

local dir_cache = {} -- [dir] = { index_path = string, root = string }
local index_cache = {} -- [index_path] = { mtime = number, root = string, files = { ... } }

local function get_dir()
	local path = vim.api.nvim_buf_get_name(0)
	if path == "" then
		return vim.fn.getcwd()
	end
	if vim.fn.isdirectory(path) == 1 then
		return path
	end
	return vim.fn.fnamemodify(path, ":h")
end

local function find_index(dir)
	if dir_cache[dir] then
		return dir_cache[dir]
	end

	local found = vim.fs.find("index", { path = dir, upward = true, type = "file" })[1]
	if not found then
		return nil
	end

	local info = {
		index_path = found,
		root = vim.fn.fnamemodify(found, ":h"),
	}
	dir_cache[dir] = info
	return info
end

local function parse_files(index_path)
	local files = {}
	for _, line in ipairs(vim.fn.readfile(index_path)) do
		local name = vim.trim(line)
		if name ~= "" and not name:match("^#") then
			table.insert(files, name)
		end
	end
	return files
end

local function get_neighbor(step)
	local data = M.load()
	if not data then
		return nil
	end

	local current = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p")
	for i, rel in ipairs(data.files) do
		local full = vim.fn.fnamemodify(data.root .. "/" .. rel, ":p")
		if full == current then
			local target = data.files[i + step]
			if target then
				return vim.fn.fnamemodify(data.root .. "/" .. target, ":p")
			end
			return nil
		end
	end

	return nil
end

function M.load()
	local info = find_index(get_dir())
	if not info then
		return nil
	end

	local mtime = vim.fn.getftime(info.index_path)
	local entry = index_cache[info.index_path]
	if entry and entry.mtime == mtime then
		return entry
	end

	entry = {
		mtime = mtime,
		root = info.root,
		files = parse_files(info.index_path),
	}
	index_cache[info.index_path] = entry
	return entry
end

function M.prev_file()
	return get_neighbor(-1)
end

function M.next_file()
	return get_neighbor(1)
end

return M
