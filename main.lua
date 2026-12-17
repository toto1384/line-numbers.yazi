--- @since 26.9.1
-- Vim-style line numbers for Yazi's file list, plus counts to use them:
--   5j / 5k   move 5 rows       12gg   go to row 12       2gt   go to tab 2
-- setup() draws the numbers; the `entry` handles a count started by a digit key.

local M = {}

local opts = {
	-- "hybrid": cursor row shows its absolute number, others the distance to it (Vim's nu+rnu).
	-- "relative": every row shows the distance. "absolute": every row shows its position.
	mode = "hybrid",
	width = 3,
	current = { fg = "yellow" }, -- style of the cursor row's number
	other = { dim = true }, -- style of the other numbers
}

local function style(spec)
	local s = ui.Style()
	if spec.fg then
		s = s:fg(spec.fg)
	end
	if spec.bold then
		s = s:bold()
	end
	if spec.dim then
		s = s:dim()
	end
	return s
end

-- The number column, as an Entity child. Only rows of the current folder get one;
-- a renderer that draws it elsewhere (e.g. tree.yazi before its connectors) sets
-- `_relnum_drawn` so the child doesn't draw it twice.
local function relnum(self)
	local f, cur = self._file, cx.active.current
	local same = cur.files[f.idx]
	if self._relnum_drawn or not same or tostring(same.url) ~= tostring(f.url) then
		return ""
	end
	local n
	if opts.mode == "absolute" or (opts.mode == "hybrid" and f.is_hovered) then
		n = f.idx
	else
		n = math.abs(f.idx - 1 - cur.cursor)
	end
	return ui.Span(string.format("%" .. opts.width .. "d ", n)):style(style(f.is_hovered and opts.current or opts.other))
end

function M:setup(user)
	for k, v in pairs(user or {}) do
		opts[k] = v
	end
	if not Entity.relnum then
		Entity.relnum = relnum
		Entity:children_add("relnum", 500)
	end
end

-- Counts. Bind 1-9 to `plugin line-numbers <digit>`; more digits extend the count,
-- then j/<Down>, k/<Up>, gg or gt applies it. Any other key cancels.
local DIGITS = { "0", "1", "2", "3", "4", "5", "6", "7", "8", "9" }

local cursor = ya.sync(function() return cx.active.current.cursor end)

local function read(keys)
	local cands = {}
	for i, k in ipairs(keys) do
		cands[i] = { on = k }
	end
	local idx = ya.which { cands = cands, silent = true }
	return idx and keys[idx]
end

function M:entry(job)
	local n = tonumber(job.args[1]) or 1
	while true do
		local key = read { "j", "<Down>", "k", "<Up>", "g", table.unpack(DIGITS) }
		if not key then
			return
		elseif key:match("^%d$") then
			n = n * 10 + tonumber(key)
		elseif key == "j" or key == "<Down>" then
			return ya.emit("arrow", { n })
		elseif key == "k" or key == "<Up>" then
			return ya.emit("arrow", { -n })
		elseif key == "g" then
			local second = read { "g", "t" }
			if second == "g" then
				return ya.emit("arrow", { n - 1 - cursor() })
			elseif second == "t" then
				return ya.emit("tab_switch", { n - 1 })
			end
			return
		end
	end
end

return M
