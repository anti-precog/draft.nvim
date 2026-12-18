-- NOTE: Consider validator inside submodule
local utils = require("draft.utils")
local index = require("draft.core.index")

local ns = vim.api.nvim_create_namespace("draft_edge_virt_text")

local function is_on_first_line()
	return utils.get_cursor_line_nr() == 1
end

local function is_on_last_line()
	return utils.get_cursor_line_nr() == utils.get_last_line_nr()
end

local function is_on_first_wrap_line()
	local cursor_pos = vim.api.nvim_win_get_cursor(0)
	if cursor_pos[1] ~= 1 then
		return false
	end
	local cursor_screen_pos = vim.fn.screenpos(0, cursor_pos[1], cursor_pos[2] + 1)
	local first_symbol_pos = vim.fn.screenpos(0, 1, 1)

	return cursor_screen_pos.row == first_symbol_pos.row
end

local function is_on_last_wrap_line()
	local cursor_pos = vim.api.nvim_win_get_cursor(0)
	local last_line_nr = vim.api.nvim_buf_line_count(0)
	if cursor_pos[1] ~= last_line_nr then
		return false
	end
	local cursor_screen_pos = vim.fn.screenpos(0, last_line_nr, cursor_pos[2] + 1)

	local last_symbol_pos = vim.fn.screenpos(0, last_line_nr, vim.fn.col("$") - 1)
	return cursor_screen_pos.row == last_symbol_pos.row
end

local function open_file(path)
	if not path then
		print("No page in index")
		return
	end
	local escaped = vim.fn.fnameescape(path)
	vim.cmd("argadd " .. escaped)
	vim.cmd("edit " .. escaped)
end

local function turn_page()
	local file_path = utils.current_file_path()
	open_file(index.next_file(file_path))
end

local function return_page()
	local file_path = utils.current_file_path()
	open_file(index.prev_file(file_path))
end

-- A submodule for files navigations
local M = {}

function M.commands()
	vim.api.nvim_buf_create_user_command(0, "DraftNextPage", function()
		turn_page()
	end, {
		desc = "Go to next page",
	})

	vim.api.nvim_buf_create_user_command(0, "DraftPrevPage", function()
		return_page()
	end, {
		desc = "Go to prev page",
	})
end

function M.wrap_lines_keymaps()
	vim.keymap.set("n", "j", function()
		return vim.v.count == 0 and "gj" or "j"
	end, { expr = true, buffer = 0 })

	vim.keymap.set("n", "k", function()
		return vim.v.count == 0 and "gk" or "k"
	end, { expr = true, buffer = 0 })
end

function M.try_turn_page_keymaps()
	vim.keymap.set("n", "j", function()
		if is_on_last_line() then
			return "<cmd>DraftNextPage<CR>"
		end
		return "j"
	end, { expr = true, buffer = 0 })

	vim.keymap.set("n", "k", function()
		if is_on_first_line() then
			return "<cmd>DraftPrevPage<CR>"
		end
		return "k"
	end, { expr = true, buffer = 0 })
end

function M.try_turn_page_wrap_lines_keymaps()
	vim.keymap.set("n", "j", function()
		if is_on_last_wrap_line() then
			return "<cmd>DraftNextPage<CR>"
		end
		return vim.v.count == 0 and "gj" or "j"
	end, { expr = true, buffer = 0 })

	vim.keymap.set("n", "k", function()
		if is_on_first_wrap_line() then
			return "<cmd>DraftPrevPage<CR>"
		end
		return vim.v.count == 0 and "gk" or "k"
	end, { expr = true, buffer = 0 })
end

function M.show_edged_files()
	local bufnr = vim.api.nvim_get_current_buf()
	vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)

	local last_line = math.max(0, vim.api.nvim_buf_line_count(bufnr) - 1)
	local topfill = 0

	local file_path = utils.current_file_path()
	if is_on_first_line() then
		local prev_path = index.prev_file_name(file_path)
		if prev_path and prev_path ~= "" then
			topfill = 1
			vim.api.nvim_buf_set_extmark(bufnr, ns, 0, 0, {
				virt_lines = { { { "@" .. prev_path, "Comment" } } },
				virt_lines_above = true,
			})
		end
	elseif is_on_last_line() then
		local next_path = index.next_file_name(file_path)
		if next_path and next_path ~= "" then
			vim.api.nvim_buf_set_extmark(bufnr, ns, last_line, 0, {
				virt_lines = { { { "@" .. next_path, "Comment" } } },
				virt_lines_above = false,
			})
		end
	end

	vim.fn.winrestview({ topfill = topfill })
end

return M
