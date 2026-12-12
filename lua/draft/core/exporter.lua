local regex = require("draft.config.regex")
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

local function export(output_path, raw)
	local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
	local result_lines = collect_lines(lines, raw)

	vim.fn.writefile(result_lines, output_path)
	vim.fn.setfperm(output_path, "rw-r--r--")
end

local M = {}

--TODO: consider to reprogram:
-- DraftMergeTOC
-- DraftExportRaw
function M.comments()
	vim.api.nvim_create_user_command("ExportDraft", function(opts)
		export(opts.args ~= "" and opts.args or "output.draft", false)
	end, {
		nargs = "?",
		complete = "file",
	})
	vim.api.nvim_create_user_command("ExportRaw", function(opts)
		export(opts.args ~= "" and opts.args or "output.txt", true)
	end, {
		nargs = "?",
		complete = "file",
	})
end

return M
