---@class TSPatterns
local M = {}

M.QUOTE_OPEN = "„"
M.QUOTE_CLOSE = "”"
M.DASH = "—"

M.RE_NOTE_LINE = "^/"
M.RE_ASTERISK = "^%*+$"
M.RE_TITLE = "^_"
M.RE_SECTION = "^<"
M.RE_CONTEXT = "^>"
M.RE_FOOTER = "^~"
M.RE_PARAGRAPH = "^[^/<>_*]"

return M
