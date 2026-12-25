-- lune run turn_test : the real LiftView, before and after turn_patch.luau, with the bar and posts at their measured sizes.
local fs, luau, rbx = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox")
local V3, CFr = rbx.Vector3, rbx.CFrame
local Vec = setmetatable({}, { __index = function(_, k) return if k == "zero" then V3.new() elseif k == "yAxis" then V3.new(0, 1, 0) else V3[k] end })
local CF = { new = CFr.new, Angles = CFr.Angles, lookAt = function(eye, at)
	local back = (eye - at).Unit
	local right = V3.new(0, 1, 0):Cross(back).Unit
	return CFr.fromMatrix(eye, right, back:Cross(right), back)
end }
local lf = function(s) return (string.gsub(s, "\r\n", "\n")) end
local source = lf(fs.readFile("../../Art/LiftCamera/LiftView.luau"))
local patchText = lf(fs.readFile("turn_patch.luau"))
local function patch(mode, src)
	local view = { Source = src }
	local shared = { FindFirstChild = function() return view end, Config = { Machines = "m" } }
	local services = { ReplicatedStorage = { Shared = shared }, CollectionService = { GetTagged = function() return {} end },
		ScriptEditorService = { UpdateSourceAsync = function(_, v, f) v.Source = f() end } }
	local ok, err = pcall(luau.load(luau.compile(patchText), { environment = { MODE = mode, game = { GetService = function(_, n) return services[n] end },
		require = function() return { ById = {} } end, loadstring = function(s) return luau.load(s) end } }))
	return view.Source, ok, err
end
local fixed, ok, err = patch("apply", source)
assert(ok, err)

