local config = require("draft.config")
---@type CoreConfig|boolean
local core_config = config.setup.core
local input_flow_config = config.setup.input_flow
local move_flow_config = config.setup.move_flow

-- Table of active core features
local active_features = {}

---@param feature fun() feature to activate
local function active(feature)
	table.insert(active_features, feature)
end

-- Neccesary vim setup to proper plugin operations
local function vim_setup()
	vim.opt_local.wrap = true
	vim.opt_local.linebreak = true
	vim.opt_local.breakindent = true
	vim.opt_local.conceallevel = 2

	vim.opt_local.foldmethod = "expr"
	vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"
	vim.opt_local.foldlevel = 99
end

---@return boolean config_status status of core.auto_turn_page
local function is_move_flow_line()
	return move_flow_config.line
end

---@return boolean config_status status of core.move_by_visual_lines
local function is_move_flow_file()
	return move_flow_config.file
end

---@return boolean config_status check if all navigator features are active
local function is_full_move_flow()
	return is_move_flow_file() and is_move_flow_line()
end

-- A core features module
---@class CoreModule
local M = {}

-- Init module
---@return CoreModule
function M.init()
	if input_flow_config.dash then
		active(require("lua.draft.core.input_flow").dash_keymap)
	end
	if input_flow_config.ellipsis then
		active(require("lua.draft.core.input_flow").ellipsis_keymap)
	end
	if input_flow_config.quote then
		active(require("lua.draft.core.input_flow").quotes_keymap)
	end
	if is_full_move_flow() then
		local move_flow = require("lua.draft.core.move_flow")
		active(move_flow.commands)
		active(move_flow.try_turn_page_wrap_lines_keymaps)
	elseif is_move_flow_file() then
		local move_flow = require("lua.draft.core.move_flow")
		active(move_flow.commands)
		active(move_flow.try_turn_page_keymaps)
	elseif is_move_flow_line() then
		active(require("lua.draft.core.move_flow").wrap_lines_keymaps)
	end
	if config.has_parser then
		active(require("draft.core.interpreter").comments)
	end

	-- 231:
	--active(require("draft.typography.ts.231").commands)

	active(vim_setup)

	local group = vim.api.nvim_create_augroup("draft-core", { clear = true })
	vim.api.nvim_create_autocmd({ "FileType" }, {
		group = group,
		pattern = "draft",
		callback = function()
			for _, feature in ipairs(active_features) do
				feature()
			end
		end,
		desc = "load draft.core improvements",
	})
	if core_config.skip_meta_lines then
		local skipper = require("draft.core.skipper")
		vim.api.nvim_create_autocmd({ "CursorMoved" }, {
			group = group,
			pattern = "*.draft",
			callback = function()
				skipper.try_skip()
			end,
			desc = "load draft.core skipper",
		})
	end

	if core_config.info_bar then
		local status = require("draft.core.status")
		vim.api.nvim_create_autocmd({ "CursorMoved" }, {
			group = group,
			pattern = "*.draft",
			callback = function()
				status.redraw()
			end,
			desc = "load draft.core status",
		})
	end
	return M
end
return M
