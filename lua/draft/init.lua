-- main module to load submodules
local draft = {}

---@param opts table the plugin options, configured by user
--
function draft.setup(opts)
	require("draft.config").setup(opts)

	require("draft.core").init()
	require("draft.decorator").init()
end

return draft
