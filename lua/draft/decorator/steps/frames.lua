local global = require("draft.config.decorator")
local utils = require("draft.utils")
local regex = require("draft.config.regex")
local selected_line = require("draft.decorator.line")

local SOLID = "─"
local DASHED = "-"

---@param line_pattern string type of line
local function draw_line(line_pattern)
	local win_id = selected_line.win_id

	local win_info = vim.fn.getwininfo(win_id)[1]
	if not win_info then
		return
	end

	local win_width = win_info.width - win_info.textoff

	local line_width = vim.api.nvim_strwidth(selected_line.text)
	local length = win_width - line_width - 2

	if length <= 0 then
		return
	end

	local fill = string.rep(line_pattern, length)
	local col = #selected_line.text

	vim.api.nvim_buf_set_extmark(selected_line.buf_id, global.namespace, selected_line.row_id, col, {
		virt_text = {
			{ " ", "NonText" },
			{ fill, "@comment" },
		},
		virt_text_pos = "inline",
		hl_mode = "combine",
	})
end

---@return boolean is_section check if current line represent section
local function is_section()
	return selected_line.text:match(regex.SECTION)
end

---@return boolean is_section check if current line represent section
local function is_end_section()
	return selected_line.text:match(regex.END_CONTEXT)
end

---@return boolean is_footer check if current line represent footer
local function is_footer()
	return selected_line.text:match(regex.FOOTER)
end

-- a submodule to decorate groups by frames
---@class Frames
local M = {}

-- Draw frames on line
---@return NextStep next_step Return true if is NOT a comment
-- PERF: This is slower function than regex so use it as one of the last step in decorator to avoid uncecceary slower tree-sitter comunication
function M.try_set_frame_line()
	if utils.is_insert_mode() then
		return true
	end
	--	elseif is_section() then
	--		draw_line(DASHED)
	--		return false
	if is_footer() then
		draw_line(SOLID)
		return false
	end
	return true
end

return M
