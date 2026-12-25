-- lune run test_fit.luau <this folder> <folder with GrowthFX, ProgressClient.Round2 (full path as name) and auras.luau>: the two edits for the first growth
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local here, copies = process.args[1], process.args[2]
local read = function(p) return (fs.readFile(p):gsub("\r\n", "\n")) end
local src = {}
local function put(name, old, new, who)
	local s = src[name] or read(copies .. "/" .. name .. ".luau")
	local a, b = s:find(old, 1, true) assert(a, who .. ": not found in " .. name) assert(not s:find(old, b + 1, true), who .. ": twice")
	src[name] = s:sub(1, a - 1) .. new .. s:sub(b + 1)
end
local G, R = "ReplicatedStorage.Shared.VFX.GrowthFX", "StarterPlayer.StarterPlayerScripts.ProgressClient.Round2"
for i, e in luau.load(read(copies .. "/auras.luau"))() do put(G, e[1], e[2], "auras " .. i) end
for i, e in luau.load(read(here .. "/order_edits.luau"))() do if e[1] == G or e[1] == R then put(e[1], e[2], e[3], "mine " .. i) end end
for n, s in src do luau.compile(s) print("fits and compiles", n) end
-- the tier line, run for real
local body = src[R]:match("(local function grewMoment%(tier%).-\nend)\n")
local function shows(attr, save, since)
	local hit = false
	local env = { player = { Character = {}, GetAttribute = function(_, k) return k == "FirstMinute" and attr or nil end }, ClientData = { Get = function() return save end },
		GrowthSpurts = { FirstGrowthSince = function() return since end }, type = type, tonumber = tonumber, Audio = { Play2D = function() hit = true error("stop") end } }
	pcall(luau.load(body .. "\nreturn grewMoment", { environment = env })(), 1) return hit
end
local bad = 0
local function eq(n, a, b) if a ~= b then bad += 1 print("FAIL", n) end end
eq("first minute: quiet", shows(true, { growthSpurts = 1, meta = {} }, nil), false)
eq("old half, first bar: quiet", shows(nil, { growthSpurts = 0, meta = { firstJoin = 200 } }, 100), false)
eq("old half, after the growth: shows", shows(nil, { growthSpurts = 1, meta = { firstJoin = 200 } }, 100), true)
eq("older player: shows", shows(nil, { growthSpurts = 0, meta = { firstJoin = 50 } }, 100), true)
eq("bodies' switch off: as today", shows(nil, { growthSpurts = 0, meta = { firstJoin = 200 } }, nil), true)
-- the skip line
local line = src[G]:match("if os%.clock%(%) %- startedAt[^\n]- skipped = true end")
local function skips(first, t) local env = { os = { clock = function() return t end }, startedAt = 0, SKIP_AFTER = 1, hooks = { first = first } } return luau.load("local skipped = false " .. line .. " return skipped", { environment = env })() end
eq("first growth, tap at 1.5 s", skips(true, 1.5), false) eq("tap at 3.2 s", skips(true, 3.2), false) eq("tap at 4.1 s", skips(true, 4.1), true) eq("later growths as today", skips(nil, 1.5), true)
print(bad == 0 and "ALL OK, 9 checks" or bad .. " FAILED")