local wall = nil -- function(from, dir) -> hit
local cam = { CameraType = "Custom" }
local rays, badRays, badDist = 0, 0, 0
local function load(src)
	return luau.load(luau.compile(src), { environment = { CFrame = CF, Vector3 = Vec, workspace = { CurrentCamera = cam, Raycast = function(_, a, d, p) rays += 1 if (a - V3.new(-82, 8.25, 12)).Magnitude > 0.01 or #p.FilterDescendantsInstances ~= 2 then badRays += 1 end return wall and wall(a, d) or nil end },
		game = { GetService = function(_, n) return if n == "Players" then { LocalPlayer = {} } else {} end }, Enum = { CameraType = { Custom = "Custom" }, RaycastFilterType = { Exclude = 1 } },
		RaycastParams = { new = function() return {} end }, task = { delay = function() end, spawn = function() end, wait = function() end } } })()
end
local today, new = load(source), load(fixed)

-- Roblox's occlusion, simply: the line from the focus back to the camera, posts padded for the lens's own width
local function crosses(cf, size, from, to, pad)
	local a, b, h = cf:PointToObjectSpace(from), cf:PointToObjectSpace(to), size / 2 + V3.new(pad, pad, pad)
	local n, f = 0, 1
	for _, k in { "X", "Y", "Z" } do
		local s = b[k] - a[k]
		if math.abs(s) < 1e-6 then if math.abs(a[k]) > h[k] then return nil end
		else local p, q = (-h[k] - a[k]) / s, (h[k] - a[k]) / s n, f = math.max(n, math.min(p, q)), math.min(f, math.max(p, q)) end
	end
	return if n < f then n else nil
end
-- one entry: world yaw of the look, tilt, wanted zoom, yaw of the machine -> zoom you get, lens to bar, turn
local PAD = 0.35
local function enter(V, yaw, tilt, zoom, turned, long, pose, before)
	local at = CF.new(-82, 0, 12) * CF.Angles(0, math.rad(turned), 0)
	local barSize = if long == "Z" then V3.new(0.22, 0.22, 8.2) elseif long == "Y" then V3.new(0.22, 8.2, 0.22) else V3.new(8.2, 0.22, 0.22)
	local bar = { Size = barSize, IsA = function() return true end, CFrame = at * CF.new(0, 9.25, 0) * (if long == "Z" then CF.Angles(0, math.pi / 2, 0) elseif long == "Y" then CF.Angles(0, 0, math.pi / 2) else CF.new()) }
	bar.Position = bar.CFrame.Position
	local model = { FindFirstChild = function(_, n) return if n == "Bar" then bar else nil end, GetAttribute = function() return nil end, GetPivot = function() return at end }
	local root = { CFrame = CF.new(-85.5, 3.7, 12), Size = V3.new(2, 2, 1), Anchored = true }
	local char = { FindFirstChildOfClass = function() return { RootPart = root, GetAttribute = function() return nil end, FindFirstChild = function() return nil end } end }
	local y, t = math.rad(yaw), math.rad(tilt)
	local look = V3.new(math.sin(y) * math.cos(t), -math.sin(t), math.cos(y) * math.cos(t))
	local walk = V3.new(-85.5, 5.2, 12)
	cam.CameraType = "Custom"
	cam.Focus, cam.CFrame = CF.new(walk), CF.lookAt(walk - look * (before or zoom), walk)
	local was = cam.CFrame.LookVector
	V.Enter(model, pose or "PullUp", char)
	if math.abs((cam.CFrame.Position - walk).Magnitude - (before or zoom)) > 1e-3 then badDist += 1 end
	local now, focus = cam.CFrame.LookVector, V3.new(-82, 8.13, 12) -- (size 0, hanging)
	local eye, got = focus - now * zoom, zoom
	for _, x in { 3.9, -3.9 } do
		local hit = crosses(at * CF.new(x, 4.93, 0), V3.new(0.36, 9.35, 0.36), focus, eye, PAD)
		if hit then got = math.min(got, hit * zoom) end
	end
	local p = bar.CFrame:PointToObjectSpace(focus - now * got)
	local h = barSize / 2
	local gap = V3.new(math.max(math.abs(p.X) - h.X, 0), math.max(math.abs(p.Y) - h.Y, 0), math.max(math.abs(p.Z) - h.Z, 0)).Magnitude
	local flatten = function(v) return V3.new(v.X, 0, v.Z).Unit end
	return got, gap, math.deg(math.acos(math.clamp(flatten(was):Dot(flatten(now)), -1, 1))), now, was
end
local fails = 0
local function check(c, m) print((if c then "ok   " else "FAIL ") .. m) if not c then fails += 1 end end

-- 1. onboarding's sweep: 12 directions, size 0, zoom 5.9, 18 degrees down. The bar runs along world Z (machine turned 90)
local function sweep(V)
	local bad, least, gap = {}, 99, 99
	for i = 0, 11 do
		local z, g = enter(V, i * 30, 18.4, 5.9, 90)
		if z < 5.5 or g < 1 then table.insert(bad, i * 30 .. "=" .. string.format("%.1f/%.1f", z, g)) end
		least, gap = math.min(least, z), math.min(gap, g)
	end
	return bad, least, gap
end
local bad = sweep(today)
check(#bad == 2 and string.find(bad[1], "^0=") and string.find(bad[2], "^180="), "today fails at 0 and 180 only, like in the game: " .. table.concat(bad, " "))
local bad2, least, gap = sweep(new)
check(#bad2 == 0, string.format("patched: 12 of 12, zoom never under %.1f, lens never nearer than %.1f to the bar %s", least, gap, table.concat(bad2, " ")))
-- 2. every degree, tilts, machines turned any way, bar long in X or Z
local n, wrong, turnedFar, outside, levels = 0, 0, 0, 0, 0
for _, turned in { 0, 37, 90, 180, 270 } do for _, long in { "X", "Y", "Z" } do for _, tilt in { 0, 10, 18.4, 35 } do for _, zoom in { 5.9, 7.7 } do for yaw = 0, 359 do
	n += 1
	local z, g, turn, now, was = enter(new, yaw, tilt, zoom, turned, long)
	if z < zoom - 0.01 or (tilt > 9 and g < 1) then wrong += 1 end
	if turn > 45.1 then turnedFar += 1 end
	local off = math.abs((V3.new(was.X, 0, was.Z).Unit):Dot((CF.Angles(0, math.rad(turned), 0) * CF.new(1, 0, 0)).Position))
	if off < math.cos(math.rad(25.1)) and turn > 0.1 then outside += 1 end
	if math.abs(now.Y - was.Y) > 1e-3 then levels += 1 end
end end end end end
check(wrong == 0, wrong .. " of " .. n .. " entries still pulled in or close to the bar")
check(turnedFar == 0, "never turns more than 45 degrees with free space (" .. turnedFar .. ")")
check(outside == 0, "more than 25 degrees off the bar: not touched (" .. outside .. ")")
check(rays > 0 and badRays == 0, "wall rays start at the bar and skip you and the machine (" .. badRays .. " of " .. rays .. ")")
check(badDist == 0, "the camera is put back at its own distance (" .. badDist .. ")")
check(levels == 0, "tilt stays (" .. levels .. ")")
-- 3. already pulled in to 4.0 when the turn comes
check(enter(new, 0, 18.4, 5.9, 90, "X", nil, 4) > 5.5, "camera already pulled in when the turn comes: free after")
-- 4. a wall on one side, on both, on all
for _, side in { 1, -1 } do
	wall = function(_, d) return if d.X * side > 1 then {} else nil end
	local z, _, _, now = enter(new, 0, 18.4, 5.9, 90)
	check(z > 5.5 and -now.X * side <= 0, "wall on side " .. side .. ": turns the other way")
end
wall = function(_, d) return if d.Z < 0 then {} else nil end
local z, _, _, now = enter(new, 0, 18.4, 5.9, 90)
check(z > 5.5 and now.Z < 0, "wall behind the camera's end: goes to the other end")
wall = function() return {} end
check(enter(new, 0, 18.4, 5.9, 90) > 5.5, "walls everywhere: no error")
wall = nil
-- 5. other lifts and straight down
for _, pose in { "Curl", "LegRaise", "Dips", "OverheadPress" } do
	local _, _, turn = enter(new, 0, 18.4, 5.9, 90, "X", pose)
	check(turn < 0.1, pose .. ": not touched")
end
check(pcall(enter, new, 0, 89.9, 5.9, 90), "straight down: no error")
-- 6. the patch itself
local _, okTwice = patch("apply", fixed)
check(not okTwice, "a second apply is refused")
local back = patch("undo", fixed)
check(back == source, "undo gives the old text back exactly")
check(patch("dry", source) == source, "dry writes nothing")
print(if fails == 0 then "ALL OK" else fails .. " FAILED")
