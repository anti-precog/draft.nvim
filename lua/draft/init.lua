-- main module to load submodules
local draft = {}

function draft.setup(opts)
	require("draft.config").setup(opts)
	require("draft.core")
	require("draft.decorator")
end

return draft
