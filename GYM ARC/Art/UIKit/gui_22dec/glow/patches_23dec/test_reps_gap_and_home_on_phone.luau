-- Offline: lune run test_reps_gap_and_home_on_phone.luau <MachineHud source> <HomeClient source> <LiftSoul source, v4799>: do the edits fit, compile, and keep the gap?
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local hud = { Source = (fs.readFile(process.args[1]):gsub("\r\n", "\n")), GetFullName = function() return "MachineHud" end }
local home = { Source = (fs.readFile(process.args[2]):gsub("\r\n", "\n")), GetFullName = function() return "HomeClient" end }
local soul = { Source = (fs.readFile(process.args[3]):gsub("\r\n", "\n")), GetFullName = function() return "LiftSoul" end }
local old = hud.Source
print(luau.load(fs.readFile("14_reps_gap_and_home_on_phone.luau"), { environment = setmetatable({
	game = { PlaceId = 80031260599632, ReplicatedStorage = { Shared = { UI = { MachineHud = hud, LiftSoul = soul } } }, StarterPlayer = { StarterPlayerScripts = { HomeClient = home } } },
	loadstring = function(s) local ok, e = pcall(luau.compile, s) return if ok then s else error(e) end }, { __index = getfenv() }) })())
-- the gap on the screen, in pixels: k * (weight offset + 10) - the weight's own width
local function gap(src, k, px)
	local body = src:match("(local weightLine = hud%.readout:FindFirstChild%(\"Weight\"%).-)\n\t\t\tfor i, name")
	local line = { TextBounds = { X = px }, IsA = function() return true end }
	local w = luau.load(body .. "\nreturn weightW", { environment = { math = math, hud = { readout = { AbsoluteSize = { X = 240 * k }, FindFirstChild = function() return line end } } } })()
	return k * (w + 10) - px
end
for _, k in { 0.8, 0.925, 1, 1.3 } do for _, px in { 66, 123 } do
	local a, b = gap(old, k, px), gap(hud.Source, k, px)
	print(string.format("scale %.3f, weight %d px: gap before %5.1f, now %5.1f %s", k, px, a, b, if b >= 10 * k - 0.01 and b < 12 * k then "PASS" else "FAIL"))
end end
print("LiftSoul as in the folder:", if fs.readFile("../../lift_soul/build/LiftSoul.luau") == soul.Source then "PASS" else "FAIL")
