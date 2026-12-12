local M = {}

function M.setup(cfg)
	M.input_flow = cfg.input_flow
	M.move_flow = cfg.move_flow
	M.meta = cfg.meta
	M.marker = cfg.marker
	M.exporter = cfg.exporter
end

return M
