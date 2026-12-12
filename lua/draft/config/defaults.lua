-- default options for all submodules
return {

	-- Dialogue dash style:
	-- "em"		-> — long dash
	-- "en"		-> – short dash
	dash_style = "em",

	-- Quotation mark style:
	-- "9999"          -> „...”
	-- "9966"          -> „...“
	-- "6699"          -> “...”
	-- "9999_top"      -> ”...”
	-- "guillemet_in"  -> «...»
	-- "guillemet_out" -> »...«
	quote_style = "9966",

	-- Replace input by story marks
	dash_trigger = "--",
	ellipsis_trigger = "...",
	quote_trigger = '"',

	-- Cursor movement improvements
	nav_visual_line = true,
	nav_across_files = true,
	nav_skip_context = false, -- WARN: Experimental feature

	-- Show bar wiht story context
	context_bar = false, -- WARN: Experimental feature

	-- Export file without meta or as a raw file
	exporter = { -- WARN: Experimantal feature
		separate_headers = true,
		separate_paragraphs = false,
	},

	meta = {
		align_context = true,
		group_frames = true,
		-- footer
	},

	_typography = {
		indent_size = 4,
		center_asterisk = true,
		center_title = true,
	},

	marker = {},

	-- Configuration for typography module
	typography = {
		indent_size = 4,
		center_asterisk = true,
		center_title = true,
		align_context = true,
		group_frames = true,

		dictionaries = { -- WARN: work in progress
			--name = "path.txt",
		},
		rule231 = {
			last = "@markup.underline",
			one = "@markup.strong",
			two = "@none",
			three = "@comment",
		},
	},
}
