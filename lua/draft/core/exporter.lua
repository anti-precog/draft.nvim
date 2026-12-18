local utils = require("draft.utils")
local regex = require("draft.config.regex")
local index = require("draft.core.index")
local config = require("draft.config.core").exporter

local function collect_lines(lines, raw)
	local out = {}

	for _, line in ipairs(lines) do
		if line:match(regex.FOOTER) then
			break
		elseif line:match(regex.PARAGRAPH) then
			local paragraph = vim.trim(line:gsub("/.*$", ""))
			if config.separate_paragraphs then
				table.insert(out, paragraph)
				table.insert(out, "")
			else
				table.insert(out, paragraph)
			end
		elseif line:match(regex.TITLE) then
			local title = vim.trim(line)
			if raw then
				title = line:sub(2)
			end
			if config.separate_headers then
				table.insert(out, title)
				table.insert(out, "")
			else
				table.insert(out, title)
			end
		elseif line:match(regex.ASTERISK) then
			local asterisk = vim.trim(line)
			if config.separate_headers then
				table.insert(out, asterisk)
				table.insert(out, "")
			else
				table.insert(out, asterisk)
			end
		end
	end

	return out
end

local function merge_all(output_path, raw)
	local merged = {}

	local file_path = utils.current_file_path()
	for _, path in ipairs(index.all_files(file_path)) do
		local lines = vim.fn.readfile(path)
		for _, line in ipairs(collect_lines(lines, raw)) do
			table.insert(merged, line)
		end
	end

	vim.fn.writefile(merged, output_path)
	vim.fn.setfperm(output_path, "rw-r--r--")
end

local function export(output_path, raw)
	local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
	local result_lines = collect_lines(lines, raw)

	vim.fn.writefile(result_lines, output_path)
	vim.fn.setfperm(output_path, "rw-r--r--")
end

local function default_output_name(ext)
	local name = vim.fn.expand("%:t:r")
	if name == "" then
		name = "file"
	end
	return name .. "_output" .. ext
end

local M = {}

function M.comments()
	vim.api.nvim_create_user_command("Export", function(opts)
		export(opts.args ~= "" and opts.args or default_output_name(".txt"), true)
	end, {
		nargs = "?",
		complete = "file",
	})
	vim.api.nvim_create_user_command("MergeDraft", function(opts)
		merge_all(opts.args ~= "" and opts.args or "merged.draft", false)
	end, {
		nargs = "?",
		complete = "file",
	})
end

return M
