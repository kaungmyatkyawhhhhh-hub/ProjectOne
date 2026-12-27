-- Lune test: the BNR34's readings (2026-11-21, client/R34Mfd's own model) behave like the real car's. Since 27 Dec 2026
-- they come from src/client/EngineSim.lua (all 58 cars: python tools/moves/dials_test.py).
--   lune run tools/r34mfd_test.luau <path to Games/CityLegends>
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")

local root = process.args[1] or "."
local src = fs.readFile(root .. "/src/client/EngineSim.lua")
local folder = {}
folder.WaitForChild = function() return folder end
local env = setmetatable({
	game = { GetService = function() return folder end },
	script = { Parent = folder },
	require = function() return { redline = function() return 8 end } end, -- (CarStats: the RB26's 8,000)
}, { __index = _G })
local M = luau.load(src, { debugName = "EngineSim", environment = env })()

local function run(s, secs, share, thr, on, mph)
	for _ = 1, math.floor(secs * 30) do
		M.step(s, 1 / 30, (share - 0.12) / 0.88, thr, on, mph, 0.8) -- (share: the game's revs, 0.12 at idle)
	end
end

local s = M.new("nisun_r34")
run(s, 2, 0.11, 0, true, 0)
assert(s.boost < -0.5, "idle off the throttle is vacuum: " .. s.boost)
assert(s.volt > 13.8, "charging at idle: " .. s.volt)

-- full throttle low in the revs: little boost; high in the revs: full boost, but not at once (lag)
local low = M.new("nisun_r34")
run(low, 3, 0.3, 1, true, 30)
assert(low.boost < 0.3, "no full boost at 2,400: " .. low.boost)
local hi = M.new("nisun_r34")
run(hi, 0.15, 0.8, 1, true, 60)
local early = hi.boost
run(hi, 3, 0.8, 1, true, 60)
assert(early < hi.boost - 0.3, "boost builds up (lag): " .. early .. " -> " .. hi.boost)
assert(hi.boost > 0.85 and hi.boost < 1.05, "full boost about 1.0: " .. hi.boost)

-- the peak stays after the throttle is lifted, then falls back
local peak = hi.peak
run(hi, 1, 0.5, 0, true, 60)
assert(hi.boost < 0, "off the throttle: vacuum again " .. hi.boost)
assert(math.abs(hi.peak - peak) < 1e-6, "peak held")
run(hi, 8, 0.5, 0, true, 60)
assert(hi.peak < peak - 0.3, "peak falls back after the hold: " .. hi.peak)

-- warm-up and load
local w = M.new("nisun_r34")
run(w, 5, 0.11, 0, true, 0)
assert(w.water < 50, "cold for the first seconds: " .. w.water)
run(w, 240, 0.11, 0, true, 0)
assert(w.water > 78 and w.water < 90, "running heat: " .. w.water)
assert(w.oil > w.water, "oil runs hotter than water")
local ex0 = w.exhaust
run(w, 10, 0.9, 1, true, 80)
assert(w.exhaust > ex0 + 300, "exhaust heats under load: " .. ex0 .. " -> " .. w.exhaust)

-- engine off: no boost, battery volts
run(w, 3, 0, 0, false, 0)
assert(math.abs(w.boost) < 0.05 and w.volt < 12.8, "engine off")
print("r34mfd_test: ok")
