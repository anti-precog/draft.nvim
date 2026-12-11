---@alias TSNode userdata -- to prevent diagnostics warning

-- Default options for all modules
---@class Config
---@field core table|boolean
---@field typography table|boolean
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

	input_flow = {
		dash = "--",
		ellipsis = "...",
		quote = '"',
	},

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

	---
	-- Configuration for core module
	---@class CoreConfig

	core = {

		--skip_meta_lines = false, -- WARN: Experimental feature
		info_bar = false, -- WARN: Experimental feature

		export = { -- WARN: Experimantal feature
			separate_headers = true,
			separate_paragraphs = false,
		},
	},

	-- Configuration for typography module
	---@class TypographyConfig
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

--- Validate options before concatenate with defaults
---@param opts table the plugin options, configured by user
local function pre_validate(opts)
	vim.validate("input_flow", opts.input_flow, "table", true)
	vim.validate("move_flow", opts.move_flow, "table", true)
end

---@class ConfigModule
local M = {}

-- Active modules & options
---@type Config
M.setup = defaults

-- Treesitter parser status for draft
M.has_parser = vim.treesitter.language.add("draft") and true or false

-- Validate options after concatenate with defaults
local function post_validate()
	--[[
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
	end]]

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
end

-- Concatenate user options with defaults
---@param opts table the plugin options, configured by user
local function concat_with_defaults(opts)
	M.setup = vim.tbl_deep_extend("force", defaults, opts)
end

---@type integer Global plugin namespace
M.namespace = vim.api.nvim_create_namespace("draft")

-- Init custom configuration
---@param opts Config
---@return ConfigModule
function M.init(opts)
	opts = opts or {}

	pre_validate(opts)
	concat_with_defaults(opts)
	post_validate()

	return M
end

return M
