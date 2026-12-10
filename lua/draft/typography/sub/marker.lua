local global = require("draft.config")
local utils = require("draft.utils")
local global_dicts = global.setup.typography.dictionaries

local selected_line = require("draft.typography.line")

local hl_group = "@constant"

local M = {}

M.active = true

local function load_dict(path)
	local dict = {}
	local f = io.open(path, "r")
	if not f then
		return dict
	end
	for line in f:lines() do
		local w = vim.trim(line)
		if w ~= "" then
			dict[vim.fn.tolower(w)] = true
		end
	end
	f:close()
	return dict
end

function M.toggle()
	M.active = not M.active
end

local dicts = {}

vim.api.nvim_create_user_command("DraftFocus", function(opts)
	local name = opts.args

	if dicts[name] then
		dicts[name].active = not dicts[name].active
	elseif global_dicts and global_dicts[name] then
		dicts[name] = { active = true, words = load_dict(global_dicts[name]) }
	else
		dicts[name] = { active = true, words = load_dict(name) }
	end
end, {
	nargs = "?",
	complete = function()
		return vim.tbl_keys(global_dicts or {})
	end,
})

local function is_boundary(text, pos)
	local ch = text:sub(pos, pos)
	return ch == "" or ch:match("[%s%p]") ~= nil
end

function M.try_highlight()
	if not M.active then
		return true
	end

	local text = vim.fn.tolower(selected_line.text)

	for _, dict in pairs(dicts) do
		if dict.active and dict.words then
			for phrase in pairs(dict.words) do
				local init = 1
				while true do
					local s, e = text:find(phrase, init, true)
					if not s then
						break
					end
					if is_boundary(text, s - 1) and is_boundary(text, e + 1) then
						vim.api.nvim_buf_add_highlight(
							selected_line.buf_id,
							global.namespace,
							hl_group,
							selected_line.row_id,
							s - 1,
							e
						)
					end
					init = e + 1
				end
			end
		end
	end

	return true
end

return M
