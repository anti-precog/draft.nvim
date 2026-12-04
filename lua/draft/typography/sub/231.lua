local global = require("draft.config")
local selected_line = require("draft.typography.line")
local config = global.setup.typography.rule231

local function is_paragraph()
	return selected_line.text:match("^[^ \t%-_]") ~= nil
end

local function is_dialogue_dash(token)
	return token == "—"
end

local function set_word_hl(buf, ns, row, base_col, start_idx, end_idx, hl_group, priority)
	if not (start_idx and end_idx) then
		return
	end
	vim.api.nvim_buf_set_extmark(buf, ns, row, base_col + start_idx - 1, {
		end_col = base_col + end_idx,
		hl_group = hl_group,
		priority = priority,
	})
end

local function find_sentence_bounds(sentence)
	local first_start, first_end
	local last_start, last_end
	local search_from = 1

	while true do
		local a, b = sentence:find("%S+", search_from)
		if not a then
			break
		end

		if not is_dialogue_dash(sentence:sub(a, b)) then
			if not first_start then
				first_start, first_end = a, b
			end
			last_start, last_end = a, b
		end

		search_from = b + 1
	end

	return first_start, first_end, last_start, last_end
end

local function clear_dialogs()
	if not global.has_parser then
		return
	end

	local files = vim.treesitter.query.get_files("draft", "highlights")
	local lines = {}
	for _, f in ipairs(files) do
		for _, line in ipairs(vim.fn.readfile(f)) do
			if not line:match("^%s*%(speech%)") and not line:match("^%s*%(quote%)") then
				table.insert(lines, line)
			end
		end
	end

	vim.treesitter.query.set("draft", "highlights", table.concat(lines, "\n"))
	vim.treesitter.stop(0)
	vim.treesitter.start(0)
end

local function restore_dialogs()
	if global.has_parser then
		vim.treesitter.query.set("draft", "highlights", nil)
		vim.treesitter.stop(0)
		vim.treesitter.start(0)
	end
end

---@deprecated Use nvim_treesitter_integration
---@class Principle231
local M = {}

M.active = false

-- Init navigation commmands
function M.commands()
	vim.api.nvim_buf_create_user_command(0, "Rule231", function()
		if not M.active then
			clear_dialogs()
			M.active = true
		else
			restore_dialogs()
			M.active = false
		end
	end, {
		desc = "231 rule",
	})
end

function M.try_highlight()
	if not (M.active and is_paragraph()) then
		return true
	end

	local text = selected_line.text
	local len = #text
	if len == 0 then
		return false
	end
	local buf = selected_line.buf_id
	local ns = global.namespace
	local row = selected_line.row_id

	local para_last_start, para_last_end
	local pos = 1

	while pos <= len do
		local s_start = text:find("[^%s]", pos)
		if not s_start then
			break
		end

		local s_end = text:find("[.!?]", s_start) or len
		local base_col = s_start - 1
		local first_start, first_end, last_start, last_end = find_sentence_bounds(text:sub(s_start, s_end))

		local mid_start = first_end and (base_col + first_end) or s_start - 1
		local mid_end = last_start and (base_col + last_start - 1) or s_end

		if mid_end > mid_start then
			vim.api.nvim_buf_set_extmark(buf, ns, row, mid_start, {
				end_col = mid_end,
				hl_group = config.three,
				priority = 10,
			})
		end

		set_word_hl(buf, ns, row, base_col, last_start, last_end, config.one, 100)

		if last_start and last_end then
			para_last_start = base_col + last_start - 1
			para_last_end = base_col + last_end
		end

		pos = s_end + 1
	end

	if para_last_start and para_last_end then
		vim.api.nvim_buf_set_extmark(buf, ns, row, para_last_start, {
			end_col = para_last_end,
			hl_group = "@comment.error",
			priority = 200,
		})
	end

	return false
end

return M
