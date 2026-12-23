-- Offline: lune run test_reps_gap_and_home_on_phone.luau <MachineHud source> <HomeClient source> <LiftSoul source, v4799> <BlizzardClient source, v4799>: do the edits fit, compile, and keep the gap?
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local hud = { Source = (fs.readFile(process.args[1]):gsub("\r\n", "\n")), GetFullName = function() return "MachineHud" end }
local home = { Source = (fs.readFile(process.args[2]):gsub("\r\n", "\n")), GetFullName = function() return "HomeClient" end }
local soul = { Source = (fs.readFile(process.args[3]):gsub("\r\n", "\n")), GetFullName = function() return "LiftSoul" end }
local storm = { Source = (fs.readFile(process.args[4]):gsub("\r\n", "\n")), GetFullName = function() return "BlizzardClient" end }
local old = hud.Source
print(luau.load(fs.readFile("14_reps_gap_and_home_on_phone.luau"), { environment = setmetatable({
	game = { PlaceId = 80031260599632, ReplicatedStorage = { Shared = { UI = { MachineHud = hud, LiftSoul = soul } } }, StarterPlayer = { StarterPlayerScripts = { HomeClient = home, BlizzardClient = storm } } },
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

-- the picking view: a lifter at z = -d in front of a camera at eye height, tipped down; where do head and chest land on the screen (0 top, 1 bottom)?
local roblox = require("@lune/roblox")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
local tip = luau.load("local LiftSoul = {}\n" .. soul.Source:match("(local AIM_MAX = .-\n)") .. soul.Source:match("(function LiftSoul%.Tip.-\nend\n)") .. "return LiftSoul.Tip", { environment = { math = math, ipairs = ipairs } })()
local tanV = math.tan(math.rad(70) / 2)
local function screenY(cf, p) local q = cf:PointToObjectSpace(p) return 0.5 - q.Y / -q.Z / tanV / 2 end
for _, case in {
	{ "bent over, deadlift, close", 7, 25, -1.6, -2.2 }, { "bent over, usual zoom", 12.5, 20, -1.6, -2.2 }, { "standing", 12.5, 15, 2, 0.8 }, { "bent over, far", 20, 30, -1.6, -2.2 },
} do
	local limit, eye = 0.52, CFrame.new(0, 0, 0) * CFrame.Angles(-math.rad(case[3]), 0, 0)
	local focus = eye.LookVector * case[2]
	local points = { focus + Vector3.new(0, case[4], 0), focus + Vector3.new(0, case[5], 0) }
	local a = tip(eye, tanV, points, limit)
	local now = CFrame.new(0, 0, 0) * CFrame.Angles(-math.rad(case[3]) - a, 0, 0)
	local before, after = 0, 0
	for _, p in points do before, after = math.max(before, screenY(eye, p)), math.max(after, screenY(now, p)) end
	print(string.format("%s: lowest point at %.2f, now %.2f (shelf limit %.2f), tipped %.1f degrees %s", case[1], before, after, limit, math.deg(a),
		if (before <= limit and a <= 0) or after <= limit + 0.005 then "PASS" elseif a > math.rad(14.9) then "AT THE 15 DEGREE LIMIT" else "FAIL"))
end
