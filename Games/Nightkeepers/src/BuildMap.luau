-- NIGHTKEEPERS BuildMap: re-runnable Edit-mode builder (run with execute_luau in Edit, never in a live server).
-- Rebuilds Workspace.Map, sets Lighting and Workspace.SpawnLocation, removes the Baseplate. Numbers come from NK.Config.
local cfgClone = game:GetService("ReplicatedStorage").NK.Config:Clone()
local Config = require(cfgClone)
local Lighting = game:GetService("Lighting")
local rng = Random.new(7)
local V, C, A, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local PI = math.pi

for _, n in { "Baseplate", "Map" } do
	local old = workspace:FindFirstChild(n)
	if old then old:Destroy() end
end

local Map = Instance.new("Folder")
Map.Name = "Map"
local function folder(name: string, parent: Instance?): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent or Map
	return f
end
local Decor = folder("Decor")
local Ground, PathF, Forest, Motel, Props =
	folder("Ground", Decor), folder("Path", Decor), folder("Forest", Decor), folder("Motel", Decor), folder("Props", Decor)
local Pads, Trees, Clues, Bounds = folder("Pads"), folder("Trees"), folder("Clues"), folder("Bounds")

-- o: solid, shadow, mat, tr, shape, class
local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, o: any?): any
	o = o or {}
	local p: any = Instance.new(o.class or "Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = o.solid == true
	p.CanQuery = o.solid == true
	p.CanTouch = false
	p.CastShadow = o.shadow == true
	p.Material = o.mat or Enum.Material.SmoothPlastic
	p.Color = color
	p.Transparency = o.tr or 0
	if o.shape then p.Shape = o.shape end
	p.Size = size
	p.CFrame = cf
	p.Parent = parent
	return p
end
local NEON = Enum.Material.Neon
local function ball(parent, name, size, cf, color, o)
	local p = part(parent, name, size, cf, color, o)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	return p
end
local function cyl(parent, name, h, d, cf, color, o)
	o = o or {}
	o.shape = Enum.PartType.Cylinder
	return part(parent, name, V(h, d, d), cf * A(0, 0, PI / 2), color, o)
end
local function light(p, color, bright, range, shadows)
	local l = Instance.new("PointLight")
	l.Color, l.Brightness, l.Range, l.Shadows = color, bright, range, shadows == true
	l.Parent = p
end
local function label(p, face, text, color, font, pps)
	local g = Instance.new("SurfaceGui")
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = pps or 40
	g.LightInfluence = 0
	g.Parent = p
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.TextScaled = true
	t.Text = text
	t.TextColor3 = color
	t.Font = font
	t.Parent = g
	return t, g
end

-- keep-clear test for scattered props
local function distToPath(x: number, z: number): number
	local best = 1e9
	local p = V(x, 0, z)
	for i = 1, #Config.Path - 1 do
		local a, b = Config.Path[i], Config.Path[i + 1]
		local ab = b - a
		local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
		local off = a + ab * t - p
		best = math.min(best, math.max(math.abs(off.X), math.abs(off.Z))) -- square, like the path's corners
	end
	return best
end
local HALF = Config.PathWidth / 2
local baitP, baitDir = Config.pointAt(Config.BaitDist)
local baitSide = V(-baitDir.Z, 0, baitDir.X)
if baitSide.Z < 0 then baitSide = -baitSide end
local baitPos = baitP + baitSide * (HALF + 2.9)
local S = Config.Spawn
local keep = { { V(S.X, 0, S.Z), 9 }, { baitPos, 4 } }
for _, p in Config.Pads do table.insert(keep, { p, 5.5 }) end
for _, p in Config.Trees do table.insert(keep, { p, 5 }) end
for _, c in Config.Clues do table.insert(keep, { c.Pos, 5.5 }) end
local function clear(x: number, z: number, r: number): boolean
	if distToPath(x, z) < HALF + 1.2 + r then return false end
	if x > 43 and z > 13 then return false end
	if x > 50 and z > -11 then return false end
	for _, k in keep do
		if (V(x, 0, z) - k[1]).Magnitude < k[2] + r then return false end
	end
	return true
end

------------------------------------------------------------------ ground
local GRASS = RGB(48, 104, 98)
part(Ground, "Grass", V(640, 4, 560), C(0, -2, -60), GRASS, { solid = true, mat = Enum.Material.Grass })
for i, t in { { -48, 10, 34, 22 }, { -4, -8, 20, 24 }, { 30, 12, 22, 16 }, { -36, -28, 30, 8 }, { 24, 28, 34, 9 }, { 22, -29, 40, 7 }, { -22, 27, 22, 9 } } do
	local tone = i % 2 == 0 and RGB(54, 113, 102) or RGB(44, 98, 97)
	-- a row of overlapping discs per patch; every top has its own height, so nothing flickers
	local n = math.max(1, math.floor(t[3] / t[4] * 1.5))
	for k = 1, n do
		local x = t[1] + (n > 1 and ((k - 1) / (n - 1) - 0.5) * (t[3] - t[4]) or 0)
		cyl(Ground, "Tone", 0.04 + i * 0.012 + k * 0.002, t[4] * (k % 2 == 0 and 0.8 or 1), C(x, 0, t[2]), tone, { mat = Enum.Material.Grass })
	end
end

------------------------------------------------------------------ path: straight pieces trimmed at corners + one square per corner (no overlap)
local ASPHALT, EDGE, DASH = RGB(158, 146, 152), RGB(92, 84, 104), RGB(236, 214, 150)
local function strip(name, width, top, color, mat)
	local pts, h = Config.Path, width / 2
	for i = 1, #pts - 1 do
		local a, b = pts[i], pts[i + 1]
		local dir = (b - a).Unit
		local s = i > 1 and a + dir * h or a - dir * 26 -- the lane comes out of the forest
		local e = i < #pts - 1 and b - dir * h or b + dir * 0.7 -- and ends at the motel wall
		local mid, len = (s + e) / 2, (e - s).Magnitude
		part(PathF, name, V(width, 0.3, len), CFrame.lookAt(V(mid.X, top - 0.15, mid.Z), V(mid.X, top - 0.15, mid.Z) + dir), color, { mat = mat })
		if i > 1 then
			part(PathF, name .. "Corner", V(width, 0.3, width), C(a.X, top - 0.15, a.Z), color, { mat = mat })
		end
	end
end
strip("Edge", Config.PathWidth + 1.6, 0.07, EDGE, Enum.Material.SmoothPlastic)
strip("Road", Config.PathWidth, 0.13, ASPHALT, Enum.Material.Concrete)
local d = 4
while d < Config.PathLength - 4 do
	local p, dir = Config.pointAt(d)
	local q, dir2 = Config.pointAt(d + 2.4)
	local p0, dir0 = Config.pointAt(math.max(d - 2, 0))
	if dir:Dot(dir2) > 0.9 and dir0:Dot(dir) > 0.9 then
		local m = (p + q) / 2
		part(PathF, "Dash", V(0.5, 0.1, 2.4), CFrame.lookAt(V(m.X, 0.11, m.Z), V(m.X, 0.11, m.Z) + dir), DASH)
	end
	d += 6
end

------------------------------------------------------------------ pads
for i, pos in Config.Pads do
	local p = part(Pads, tostring(i), V(6, 0.6, 6), C(pos), RGB(196, 186, 214), { solid = true })
	p.TopSurface = Enum.SurfaceType.Smooth
	part(Props, "PadBase", V(7.2, 0.36, 7.2), C(pos), RGB(70, 60, 96))
	part(Props, "PadInset", V(4.6, 0.1, 4.6), C(pos + V(0, 0.29, 0)), RGB(150, 138, 180))
	for _, k in { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } } do
		part(Props, "PadStud", V(0.9, 0.5, 0.9), C(pos + V(k[1] * 2.9, 0.3, k[2] * 2.9)), RGB(120, 240, 226), { mat = NEON })
	end
