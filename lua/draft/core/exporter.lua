local ts = require("draft.ts_patterns")
local exp_config = require("draft.config").setup.exporter

local function collect_lines(lines, raw)
	local out = {}

	for _, line in ipairs(lines) do
		if line:match(ts.RE_FOOTER) then
			break
		elseif line:match(ts.RE_PARAGRAPH) then
			local paragraph = vim.trim(line:gsub("/.*$", ""))
			if exp_config.separate_paragrphs then
				table.insert(out, paragraph)
				table.insert(out, "")
			else
				table.insert(out, paragraph)
			end
		elseif line:match(ts.RE_TITLE) then
			local title = vim.trim(line)
			if raw then
				title = line:sub(2)
			end
			if exp_config.separate_headers then
				table.insert(out, title)
				table.insert(out, "")
			else
				table.insert(out, title)
			end
		elseif line:match(ts.RE_ASTERISK) then
			local asterisk = vim.trim(line)
			if exp_config.separate_headers then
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
