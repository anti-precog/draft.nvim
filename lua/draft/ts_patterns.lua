---@class TSPatterns
local M = {}

M.ASTERISK = "^%*+$"
M.TITLE = "^_"
M.SECTION = "^<"
M.CONTEXT = "^>"
M.FOOTER = "^~"
M.PARAGRAPH = "^[^/<>_*]"

return M
