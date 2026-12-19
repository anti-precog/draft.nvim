local M = {}

function M.setup(cfg)
	M.indent_size = cfg.indent_size
	M.center_asterisk = cfg.center_asterisk
	M.center_title = cfg.center_title
	M.align_context = cfg.align_context
	M.group_frames = cfg.group_frames
	M.dictionaries = cfg.dictionaries
	M.rule231 = cfg.rule231

	M.namespace = vim.api.nvim_create_namespace("draft")
end

return M
