local utils = require("draft.utils")
local config = require("draft.config")
---@type TypographyConfig|boolean
local typo_config = config.setup.typography

---@type Decorator
local decorator

---@param row_id integer number of line
---@return boolean is_cursor_on_line is cursor position is on the line
local function is_cursor_on_line(row_id)
	return utils.get_cursor_row_id() == row_id
end

---@param top_row_id integer top visable real number of line
---@param line_nr integer relative (from top) number of visable line
---@return integer row_id converted visable to real line number
local function visable_to_real_row_id(top_row_id, line_nr)
	return top_row_id + line_nr - 1
end

---@param buf_id integer buffer handle
local function setup_post_cr_decore_mapping(buf_id)
	vim.keymap.set({ "i", "s" }, "<CR>", function()
		local win_id = vim.api.nvim_get_current_win()
		local cursor_row_id = utils.get_cursor_row_id()
		if cursor_row_id >= 0 then
			local content = utils.get_line_content(buf_id, cursor_row_id)

			decorator.target(win_id, buf_id, cursor_row_id, content)
			decorator.post_run()
		end
		return vim.api.nvim_replace_termcodes("<CR>", true, false, true)
	end, { buffer = buf_id, expr = true, noremap = true, silent = true })
end

-- Setup for decoration_provider and post CR text formating
---@class TypographyModule Setup for decoration_provider and post CR text formating
local M = {}

---@type table<integer, integer>
M.decorator_lim = {}

---@param buf_id integer
---@param row_id integer
---@return boolean
function M.is_below_footer(buf_id, row_id)
	local lim = M.decorator_lim[buf_id]
	if lim == nil then
		return false
	end
	return row_id > lim
end

---@param buf_id integer
function M.attach_footer_tracker(buf_id)
	M.decorator_lim[buf_id] = utils.find_footer(buf_id) - 1

	vim.api.nvim_buf_attach(buf_id, false, {
		on_lines = function(_, b, _, firstline, lastline)
			local lim = M.decorator_lim[b]
			if lim and (firstline <= lim or lastline <= lim) then
				M.decorator_lim[b] = utils.find_footer(b) - 1
			end
		end,
		on_detach = function(_, b)
			M.decorator_lim[b] = nil
		end,
	})
end

-- Init module
function M.init()
	decorator = require("draft.typography.decorator").init()

	vim.api.nvim_set_decoration_provider(config.namespace, {

		-- NOMRAL & VISUAL modes: (vim)
		on_win = function(_, win_id, buf_id, top_row_id, bottom_row_id)
			if not utils.is_draft_type(buf_id) then
				return false -- do not make any decorations
			elseif utils.is_insert_mode() then
				return true -- skip to on_line decoration
			end

			decorator.clear_decoration_for_range(buf_id, top_row_id, bottom_row_id)

			if M.is_below_footer(buf_id, top_row_id) then
				return false -- do not make any decorations below footer
			end

			local lim = M.decorator_lim[buf_id]
			if lim and bottom_row_id > lim then
				bottom_row_id = lim
			end

			local visable_lines = utils.gather_lines(buf_id, top_row_id, bottom_row_id)

			for line_nr, content in ipairs(visable_lines) do
				local row_id = visable_to_real_row_id(top_row_id, line_nr)
				decorator.target(win_id, buf_id, row_id, content)
				decorator.run()
			end
			return false -- do not make on_line decoration
		end,

		-- INSERT mode: (vim)
		on_line = function(_, win_id, buf_id, row_id)
			if is_cursor_on_line(row_id) then
				if M.is_below_footer(buf_id, row_id) then
					return false -- do not make any decoration below footer
				end
				local content = utils.get_line_content(buf_id, row_id)
				decorator.target(win_id, buf_id, row_id, content)
				decorator.clear_decoration()
				decorator.run()
			end
		end,
	})

	local group = vim.api.nvim_create_augroup("draft-typography", { clear = true })
	vim.api.nvim_create_autocmd("FileType", {
		group = group,
		pattern = "draft",
		callback = function(args)
			M.attach_footer_tracker(args.buf)
		end,
		desc = "attach footer tracker",
	})

	if config.has_parser then
		vim.api.nvim_create_autocmd("FileType", {
			group = group,
			pattern = "draft",
			callback = function(args)
				vim.treesitter.start(args.buf)
			end,
			desc = "activate tree-sitter parser for draft",
		})

		-- HACK: Redraw again after set filetype to prevent decoraor lag on first file open
		vim.api.nvim_create_autocmd("BufWinEnter", {
			group = group,
			callback = function(args)
				if utils.is_draft_type(args.buf) then
					vim.schedule(function()
						if vim.api.nvim_buf_is_valid(args.buf) then
							vim.cmd("redraw!")
						end
					end)
				end
			end,
			desc = "refresh decoration for draft",
		})
	end

	if typo_config.center_asterisk or typo_config.center_title then
		vim.api.nvim_create_autocmd("FileType", {
			group = group,
			pattern = "draft",
			callback = function(args)
				setup_post_cr_decore_mapping(args.buf)
			end,
			desc = "post <CR> decorate",
		})
	end

	if typo_config.rule231 then
		require("draft.typography.sub.231").commands()
	end
end

return M
