local QUOTE_9999_OPEN = "„"
local QUOTE_9999_CLOSE = "”"

local QUOTE_9966_OPEN = "„"
local QUOTE_9966_CLOSE = "“"

local QUOTE_6699_OPEN = "“"
local QUOTE_6699_CLOSE = "”"

local QUOTE_9999_TOP_OPEN = "”"
local QUOTE_9999_TOP_CLOSE = "”"

local QUOTE_GUILLEMET_IN_OPEN = "«"
local QUOTE_GUILLEMET_IN_CLOSE = "»"

local QUOTE_GUILLEMET_OUT_OPEN = "»"
local QUOTE_GUILLEMET_OUT_CLOSE = "«"

local EM_DASH = "—"
local EN_DASH = "–"

local M = {}

M.DASH = nil
M.QUOTE_OPEN = nil
M.QUOTE_CLOSE = nil

function M.setup(cfg)
	if cfg.dash_format == "em" then
		M.DASH = EM_DASH
	elseif cfg.dash_format == "en" then
		M.DASH = EN_DASH
	end

	if cfg.quote_format == "9999" then
		M.QUOTE_OPEN = QUOTE_9999_OPEN
		M.QUOTE_CLOSE = QUOTE_9999_CLOSE
	elseif cfg.quote_format == "9999_top" then
		M.QUOTE_OPEN = QUOTE_9999_TOP_OPEN
		M.QUOTE_CLOSE = QUOTE_9999_TOP_CLOSE
	elseif cfg.quote_format == "9966" then
		M.QUOTE_OPEN = QUOTE_9966_OPEN
		M.QUOTE_CLOSE = QUOTE_9966_CLOSE
	elseif cfg.quote_format == "6699" then
		M.QUOTE_OPEN = QUOTE_6699_OPEN
		M.QUOTE_CLOSE = QUOTE_6699_CLOSE
	elseif cfg.quote_format == "quillement_in" then
		M.QUOTE_OPEN = QUOTE_GUILLEMET_IN_OPEN
		M.QUOTE_CLOSE = QUOTE_GUILLEMET_IN_CLOSE
	elseif cfg.quote_format == "quillement_out" then
		M.QUOTE_OPEN = QUOTE_GUILLEMET_OUT_OPEN
		M.QUOTE_CLOSE = QUOTE_GUILLEMET_OUT_CLOSE
	end
end

return M
