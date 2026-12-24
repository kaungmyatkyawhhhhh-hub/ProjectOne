-- offline check: lune run check.luau (compiles, budgets, ladder)
local fs = require("@lune/fs") local luau = require("@lune/luau") local r = require("@lune/roblox")
local bad = 0
local function ok(n, v, x) if not v then bad += 1 end print((if v then "PASS " else "FAIL ") .. n .. " " .. tostring(x or "")) end
local function load(f)
	local src = fs.readFile(f)
	local c, e = pcall(luau.compile, src) ok("compiles " .. f, c, if c then "" else e)
	return src
end
local fake = setmetatable({ GetService = function() return setmetatable({ WaitForChild = function() return {} end }, { __index = function() return {} end }) end }, {})
local function run(src)
	local env = { game = fake, workspace = {}, Color3 = r.Color3, Enum = r.Enum, NumberRange = r.NumberRange, NumberSequence = r.NumberSequence, NumberSequenceKeypoint = r.NumberSequenceKeypoint, ColorSequence = r.ColorSequence, Vector3 = r.Vector3, Vector2 = r.Vector2, CFrame = r.CFrame }
	return luau.load(src, { environment = env })()
end
load("PackBurstClient.luau")
local B, A = run(load("PackBursts.luau")), run(load("PackAura.luau"))
local have = {} for _, f in fs.readDir("../../Bought packs/files/VFX Pack TU/pictures by id") do have[f:match("^%d+")] = true end
for n, ls in B.Layers do local t = 0 for _, L in ls do t += L.n * (L.waves or 1) ok(n .. " picture " .. L.tex, have[string.format("%d", L.tex)]) end ok(n .. " pieces <= 30", t <= 30, t) end
local tiers = { { "ember", "frost" }, { "storm", "toxic" }, { "shadow", "golden" }, { "forged", "gemstone" }, { "elemental", "living_legend" } }
local last = 0
for t, pair in tiers do local lo, hi = math.huge, 0 for _, look in pair do local sum = 0 for _, L in A.Looks[look] do sum += L[2] assert(A.Kinds[L[1]]) end lo, hi = math.min(lo, sum), math.max(hi, sum) end ok("tier " .. t .. " stronger than below", lo > last, lo .. "-" .. hi) last = hi end
for n, k in A.Kinds do ok("aura picture " .. n, have[string.format("%d", k.tex)]) end
print(if bad == 0 then "ALL PASS" else bad .. " FAILED")