end

------------------------------------------------------------------ unions made from corner wedges (no assets): one part per pine crown / grass tuft
local shop = Instance.new("Folder")
shop.Name = "NKBuildTmp"
shop.Parent = workspace
local function pyramid(size: number, h: number, y: number, yaw: number, list)
	for k = 0, 3 do
		local w = Instance.new("CornerWedgePart")
		w.Anchored = true
		w.Size = V(size / 2, h, size / 2)
		w.CFrame = C(0, 500 + y + h / 2, 0) * A(0, yaw + k * PI / 2, 0) * C(-size / 4, 0, size / 4)
		w.Parent = shop
		table.insert(list, w)
	end
end
local function union(list)
	local first = table.remove(list, 1)
	local u = first:UnionAsync(list, Enum.CollisionFidelity.Box)
	u.UsePartColor = true
	u.Anchored, u.CanCollide, u.CanQuery, u.CanTouch, u.CastShadow = true, false, false, false, false
	u.Material = Enum.Material.SmoothPlastic
	return u
end
local pines = {}
for v = 1, 2 do
	local l = {}
	local yaw = v * 0.35
	pyramid(9, 6, 0, yaw, l)
	pyramid(7.4, 5.4, 3.2, yaw + 0.6, l)
	pyramid(5.4, v == 1 and 5.6 or 4.4, 6.4, yaw + 1.2, l)
	pines[v] = union(l)
	task.wait()
