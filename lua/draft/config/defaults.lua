-- default options for all submodules
return {

	-- Dialogue dash style:
	-- "em"		-> — long dash
	-- "en"		-> – short dash
	dash_format = "em",

	-- Quotation mark style:
	-- "9999"          -> „...”
	-- "9966"          -> „...“
	-- "6699"          -> “...”
	-- "9999_top"      -> ”...”
	-- "guillemet_in"  -> «...»
	-- "guillemet_out" -> »...«
	quote_format = "9966",

	-- Replace input by story marks
	input_flow = {
		dash = "--",
		ellipsis = "...",
		quote = '"',
	},

	-- Cursor movement improvements
	move_flow = {
		line = true,
		file = true,
		skip_context = true, -- WARN: Experimental feature
	},

	_typography = {
		indent_size = 4,
		center_asterisk = true,
		center_title = true,
	},

	meta = {
		align_context = true,
		group_frames = true,
		-- footer
		info_bar = true, -- WARN: Experimental feature
	},

	marker = {},

	exporter = { -- WARN: Experimantal feature
		separate_headers = true,
		separate_paragraphs = false,
	},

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
