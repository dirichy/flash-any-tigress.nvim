local package_root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
local core = vim.fn.expand(arg[1] or "~/flash-any.nvim")
vim.opt.runtimepath:prepend(core)
vim.opt.runtimepath:append(package_root)
vim.opt.runtimepath:append(vim.fn.expand(arg[2] or (core .. "/.dev/flash.nvim")))
vim.opt.swapfile = false
vim.opt.shadafile = "NONE"

local build, native = require("flash-any.build"), require("flash-any.native")
local definition = require("flash-any.source").load("tigress")
local function read(path)
	local file = assert(io.open(path, "rb"))
	local bytes = file:read("*a")
	file:close()
	return bytes
end
local manifest = vim.json.decode(read(package_root .. "/data.json"))
local table_bytes = read(package_root .. "/" .. manifest.table.path)
assert(#table_bytes == manifest.table.bytes)
assert(vim.fn.sha256(table_bytes) == manifest.table.sha256)
local _, line_count = table_bytes:gsub("\n", "")
assert(line_count == manifest.table.rows)
local rows, ranks = build.read(assert(definition.file), {
	format = definition.format,
	columns = definition.columns,
	weights = true,
})
ranks = assert(ranks)
local count, pairs_count, scalars, multi, phrases = 0, 0, 0, 0, 0
for key, codes in pairs(rows) do
	count, pairs_count = count + 1, pairs_count + #codes
	if vim.fn.strchars(key) == 1 then
		scalars = scalars + 1
	else
		multi = multi + 1
	end
	if native.grapheme.len(key) > 1 then
		phrases = phrases + 1
	end
end
assert(count == 233929 and pairs_count == 251264)
assert(scalars == 103485 and multi == 130444 and phrases > 100000)
assert(vim.tbl_contains(rows["中国人民"], "drjd") and ranks.drjd["中国人民"].weight > 0)

local directory = vim.fn.tempname()
vim.fn.mkdir(directory, "p")
local output = directory .. "/tigress.bin"
local started = vim.uv.hrtime()
local _, entries = build.binary({ sources = { "tigress" }, output = output })
local build_ms = (vim.uv.hrtime() - started) / 1e6
local book = native.load(output)
local function scan(lines, query)
	return book:new_state():scan(0, 1, 1, 1, #lines, lines, query, { "a", "s", "d", " ", ";" })
end
local function has_span(found, text, col)
	local last = 0
	native.grapheme.each(text, function(_, _, _, at)
		last = at
	end)
	for _, match in ipairs(found) do
		if match.pos[2] == (col or 0) and match.end_pos[2] == (col or 0) + last then
			return true
		end
	end
	return false
end
for _, case in ipairs({
	{ "中国", "dgrn" },
	{ "中国人民", "drjd" },
	{ "中华人民共和国", "djjr" },
	{ "虎码", "zhmn" },
	{ "你好", "jxbh" },
	{ "虎", "zhh" },
}) do
	assert(rows[case[1]] and vim.tbl_contains(rows[case[1]], case[2]))
	assert(has_span(scan({ case[1] }, case[2]), case[1]), vim.inspect(case))
end
for _, case in ipairs({ { "中国人民虎码", "drjdzhmn" }, { "中国人民abc", "drjdabc" } }) do
	assert(has_span(scan({ case[1] }, case[2]), case[1]), "word codes continue into following text")
end
-- 中国人/drjr and 中国人民/drjd share this prefix; the earlier ending is displayed.
assert(has_span(scan({ "中国人民" }, "drj"), "中国人"), "overlapping previews prefer the earlier ending")
assert(#scan({ "中国", "人民" }, "drjd") == 0, "word matches cannot cross lines")
assert(#scan({ "虎́码" }, "zhmn") == 0, "words cannot skip a combining suffix")
local overlap = scan({ "中国人民 中国" }, "dgrn")
assert(has_span(overlap, "中国", 0) and has_span(overlap, "中国", #"中国人民 "))

-- Independently rank one real phrase's candidates from the original weights.
local candidates = vim.tbl_keys(ranks.dgrn)
table.sort(candidates, function(a, b)
	local x, y = ranks.dgrn[a], ranks.dgrn[b]
	if x.weight ~= y.weight then
		return x.weight > y.weight
	end
	return x.order ~= y.order and x.order < y.order or x.order == y.order and a < b
end)
for i = 1, math.min(2, #candidates) do
	local text = candidates[i]
	assert(has_span(scan({ text }, "dgrn" .. ({ " ", ";" })[i]), text))
end

-- Exercise discovery and matching through the real Flash state.
vim.o.lines, vim.o.columns = 40, 100
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "中国人民虎码 中国" })
local State = require("flash.state")
local loop = State.loop
State.loop = function() end
local plugin = require("flash-any")
plugin.setup({ sources = { "tigress" }, binary = output })
local state = plugin.jump()
state:update({ pattern = "drjdzhmn", check_jump = false, force = true })
assert(has_span(state.results, "中国人民虎码"))
state:hide()
State.loop = loop
assert(vim.v.errmsg == "", vim.v.errmsg)
print(vim.json.encode({
	keys = count,
	codes = pairs_count,
	scalars = scalars,
	multicodepoint = multi,
	phrases = phrases,
	compiled_entries = entries,
	bytes = assert(vim.uv.fs_stat(output)).size,
	build_ms = build_ms,
}))
vim.fn.delete(directory, "rf")
print("tigress source, word continuation, boundaries, selectors and real Flash integration passed")
