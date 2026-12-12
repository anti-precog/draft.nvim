local M = {}

function M.setup(cfg)
	-- input_rule submodule:
	M.dash_trigger = cfg.dash_trigger
	M.ellipsis_trigger = cfg.ellipsis_trigger
	M.quote_trigger = cfg.quote_trigger

	-- move_rule submodule:
	M.is_visual_line_nav = cfg.nav_visual_line
	M.is_across_files_nav = cfg.nav_across_files
	M.is_all_nav = cfg.nav_visual_line and cfg.nav_across_files

	-- skiper submodule:
	M.is_skip_context_nav = cfg.nav_skip_context

	-- context_bar submodule:
	M.is_context_bar = cfg.context_bar

	-- exporter submodule:
	M.exporter = cfg.exporter
end

return M
