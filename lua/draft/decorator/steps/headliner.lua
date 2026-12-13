local global = require("draft.config.decorator")

local utils = require("draft.utils")
local regex = require("draft.config.regex")
local selected_line = require("draft.decorator.line")

---@return boolean is_asterisk check if current line represent asterisk
local function is_asterisk()
	return selected_line.text:match(regex.ASTERISK)
end

---@return boolean is_title check if current line represent section
local function is_title()
	return selected_line.text:match(regex.TITLE)
end

---@return boolean is_context check if current line represent section
local function is_context()
	return selected_line.text:match(regex.CONTEXT)
end

local function is_section()
	local text = selected_line.text
	return text:match(regex.SECTION) or text:match(regex.END_SECTION)
end

local function make_right()
	local win_id = selected_line.win_id
	local win_width = vim.api.nvim_win_get_width(win_id)
	local info = vim.fn.getwininfo(win_id)[1]
	local textoff = info and info.textoff or 0

	local avail_width = win_width - textoff
	local line_width = vim.api.nvim_strwidth(selected_line.text)
	local length = avail_width - line_width

	if length <= 0 then
		return
	end

	local space = string.rep(" ", length)
	vim.api.nvim_buf_set_extmark(selected_line.buf_id, global.namespace, selected_line.row_id, 0, {
		virt_text = { { space, "NonText" } },
		virt_text_pos = "inline",
		hl_mode = "combine",
	})
end

local function make_center()
	local win_id = selected_line.win_id
	local win_width = vim.api.nvim_win_get_width(win_id)
	local info = vim.fn.getwininfo(win_id)[1]
	local textoff = info and info.textoff or 0

	local avail_width = win_width - textoff
	local line_width = vim.api.nvim_strwidth(selected_line.text)
	local length = math.floor((avail_width - line_width) / 2)

	if length <= 0 then
		return
	end

	local space = string.rep(" ", length)
	vim.api.nvim_buf_set_extmark(selected_line.buf_id, global.namespace, selected_line.row_id, 0, {
		virt_text = { { space, "NonText" } },
		virt_text_pos = "inline",
		hl_mode = "combine",
	})
end

local function clear_line()
	selected_line:clear(global.namespace)
end

-- A submodule to decorate titles and asterisks
---@class Headliner
local M = {}

-- Center if section
---@return NextStep next_step Return true if is NOT section or in insert mode
function M.try_center_title()
	if utils.is_insert_mode() then
		return true
	end
	if is_title() then
		make_center()
		return false
	end
	return true
end

-- Center if context
---@return NextStep next_step Return true if is NOT section or in insert mode
function M.try_set_context()
	if utils.is_insert_mode() then
		return true
	end
	if is_context() or is_section() then
		make_right()
		return false
	end
	return true
end

-- Center if section with line decoration reset
---@return NextStep next_step Return true if is NOT section
function M.try_reset_context()
	if is_context() then
		clear_line()
		make_right()
		return false
	end
	return true
end

-- Center if section with line decoration reset
---@return NextStep next_step Return true if is NOT section
function M.try_recenter_title()
	if is_title() then
		clear_line()
		make_center()
		return false
	end
	return true
end

-- Center if asterisk
---@return NextStep next_step Return true if is NOT asterisk or in insert mode
function M.try_center_asterisk()
	if utils.is_insert_mode() then
		return true
	end
	if is_asterisk() then
		make_center()
		return false
	end
	return true
end

-- Center if asterisk with line decoration reset
---@return NextStep next_step Return true if is NOT asterisk
function M.try_recenter_asterisk()
	if is_asterisk() then
		clear_line()
		make_center()
		return false
	end
	return true
end

return M
