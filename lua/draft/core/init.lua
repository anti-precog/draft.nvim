local config = require("draft.config")
---@type CoreConfig|boolean
local core_config = config.setup.core
local input_flow_config = config.setup.input_flow
local move_flow_config = config.setup.move_flow
local meta_config = config.setup.meta
local exporter_config = config.setup.exporter

-- Table of active core features triggered by file type
local ft_reg = {}
-- Table of active core features triggered by coursor move
local cm_reg = {}

---@param list fun()[]
---@param action fun()
local function on(list, action)
	table.insert(list, action)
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
local function is_complex_move_flow()
	return is_move_flow_file() and is_move_flow_line()
end

-- A core features module
---@class CoreModule
local M = {}

-- Init module
---@return CoreModule
function M.init()
	if input_flow_config.dash then
		on(ft_reg, require("draft.core.input_flow").dash_keymap)
	end
	if input_flow_config.ellipsis then
		on(ft_reg, require("draft.core.input_flow").ellipsis_keymap)
	end
	if input_flow_config.quote then
		on(ft_reg, require("draft.core.input_flow").quotes_keymap)
	end
	if is_complex_move_flow() then
		local move_flow = require("draft.core.move_flow")
		on(ft_reg, move_flow.commands)
		on(ft_reg, move_flow.try_turn_page_wrap_lines_keymaps)
	elseif is_move_flow_file() then
		local move_flow = require("draft.core.move_flow")
		on(ft_reg, move_flow.commands)
		on(ft_reg, move_flow.try_turn_page_keymaps)
	elseif is_move_flow_line() then
		on(ft_reg, require("draft.core.move_flow").wrap_lines_keymaps)
	end

	if move_flow_config.skip_context then
		on(cm_reg, require("draft.core.skipper").try_skip_context)
	end

	if meta_config.info_bar then
		on(cm_reg, require("draft.core.bar").redraw)
		on(ft_reg, require("draft.core.bar").redraw)
	end

	if exporter_config then
		on(ft_reg, require("lua.draft.core.exporter").comments)
	end

	-- 231:
	--active(require("draft.typography.ts.231").commands)

	on(ft_reg, vim_setup)

	local group = vim.api.nvim_create_augroup("draft-core", { clear = true })
	vim.api.nvim_create_autocmd({ "FileType" }, {
		group = group,
		pattern = "draft",
		callback = function()
			for _, feature in ipairs(ft_reg) do
				feature()
			end
		end,
		desc = "load features for ft draft",
	})

	vim.api.nvim_create_autocmd({ "CursorMoved" }, {
		group = group,
		pattern = "*.draft",
		callback = function()
			for _, feature in ipairs(cm_reg) do
				feature()
			end
		end,
		desc = "load features for cursor move in draft",
	})

	return M
end
return M
