-- offline: lune run test.luau <PumpShopClient.luau>. The old text fits, undo gives the same file back, it compiles, and the
-- real scroll code (cut out of the patched script) reaches every card. It has no Roblox layout: a Play is still needed.
local fs, process, luau, task = require("@lune/fs"), require("@lune/process"), require("@lune/luau"), require("@lune/task")
local here = process.args[2]
local patch = luau.load(fs.readFile(here .. "/patch.luau"), { environment = { game = nil } })()
local before = string.gsub(fs.readFile(process.args[1]), "\r", "")
local after = patch.patched(before, false)
luau.compile(after)
assert(patch.patched(after, true) == before, "undo is not the same")
print("applies, compiles, undo gives the same file")

local a = string.find(after, "local gearView = {", 1, true)
local b = string.find(after, "gearRows:GetPropertyChangedSignal", a, true)
local W = 2 * 8 + 128 + 5 * (12 + 212)
for _, case in { { "phone a06", 0.826, 754 }, { "PC 739x596", 0.90, 754 }, { "wide PC", 1.4, 754 } } do
	local name, factor, room = case[1], case[2], case[3]
	local rows = { AbsoluteCanvasSize = { X = W * factor }, AbsoluteWindowSize = { X = room * factor }, CanvasPosition = { X = 0 } }
	local env = setmetatable({ gearRows = rows, TILE_GLOW = 8, Vector2 = { new = function(x, y) return { X = x, Y = y } end } }, { __index = getfenv and getfenv() or _G })
	local view = luau.load("local math, string = math, string\n" .. string.sub(after, a, b - 1) .. "\nreturn gearView", { environment = env :: any })()
	view.width = W
	view.spots.Label = { 0, 136 }
	for n = 1, 5 do local left = 8 + 128 + 12 + (n - 1) * 224 view.spots["L" .. n] = { left, left + 212, n } end
	local function seen(key) local s, at = view.spots[key], rows.CanvasPosition.X / factor return s[1] >= at - 1.5 and s[2] <= at + room + 1.5 end
	local line = {}
	for n = 1, 5 do -- opening on level n
		local s = view.spots["L" .. n]
		view.at = if n > 1 then s[1] - 12 - 106 else 0
		view.apply()
		assert(seen("L" .. n), name .. " opening on " .. n)
		local full = {}
		for m = 1, 5 do if seen("L" .. m) then table.insert(full, m) end end
		table.insert(line, n .. ":[" .. table.concat(full, ",") .. "]")
	end
	for _, from in { "L1", "L5", "Label" } do for _, key in { "L5", "L1", "L3", "Label", "L4", "L2" } do
		view.show(from) assert(seen(from)) view.show(key) assert(seen(key), name .. " " .. from .. " to " .. key)
	end end
	print(name, "whole cards when it opens on level n", table.concat(line, " "))
end
