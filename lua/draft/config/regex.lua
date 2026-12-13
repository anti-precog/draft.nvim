local M = {}

M.NOTE_LINE = "^/"
M.ASTERISK = "^%*+$"
M.TITLE = "^_"
M.SECTION = "^>"
M.CONTEXT = "^+"
M.END_SECTION = "^<"
M.FOOTER = "^~"
M.PARAGRAPH = "^[^/<+>_*]"

return M