end
local tuftParts = {}
pyramid(0.7, 1.7, 0, 0.3, tuftParts)
for k = 0, 2 do
	local before = #tuftParts
	pyramid(0.55, 1.2, 0, 0, tuftParts)
	for i = before + 1, #tuftParts do
		tuftParts[i].CFrame = C(0, 500, 0) * A(0, k * 2.1, 0) * C(0.4, 0, 0) * A(0, 0, -0.35) * C(0, -500, 0) * tuftParts[i].CFrame
	end
end
local tuft = union(tuftParts)
local rockParts = {}
for k = 0, 2 do
	local b = Instance.new("Part")
	b.Anchored = true
	b.Size = V(2, 1.3 - k * 0.1, 1.7)
	b.CFrame = C(0, 500, 0) * A(0.25 * k, k * 0.75, 0.3 * k)
	b.Parent = shop
	table.insert(rockParts, b)
end
local rock = union(rockParts)

------------------------------------------------------------------ background forest (2 parts a tree)
local placed = {}
local PINE = { RGB(30, 78, 84), RGB(36, 90, 88), RGB(28, 68, 82), RGB(44, 98, 92) }
local function pine(x: number, z: number, s: number)
	for _, q in placed do
		if (q - V(x, 0, z)).Magnitude < 5.8 * s then return end
	end
	table.insert(placed, V(x, 0, z))
	local th = 2.6 * s
	cyl(Forest, "Trunk", th + 1, 1.5 * s, C(x, (th + 1) / 2, z), RGB(78, 62, 78))
	local u = pines[rng:NextInteger(1, 2)]:Clone()
	u.Name = "Pine"
	u.Size *= s
	u.Color = PINE[rng:NextInteger(1, #PINE)]
	u.CFrame = C(x, th + u.Size.Y / 2, z) * A(0, rng:NextNumber(0, 6), 0)
	u.Parent = Forest
end
local function belt(n, x1, x2, z1, z2, s1, s2)
	for _ = 1, n do
		local x, z = rng:NextNumber(x1, x2), rng:NextNumber(z1, z2)
		if not (x < -58 and math.abs(z - Config.Path[1].Z) < 9) then
			pine(x, z, rng:NextNumber(s1, s2))
		end
	end
end
-- tight front row so the edge reads as a wall of trees, then looser depth
for x = -66, 74, 9 do pine(x + rng:NextNumber(-1.5, 1.5), -43 + rng:NextNumber(-1.5, 1), rng:NextNumber(1, 1.3)) end
belt(60, -100, 100, -84, -47, 1.1, 1.6)
belt(26, -104, -73, -46, 50, 1, 1.5)
belt(20, 79, 106, -46, 50, 1, 1.5)
belt(40, -72, 78, 47, 66, 0.8, 1.05)

------------------------------------------------------------------ fence and bounds
local WOOD, WOOD2 = RGB(142, 112, 104), RGB(116, 90, 92)
local function fence(x1, z1, x2, z2)
	local a, b = V(x1, 0, z1), V(x2, 0, z2)
	local n = math.floor((b - a).Magnitude / 8 + 0.5)
	local dir = (b - a).Unit
	local step = (b - a).Magnitude / n
	for i = 0, n do
		local p = a + dir * step * i
		part(Props, "Post", V(0.7, 3.4, 0.7), C(p + V(0, 1.6, 0)) * A(rng:NextNumber(-0.07, 0.07), 0, rng:NextNumber(-0.07, 0.07)), WOOD2)
		if i < n and rng:NextNumber() > 0.14 then
			local m = p + dir * step / 2
			part(Props, "Rail", V(0.3, 0.7, step), CFrame.lookAt(m + V(0, 2.4, 0), m + V(0, 2.4, 0) + dir) * A(rng:NextNumber(-0.05, 0.05), 0, 0), WOOD)
			part(Props, "Rail", V(0.3, 0.7, step), CFrame.lookAt(m + V(0, 1.2, 0), m + V(0, 1.2, 0) + dir), WOOD)
		end
	end
end
-- walls stay 14 high: a colliding part always answers raycasts, so a taller one would sit between the night camera and the pads
fence(-64, -33.5, 72, -33.5)
fence(-64, 33.5, 72, 33.5)
fence(-64, -33.5, -64, -25)
fence(-64, -11, -64, 33.5)
for _, b in { { 4, 0, 72, -35, 0 }, { 4, 0, 72, 35, 0 }, { 0, 4, 0, 0, -66 }, { 0, 4, 0, 0, 74 } } do
	local alongX = b[1] == 4
	part(Bounds, "Wall", alongX and V(146, 14, 2) or V(2, 14, 72), alongX and C(4, 7, b[4]) or C(b[5], 7, 0), RGB(255, 255, 255), { tr = 1 }).CanCollide = true
end

------------------------------------------------------------------ path lamps
local WARM = RGB(255, 206, 130)
for i, p in { V(-48, 0, -24), V(-26.2, 0, 1.2), V(-9.5, 0, 8), V(38, 0, -20), V(53.5, 0, 4) } do
	part(Props, "LampFoot", V(1.4, 0.8, 1.4), C(p + V(0, 0.4, 0)), RGB(58, 52, 78))
	part(Props, "LampPost", V(0.5, 7, 0.5), C(p + V(0, 3.9, 0)), RGB(74, 66, 98), { solid = true })
	local g = part(Props, "LampGlow", V(1.4, 1.5, 1.4), C(p + V(0, 8, 0)), WARM, { mat = NEON })
	part(Props, "LampCap", V(2.1, 0.5, 2.1), C(p + V(0, 9, 0)), RGB(58, 52, 78))
	light(g, WARM, i == 5 and 0.6 or 1.1, 26, i == 5)
	table.insert(keep, { p, 1.5 })
end

------------------------------------------------------------------ motel (door at the path's end)
local last = Config.Path[#Config.Path]
local WX, DZ = last.X + 1.2, last.Z -- west wall plane, door z
local WALL, TRIM, ROOF = RGB(204, 160, 146), RGB(72, 134, 142), RGB(98, 72, 122)
local function west(name, w, h, y, z, thick, color, o) -- thing on the west wall
	return part(Motel, name, V(thick, h, w), C(WX - thick / 2, y, z), color, o)
end
part(Motel, "Body", V(10, 9, 24), C(WX + 5, 4.5, DZ), WALL, { solid = true, shadow = true })
part(Motel, "Band", V(10.2, 2.2, 24.2), C(WX + 5, 1.1, DZ), TRIM)
part(Motel, "Roof", V(12.4, 1, 26), C(WX + 4.8, 9.5, DZ), ROOF, { solid = true, shadow = true })
part(Motel, "RoofTop", V(10.8, 0.5, 24.4), C(WX + 4.8, 10.2, DZ), RGB(124, 94, 150))
part(Motel, "RoofTrim", V(0.3, 0.5, 26), C(WX - 1.5, 9.5, DZ), RGB(255, 120, 170), { mat = NEON })
part(Motel, "RoofTrimS", V(12.4, 0.5, 0.3), C(WX + 4.8, 9.5, DZ + 13.1), RGB(255, 120, 170), { mat = NEON })
part(Motel, "AC", V(3, 1.8, 3), C(WX + 6.5, 11.3, DZ - 6), RGB(168, 170, 186))
part(Motel, "Vent", V(1.6, 1.4, 1.6), C(WX + 4, 11.1, DZ + 6), RGB(168, 170, 186))
west("DoorFrame", 7, 8, 4, DZ, 0.4, RGB(196, 70, 88))
local door = part(Map, "Door", V(0.6, 7, 5), C(WX - 0.4, 3.5, DZ), RGB(255, 205, 120), { mat = NEON })
part(Motel, "DoorPanel", V(0.2, 2.2, 3.6), C(WX - 0.75, 1.7, DZ), RGB(226, 140, 84))
part(Motel, "DoorBar", V(0.2, 0.4, 5), C(WX - 0.75, 3.4, DZ), RGB(196, 70, 88))
ball(Motel, "Knob", V(0.5, 0.5, 0.5), C(WX - 0.95, 3.4, DZ + 1.8), RGB(90, 60, 80))
light(door, RGB(255, 190, 110), 1.2, 24, true)
for i, dz in { -9.5, 9.5 } do
	west("RoomFrame", 3.8, 6.8, 3.4, DZ + dz, 0.3, RGB(255, 236, 214))
	west("RoomDoor", 3, 6.2, 3.1, DZ + dz, 0.5, i == 1 and RGB(72, 128, 140) or RGB(196, 108, 92))
	local num = west("Number", 1.2, 1.2, 5, DZ + dz, 0.6, RGB(255, 236, 214))
	label(num, Enum.NormalId.Left, tostring(i + 1), RGB(80, 50, 80), Enum.Font.FredokaOne)
end
for i, dz in { -5.6, 5.6 } do
	west("WinFrame", 3.4, 3.6, 5, DZ + dz, 0.3, RGB(255, 236, 214))
	west("Window", 2.8, 3, 5, DZ + dz, 0.45, i == 1 and RGB(255, 214, 140) or RGB(70, 90, 128), { mat = i == 1 and NEON or nil })
	west("WinBar", 0.3, 3, 5, DZ + dz, 0.55, RGB(255, 236, 214))
end
part(Motel, "Plank", V(0.3, 0.8, 4.4), C(WX - 0.7, 5, DZ + 5.6) * A(0.35, 0, 0), WOOD)
-- south side, seen from the night camera: vending machine and ice box
local sz = DZ + 12
part(Motel, "Vending", V(3.4, 6, 2), C(WX + 2.6, 3, sz + 1), RGB(206, 62, 86), { solid = true, shadow = true })
part(Motel, "VendingGlass", V(2.2, 3.8, 0.2), C(WX + 2.3, 3.7, sz + 2.05), RGB(140, 236, 255), { mat = NEON })
part(Motel, "IceBox", V(3.6, 3.4, 2.4), C(WX + 7, 1.7, sz + 1.2), RGB(206, 226, 240), { solid = true })
part(Motel, "IceLid", V(3.8, 0.4, 2.6), C(WX + 7, 3.6, sz + 1.2), RGB(92, 150, 190))
-- parking lot
part(Ground, "Lot", V(14, 0.3, 17.2), C(52.2, -0.06, 23.4), RGB(118, 112, 132), { mat = Enum.Material.Concrete })
for i = 0, 2 do
	part(Ground, "LotLine", V(0.35, 0.1, 6), C(47 + i * 5.2, 0.06, 28.5), RGB(232, 228, 214))
end

-- roadside pole sign, tilted a little up so both players and the night camera read it
local signP = V(WX - 2, 10.6, DZ - 17)
local signCF = CFrame.lookAt(signP, signP + V(-0.12, 0.45, 1))
for _, sx in { -3, 3 } do
	part(Motel, "SignPole", V(0.7, 9.4, 0.7), C(signP.X + sx, 4.7, signP.Z - 1), RGB(74, 66, 98), { solid = true })
end
local board = part(Motel, "SignBoard", V(11, 4.6, 0.8), signCF, RGB(44, 30, 74))
part(Motel, "SignRim", V(11.8, 5.4, 0.5), signCF * C(0, 0, 0.25), RGB(255, 96, 160), { mat = NEON })
local t, sg = label(board, Enum.NormalId.Front, "MOTEL", RGB(255, 150, 200), Enum.Font.FredokaOne, 22)
sg.Brightness = 1.6
t.Size, t.Position = UDim2.fromScale(0.92, 0.92), UDim2.fromScale(0.04, 0.04)
local sub = part(Motel, "SignSub", V(7, 1.9, 0.6), signCF * C(0, -3.7, 0), RGB(40, 58, 84))
label(sub, Enum.NormalId.Front, "ROOMS :)", RGB(130, 244, 255), Enum.Font.FredokaOne)
light(board, RGB(255, 120, 180), 1.6, 20)

------------------------------------------------------------------ cars
local function car(cf: CFrame, color: Color3)
	local m = folder("Car", Props)
	part(m, "Body", V(10, 2, 4.8), cf * C(0, 1.9, 0), color, { solid = true, shadow = true })
	part(m, "Cabin", V(5, 1.8, 4.2), cf * C(-0.4, 3.7, 0), RGB(150, 190, 214))
	part(m, "Top", V(5.2, 0.4, 4.4), cf * C(-0.4, 4.7, 0), color)
	part(m, "Bumper", V(10.6, 0.6, 4.4), cf * C(0, 1.2, 0), RGB(180, 178, 194))
	for _, z in { -1.6, 1.6 } do
		part(m, "Headlight", V(0.2, 0.7, 0.9), cf * C(5.02, 2.2, z), RGB(255, 240, 200))
	end
	for _, x in { -3, 3 } do
		-- one axle-wide cylinder makes both wheels
		cyl(m, "Wheels", 5, 1.9, cf * C(x, 0.95, 0) * A(PI / 2, 0, 0), RGB(44, 40, 56))
	end
end
car(C(52.4, 0.09, 28.6) * A(0, PI, 0), RGB(238, 176, 84))
car(C(-53, 0, 8) * A(0, 0.5, 0), RGB(108, 156, 170))
table.insert(keep, { V(-53, 0, 8), 6.5 })

------------------------------------------------------------------ the three hiding trees: fat, round, candy coloured, with a hollow
local CROWN = {
	{ RGB(168, 112, 224), RGB(196, 142, 244) },
	{ RGB(240, 140, 74), RGB(255, 176, 96) },
	{ RGB(232, 104, 158), RGB(252, 146, 190) },
}
for i, pos in Config.Trees do
	local m = Instance.new("Model")
	m.Name = tostring(i)
	m.Parent = Trees
	local col = CROWN[(i - 1) % 3 + 1]
	local BARK, BARK2 = RGB(124, 92, 104), RGB(104, 76, 92)
	local trunk = cyl(m, "Trunk", 8, 4, C(pos + V(0, 4, 0)), BARK, { solid = true, shadow = true })
	trunk.PivotOffset = trunk.CFrame:ToObjectSpace(C(pos))
	m.PrimaryPart = trunk
	for k = 0, 5 do
		local a = k * PI / 3 + 0.25
		local dir = V(math.cos(a), 0, math.sin(a))
		local at = pos + dir * 2.8 + V(0, 1, 0)
		part(m, "Root", V(1.3, 2, 2.6), CFrame.lookAt(at, at + dir), BARK2, { class = "WedgePart" })
	end
	-- hollow faces the night camera (+Z)
	ball(m, "HollowRim", V(2.7, 3.1, 1), C(pos + V(0, 3.1, 1.75)), BARK2)
	ball(m, "Hollow", V(2, 2.4, 1), C(pos + V(0, 3.1, 1.95)), RGB(38, 24, 48))
	-- the crown leans back (-Z) so the hollow stays visible from the night camera
	for k, b in { { 0, 11.5, -1.8, 9.2, 8 }, { 2.7, 9.6, -1.2, 6.2, 5.2 }, { -2.9, 9.8, -1.4, 6.2, 5.2 }, { 0.4, 9.8, -4, 6, 5 }, { -0.8, 14.2, -2.2, 6, 4.6 } } do
		ball(m, "Crown", V(b[4], b[5], b[4]), C(pos + V(b[1], b[2], b[3])), k % 2 == 1 and col[1] or col[2], { shadow = k == 1 })
	end
	cyl(m, "Leaves", 0.3, 13, C(pos), col[1]:Lerp(GRASS, 0.55), { mat = Enum.Material.Grass })
	for k = 1, 6 do
		local a = k * 1.05 + i
		part(m, "Leaf", V(0.9, 0.1, 0.6), C(pos + V(math.cos(a) * 5, 0.14, math.sin(a) * 5)) * A(0, a * 2, 0), col[2])
	end
end

------------------------------------------------------------------ clues
local function clue(i: number): (Model, Vector3)
	local m = Instance.new("Model")
	m.Name = tostring(i)
	m.Parent = Clues
	return m, Config.Clues[i].Pos
end
local function primary(m: Model, p: BasePart, pos: Vector3)
	p.CanQuery = true
	p.PivotOffset = p.CFrame:ToObjectSpace(C(pos))
	m.PrimaryPart = p
end
do -- 1 muddy giant footprint + yellow marker flag
	local m, pos = clue(1)
	ball(m, "Mud", V(10, 0.3, 8), C(pos), RGB(150, 112, 84))
	local DARK = RGB(66, 42, 40)
	local cf = C(pos) * A(0, PI / 2 - 0.25, 0)
	primary(m, ball(m, "Sole", V(3.4, 0.5, 4.4), cf * C(0, 0.02, 0.9), DARK), pos)
	for k, x in { -1.7, 0, 1.7 } do
		ball(m, "Toe", V(1.4, 0.5, 2), cf * C(x, 0.02, k == 2 and -2.7 or -2.1) * A(0, -x * 0.2, 0), DARK)
	end
	local f = pos + V(-1, 0, -3.6)
	part(m, "FlagPole", V(0.3, 5, 0.3), C(f + V(0, 2.5, 0)), RGB(240, 236, 226))
	local flag = part(m, "Flag", V(2.8, 2.2, 0.2), CFrame.lookAt(f + V(0, 3.9, 0), f + V(1.6, 3.9, 1.8)) * C(-1.4, 0, 0), RGB(255, 214, 64))
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		label(flag, face, "?", RGB(60, 40, 60), Enum.Font.FredokaOne)
	end
end
do -- 2 old tape recorder on a stump
	local m, pos = clue(2)
	cyl(m, "Stump", 1.6, 4, C(pos + V(0, 0.8, 0)), RGB(120, 88, 96), { solid = true })
	cyl(m, "StumpTop", 0.1, 3.4, C(pos + V(0, 1.62, 0)), RGB(214, 176, 142))
	local cf = CFrame.lookAt(pos + V(0, 2.75, 0), pos + V(3, 2.75 + 1.2, 2.4)) -- front looks at the spawn side, tilted up
	primary(m, part(m, "Body", V(3.6, 2.2, 1), cf, RGB(240, 226, 196)), pos)
	part(m, "Face", V(3.2, 1.2, 0.1), cf * C(0, 0.35, -0.53), RGB(64, 52, 78))
	for _, x in { -0.85, 0.85 } do
		cyl(m, "Reel", 0.12, 1, cf * C(x, 0.35, -0.62) * A(PI / 2, 0, 0), RGB(255, 148, 72))
		cyl(m, "Hub", 0.14, 0.4, cf * C(x, 0.35, -0.68) * A(PI / 2, 0, 0), RGB(250, 246, 236))
	end
	for k, x in { -1.1, -0.4, 0.3 } do
		part(m, "Key", V(0.55, 0.35, 0.3), cf * C(x, -0.7, -0.6), k == 1 and RGB(230, 70, 84) or RGB(120, 110, 140))
	end
	part(m, "Rec", V(0.4, 0.4, 0.3), cf * C(1.3, -0.7, -0.6), RGB(255, 70, 80), { mat = NEON })
	part(m, "Handle", V(2.6, 0.3, 0.3), cf * C(0, 1.6, 0), RGB(120, 110, 140))
	for _, x in { -1.2, 1.2 } do
		part(m, "HandleLeg", V(0.3, 0.5, 0.3), cf * C(x, 1.3, 0), RGB(120, 110, 140))
	end
end
do -- 3 torn note nailed to a leaning board
	local m, pos = clue(3)
	local cf = CFrame.lookAt(pos + V(0, 2.9, 0), pos + V(3, 2.9 + 1, 1.6))
	part(m, "Post", V(0.7, 4.6, 0.7), C(pos + V(-0.7, 2.3, -0.4)), WOOD2, { solid = true })
	part(m, "Board", V(4.4, 3.8, 0.4), cf * C(0, 0, 0.3), WOOD)
	local note = part(m, "Paper", V(3.2, 3.2, 0.12), cf * A(0, 0, 0.09), RGB(255, 246, 214))
	primary(m, note, pos)
	label(note, Enum.NormalId.Front, "IT LIKES\nB...", RGB(150, 44, 62), Enum.Font.PermanentMarker)
	-- torn bottom edge: board-coloured bites
	for _, x in { -1.1, 0.1, 1.2 } do
		part(m, "Tear", V(0.6, 0.6, 0.16), cf * A(0, 0, 0.09) * C(x, -1.6, 0) * A(0, 0, PI / 4), WOOD)
	end
	ball(m, "Pin", V(0.5, 0.5, 0.5), cf * C(0.1, 1.3, -0.15), RGB(236, 70, 84))
end

------------------------------------------------------------------ bait: berry bush just beside the path
do
	local m = Instance.new("Model")
	m.Name = "Bait"
	m.Parent = Map
	local core = ball(m, "Bush", V(3, 2.6, 3), C(baitPos + V(0, 1.1, 0)), RGB(98, 178, 92))
	core.PivotOffset = core.CFrame:ToObjectSpace(C(baitPos))
	m.PrimaryPart = core
	ball(m, "Bush", V(2, 1.8, 2), C(baitPos + V(1.1, 0.7, 0.3)), RGB(118, 200, 104))
	ball(m, "Bush", V(2, 1.8, 2), C(baitPos + V(-1.1, 0.8, 0.2)), RGB(84, 160, 88))
	for _, b in { { 0, 2.3, 0.5 }, { 0.8, 1.9, 0.9 }, { -0.8, 1.8, 1 }, { 1.5, 1.3, 0.9 }, { -1.6, 1.4, 0.6 }, { 0.1, 1.3, 1.5 }, { -0.7, 2.2, -0.4 } } do
		ball(m, "Berry", V(0.65, 0.65, 0.65), C(baitPos + V(b[1], b[2], b[3])), RGB(255, 70, 110), { mat = NEON })
	end
end

------------------------------------------------------------------ small dressing, only where the clear test passes
local function scatter(n: number, r: number, fn)
	local made, tries = 0, 0
	while made < n and tries < 4000 do
		tries += 1
		local x, z = rng:NextNumber(-62, 70), rng:NextNumber(-31.5, 31.5)
		if clear(x, z, r) then
			fn(x, z)
			made += 1
			table.insert(keep, { V(x, 0, z), r + 0.6 })
		end
	end
end
scatter(12, 2, function(x, z)
	local s = rng:NextNumber(1.6, 2.8)
	local g = rock:Clone()
	g.Name = "Rock"
	g.Size *= s / 2.4
	g.Color = RGB(128, 134, 158)
	g.CFrame = C(x, g.Size.Y * 0.3, z) * A(0, rng:NextNumber(0, 6), 0)
	g.Parent = Props
end)
scatter(12, 1.8, function(x, z)
	local s = rng:NextNumber(2.2, 3.4)
	ball(Props, "Shrub", V(s, s * 0.8, s), C(x, s * 0.28, z), RGB(62, 136, 112))
	ball(Props, "Shrub", V(s * 0.7, s * 0.6, s * 0.7), C(x + s * 0.45, s * 0.2, z + 0.4), RGB(76, 154, 122))
end)
scatter(12, 1, function(x, z)
	local s = rng:NextNumber(0.8, 1.3)
	cyl(Props, "Stem", s, s * 0.45, C(x, s / 2, z), RGB(240, 230, 220))
	ball(Props, "Cap", V(s * 1.5, s * 0.9, s * 1.5), C(x, s * 1.05, z), rng:NextNumber() < 0.5 and RGB(110, 236, 220) or RGB(255, 140, 190), { mat = NEON })
end)
scatter(70, 1.2, function(x, z)
	local g = tuft:Clone()
	g.Name = "Tuft"
	g.Size *= rng:NextNumber(0.8, 1.4)
	g.Color = rng:NextNumber() < 0.5 and RGB(74, 150, 128) or RGB(60, 130, 118)
	g.CFrame = C(x, g.Size.Y / 2 - 0.05, z) * A(0, rng:NextNumber(0, 6), 0)
	g.Parent = Props
end)
shop:Destroy()
for _, u in pines do u:Destroy() end
tuft:Destroy()
rock:Destroy()
cfgClone:Destroy()

------------------------------------------------------------------ spawn
local sp = workspace:FindFirstChild("SpawnLocation") :: SpawnLocation?
if not sp then
	sp = Instance.new("SpawnLocation")
	sp.Name = "SpawnLocation"
end
sp:ClearAllChildren()
sp.Anchored, sp.Neutral, sp.Duration = true, true, 0
sp.CanCollide, sp.CanTouch, sp.CanQuery, sp.CastShadow = false, false, false, false
sp.Transparency = 1
sp.Size = V(8, 0.2, 8)
sp.CFrame = CFrame.lookAt(V(S.X, 0.1, S.Z), V(S.X - 1, 0.1, S.Z))
sp.Parent = workspace

------------------------------------------------------------------ lighting: moonlit but readable (works from surfaces and ambient, not lamps)
for _, c in Lighting:GetChildren() do
	if c:IsA("PostEffect") or c:IsA("Atmosphere") then c:Destroy() end
end
Lighting.LightingStyle = Enum.LightingStyle.Soft
Lighting.ClockTime = 0.6
Lighting.GeographicLatitude = 25
Lighting.Brightness = 2.6
Lighting.Ambient = RGB(150, 156, 200)
Lighting.OutdoorAmbient = RGB(186, 198, 238)
Lighting.ColorShift_Top = RGB(40, 60, 110)
Lighting.ColorShift_Bottom = RGB(0, 0, 0)
Lighting.EnvironmentDiffuseScale = 0.2
Lighting.EnvironmentSpecularScale = 0.1
Lighting.ExposureCompensation = 0.15
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.4
Lighting.FogColor = RGB(44, 58, 104)
Lighting.FogStart = 170
Lighting.FogEnd = 420
local air = Instance.new("Atmosphere") -- only gives the horizon a blue glow instead of a black sky
air.Name = "NK_Atmosphere"
air.Density, air.Offset, air.Haze, air.Glare = 0.22, 0, 1.6, 0
air.Color, air.Decay = RGB(92, 112, 190), RGB(64, 70, 140)
air.Parent = Lighting
local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "NK_ColorCorrection"
cc.Contrast, cc.Saturation, cc.Brightness = 0.12, 0.14, 0.02
cc.TintColor = RGB(240, 244, 255)
cc.Parent = Lighting
local bloom = Instance.new("BloomEffect")
bloom.Name = "NK_Bloom"
bloom.Intensity, bloom.Size, bloom.Threshold = 0.2, 18, 1.8
bloom.Parent = Lighting

Map.Parent = workspace
local n, l = 0, 0
for _, x in Map:GetDescendants() do
	if x:IsA("BasePart") then n += 1 elseif x:IsA("Light") then l += 1 end
end
return ("parts %d lights %d"):format(n, l)
