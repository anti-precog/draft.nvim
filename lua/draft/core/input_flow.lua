-- NOTE: Consider validator inside submodule
local symbol = require("draft.config.symbol")
local config = require("draft.config.core").input_flow

---@param text string text line with probable quote marks
---@return boolean quote_status is already closed
local function is_quote_closed_in(text)
	local open_count = select(2, text:gsub(symbol.QUOTE_OPEN, ""))
	local close_count = select(2, text:gsub(symbol.QUOTE_CLOSE, ""))

	return open_count == close_count
end

-- A submodule for auto replacement symbols
---@class InputFlow
local M = {}

-- Map key for repleacement of dash symbol
function M.dash_keymap()
	vim.keymap.set("i", config.dash, symbol.DASH, { buffer = true })
end

-- Map key for repleacement of ellipsis symbol
function M.ellipsis_keymap()
	vim.keymap.set("i", config.ellipsis, "…", { buffer = true })
end

-- Map key for repleacement of smart quotes
function M.quotes_keymap()
	vim.keymap.set("i", config.quote, function()
		local text = vim.api.nvim_get_current_line()
		if is_quote_closed_in(text) then
			return symbol.QUOTE_OPEN
		else
			return symbol.QUOTE_CLOSE
		end
	end, { expr = true, buffer = true })
end

return M
