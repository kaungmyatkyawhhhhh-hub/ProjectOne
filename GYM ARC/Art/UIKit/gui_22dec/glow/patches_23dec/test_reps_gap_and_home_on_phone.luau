-- Offline: lune run test_reps_gap_and_home_on_phone.luau <MachineHud source> <HomeClient source> <LiftSoul source, v4799> <BlizzardClient source, v4799>: do the edits fit, compile, and keep the gap?
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local hud = { Source = (fs.readFile(process.args[1]):gsub("\r\n", "\n")), GetFullName = function() return "MachineHud" end }
local home = { Source = (fs.readFile(process.args[2]):gsub("\r\n", "\n")), GetFullName = function() return "HomeClient" end }
local soul = { Source = (fs.readFile(process.args[3]):gsub("\r\n", "\n")), GetFullName = function() return "LiftSoul" end }
local storm = { Source = (fs.readFile(process.args[4]):gsub("\r\n", "\n")), GetFullName = function() return "BlizzardClient" end }
local old = hud.Source
print(luau.load(fs.readFile("14_reps_gap_and_home_on_phone.luau"), { environment = setmetatable({
	game = { PlaceId = 80031260599632, ReplicatedStorage = { Shared = { UI = { MachineHud = hud, LiftSoul = soul } } }, StarterPlayer = { StarterPlayerScripts = { HomeClient = home, BlizzardClient = storm, PumpShopClient = { Source = "local x = {}\nlocal function f()\n\t\t\taffordButton.Visible = not (UIBus.TopBusy() or player)\nend\n", GetFullName = function() return "PumpShopClient (one line stand-in)" end } } } },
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

-- lifting's case: LiftView turns the camera BETWEEN two frames while the picker is open and tilting. Its turn must stay, and it must read the real view.
-- (lune's CFrame.lookAt faces backwards; Studio's does not, checked 24 Dec)
local GameCFrame = setmetatable({ lookAt = function(from, to)
	local back = (from - to).Unit
	local right = Vector3.new(0, 1, 0):Cross(back).Unit
	return CFrame.fromMatrix(from, right, back:Cross(right), back)
end }, { __index = CFrame })
do
	local want = Vector3.new(1, -2, -3)
	assert((GameCFrame.lookAt(Vector3.new(4, 5, 6), Vector3.new(4, 5, 6) + want).LookVector - want.Unit).Magnitude < 1e-3, "the stand-in lookAt is wrong")
end
local function start(guarded, early)
	local clock, steps, cam = 10, {}, { CFrame = CFrame.new(0, 3, 12) * CFrame.Angles(-0.25, 0, 0), CameraType = "Custom", FieldOfView = 70, ViewportSize = { X = 844, Y = 390 } }
	local function box(y, h) return { Visible = true, AbsolutePosition = { X = 0, Y = y }, AbsoluteSize = { X = 844, Y = h } } end
	local part = function(y) return { Position = Vector3.new(0, y, 0), Size = Vector3.new(1, 1, 1), IsA = function() return true end } end
	local parts = { Head = part(-1.6), UpperTorso = part(-2.2) }
	local env = setmetatable({ workspace = { CurrentCamera = cam }, os = { clock = function() return clock end }, CFrame = GameCFrame, Vector3 = Vector3,
		Enum = { CameraType = { Custom = "Custom" } }, game = { GetService = function() return { GetGuiInset = function() return { Y = 0 } end } end },
		player = { Character = { FindFirstChild = function(_, n) return parts[n] end } },
		ui = { root = { Visible = true }, pick = { Visible = true }, shelf = { frame = { Visible = true }, scroll = box(200, 90) }, steps = box(300, 80) } }, { __index = getfenv() })
	local block = soul.Source:match("(local AIM_MAX = .-)\nfunction LiftSoul%.Attach")
	if early then block = block:gsub("local AIM_WAIT = 1 ", "local AIM_WAIT = -1 ") end
	local off, on, guard = luau.load("local LiftSoul = {}\n" .. block .. "\nsatAt = 10\nreturn aimOff, aimOn, guardStartView", { environment = env })()
	local seen, turned
	local view = { Leave = function() end, Enter = function() seen = cam.CFrame turned = CFrame.new(9, 3, 9) * CFrame.Angles(0, 0.7, 0) cam.CFrame = turned end }
	if guarded then guard(view) end
	local real, most = cam.CFrame, 0
	local function frame() off() local base = cam.CFrame on(1 / 60) clock += 1 / 60 most = math.max(most, math.acos(math.clamp(base.LookVector:Dot(cam.CFrame.LookVector), -1, 1))) end
	for _ = 1, 48 do frame() end -- 0.8 s, the latest moment LiftView turns
	local tiltThen = most
	view.Enter()
	off()
	local kept, readReal = (cam.CFrame.Position - turned.Position).Magnitude < 1e-3 and cam.CFrame.LookVector:Dot(turned.LookVector) > 0.999999, (seen.LookVector - real.LookVector).Magnitude < 1e-4
	for _ = 1, 120 do frame() end
	off()
	local after = (cam.CFrame.Position - turned.Position).Magnitude < 1e-3 and cam.CFrame.LookVector:Dot(turned.LookVector) > 0.99999
	return kept, readReal, after, math.deg(tiltThen), math.deg(most)
end
for _, case in { { "without the guard, tilting from the start", false, true, false }, { "guard only, tilting from the start", true, true, true }, { "guard and 1 s wait", true, false, true } } do
	local kept, readReal, after, early, most = start(case[2], case[3])
	print(string.format("%s: tilt when LiftView turns %.1f, later up to %.1f degrees; its turn stays %s, it read the real view %s, still there 2 s later %s: %s", case[1], early, most,
		tostring(kept), tostring(readReal), tostring(after), if (kept and readReal and after) == case[4] and most > 1 and most < 15.1 and (case[3] or early < 0.01) then "PASS" .. (if case[4] then "" else " (fails as it should)") else "FAIL"))
end
