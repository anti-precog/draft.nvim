-- NOTE: Consider validator inside submodule
local utils = require("draft.utils")
local index = require("draft.core.index")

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

local function get_dir()
	return vim.fn.expand("%:p:h")
end

local function get_filename()
	return vim.fn.expand("%:t")
end

local function get_page(filename)
	return tonumber(filename:match("(%d+)"))
end

local function load_page(filename, number)
	local full_path = get_dir() .. "/" .. filename:gsub("(%d+)", tostring(number), 1)
	vim.cmd("argadd " .. vim.fn.fnameescape(full_path))
	vim.cmd("edit " .. vim.fn.fnameescape(full_path))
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

local function select_page()
	local num = tonumber(vim.fn.input("number: "))
	vim.cmd("redraw!")
	if not num then
		print("Give correct number of file.")
		return
	end
	local filename = get_filename()
	load_page(filename, num)
end

local function turn_page()
	open_file(index.next_file())
end

local function return_page()
	open_file(index.prev_file())
end

local ns = vim.api.nvim_create_namespace("draft_edge_virt_text")
local attached = {}

local function show_topfill(bufnr, lines_count)
	local win = vim.fn.bufwinid(bufnr)
	if win == -1 or lines_count <= 0 then
		return
	end

	vim.fn.win_execute(win, string.format("lua vim.fn.winrestview({ topfill = %d })", lines_count))
end

local function render(bufnr)
	bufnr = bufnr == 0 and vim.api.nvim_get_current_buf() or bufnr
	if not vim.api.nvim_buf_is_valid(bufnr) then
		return
	end

	vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)

	local top_text = index.prev_file()
	local bottom_text = index.next_file()
	local last_line = math.max(0, vim.api.nvim_buf_line_count(bufnr) - 1)
	local top_count = 0

	if top_text and top_text ~= "" then
		top_count = 1
		vim.api.nvim_buf_set_extmark(bufnr, ns, 0, 0, {
			virt_lines = { { { "@" .. top_text, "Comment" } } },
			virt_lines_above = true,
		})
	end

	if bottom_text and bottom_text ~= "" then
		vim.api.nvim_buf_set_extmark(bufnr, ns, last_line, 0, {
			virt_lines = { { { "@" .. bottom_text, "Comment" } } },
			virt_lines_above = false,
		})
	end

	show_topfill(bufnr, top_count)
end

-- A submodule for files navigations
local M = {}

function M.show_edged_files()
	local bufnr = vim.api.nvim_get_current_buf()

	vim.schedule(function()
		render(bufnr)
	end)

	if attached[bufnr] then
		return
	end
	attached[bufnr] = true
	vim.api.nvim_create_autocmd({ "BufWinEnter", "TextChanged", "TextChangedI", "CursorMoved" }, {
		buffer = bufnr,
		callback = function()
			vim.schedule(function()
				render(bufnr)
			end)
		end,
	})
end

function M.commands()
	vim.api.nvim_buf_create_user_command(0, "SelectPage", function()
		select_page()
	end, {
		desc = "Create or open a file with selected number",
	})

	vim.api.nvim_buf_create_user_command(0, "NextPage", function()
		--local choice = vim.fn.confirm("Next page", "Open\nkback", 1)
		--if choice == 1 then
		turn_page()
		--end
	end, {
		desc = "Go to next page",
	})

	vim.api.nvim_buf_create_user_command(0, "PrevPage", function()
		--local choice = vim.fn.confirm("Prev page", "Open\njback", 1)
		--if choice == 1 then
		return_page()
		--end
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
			return "<cmd>NextPage<CR>"
		end
		return "j"
	end, { expr = true, buffer = 0 })

	vim.keymap.set("n", "k", function()
		if is_on_first_line() then
			return "<cmd>PrevPage<CR>"
		end
		return "k"
	end, { expr = true, buffer = 0 })
end

function M.try_turn_page_wrap_lines_keymaps()
	vim.keymap.set("n", "j", function()
		if is_on_last_wrap_line() then
			return "<cmd>NextPage<CR>"
		end
		return vim.v.count == 0 and "gj" or "j"
	end, { expr = true, buffer = 0 })

	vim.keymap.set("n", "k", function()
		if is_on_first_wrap_line() then
			return "<cmd>PrevPage<CR>"
		end
		return vim.v.count == 0 and "gk" or "k"
	end, { expr = true, buffer = 0 })
end

return M
