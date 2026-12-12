local M = {}

function M.setup(cfg)
	M.typography = cfg.typography
	M.namespace = vim.api.nvim_create_namespace("draft")
end

return M
