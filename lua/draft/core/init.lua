local config = require("draft.config.core")
-- Table of active core features triggered by file type
local ft_reg = {}
-- Table of active core features triggered by coursor move
local cm_reg = {}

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

-- [[ Collect core features ]]

if config.dash_trigger then
	on(ft_reg, require("draft.core.input_rule").dash_keymap)
end
if config.ellipsis_trigger then
	on(ft_reg, require("draft.core.input_rule").ellipsis_keymap)
end
if config.quote_trigger then
	on(ft_reg, require("draft.core.input_rule").quotes_keymap)
end

if config.is_all_nav then
	local nav_rule = require("draft.core.nav_rule")
	on(ft_reg, nav_rule.commands)
	on(ft_reg, nav_rule.try_turn_page_wrap_lines_keymaps)
elseif config.is_across_files_nav then
	local nav_rule = require("draft.core.nav_rule")
	on(ft_reg, nav_rule.commands)
	on(ft_reg, nav_rule.try_turn_page_keymaps)
elseif config.is_visual_line_nav then
	on(ft_reg, require("draft.core.nav_rule").wrap_lines_keymaps)
end

if config.is_skip_context_nav then
	on(cm_reg, require("draft.core.skipper").try_skip_context)
end

if config.is_context_bar then
	on(cm_reg, require("draft.core.context_bar").redraw)
	on(ft_reg, require("draft.core.context_bar").redraw)
end

if config.exporter then
	on(ft_reg, require("draft.core.exporter").comments)
end

on(ft_reg, vim_setup)

-- [[ Init core features ]]

local group = vim.api.nvim_create_augroup("draft-core", { clear = true })

vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
	group = group,
	pattern = "*.draft",
	callback = function()
		if config.is_all_nav or config.is_across_files_nav then
			vim.defer_fn(function()
				require("draft.core.nav_rule").show_edged_files()
			end, 50)
		end
	end,
})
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
