local fs, luau, roblox = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox")
local DIR = "C:/ObsidianOne/Claude+Obsidian/GYM ARC/Patches/2026-12-23 vanished body/test/config/"
local cache = {}
local req
local function node(name) return setmetatable({ __n = name }, { __index = function(_, k)
	if k == "Parent" then return node("PARENT") end
	if k == "FindFirstChild" or k == "WaitForChild" then return function(_, n) return node(n) end end
	return node(k) end }) end
req = function(n)
	local name = n.__n
	if cache[name] == nil then
		local src = fs.readFile(DIR .. name .. ".luau")
		local env = setmetatable({ script = node("SELF"), require = req, Vector3 = roblox.Vector3, CFrame = roblox.CFrame, Color3 = roblox.Color3, Enum = roblox.Enum, UDim2 = roblox.UDim2, UDim = roblox.UDim, Vector2 = roblox.Vector2, ColorSequence = roblox.ColorSequence, NumberSequence = roblox.NumberSequence, NumberRange = roblox.NumberRange, ColorSequenceKeypoint = roblox.ColorSequenceKeypoint, NumberSequenceKeypoint = roblox.NumberSequenceKeypoint, game = node("game"), workspace = node("ws") }, { __index = getfenv and getfenv() or _G })
		cache[name] = luau.load(luau.compile(src), { environment = env, injectGlobals = true, debugName = name })()
	end
	return cache[name]
end
local M, G = req(node("Muscles")), req(node("GrowthSpurts"))
local pts = M.LookCurve
local function raw(look) look = math.clamp(look, .1, 1) for i = 2, #pts do local a, b = pts[i-1], pts[i] if look <= b[2] then return a[1] + (b[1]-a[1])*(look-a[2])/math.max(b[2]-a[2],1e-6) end end return 25 end
print("first bar: share of the bar -> look, raw stage")
for t = 0, 10 do local d = M.DrawShare(t/10 - (t == 10 and 1e-9 or 0)) print(string.format("  bar %3d%%  look %.3f  raw %.2f", t*10, d, raw(d))) end
print("spurt n: raw stage at the end of the bar before -> right after the spurt | height")
for n = 1, 25 do print(string.format("  %2d  %.2f -> %.2f   %.1f", n, raw(M.DrawShare(n - 1e-9)), raw(M.DrawShare(n)), G.GetHeight(n))) end
local Body = req(node("Body")) if Body.DrawScale then for _, h in {60, 60.7, 61.4, 63.6, 67.2, 78} do print(h, Body.DrawScale(h/60)) end end
