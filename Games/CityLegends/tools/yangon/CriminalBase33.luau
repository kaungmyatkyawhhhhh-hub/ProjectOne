--!nocheck
--[[ CriminalBase33: the criminal base, 1 Jan 2027. An old warehouse near Saya San (OpenStreetMap way 1574354626), our own inside. Notes: build/swarm31/base/HANDOVER.md.
Made by build/swarm31/base/make.py (head.luau, body.luau: change it there). In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.count())       -- reads only: what it will build, what would go, is the kit there
	print(M.go(KITID))     -- KITID = the uploaded tools/base_kit/BaseKit.glb, or put the imported model into ServerStorage as BaseKitHold and leave it out.
	                       -- Without the kit it builds the shell only. Safe to run again
	print(M.check())       -- must say FINE
	print(M.undo())        -- everything back
	print(M.done())        -- only after the owner's yes: deletes the old house blocks
Afterwards tools/guns/GunStore.luau puts the gun store on the slab in its yard. Old parts wait in ServerStorage.CriminalBaseOld. ]]
local M = {}
local CS, SS, RS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage"), game:GetService("InsertService")
local C, V, E = Color3.fromRGB, Vector3.new, Enum.Material
local NAME = "CriminalBase"
local AT = CFrame.new(38755.98, 33.6, 29680.33) * CFrame.Angles(0, -1.3709, 0) -- shared/BaseData: At, Yaw. x along the hall (+ south), z across (+ street), y over the floor
local GOES = { { 38755.98, 38.69, 29680.33, 15.32 }, { 38788.58, 38.73, 29671.12, 15.4 } } -- the two house blocks of this warehouse: middle, height
-- where the client's street kit builds nothing: x, z, size
local KEEP = { { 0, 0, 158, 50 }, { -2.5, -34, 26, 24 }, { 0, 52, 156, 58 }, { -52, 88, 26, 18 }, { 52, 86, 26, 16 }, { 0, 84, 36, 10 } }
-- material, variant, colour
local ZINC = { E.Metal, "YgnCorrugatedZinc", C(176, 196, 180) }
local GREEN = { E.Metal, "YgnCorrugatedZinc", C(140, 178, 152) }
local PATCH = { E.Metal, "YgnCorrugatedZinc", C(226, 228, 226) }
local RUST = { E.CorrodedMetal, "YgnCorrugatedRust", C(222, 214, 208) }
local WALL = { E.Plaster, "YgnRenderStained", C(168, 160, 142) }
local FLOOR = { E.Concrete, "YgnConcreteStained", C(214, 210, 202) }
local LANE = { E.Concrete, "YgnLaneConcrete", C(205, 201, 192) }
local STEEL = { E.Metal, "YgnSteelPainted", C(70, 74, 76) }
local SHUTTER = { E.Metal, "YgnRollerShutter", C(176, 180, 178) }
local BOARD = { E.WoodPlanks, "YgnWoodPainted", C(34, 42, 40) }
local WOOD = { E.WoodPlanks, "YgnWoodRaw", C(214, 200, 186) }
local PAINT = { E.Concrete, "YgnConcreteBare", C(238, 226, 176) }
local GLOW = { E.Neon, "", C(255, 226, 178) }
local OK = { E.Neon, "", C(120, 235, 150) }
-- triangles on the ground, hall numbers: the two drives from the doors over the pavement down to the road; the step from the yard's slab to the pavement
local APRON = {
	{ -64, 0, 21.5, -52, 0, 21.5, -52, 0.33, 91.45 },
	{ -64, 0, 21.5, -52, 0.33, 91.45, -64, 0.3, 92.45 },
	{ -64, 0.3, 92.45, -52, 0.33, 91.45, -52, 0.42, 94.9 },
	{ -64, 0.3, 92.45, -52, 0.42, 94.9, -64, 0.39, 95.9 },
	{ -64, 0.39, 95.9, -52, 0.42, 94.9, -52, -0.36, 101.75 },
	{ -64, 0.39, 95.9, -52, -0.36, 101.75, -64, -0.38, 102.75 },
	{ -52, 0, 21.5, -40, 0, 21.5, -40, 0.36, 90.45 },
	{ -52, 0, 21.5, -40, 0.36, 90.45, -52, 0.33, 91.45 },
	{ -52, 0.33, 91.45, -40, 0.36, 90.45, -40, 0.45, 93.9 },
	{ -52, 0.33, 91.45, -40, 0.45, 93.9, -52, 0.42, 94.9 },
	{ -52, 0.42, 94.9, -40, 0.45, 93.9, -40, -0.35, 100.75 },
	{ -52, 0.42, 94.9, -40, -0.35, 100.75, -52, -0.36, 101.75 },
	{ 40, 0, 21.5, 52, 0, 21.5, 52, 0.85, 82.7 },
	{ 40, 0, 21.5, 52, 0.85, 82.7, 40, 0.74, 83.7 },
	{ 40, 0.74, 83.7, 52, 0.85, 82.7, 52, 0.91, 86.4 },
	{ 40, 0.74, 83.7, 52, 0.91, 86.4, 40, 0.82, 87.4 },
	{ 40, 0.82, 87.4, 52, 0.91, 86.4, 52, 0.15, 93.25 },
	{ 40, 0.82, 87.4, 52, 0.15, 93.25, 40, 0.05, 94.25 },
	{ 52, 0, 21.5, 64, 0, 21.5, 64, 0.89, 81.7 },
	{ 52, 0, 21.5, 64, 0.89, 81.7, 52, 0.85, 82.7 },
	{ 52, 0.85, 82.7, 64, 0.89, 81.7, 64, 1.01, 85.4 },
	{ 52, 0.85, 82.7, 64, 1.01, 85.4, 52, 0.91, 86.4 },
	{ 52, 0.91, 86.4, 64, 1.01, 85.4, 64, 0.19, 92.25 },
	{ 52, 0.91, 86.4, 64, 0.19, 92.25, 52, 0.15, 93.25 },
}
local STEP = {
	{ -17, 0.4, 84, 0, 0.4, 84, 0, 0.53, 87.2 },
	{ -17, 0.4, 84, 0, 0.53, 87.2, -17, 0.43, 88.45 },
	{ 0, 0.4, 84, 17, 0.4, 84, 17, 0.59, 85.7 },
	{ 0, 0.4, 84, 17, 0.59, 85.7, 0, 0.53, 87.2 },
}
local PIECE = { -- the kit: slot, middle over its foot, size (tools/base_kit/BaseKit.info.json)
	Truss = { 0, V(0, 3.38, 0), V(42.78, 7.77, 0.68) },
	Lamp = { 1, V(0, 2.16, 0), V(3.24, 4.08, 3.16) },
	Vent = { 2, V(0, 1.88, 0), V(3.5, 3.75, 3.41) },
	Rack = { 3, V(0.02, 3.82, 0), V(8.64, 7.63, 2.5) },
	Tyres = { 4, V(-0.03, 1.68, -0.33), V(4.6, 3.37, 2.86) },
	Drums = { 5, V(-0.05, 1.42, -0.6), V(3.72, 2.84, 3.62) },
	Bench = { 6, V(0, 3.3, -0.23), V(9.2, 6.6, 3.55) },
	Tea = { 7, V(0.05, 1.54, -0.89), V(6.14, 3.08, 4.47) },
	HandIn = { 8, V(0, 3.04, 0), V(7.2, 6.07, 2.6) },
	Trophy_bank = { 9, V(-0, 1.5, 0), V(2.65, 3.01, 1.1) },
	Trophy_gems = { 10, V(0.01, 1.32, -0.1), V(1.9, 2.65, 1.96) },
	Trophy_sedona = { 11, V(0, 1.39, 0), V(1.8, 2.79, 1.14) },
	Trophy_truck = { 12, V(0.11, 1.09, 0), V(2.42, 2.18, 1.22) },
	Trophy_atm = { 13, V(0, 1.38, 0), V(1.8, 2.75, 1.1) },
}
local TRUSS = { -66, -38.5, -13, 13, 38.5, 66 }
local ROOF_TOP, SLOPE = 23.4, 0.331
local PITCH = math.atan(SLOPE)
---------------------------------------------------------------- the plan: every part, in the hall's numbers
local function plan()
	local list = {}
	local function add(name, x0, y0, z0, x1, y1, z1, look, more)
		table.insert(list, { name = name, size = V(x1 - x0, y1 - y0, z1 - z0), cf = CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), look = look, more = more or {} })
		return list[#list]
	end
	local QUIET = { quiet = true }
	add("Floor", -76.4, -1, -21.45, 76.4, 0, 21.45, FLOOR)
	-- the long walls: a stained base, sheets over it in tones that never match, like every old godown's
	local function base(x0, x1, s) add("Base", x0, -1.4, math.min(s * 21.45, s * 22.25), x1, 3.6, math.max(s * 21.45, s * 22.25), WALL) end
	local function sheet(x0, x1, y0, s, look) add("Sheet", x0, y0, math.min(s * 21.65, s * 22.05), x1, 16, math.max(s * 21.65, s * 22.05), look) end
	for _, r in { { -77.2, -61.4, ZINC }, { -42.6, -13, GREEN }, { -13, 13, ZINC }, { 13, 42.6, GREEN }, { 61.4, 77.2, RUST } } do
		sheet(r[1], r[2], 3.6, 1, r[3])
	end
	base(-77.2, -61.4, 1) base(-42.6, 42.6, 1) base(61.4, 77.2, 1)
	for _, r in { { -77.2, -38.5, GREEN }, { -38.5, 0, ZINC }, { 0, 38.5, RUST }, { 38.5, 77.2, ZINC } } do
		sheet(r[1], r[2], 3.6, -1, r[3])
	end
	base(-77.2, 77.2, -1)
	for _, s in { -1, 1 } do -- the gable ends
		local a, b = math.min(s * 76.4, s * 77.2), math.max(s * 76.4, s * 77.2)
		add("Base", a, -1.4, -21.45, b, 3.6, 21.45, WALL)
		local p, q = math.min(s * 76.6, s * 77), math.max(s * 76.6, s * 77)
		add("Sheet", p, 3.6, -21.45, q, 16, 21.45, if s > 0 then GREEN else ZINC)
		for _, e in { -1, 1 } do -- (a wedge is high at its +Z end: that end looks to the ridge)
			local w = add("Gable", p, 16, math.min(0, e * 21.45), q, 23.2, math.max(0, e * 21.45), if s > 0 then GREEN else ZINC, { wedge = true })
			if e > 0 then w.cf = w.cf * CFrame.Angles(0, math.pi, 0) end
		end
	end
	-- the doors: frame, drum, the leaf the client rolls up, the wall the server takes away
	for i, x in { -52, 52 } do
		add("Frame", x - 9.4, -1.4, 21.45, x - 9, 13.4, 22.35, STEEL)
		add("Frame", x + 9, -1.4, 21.45, x + 9.4, 13.4, 22.35, STEEL)
		add("Frame", x - 9, 13, 21.45, x + 9, 13.4, 22.35, STEEL)
		add("Sheet", x - 9.4, 13.4, 21.65, x + 9.4, 16, 22.05, if i == 1 then RUST else ZINC)
		add("Drum", x - 9.7, 13.6, 19.1, x + 9.7, 15.5, 21, STEEL, { cylinder = true, quiet = true })
		add("DoorLeaf" .. i, x - 9.5, 0, 21.08, x + 9.5, 13.3, 21.38, SHUTTER, QUIET)
		add("DoorWall" .. i, x - 9, 0, 21.4, x + 9, 13, 22.2, nil, { ghost = true, solid = true })
		add("DoorLamp", x - 1.2, 14.2, 22.12, x + 1.2, 14.5, 22.6, GLOW, { quiet = true, spot = true })
		add("Lookout" .. i, x + 10.4, 7.6, 20.8, x + 11.4, 8.6, 21.6, OK, { quiet = true, ball = true })
	end
	-- the roof: sheets of all ages, a few laid over the holes, a cap on the ridge
	local function slopeAt(s, x0, x1, z0, z1, lift, thick, look, name)
		local m = (z0 + z1) / 2
		local w = add(name, 0, 0, 0, x1 - x0, thick, (z1 - z0) / math.cos(PITCH), look)
		w.cf = CFrame.new((x0 + x1) / 2, ROOF_TOP - SLOPE * m, s * m) * CFrame.Angles(s * PITCH, 0, 0) * CFrame.new(0, thick / 2 + lift, 0)
		return w
	end
	local T1, T2 = { ZINC, RUST, PATCH, RUST, ZINC }, { RUST, ZINC, RUST, PATCH, RUST }
	for k = 1, 5 do
		local x0 = -78 + (k - 1) * 31.2
		slopeAt(1, x0, x0 + 31.2, 0.05, 23.2, 0, 0.25, T1[k], "Roof")
		slopeAt(-1, x0, x0 + 31.2, 0.05, 23.2, 0, 0.25, T2[k], "Roof")
	end
	for _, r in { { 1, -70, -61, 6, 15, PATCH }, { 1, -22, -13, 12, 22, RUST }, { 1, 20, 26, 4, 14, RUST }, { 1, 57, 69, 9, 19, RUST }, { -1, -60, -52, 8, 18, PATCH }, { -1, 30, 41, 3, 12, ZINC } } do
		slopeAt(r[1], r[2], r[3], r[4], r[5], 0.31, 0.12, r[6], "RoofPatch").more.quiet = true
	end
	for _, s in { -1, 1 } do slopeAt(s, -78, 78, 0.06, 1.3, 0.48, 0.12, PATCH, "RidgeCap").more.quiet = true end
	for _, x in TRUSS do for _, s in { -1, 1 } do add("Post", x - 0.25, 0, math.min(s * 20.8, s * 21.3), x + 0.25, 15.6, math.max(s * 20.8, s * 21.3), STEEL) end end
	-- the shed behind it: only its outside
	add("Shed", -14.2, -1.4, -44.7, 9.1, 12.4, -44.2, GREEN)
	add("Shed", -14.2, -1.4, -44.2, -13.7, 12.4, -22.4, ZINC)
	add("Shed", 8.6, -1.4, -44.2, 9.1, 12.4, -22.4, RUST)
	add("ShedRoof", -14.8, 0, 0, 9.7, 0.25, 23.2, PATCH).cf = CFrame.new(-2.55, 13.2, -34) * CFrame.Angles(-math.rad(3), 0, 0)
	-- inside: the board, the shelf of the trophies, the bays, the place to start from
	local w = add("Board", -11, 2.7, -21.3, 11, 13.7, -21, BOARD, QUIET)
	w.cf = w.cf * CFrame.Angles(0, math.pi, 0)
	add("Trim", -11.4, 2.3, -21.35, 11.4, 2.65, -20.85, WOOD, QUIET) add("Trim", -11.4, 13.75, -21.35, 11.4, 14.1, -20.85, WOOD, QUIET)
	add("Trim", -11.4, 2.65, -21.35, -11.05, 13.75, -20.85, WOOD, QUIET) add("Trim", 11.05, 2.65, -21.35, 11.4, 13.75, -20.85, WOOD, QUIET)
	add("Shelf", 14.2, 4.85, -21.35, 37.4, 5.15, -18.9, WOOD)
	for _, x in { 15, 25.8, 36.2 } do add("Bracket", x, 3.2, -21.3, x + 0.3, 4.8, -20.2, STEEL, QUIET) end
	w = add("ShelfText", 14.3, 3.57, -18.85, 37.3, 4.82, -18.73, BOARD, QUIET)
	w.cf = w.cf * CFrame.Angles(0, math.pi, 0)
	for _, x in { 55.6, 66.05 } do add("Line", x, 0.05, -20, x + 0.4, 0.11, -2, PAINT, QUIET) end
	add("HomeSpot", 47.5, 2, -15.5, 48.5, 3, -14.5, nil, { ghost = true })
	-- lamps: the shade is the kit's, here the cord, the bulb and its light
	for _, l in { { -22, 13, -12 }, { 0, 13, 7 }, { -52, 13, 5 }, { 52, 13, 5 }, { 26, 11, -14 }, { 48, 9.5, -13 }, { -61, 11, -13 }, { 66, 12, -9 } } do
		add("Cord", l[1] - 0.05, l[2] + 4.2, l[3] - 0.05, l[1] + 0.05, ROOF_TOP - SLOPE * math.abs(l[3]), l[3] + 0.05, STEEL, QUIET)
		add("Bulb", l[1] - 0.3, l[2] + 0.25, l[3] - 0.3, l[1] + 0.3, l[2] + 0.85, l[3] + 0.3, GLOW, { quiet = true, ball = true, light = true })
	end
	-- the yard: the slab of the gun store, a low wall on the street
	add("Slab", -17, -1.3, 55, 17, 0.4, 84, LANE)
	for _, r in { { -76, -66 }, { -38, -19 }, { 19, 38 }, { 66, 76 } } do
		add("YardWall", r[1], -1.8, 77.6, r[2], 4.4, 78.3, WALL)
		add("YardCap", r[1] - 0.15, 4.4, 77.4, r[2] + 0.15, 4.75, 78.5, FLOOR)
	end
	-- where the kit's pieces stand: name, foot, turn (their front looks to -Z); box = what you bump into
	local kit = {}
	local function piece(name, x, y, z, turn, box) table.insert(kit, { name = name, cf = CFrame.new(x, y, z) * CFrame.Angles(0, turn, 0), box = box }) end
	for _, x in TRUSS do piece("Truss", x, 16, 0, math.pi / 2) end
	for _, l in list do if l.name == "Bulb" then piece("Lamp", l.cf.Position.X, l.cf.Position.Y - 0.55, l.cf.Position.Z, 0) end end
	for _, x in { -52, 0, 52 } do piece("Vent", x, ROOF_TOP - 0.2, 0, 0) end
	piece("HandIn", -22, 0, -13, math.pi, true)
	piece("Rack", -74.9, 0, -8, -math.pi / 2, true) piece("Rack", -29, 0, -19.4, math.pi, true)
	piece("Bench", -62, 0, -19, math.pi, true)
	piece("Drums", -51.5, 0, -18, math.pi, true) piece("Tyres", -44.5, 0, -18.6, math.pi, true)
	piece("Tea", 48, 0, -15, math.pi)
	for i, k in { "bank", "gems", "sedona", "truck", "atm" } do piece("Trophy_" .. k, 25.8 + (i - 3) * 4.6, 5.15, -20.1, math.pi) end
	return list, kit
end
M.plan = plan
---------------------------------------------------------------- the floor's triangles (from Fuel31)
local function dress(p, look)
	p.Material, p.MaterialVariant, p.Color = look[1], look[2], look[3]
end
local THICK = 1.7 -- (its foot stays in the ground all the way: the yard lies 0.75 lower)
local function right(m, c, a, b) -- flat right triangle, the right angle at c, its top exactly through the three points
	local x, y = a - c, b - c
	local n = x:Cross(y).Unit
	if n.Y < 0 then n = -n end
	local up, bk = x.Unit, -y.Unit
	local p = Instance.new("WedgePart")
	p.Name, p.Anchored, p.CanTouch, p.CastShadow = "Drive", true, false, false
	p.Size, p.CFrame = V(THICK, x.Magnitude, y.Magnitude), CFrame.fromMatrix((a + b) / 2 - n * (THICK / 2), up:Cross(bk), up)
	dress(p, LANE)
	p.Parent = m
end
local function tri(m, a, b, c)
	local ab, bc, ca = (b - a).Magnitude, (c - b).Magnitude, (a - c).Magnitude
	if bc >= ab and bc >= ca then a, b, c = b, c, a elseif ca >= ab and ca >= bc then a, b, c = c, a, b end
	local d = a + (b - a).Unit * (c - a):Dot((b - a).Unit)
	if (c - d).Magnitude < 0.05 then return end
	if (a - d).Magnitude > 0.05 then right(m, d, a, c) end
	if (b - d).Magnitude > 0.05 then right(m, d, b, c) end
end
local function points(t) return AT * V(t[1], t[2], t[3]), AT * V(t[4], t[5], t[6]), AT * V(t[7], t[8], t[9]) end
---------------------------------------------------------------- building
local function lightOf(p, spot)
	local l = Instance.new(if spot then "SpotLight" else "PointLight")
	l.Color, l.Shadows = C(255, 214, 160), false
	if spot then
		l.Face, l.Angle, l.Range, l.Brightness = Enum.NormalId.Bottom, 120, 30, 2
		CS:AddTag(l, "DayOff")
	else
		l.Range, l.Brightness = 34, 1.5
	end
	CS:AddTag(l, "LODLight")
	l.Parent = p
end
local function put(m, q)
	local o, p = q.more, nil
	p = Instance.new(if o.wedge then "WedgePart" else "Part")
	p.Name, p.Anchored, p.CanTouch, p.Size, p.CFrame = q.name, true, false, q.size, AT * q.cf
	if o.cylinder then p.Shape = Enum.PartType.Cylinder elseif o.ball then p.Shape = Enum.PartType.Ball end
	if q.look then dress(p, q.look) end
	if o.ghost then p.Transparency, p.CastShadow, p.CanQuery, p.CanCollide = 1, false, false, o.solid == true end
	if o.quiet then p.CanCollide, p.CanQuery, p.CastShadow = false, false, false end
	if o.light or o.spot then lightOf(p, o.spot) end
	p.Parent = m
end
local function openKit(id) -- the uploaded pieces by name, and which way the import turned them
	local hold = SS:FindFirstChild("BaseKitHold")
	local loaded = nil
	if not hold and id then loaded = IS:LoadAsset(id) hold = loaded end
	if not hold then return nil, "no kit: the shell only" end
	local by = {}
	for _, d in hold:GetDescendants() do if d:IsA("MeshPart") then by[(d.Name:match("([^%.]+)$") or d.Name):gsub("_Node$", "")] = d end end
	local a, b = by.KitRef, by.KitRefX
	if not a or not b then return nil, "the kit has no KitRef markers" end
	local d = b.Position - a.Position
	if math.abs(d.Magnitude - 100) > 0.1 then return nil, "the kit's scale is off: " .. d.Magnitude end
	local origin = CFrame.new(a.Position) * CFrame.Angles(0, math.atan2(-d.Z, d.X), 0) * CFrame.new(0, 30, 0)
	local out, miss = {}, {}
	for n, e in PIECE do
		local p = by[n]
		if p then out[n] = { part = p, at = CFrame.new(-60 * e[1], 0, 0) * origin:Inverse() * p.CFrame } else table.insert(miss, n) end
	end
	return out, #miss > 0 and "the kit misses " .. table.concat(miss, " ") or nil, loaded
end
local METAL = { Truss = true, Vent = true, Lamp = true }
local function setPiece(m, k, q)
	local e = k[q.name]
	if not e then return end
	local p = e.part:Clone()
	for _, x in p:GetChildren() do x:Destroy() end
	p.Name, p.TextureID = q.name, ""
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Material, p.Color = Enum.Material.SmoothPlastic, C(255, 255, 255)
	if METAL[q.name] then p.Reflectance = 0.03 end
	if q.name:match("^Trophy_") then p.Material, p.Color = Enum.Material.Metal, C(58, 56, 54) end -- (each player sees his own: client/BaseClient)
	p.CFrame = AT * q.cf * e.at
	p.Parent = m
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	if q.box then
		local s, c = PIECE[q.name][3], PIECE[q.name][2]
		put(m, { name = "Wall_Base", size = s, cf = q.cf * CFrame.new(c), more = { ghost = true, solid = true } })
	end
end
local function trees(m)
	local ok, a = pcall(function() return IS:LoadAsset(91489683436845) end) -- (Trees31: in the game already)
	if not ok then return end
	for _, e in { { -29, 58, 20, 26, 28 }, { 27, 52, 130, 24, 25 }, { 71, 58, 250, 22, 26 } } do -- x, z, turn, wide, high
		local p = a:FindFirstChild("Shade", true):Clone()
		local w = e[4] / math.max(p.Size.X, p.Size.Z)
		local k = V(w, e[5] / p.Size.Y, w)
		for _, x in p:GetChildren() do x:Destroy() end
		local mid = p.Position
		p.Name = "Tree"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, true
		p.Material, p.Color, p.CollisionFidelity, p.RenderFidelity = Enum.Material.Plastic, C(255, 255, 255), Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
		p.Size, p.CFrame = p.Size * k, AT * CFrame.new(e[1], -1, e[2]) * CFrame.Angles(0, math.rad(e[3]), 0) * CFrame.new(mid * k)
		local q = Instance.new("SurfaceAppearance")
		q.ColorMap, q.RoughnessMap, q.AlphaMode, q.Parent = "rbxassetid://131985179606788", "rbxassetid://129339459957618", Enum.AlphaMode.Transparency, p
		p.Parent = m
		put(m, { name = "Wall_Base", size = V(1.8, 12, 1.8), cf = CFrame.new(e[1], 5, e[2]), more = { ghost = true, solid = true } })
	end
	a:Destroy()
end
---------------------------------------------------------------- old pieces: out of the world and back
local function marks() return workspace.Yangon1to1.Landmarks end
local function old() -- the two house blocks, and loose pieces inside the lot; never roads, landmarks
	local mp, out, seen, text, found = workspace.Yangon1to1, {}, {}, {}, 0
	local off = { mp:FindFirstChild("Roads"), mp:FindFirstChild("Landmarks") }
	local function free(p)
		if seen[p] or not p:IsDescendantOf(mp) or p:GetAttribute("RoadBox") ~= nil then return false end
		for _, k in off do if p:IsDescendantOf(k) then return false end end
		return true
	end
	for _, g in GOES do
		local hit = false
		for _, p in workspace:GetPartBoundsInBox(CFrame.new(g[1], g[2], g[3]), V(4, 4, 4)) do
			if free(p) and (p.Position - V(g[1], g[2], g[3])).Magnitude < 2 and math.abs(p.Size.Y - g[4]) < 2 then seen[p] = true table.insert(out, p) hit = true end
		end
		if hit then found += 1 else table.insert(text, ("NOT FOUND: block at %.0f, %.0f"):format(g[1], g[3])) end
	end
	for _, r in { { 0, 28, 156, 102 }, { -2.5, -34, 24, 22 } } do
		for _, p in workspace:GetPartBoundsInBox(AT * CFrame.new(r[1], 20, r[2]), V(r[3], 60, r[4])) do
			local l = AT:Inverse() * p.Position
			if free(p) and math.max(p.Size.X, p.Size.Z) < 95 and math.abs(l.X - r[1]) < r[3] / 2 and math.abs(l.Z - r[2]) < r[4] / 2 then
				seen[p] = true
				table.insert(out, p)
				table.insert(text, ("loose: %s %.0f,%.0f"):format(p.Name, p.Position.X, p.Position.Z))
			end
		end
	end
	return out, ("%d of %d blocks found"):format(found, #GOES) .. (#text > 0 and "; " .. table.concat(text, "; ", 1, math.min(#text, 12)) or "")
end
local function keepOut() local k = RS:FindFirstChild("YgnKit") return k and k:FindFirstChild("KeepOut") end
local function missing() -- materials the place doesn't have
	local ms, miss = game:GetService("MaterialService"), {}
	for _, l in { ZINC, RUST, WALL, FLOOR, LANE, STEEL, SHUTTER, BOARD, WOOD, PAINT } do
		if not ms:FindFirstChild(l[2], true) then table.insert(miss, l[2]) end
	end
	return miss
end
function M.count()
	local list, kit = plan()
	local out, text = old()
	local miss = missing()
	return ("will build %d parts, %d drive triangles, %d pieces of the kit, 3 trees. Kit: %s. Would go: %d (%s). %s%s"):format(#list, #APRON + #STEP, #kit, SS:FindFirstChild("BaseKitHold") and "in ServerStorage" or "give its id", #out, text, #miss == 0 and "Materials: all there" or "MISSING materials: " .. table.concat(miss, " "), keepOut() and "" or "; NO KeepOut folder")
end
function M.undo()
	local cur, n = marks():FindFirstChild(NAME), 0
	if cur then cur:Destroy() end
	for _, p in CS:GetTagged(NAME .. "Keep") do p:Destroy() end
	local s = SS:FindFirstChild(NAME .. "Old")
	for _, d in s and s:GetChildren() or {} do
		local h = d:FindFirstChild("Home33")
		if h and h.Value then d.Parent = h.Value h:Destroy() n += 1 end
	end
	if s and #s:GetChildren() == 0 then s:Destroy() end
	return n .. " old pieces back"
end
function M.go(id)
	local miss = missing()
	if #miss > 0 then return "nothing changed: the place has no material " .. table.concat(miss, " ") end
	M.undo()
	local gone, text = old()
	local k, why, loaded = openKit(id)
	local list, kit = plan()
	local m = Instance.new("Model")
	m.Name = NAME
	for i, q in list do put(m, q) if i % 40 == 0 then task.wait() end end
	for _, T in { APRON, STEP } do for _, t in T do tri(m, points(t)) end task.wait() end
	m.WorldPivot, m.ModelStreamingMode = AT, Enum.ModelStreamingMode.Atomic
	m.Parent = marks()
	if k then for i, q in kit do setPiece(m, k, q) if i % 6 == 0 then task.wait() end end end
	if loaded then loaded:Destroy() end
	trees(m)
	local s = SS:FindFirstChild(NAME .. "Old") or Instance.new("Folder")
	s.Name, s.Parent = NAME .. "Old", SS
	for _, p in gone do
		local h = Instance.new("ObjectValue")
		h.Name, h.Value, h.Parent = "Home33", p.Parent, p
		p.Parent = s
	end
	local ko = keepOut()
	for _, b in ko and KEEP or {} do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.Transparency, p.CanCollide, p.CanQuery, p.CanTouch = NAME, true, 1, false, false, false
		p.Size, p.CFrame = V(b[3], 90, b[4]), AT * CFrame.new(b[1], 20, b[2])
		CS:AddTag(p, NAME .. "Keep")
		p.Parent = ko
	end
	return ("%s in: %d things%s. Away: %d. %s%s. Now M.check()"):format(NAME, #m:GetDescendants(), why and " (" .. why .. ")" or "", #gone, text, ko and "" or "; NO KeepOut folder")
end
-- the way of a car: from the road through one door, along the hall, out of the other: the ground by numbers, and nothing in the way
function M.check()
	local m = marks():FindFirstChild(NAME)
	if not m then return "not built" end
	local bad, n, rp = {}, 0, RaycastParams.new()
	local off = { m:FindFirstChild("DoorWall1"), m:FindFirstChild("DoorWall2") }
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, off
	local WAY = { { -52, 104 }, { -52, 20 }, { -40, 8 }, { 40, 8 }, { 52, 20 }, { 52, 96 } }
	for i = 1, #WAY - 1 do
		local a, b = WAY[i], WAY[i + 1]
		local len = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
		local side, last = V(-(b[2] - a[2]) / len, 0, (b[1] - a[1]) / len), {}
		for d = 0, len, 1.5 do
			for _, w in { -4, 0, 4 } do
				local p = V(a[1] + (b[1] - a[1]) * d / len, 0, a[2] + (b[2] - a[2]) * d / len) + side * w
				local h = workspace:Raycast(AT * V(p.X, 6, p.Z), V(0, -12, 0), rp)
				n += 1
				local y = h and h.Position.Y - AT.Position.Y
				if not y then table.insert(bad, ("no ground at %.0f, %.0f"):format(p.X, p.Z))
				elseif math.abs(y) > 1.4 then table.insert(bad, ("%s in the way at %.0f, %.0f"):format(h.Instance.Name, p.X, p.Z))
				elseif last[w] and math.abs(y - last[w]) > 0.3 then table.insert(bad, ("a step of %.2f at %.0f, %.0f"):format(y - last[w], p.X, p.Z)) end
				last[w] = y
			end
		end
	end
	for _, x in { "DoorLeaf1", "DoorLeaf2", "DoorWall1", "DoorWall2", "Lookout1", "Lookout2", "Board", "ShelfText", "HomeSpot" } do
		if not m:FindFirstChild(x) then table.insert(bad, "no " .. x) end
	end
	for _, k in { "bank", "gems", "sedona", "truck", "atm" } do if not m:FindFirstChild("Trophy_" .. k) then table.insert(bad, "no Trophy_" .. k .. " (the kit)") end end
	return (#bad == 0 and "FINE" or "WRONG: " .. table.concat(bad, "; ", 1, math.min(#bad, 10))) .. (" (%d points of the drive, %d wrong)"):format(n, #bad)
end
function M.done()
	local f = SS:FindFirstChild(NAME .. "Old")
	if f then f:Destroy() end
	return NAME .. ": old pieces deleted"
end
return M
