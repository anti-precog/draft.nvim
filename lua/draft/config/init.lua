local function concat_with_defaults(opts)
	return vim.tbl_deep_extend("force", {}, require("draft.config.defaults"), opts)
end

local M = {}

-- init configuration
function M.setup(opts)
	local config = concat_with_defaults(opts or {})
	--TODO: add new validators

	require("draft.config.prose_symbols").setup(config)
	require("draft.config.core").setup(config)
	require("draft.config.decorator").setup(config)

	M.has_parser = vim.treesitter.language.add("draft") and true or false

	return M
end

return M
