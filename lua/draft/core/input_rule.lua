-- NOTE: Consider validator inside submodule
local ascii = require("draft.config.prose_symbols")
local config = require("draft.config.core")

local function is_quote_closed_in(text)
	local open_count = select(2, text:gsub(ascii.QUOTE_OPEN, ""))
	local close_count = select(2, text:gsub(ascii.QUOTE_CLOSE, ""))

	return open_count == close_count
end

-- A submodule for auto replacement symbols
local M = {}

-- Map key for repleacement of dash symbol
function M.dash_keymap()
	vim.keymap.set("i", config.dash_trigger, ascii.DASH, { buffer = true })
end

-- Map key for repleacement of ellipsis symbol
function M.ellipsis_keymap()
	vim.keymap.set("i", config.ellipsis_trigger, "…", { buffer = true })
end

-- Map key for repleacement of smart quotes
function M.quotes_keymap()
	vim.keymap.set("i", config.quote_trigger, function()
		local text = vim.api.nvim_get_current_line()
		if is_quote_closed_in(text) then
			return ascii.QUOTE_OPEN
		else
			return ascii.QUOTE_CLOSE
		end
	end, { expr = true, buffer = true })
end

return M
