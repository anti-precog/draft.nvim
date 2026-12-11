-- default options for all submodules
local defaults = {

	-- Dialogue dash style:
	-- "em"		-> — long dash
	-- "en"		-> – short dash
	dash_format = "em",

	-- Quotation mark style:
	-- "9999"          -> „...”
	-- "9966"          -> „...“
	-- "6699"          -> “...”
	-- "9999_top"      -> ”...”
	-- "guillemet_in"  -> «...»
	-- "guillemet_out" -> »...«
	quote_format = "9966",

	-- Replace input by story marks
	input_flow = {
		dash = "--",
		ellipsis = "...",
		quote = '"',
	},

	-- Cursor movement improvements
	move_flow = {
		line = true,
		file = true,
		skip_context = true, -- WARN: Experimental feature
	},

	_typography = {
		indent_size = 4,
		center_asterisk = true,
		center_title = true,
	},

	meta = {
		align_context = true,
		group_frames = true,
		-- footer
		info_bar = true, -- WARN: Experimental feature
	},

	marker = {},

	exporter = { -- WARN: Experimantal feature
		separate_headers = true,
		separate_paragraphs = false,
	},

	-- Configuration for typography module
	typography = {
		indent_size = 4,
		center_asterisk = true,
		center_title = true,
		align_context = true,
		group_frames = true,

		dictionaries = { -- WARN: work in progress
			--name = "path.txt",
		},
		rule231 = {
			last = "@markup.underline",
			one = "@markup.strong",
			two = "@none",
			three = "@comment",
		},
	},
}

--[[
-- Validate options after concatenate with defaults
local function post_validate()
	if type(M.setup.core) == "table" then
		vim.validate({
			move_by_visual_lines = { M.setup.core.move_by_visual_lines, "boolean", false },
			smart_quotes = { M.setup.core.smart_quotes, "boolean", false },
			repleace_dash = { M.setup.core.repleace_dash, { "string", "boolean" }, false },
			repleace_ellipsis = { M.setup.core.repleace_ellipsis, { "string", "boolean" }, false },
			auto_turn_page = { M.setup.core.auto_turn_page, "boolean", false },
			info_bar = { M.setup.core.info_bar, "boolean", false },
			skip_meta_lines = { M.setup.core.skip_meta_lines, "boolean", false },
		})
	end

	if type(M.setup.typography) == "table" then
		vim.validate({
			indent_size = { M.setup.typography.indent_size, "number", false },
			center_title = { M.setup.typography.center_title, "boolean", false },
			align_context = { M.setup.typography.align_context, "boolean", false },
			center_asterisk = { M.setup.typography.center_asterisk, "boolean", false },
			group_frames = { M.setup.typography.group_frames, "boolean", true },
			rule231 = { M.setup.typography.rule231, { "table", "boolean" }, true },
		})
	end
end]]

-- concatenate user config with defaults
local function concat_with_defaults(opts)
	return vim.tbl_deep_extend("force", defaults, opts)
end

local M = {}

M.namespace = nil -- global plugin namespace
M.has_parser = nil -- treesitter parser status for draft
-- submodules:
M.input_flow = nil
M.move_flow = nil
M.meta = nil
M.exporter = nil
M.typography = nil

function M.unpack_cfg_modules(cfg)
	vim.validate("input_flow", cfg.input_flow, "table", true)
	M.input_flow = cfg.input_flow
	vim.validate("move_flow", cfg.move_flow, "table", true)
	M.move_flow = cfg.move_flow
	vim.validate("meta", cfg.meta, "table", true)
	M.meta = cfg.meta
	vim.validate("exporter", cfg.exporter, "table", true)
	M.exporter = cfg.exporter
	vim.validate("typography", cfg.typography, "table", true)
	M.typography = cfg.typography
end

-- init configuration
function M.setup(opts)
	opts = opts or {}

	local cfg = concat_with_defaults(opts)
	require("draft.config.patterns").setup(cfg.dash_format, cfg.quote_format)
	M.unpack_cfg_modules(cfg)

	M.namespace = vim.api.nvim_create_namespace("draft")
	M.has_parser = vim.treesitter.language.add("draft") and true or false

	return M
end

return M
