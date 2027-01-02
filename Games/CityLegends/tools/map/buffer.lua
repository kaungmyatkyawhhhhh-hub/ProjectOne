-- buffer.lua (2 Jan 2027): a small stand-in for Luau's buffer in plain Lua 5.4, for the tests that run client/RouteFinder (ui_pack/preview.lua,
-- test_routes.py). A number stays at the offset it was written to: don't read it back with another width. Out of bounds is an error, as in Roblox.
local LEN = setmetatable({}, { __mode = "k" })
local function at(b, i, size) if i < 0 or i + size > LEN[b] then error("buffer access out of bounds", 3) end end
buffer = {
	create = function(n) local b = {} LEN[b] = n return b end,
	len = function(b) return LEN[b] end,
	fill = function(b, from, v, n) assert(from == 0 and v == 0 and (n or LEN[b]) == LEN[b], "the stand-in only empties a whole buffer") for i in pairs(b) do b[i] = nil end end,
}
for name, size in pairs({ u8 = 1, u16 = 2, u32 = 4, f32 = 4 }) do
	local most = name ~= "f32" and (1 << size * 8) - 1
	buffer["read" .. name] = function(b, i) at(b, i, size) return b[i] or 0 end
	buffer["write" .. name] = function(b, i, v) at(b, i, size) b[i] = most and math.floor(v) & most or v end
end
