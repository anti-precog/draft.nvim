local global = require("draft.config.decorator")
local regex = require("draft.config.regex")
local selected_line = require("draft.decorator.line")
local config = require("draft.config.decorator").typography.rule231

-- Sprawdza, czy bieżąca linia to zwykły akapit (nie zaczyna się od spacji, tabulatora, '-' ani '_')
local function is_paragraph()
	return selected_line.text:match(regex.PARAGRAPH)
end

-- Sprawdza, czy token to pauza dialogowa (em-dash)
local function is_dialogue_dash(token)
	return token == "—"
end

-- Znajduje początek i koniec pierwszego oraz ostatniego słowa w zdaniu, pomijając pauzy dialogowe
local function find_sentence_bounds(sentence)
	local first_start, first_end
	local last_start, last_end
	local search_from = 1

	while true do
		local a, b = sentence:find("%S+", search_from)
		if not a then
			break
		end

		if not is_dialogue_dash(sentence:sub(a, b)) then
			if not first_start then
				first_start, first_end = a, b
			end
			last_start, last_end = a, b
		end

		search_from = b + 1
	end

	return first_start, first_end, last_start, last_end
end

-- Tymczasowo usuwa reguły (speech) i (quote) z zapytań highlight Treesittera dla języka 'draft'
local function clear_dialogs()
	if not global.has_parser then
		return
	end

	local files = vim.treesitter.query.get_files("draft", "highlights")
	local lines = {}
	for _, f in ipairs(files) do
		for _, line in ipairs(vim.fn.readfile(f)) do
			if not line:match("^%s*%(speech%)") and not line:match("^%s*%(quote%)") then
				table.insert(lines, line)
			end
		end
	end

	vim.treesitter.query.set("draft", "highlights", table.concat(lines, "\n"))
	-- Restart parsera w bieżącym buforze, aby odświeżyć podświetlenia
	vim.treesitter.stop(0)
	vim.treesitter.start(0)
end

-- Przywraca domyślne zapytania highlight Treesittera dla języka 'draft'
local function restore_dialogs()
	if global.has_parser then
		vim.treesitter.query.set("draft", "highlights", nil)
		vim.treesitter.stop(0)
		vim.treesitter.start(0)
	end
end

---@deprecated Use nvim_treesitter_integration
---@class Principle231
local M = {}

-- Czy reguła 231 jest obecnie aktywna
M.active = false

-- Rejestruje komendę :Rule231 przełączającą podświetlanie reguły 231 i wyłączanie dialogów
function M.commands()
	vim.api.nvim_buf_create_user_command(0, "Rule231", function()
		if not M.active then
			--clear_dialogs()
			M.active = true
		else
			--restore_dialogs()
			M.active = false
		end
	end, {
		desc = "231 rule",
	})
end

-- Nakłada rozłączne podświetlenia reguły 231 na zdania w bieżącej linii akapitu:
-- config.three = fragmenty poza pierwszym i ostatnim słowem zdania
-- config.two   = pierwsze słowo zdania (gdy zdanie ma więcej niż jedno słowo)
-- config.one   = ostatnie słowo zdania
-- config.last  = ostatnie słowo w akapicie (koniec linii lub przed znakiem '/')
function M.try_highlight()
	-- Zwraca true, jeśli moduł jest nieaktywny lub linia nie jest akapitem
	if not (M.active and is_paragraph()) then
		return true
	end

	local text = selected_line.text
	local len = #text
	if len == 0 then
		return false
	end

	local buf = selected_line.buf_id
	local ns = global.namespace
	local row = selected_line.row_id
	-- Zapamiętuje zakres ostatniego słowa w całym akapicie (w kolumnach bajtowych 0-based)
	local para_last_col_start, para_last_col_end
	local pos = 1

	-- Iteruje po kolejnych zdaniach w linii rozdzielanych przez '.', '!', '?' lub '/'
	while pos <= len do
		local s_start = text:find("[^%s]", pos)
		if not s_start then
			break
		end

		local s_end = text:find("[.!?/]", s_start) or len
		local is_slash_end = text:sub(s_end, s_end) == "/"
		-- Jeśli zdanie kończy się znakiem '/', nie włączamy samego '/' do zakresu zdania
		local content_end = is_slash_end and (s_end - 1) or s_end

		if content_end >= s_start then
			local base_col = s_start - 1
			local first_start, first_end, last_start, last_end = find_sentence_bounds(text:sub(s_start, content_end))

			-- Jeśli zdanie nie zawiera żadnego słowa, cała treść traktowana jest jako "reszta"
			if not (first_start and last_start) then
				vim.api.nvim_buf_set_extmark(buf, ns, row, base_col, {
					end_col = content_end,
					hl_group = config.three,
				})
			else
				local first_col_start = base_col + first_start - 1
				local first_col_end = base_col + first_end
				local last_col_start = base_col + last_start - 1
				local last_col_end = base_col + last_end

				-- 1. Fragment przed pierwszym słowem (np. pauza lub spacje)
				if first_col_start > base_col then
					vim.api.nvim_buf_set_extmark(buf, ns, row, base_col, {
						end_col = first_col_start,
						hl_group = config.three,
					})
				end

				-- 2. Środek między pierwszym a ostatnim słowem (gdy są różne słowa)
				if last_col_start > first_col_end then
					vim.api.nvim_buf_set_extmark(buf, ns, row, first_col_end, {
						end_col = last_col_start,
						hl_group = config.three,
					})
				end

				-- 3. Fragment po ostatnim słowie (np. interpunkcja na końcu zdania)
				if content_end > last_col_end then
					vim.api.nvim_buf_set_extmark(buf, ns, row, last_col_end, {
						end_col = content_end,
						hl_group = config.three,
					})
				end

				-- Pierwsze słowo (pomijane dla zdań jednowyrazowych, gdzie to samo słowo jest końcem)
				if first_col_start ~= last_col_start then
					vim.api.nvim_buf_set_extmark(buf, ns, row, first_col_start, {
						end_col = first_col_end,
						hl_group = config.two,
					})
				end

				-- Ostatnie słowo bieżącego zdania
				vim.api.nvim_buf_set_extmark(buf, ns, row, last_col_start, {
					end_col = last_col_end,
					hl_group = config.one,
				})

				-- Aktualizuje kandydata na ostatnie słowo całego akapitu
				para_last_col_start = last_col_start
				para_last_col_end = last_col_end
			end
		end

		-- Znak '/' kończy akapit w tym miejscu
		if is_slash_end then
			break
		end

		pos = s_end + 1
	end

	-- Ostatnie słowo w całym akapicie dostaje config.last (wyższy priorytet nad config.one)
	if para_last_col_start and para_last_col_end then
		vim.api.nvim_buf_set_extmark(buf, ns, row, para_last_col_start, {
			end_col = para_last_col_end,
			hl_group = config.last,
			priority = 200,
		})
	end

	return false
end

return M
