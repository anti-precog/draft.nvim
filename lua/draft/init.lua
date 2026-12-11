-- Main module
---@class Draft
local draft = {}

---@param opts table the plugin options, configured by user
function draft.setup(opts)
	local setup = require("draft.config").init(opts).setup

	require("draft.ts_patterns").init()
	require("draft.core").init()
	if setup.typography then
		-- load typography module according to user configuration
		require("draft.decorator.init").init()
	end
end

return draft
