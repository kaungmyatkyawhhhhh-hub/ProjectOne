--!nonstrict
-- GemRoomDress (30 Nov 2026; ServerStorage._Builders.GemRoomDress). Owner: "this part of the gem mine feels plain and boring".
-- Builds the Gem Mine machine room's set dressing from the low-poly kit (vault GYM ARC/Art/GemMine/build_gemkit4.py) to
-- ChatGPT's paintover (Art/GemMine/room/chatgpt_paintover_A.png). Edit-time only; nothing here runs in the live game.
-- Run in Studio (Edit): local B = require(game.ServerStorage._Builders.GemRoomDress:Clone()); B.Build()
--   ImportKit(raw)  the inserted kit asset -> ServerStorage.RemodelMeshes.GemKit4 (one Model per prop, coloured)
--   Rock()          cave Terrain -> the faceted violet rock material; old boulders parked; old rock meshes re-tinted
--   Build()         everything in GemMineGym.RoomDress from the LAYOUT tables below (deletes and rebuilds that folder)
--   Carts()         the four carts on the loop become one welded assembly each (GemMineLifeClient drives them)
-- Machines, mats, forge, stage, throne, stairs, track and the Christmas set are never moved.
local M = {}
local RM = game:GetService("ServerStorage").RemodelMeshes
local T = workspace.Terrain
local TAG = "GemRoom30Nov"
local STEP = 24
local PROPS = { "Frame", "Lantern", "SeamA", "SeamB", "SeamC", "Stalac", "Geode", "LedgeA", "LedgeB", "Buttress", "Pillar", "ClusterL", "ClusterS", "StalagA", "StalagB", "Crate", "CrateOre", "OrePile", "Barrel", "PlanksA", "PlanksB", "RubbleA", "RubbleB", "Pool", "Rib", "Ballast", "SlabA", "SlabB" }
local TRIS = { Frame = 264, Lantern = 96, SeamA = 156, SeamB = 104, SeamC = 208, Stalac = 82, Geode = 1013, LedgeA = 58, LedgeB = 54, Buttress = 92, Pillar = 182, ClusterL = 110, ClusterS = 54, StalagA = 50, StalagB = 54, Crate = 164, CrateOre = 334, OrePile = 92, Barrel = 132, PlanksA = 56, PlanksB = 70, RubbleA = 144, RubbleB = 60, Pool = 266, Rib = 126, Ballast = 25, SlabA = 22, SlabB = 19 }
local PAL = { -- round 2 (both reviewers: "purple soup"): grey-violet slate rock, darker oak, toned crystals
	RockL = "#5A5862", RockM = "#45434D", RockD = "#2F2E37", GRockM = "#3A3842", Inner = "#18283E", Inner2 = "#1F2547", Crevice = "#171326",
	Timber = "#644334", TimberL = "#7A5338", TimberD = "#44291E", Iron = "#3B3945", Bolt = "#777181",
	Cyan = "#42C6E8", CyanD = "#226B9E", CyanL = "#B6F4FF", Mag = "#C447E8", MagD = "#7736AB", MagL = "#EBA3F5",
	Cry = "#38CDE8", CryD = "#16769E", CryL = "#AEF5FF", Glow = "#E9F6FF", LBody = "#30232B", SeamGlow = "#C447E8", SeamGlowL = "#EBA3F5", SeamD = "#7736AB",
	Tip = "#C53DFF", Gold = "#EFC34D", GoldL = "#FFE498", Basin = "#10344D", Water = "#168EAF", WaterL = "#6ADBE9",
	Gravel = "#35343B", GravelL = "#414047", SlabL = "#4A4952", SlabM = "#424149", SlabD = "#34333A" }
-- (ChatGPT: "keep at least 85% of the environment non-emissive") only the lightest crystal facets, seam cores and lantern cores glow
local NEON = { Glow = true, SeamGlowL = true, Tip = true, CyanL = true, MagL = true, CryL = true, WaterL = true } -- lantern cores and crystal tips only
local GEM = {
	mag = { CryL = "#EBA3F5", Cry = "#C447E8", CryD = "#7736AB", SeamGlow = "#A93ECB", SeamGlowL = "#D98AE8", SeamD = "#6A3099", Tip = "#C53DFF", Gold = "#C447E8", GoldL = "#EBA3F5" },
	cyan = { CryL = "#AEF5FF", Cry = "#38CDE8", CryD = "#16769E", SeamGlow = "#38CDE8", SeamGlowL = "#AEF5FF", SeamD = "#16769E", Tip = "#38DEFF", Gold = "#38CDE8", GoldL = "#AEF5FF" },
}

function M.ImportKit(raw: Instance)
	assert(game.PlaceId == 80031260599632)
	local parts = {}
	for _, d in raw:GetDescendants() do if d:IsA("MeshPart") then parts[d.Name] = d end end
	local a, b = parts.KitRef, parts.KitRefX
	local dx = b.Position - a.Position
	assert(math.abs(dx.Magnitude - 100) < 0.5, "kit scale is off")
	local origin = CFrame.new(a.Position) * CFrame.Angles(0, math.atan2(-dx.Z, dx.X), 0) * CFrame.new(0, -0.15, -30)
	local old = RM:FindFirstChild("GemKit4") if old then old:Destroy() end
	local kit = Instance.new("Folder") kit.Name = "GemKit4"
	for i, p in PROPS do
		local m = Instance.new("Model") m.Name = p
		for name, part in parts do
			local prop, tone = name:match("^(%w+)_(%w+)$")
			if prop == p then
				local c = part:Clone()
				c.Name = tone c.Color = Color3.fromHex(PAL[tone]) c.Material = if NEON[tone] then Enum.Material.Neon else Enum.Material.SmoothPlastic
				c.Anchored = true c.CanCollide = false c.CanQuery = false c.CanTouch = false c.CastShadow = false
				c.Parent = m
			end
		end
		assert(#m:GetChildren() > 0, p)
		m.WorldPivot = origin * CFrame.new((i - 1) * STEP, 0, 0)
		m:PivotTo(CFrame.new(0, 50, 0))
		m.Parent = kit
	end
	kit.Parent = RM
	raw:Destroy()
	return kit
end

-- ---------------------------------------------------------------------------------------------- the room
local WALL = { -- the room's four flat Terrain walls (measured by rays, 30 Nov)
	W = { c = 69.8, into = Vector3.new(-1, 0, 0), z = true }, E = { c = 212, into = Vector3.new(1, 0, 0), z = true },
	S = { c = 166.2, into = Vector3.new(0, 0, 1) }, N = { c = 96, into = Vector3.new(0, 0, -1) },
}
local rpT = RaycastParams.new() rpT.FilterType = Enum.RaycastFilterType.Include rpT.FilterDescendantsInstances = { T }
local function floorY(x, z) local r = workspace:Raycast(Vector3.new(x, -14, z), Vector3.new(0, -20, 0), rpT) return if r then r.Position.Y else -26.3 end
local function ceilY(x, z) local r = workspace:Raycast(Vector3.new(x, -20, z), Vector3.new(0, 40, 0), rpT) return if r then r.Position.Y else -10 end
local function wallPos(side, along, y) local w = WALL[side] return if w.z then Vector3.new(w.c, y, along) else Vector3.new(along, y, w.c) end
local function wallCF(side, along, h) -- h = studs above the floor; the prop's LookVector points into the wall
	local p = wallPos(side, along, 0) local w = WALL[side]
	local f = floorY(p.X - w.into.X * 2, p.Z - w.into.Z * 2)
	p = Vector3.new(p.X, f + h, p.Z)
	return CFrame.lookAt(p, p + w.into)
end
local function floorCF(x, z, yawDeg) return CFrame.new(x, floorY(x, z), z) * CFrame.Angles(0, math.rad(yawDeg or 0), 0) end
local function zone(x) return if x < 118 then "mag" elseif x > 168 then "cyan" else nil end

-- LAYOUT (side, along, ...). Bays follow the machines: one thing per 15-stud bay, never the same pair twice in a row.
local FRAMES = { -- side, along, lantern light brightness. (owner, 30 Nov: "not cozy or chill": the amber is gone, lanterns are crisp ice-white)
	{ "S", 92, 1.5 }, { "S", 124, 1.5 }, { "S", 154, 1.5 }, { "S", 184, 1.5 }, { "N", 92, 1.5 }, { "N", 177, 1.5 }, { "N", 206, 1.5 },
	{ "W", 115, 1.5 }, { "W", 160, 1.5 },
}
local SEAMS = { -- prop, side, along, height, roll, colour (round 3: none within reach of the geode, it owns the east wall)
	{ "SeamB", "S", 75, 9, 12, "mag" }, { "SeamA", "S", 131.5, 11.5, 6, "mag" }, { "SeamA", "N", 108, 11, 6, "mag" }, { "SeamC", "W", 137.5, 11, 0, "mag" },
	{ "SeamA", "S", 199, 12.5, 8, "cyan" },
}
local CEIL_SEAMS = { { "SeamA", 128, 150, 60, "mag" }, { "SeamA", 190, 150, -30, "cyan" } } -- prop, x, z, yaw, colour
local LEDGES = { -- prop, side, along, height of the top, what stands on it, its colour (round 3: 8, with bare stone between the deposits)
	{ "LedgeA", "S", 107, 7, "ClusterL", "mag" }, { "LedgeA", "S", 139, 8, "OrePile", "mag" }, { "LedgeB", "S", 169, 10.5, "ClusterS", "cyan" },
	{ "LedgeA", "S", 199, 7, "ClusterL", "cyan" }, { "LedgeB", "W", 107.5, 7, "ClusterS", "mag" }, { "LedgeA", "W", 122.5, 10.5, "ClusterL", "mag" },
	{ "LedgeB", "E", 117, 10.5, "ClusterS", "cyan" }, { "LedgeA", "E", 158, 9, "ClusterL", "cyan" },
}
-- round 3 (ChatGPT: "the ceiling is still a continuous lid"; "the mine should continue beyond the room")
local POCKETS = { { 84, 131, 7.5 }, { 100, 150, 7 }, { 116, 125, 6.5 }, { 92, 108, 6.5 }, { 190, 116, 7 } } -- x, z, radius: domes cut up into the ceiling rock (4+ studs stay under the street)
local HANG = { { 96, 119, 30 }, { 108, 139, 120 }, { 88, 147, 75 }, { 126, 157, 200 }, { 196, 127, 300 } } -- x, z, yaw: big rock masses hanging between the pockets
local RECESS = { { 163, "lantern" }, { 187, "crystal" } } -- N wall, along: a blocked-off tunnel mouth, 6.4 wide, 6 deep, 8.5 high, with a small timber frame
local BUTTRESS = { { "S", 116.8, 1 }, { "S", 192, 0.9 }, { "N", 101, 1 }, { "W", 137.5, 0.9 } } -- side, along, scale
local RIBS = { { "S", 100.5 }, { "S", 176.5 }, { "N", 168.8 }, { "N", 196 }, { "W", 130 }, { "E", 109.5 } } -- tall rock ribs between bays: the walls are no longer flat planes
local STALAG = { -- prop, x, z, yaw
	{ "StalagA", 86.8, 97.5, 90 }, { "StalagA", 71.4, 104.8, 45 }, { "StalagA", 210.4, 154.6, 180 }, { "StalagA", 160.4, 97.7, 30 }, { "StalagA", 210.6, 104.5, 135 },
	{ "StalagB", 120.9, 164.9, 30 }, { "StalagB", 104.8, 97.3, 0 }, { "StalagB", 210.5, 126, 90 }, { "StalagB", 196.3, 165, -45 }, { "StalagB", 71.2, 149.5, 120 },
	{ "StalagB", 190.2, 97.5, 90 }, { "StalagB", 87.4, 164.9, 0 }, { "StalagB", 152.6, 97.3, 45 },
}
local STALAC = { { 95, 138, "mag" }, { 110, 125, "mag" }, { 120, 158, "mag" }, { 190, 152, "cyan" }, { 200, 118, "cyan" } } -- x, z, tip colour
local SLABS = { -- prop, x, z, yaw, scale: low stone plates (0.3 high, walked over, no collision) so the floor is not one plane
	{ "SlabA", 173.5, 124, 90 }, { "SlabB", 174, 137.5, 30 }, { "SlabA", 193.5, 118, 0, 0.9 }, { "SlabA", 195, 140, 90 }, { "SlabA", 161, 107, 0 },
	{ "SlabB", 118, 150.8, 0 }, { "SlabB", 165, 150.8, 180 }, { "SlabB", 186, 150.8, 60 }, { "SlabB", 84, 123, 90 }, { "SlabB", 100, 140, 90 },
	{ "SlabB", 100, 110, -90 }, { "SlabB", 116, 135, 90, 0.9 }, { "SlabB", 131.5, 159.2, 0, 0.8 },
}
local FLOOR = { -- prop, x, z, yaw, options
	-- plank crossings where the walkways cross the rails (two side by side = 5 studs wide)
	{ "PlanksA", 146.0, 145, 0 }, { "PlanksA", 148.6, 145, 0 }, { "PlanksA", 122, 129.0, 90 }, { "PlanksA", 122, 131.6, 90 },
	{ "PlanksA", 160.0, 114.5, 0 }, { "PlanksA", 162.6, 114.5, 0 }, { "PlanksA", 184, 133.0, 90 }, { "PlanksA", 184, 135.6, 90 },
	-- three small mining scenes (stairs, forge, pool) + the pillar's ore, never in an aisle
	{ "PlanksB", 111, 113, 15 },
	{ "Crate", 106, 110.2, 15, { solid = Vector3.new(1.8, 1.8, 1.8) } }, { "Crate", 106.2, 110.3, 45, { lift = 1.8, scale = 0.85 } }, { "Barrel", 108.6, 108.4, 0, { solid = Vector3.new(1.3, 2, 1.3) } },
	{ "OrePile", 107.8, 112.3, 30, { ore = "mag" } }, { "RubbleB", 104.2, 112.8, 60 },
	{ "CrateOre", 127.0, 119.7, -15, { solid = Vector3.new(1.9, 1.9, 1.9) } }, { "Crate", 127.2, 122.0, 15, { solid = Vector3.new(1.8, 1.8, 1.8) } }, { "Barrel", 126.9, 117.6, 0, { solid = Vector3.new(1.3, 2, 1.3) } },
	{ "PlanksB", 131.5, 159.6, 90 }, { "RubbleB", 127.4, 164.8, 0 }, { "RubbleB", 135.3, 165.3, 150 },
	{ "CrateOre", 189.2, 123, 15, { ore = "cyan", solid = Vector3.new(1.9, 1.9, 1.9) } }, { "Barrel", 191.2, 124.6, 30, { solid = Vector3.new(1.3, 2, 1.3) } }, { "PlanksB", 189.6, 125, -15 },
	{ "CrateOre", 82, 97.6, -15, { ore = "mag", solid = Vector3.new(1.9, 1.9, 1.9) } }, { "Crate", 84.3, 97.8, 15, { solid = Vector3.new(1.8, 1.8, 1.8) } },
	-- rubble under the rock it fell from
	{ "RubbleA", 121.2, 163.6, 30 }, { "RubbleA", 196.2, 163.8, -60 }, { "RubbleA", 105.6, 98.2, 120 }, { "RubbleA", 179.6, 164.6, 75 }, { "RubbleA", 198, 121.6, 0 },
	{ "RubbleB", 97.4, 165.2, 0 }, { "RubbleB", 72.6, 133.4, 90 }, { "RubbleB", 210.6, 113.6, 45 }, { "RubbleB", 171.8, 97.4, 30 }, { "RubbleB", 193.2, 97.3, -30 },
	-- the big cluster under the stairs
	{ "RubbleA", 131.5, 110.8, 0 }, { "ClusterL", 131.5, 110.8, 30, { gem = "mag", scale = 1.3, lift = -0.5 } },
}
-- ENERGY LIGHTING (owner, 30 Nov: "the lighting in the gem mine has to not be cozy or chill because thats what makes players
-- feel sleepy or bored"). A crystal-powered sports arena: neutral white on the machines and the players, saturated cyan /
-- magenta / violet from the crystals, the geode the strongest colour in the room. No amber, no dim pools.
local LIGHTS = { -- name, position, colour, brightness, range, pulse (true = breathes in a wave that runs down the room)
	{ "GeodeCore", Vector3.new(209, -15.5, 138), "#35E5FF", 3.2, 30, true }, { "GeodeLeft", Vector3.new(210.5, -17, 129.5), "#CF42FF", 1.8, 16, true },
	{ "GeodeRight", Vector3.new(210.5, -17, 146.5), "#6178FF", 1.8, 16, true }, { "GeodeTop", Vector3.new(209.5, -7, 138), "#A6DFFF", 1.2, 16 },
	-- crystal accents: beside a cluster, so the colour spills on the rock, never on every gem
	{ "CrystalC1", Vector3.new(199, -17.6, 163.6), "#24DFFF", 1.8, 14, true }, { "CrystalC2", Vector3.new(209.6, -14.5, 117), "#24DFFF", 1.8, 14, true },
	{ "CrystalC3", Vector3.new(209.6, -16, 158), "#24DFFF", 1.8, 14, true }, { "CrystalC4", Vector3.new(169, -14.5, 163.8), "#24DFFF", 1.8, 14, true },
	{ "CrystalC5", Vector3.new(197.4, -22.5, 114.8), "#24DFFF", 1.8, 14, true },
	{ "CrystalM1", Vector3.new(72.4, -14.2, 122.5), "#EB38FF", 1.4, 11, true }, { "CrystalM2", Vector3.new(107, -18, 163.8), "#EB38FF", 1.4, 11, true },
	{ "CrystalM3", Vector3.new(72.4, -18, 107.5), "#EB38FF", 1.4, 11, true }, { "CrystalM4", Vector3.new(131.5, -22, 112.6), "#EB38FF", 1.4, 11, true },
	{ "CrystalV1", Vector3.new(139, -17, 163.8), "#8054FF", 1.2, 12, true }, { "CrystalV2", Vector3.new(75, -16.5, 163.8), "#8054FF", 1.2, 12, true },
	{ "CrystalV3", Vector3.new(108, -14.5, 98.2), "#8054FF", 1.2, 12, true },
}
local KEYS = { { 83.5, 107 }, { 83.5, 137 }, { 100, 115 }, { 100, 145 }, { 131, 154 }, { 161, 154 }, { 191, 154 }, { 199, 112 }, { 199, 140 } } -- x, z: white key lights over the aisles in front of the machines (faces and plates lit, not only heads)
local LOOP = { { 126.75, 114.5 }, { 179.25, 114.5 }, { 184, 119.3 }, { 184, 140.3 }, { 179.25, 145 }, { 126.75, 145 }, { 122, 140.3 }, { 122, 119.3 } } -- the rail loop's centre line (x, z)

local function tint(m: Model, key: string?)
	local set = key and GEM[key]
	if not set then return end
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") and set[p.Name] then
			p.Color = Color3.fromHex(set[p.Name])
		end
	end
end

function M.Build()
	assert(game.PlaceId == 80031260599632)
	local KIT = RM.GemKit4
	local gym = workspace.Town.GemMineGym
	local old = gym:FindFirstChild("RoomDress") if old then old:Destroy() end
	local root = Instance.new("Folder") root.Name = "RoomDress" root:SetAttribute(TAG, true)
	local F = {}
	for _, n in { "Frames", "Geode", "Seams", "Ledges", "Rocks", "Floor", "Lights", "Colliders", "Sounds", "FX" } do
		local f = Instance.new("Folder") f.Name = n f.Parent = root F[n] = f
	end
	local count, tris = {}, 0
	local function put(folder, prop, cf, o)
		o = o or {}
		local m = KIT[prop]:Clone()
		if o.scale then m:ScaleTo(o.scale) end
		m:PivotTo(cf)
		tint(m, o.gem or o.ore)
		if o.floating then m:SetAttribute("Floating", true) end
		m.Parent = folder
		count[prop] = (count[prop] or 0) + 1 tris += TRIS[prop]
		return m
	end
	local function solid(cf, size, name) -- an unseen collider so players don't walk through props
		local p = Instance.new("Part") p.Name = name or "Collider" p.Size = size p.CFrame = cf p.Transparency = 1 p.Anchored = true
		p.CanCollide = true p.CanQuery = false p.CanTouch = false p.CastShadow = false p.Parent = F.Colliders
		return p
	end
	local function light(parent, color, brightness, range, name)
		local l = Instance.new("PointLight") l.Name = name or "Glow" l.Color = Color3.fromHex(color) l.Brightness = brightness l.Range = range l.Shadows = false
		l:SetAttribute("Base", brightness) l.Parent = parent
		return l
	end
	local function spot(name, pos) -- an unseen point to hang a light, an emitter or a sound on
		local p = Instance.new("Part") p.Name = name p.Size = Vector3.new(0.2, 0.2, 0.2) p.Position = pos p.Transparency = 1 p.Anchored = true
		p.CanCollide = false p.CanQuery = false p.CanTouch = false p.CastShadow = false
		return p
	end

	-- the geode in its alcove (east wall, behind the tree). The alcove is cut once; the cut is recorded on the Terrain.
	if not T:GetAttribute("GemRoom_GeodeAlcove2") then
		T:FillBlock(CFrame.new(214.5, -15, 138), Vector3.new(5, 23, 28), Enum.Material.Air) -- the alcove
		for _, b in { { 204, 131 }, { 204, 145 }, { 199.5, 138 } } do T:FillBall(Vector3.new(b[1], -11.5, b[2]), 8, Enum.Material.Air) end -- the ceiling rises in front of it
		T:SetAttribute("GemRoom_GeodeAlcove2", "FillBlock Air (214.5,-15,138) size (5,23,28) + FillBall r8 at (204,-11.5,131) (204,-11.5,145) (199.5,-11.5,138); refill with Salt / Cobblestone to undo")
	end
	local gp = Vector3.new(216.2, floorY(208, 138), 138)
	put(F.Geode, "Geode", CFrame.lookAt(gp, gp + Vector3.xAxis), { scale = 1.6 })
	solid(CFrame.new(212.2, gp.Y + 11, 138), Vector3.new(1.2, 22, 26), "GeodeBlock")

	-- ceiling pockets (cut once) and the rock masses that hang between them
	if not T:GetAttribute("GemRoom_CeilPockets") then
		for _, p in POCKETS do T:FillBall(Vector3.new(p[1], -11.5, p[2]), p[3], Enum.Material.Air) end
		T:SetAttribute("GemRoom_CeilPockets", "FillBall Air at y -11.5: (84,131) r7.5, (100,150) r7, (116,125) r6.5, (92,108) r6.5, (190,116) r7; refill with Salt to undo")
	end
	local backup = game:GetService("ServerStorage").RemodelBackup:FindFirstChild("GemRoom_CeilPanels")
	if backup then -- old ceiling panels that now hang in a pocket's air
		for _, k in gym.CeilPanels:GetChildren() do
			local kp = k:GetPivot().Position
			for _, p in POCKETS do if (Vector2.new(kp.X, kp.Z) - Vector2.new(p[1], p[2])).Magnitude < p[3] + 3 then k.Parent = backup break end end
			if math.abs(kp.Z - 138) < 15 and kp.X > 194 then k.Parent = backup end
		end
	end
	for _, h in HANG do
		put(F.Rocks, "Buttress", CFrame.new(h[1], ceilY(h[1], h[2]) + 5.6, h[2]) * CFrame.Angles(0, math.rad(h[3]), 0) * CFrame.Angles(math.pi, 0, 0), { scale = 1.05, floating = true }):SetAttribute("AllowTilt", true)
	end
	if backup then for _, k in gym.CeilPanels:GetChildren() do k.Parent = backup end end

	-- two blocked-off tunnel mouths in the north wall: the mine goes on beyond this room
	if not T:GetAttribute("GemRoom_Recesses") then
		for _, r in RECESS do
			local f = floorY(r[1], 100)
			T:FillBlock(CFrame.new(r[1], f + 4.25, 93), Vector3.new(6.4, 8.5, 6), Enum.Material.Air)
			T:ReplaceMaterial(Region3.new(Vector3.new(r[1] - 6, f - 2, 86), Vector3.new(r[1] + 6, f + 12, 96)):ExpandToGrid(4), 4, Enum.Material.Cobblestone, Enum.Material.Salt) -- darker rock inside
		end
		T:SetAttribute("GemRoom_Recesses", "FillBlock Air size (6.4,8.5,6) at (163, floor+4.25, 93) and (187, floor+4.25, 93); refill with Cobblestone to undo")
	end
	for _, r in RECESS do
		local cf = wallCF("N", r[1], 0)
		put(F.Frames, "Frame", cf, { scale = 0.55 })
		local back = Vector3.new(r[1], cf.Position.Y, 92.4)
		if r[2] == "lantern" then
			local lan = put(F.Frames, "Lantern", CFrame.new(back + Vector3.new(0.6, 7.6, 0)), { scale = 0.8, floating = true })
			light(lan.Glow, "#D5EDFF", 0.6, 9, "RecessLight")
			put(F.Floor, "Crate", CFrame.new(back + Vector3.new(-1.2, 0, -0.6)) * CFrame.Angles(0, math.rad(15), 0))
			put(F.Floor, "RubbleB", CFrame.new(back + Vector3.new(1.4, 0, 0.8)))
		else
			local cl = put(F.Rocks, "ClusterL", CFrame.new(back + Vector3.new(0.4, -0.4, -0.2)) * CFrame.Angles(0, math.rad(45), 0), { gem = "cyan", scale = 0.9 })
			light(cl.Cry, "#58DFFF", 0.35, 7, "RecessLight")
			put(F.Floor, "RubbleA", CFrame.new(back + Vector3.new(-0.6, 0, 0.9)))
		end
	end

	-- frames + lanterns
	for _, f in FRAMES do
		local cf = wallCF(f[1], f[2], 0)
		put(F.Frames, "Frame", cf)
		local lan = put(F.Frames, "Lantern", cf * CFrame.new(0, 14.15, 1.0), { floating = true })
		light(lan.Glow, "#D5EDFF", f[3], 16, "LanternLight")
		for _, sx in { -5, 5 } do solid(cf * CFrame.new(sx, 7.2, 1.0), Vector3.new(1.5, 14.4, 1.5), "PostBlock") end
	end

	-- seams: walls, then ceiling
	for _, s in SEAMS do
		put(F.Seams, s[1], wallCF(s[2], s[3], s[4]) * CFrame.new(0, 0, 0.04) * CFrame.Angles(0, 0, math.rad(s[5])), { gem = s[6], floating = true }):SetAttribute("AllowTilt", true)
	end
	local panels = {}
	for _, d in gym.CeilPanels:GetDescendants() do if d:IsA("BasePart") then table.insert(panels, d) end end
	for _, s in CEIL_SEAMS do
		local x, z = s[2], s[3]
		local blocked = false
		for _, p in panels do
			if math.abs(p.Position.X - x) < p.Size.X / 2 + 2 and math.abs(p.Position.Z - z) < p.Size.Z / 2 + 2 then blocked = true break end
		end
		if not blocked then
			put(F.Seams, s[1], CFrame.new(x, ceilY(x, z) - 0.04, z) * CFrame.Angles(0, math.rad(s[4]), 0) * CFrame.Angles(math.rad(90), 0, 0), { gem = s[5], floating = true }):SetAttribute("AllowTilt", true)
		end
	end

	-- ledges and what stands on them
	for i, l in LEDGES do
		local cf = wallCF(l[2], l[3], l[4])
		put(F.Ledges, l[1], cf, { floating = true }).RockD.Color = Color3.fromHex(PAL.RockM)
		local sink = if l[5] == "ClusterL" then -0.6 elseif l[5] == "ClusterS" then -0.3 else -0.1 -- 15-25% of the crystal sits in the rock
		put(F.Ledges, l[5], cf * CFrame.new(if l[5] == "OrePile" then -1 else 0, sink, 1.25) * CFrame.Angles(0, math.rad((i * 75) % 360), 0), { gem = l[6], floating = true })
		if l[5] == "OrePile" then put(F.Ledges, "ClusterS", cf * CFrame.new(1.6, -0.3, 1.1), { gem = l[6], floating = true }) end
		local w = if l[1] == "LedgeA" then 6 else 3.8
		solid(cf * CFrame.new(0, -0.6, 1.1), Vector3.new(w, 1.2, 2.2), "LedgeBlock") -- a ledge you can jump onto
	end

	-- wall rock masses, pillar, stalagmites, stalactites
	for _, b in BUTTRESS do
		local cf = wallCF(b[1], b[2], 0)
		put(F.Rocks, "Buttress", cf, { scale = b[3] })
		solid(cf * CFrame.new(0, 3, 1.6), Vector3.new(6 * b[3], 6, 3.4), "ButtressBlock")
	end
	for i, r in RIBS do
		local cf = wallCF(r[1], r[2], 0)
		put(F.Rocks, "Rib", cf * CFrame.Angles(0, 0, 0), { scale = if i % 2 == 0 then 1.08 else 1 })
		solid(cf * CFrame.new(0, 4, 1.4), Vector3.new(4, 8, 2.8), "RibBlock")
	end
	local pcf = floorCF(193.5, 118, 30)
	put(F.Rocks, "Pillar", pcf, { scale = 0.8 })
	local pb = solid(pcf * CFrame.new(0, 7.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Vector3.new(15, 4.8, 4.8), "PillarBlock") pb.Shape = Enum.PartType.Cylinder
	put(F.Rocks, "RubbleA", floorCF(196.6, 116.4, 0))
	put(F.Rocks, "ClusterL", floorCF(196.6, 116.4, 60) * CFrame.new(0, -0.5, 0), { gem = "cyan" })
	put(F.Rocks, "ClusterS", pcf * CFrame.new(0, 8.4, 2.05) * CFrame.Angles(math.rad(70), 0, 0), { gem = "cyan", floating = true }):SetAttribute("AllowTilt", true)
	for _, s in STALAG do put(F.Rocks, s[1], floorCF(s[2], s[3], s[4])) end
	for i, s in STALAC do
		put(F.Rocks, "Stalac", CFrame.new(s[1], ceilY(s[1], s[2]) + 0.3, s[2]) * CFrame.Angles(0, math.rad(i * 45), 0), { gem = s[3], scale = 0.8, floating = true })
	end

	-- floor: plank crossings, crates, barrels, rubble, the pool
	for _, p in FLOOR do
		local o = p[5] or {}
		local cf = floorCF(p[2], p[3], p[4]) * CFrame.new(0, o.lift or 0, 0)
		if o.lift then o.floating = true end
		put(F.Floor, p[1], cf, o)
		if o.solid then solid(cf * CFrame.new(0, o.solid.Y / 2, 0), o.solid, p[1] .. "Block") end
	end
	for _, sl in SLABS do put(F.Floor, sl[1], floorCF(sl[2], sl[3], sl[4]), { scale = sl[5] }) end
	-- ballast: a gravel bed under the rails all round the loop, a piece every 9.6 studs or so (the rails are not moved)
	for i, a in LOOP do
		local b = LOOP[i % #LOOP + 1]
		local A, B = Vector3.new(a[1], 0, a[2]), Vector3.new(b[1], 0, b[2])
		local n = math.max(1, math.floor((B - A).Magnitude / 9.6 + 0.5))
		for k = 1, n do
			local p = A:Lerp(B, (k - 0.5) / n)
			local base = Vector3.new(p.X, floorY(p.X, p.Z), p.Z)
			put(F.Floor, "Ballast", CFrame.lookAt(base, base + (B - A).Unit))
		end
	end
	local poolCF = floorCF(131.5, 163.5, 0)
	put(F.Floor, "Pool", poolCF, { scale = 0.85 })

	-- lights (GymLightsClient switches every Light in the gym off while you are in another gym)
	for _, l in LIGHTS do
		local p = spot(l[1], l[2]) p.Parent = F.Lights
		local li = light(p, l[3], l[4], l[5], "Light")
		if l[6] then li:SetAttribute("Pulse", (l[2].X - 70) / 142) end -- 0 at the west wall, 1 at the east: the wave's phase
	end
	for i, k in KEYS do
		local p = spot("Key" .. i, Vector3.new(k[1], floorY(k[1], k[2]) + 13, k[2])) p.CFrame = CFrame.new(p.Position) * CFrame.Angles(math.rad(-90), 0, 0) p.Parent = F.Lights
		local sl = Instance.new("SpotLight") sl.Name = "Light" sl.Face = Enum.NormalId.Front sl.Angle = 110 sl.Color = Color3.fromHex("#F2F7FF") sl.Brightness = 2.4 sl.Range = 26 sl.Shadows = false
		sl:SetAttribute("Base", 2.4) sl.Parent = p
	end
	local pl = spot("Pool", poolCF.Position + Vector3.new(0, 0.5, 0)) pl.Parent = F.Lights
	light(pl, "#24DFFF", 0.8, 9, "Light"):SetAttribute("Pulse", 0.43)

	-- sounds (GemMineLifeClient plays them, only while you are in the mine). Our own synthesis: vault GYM ARC/Sounds/GemMine.
	local group = game:GetService("SoundService"):FindFirstChild("Gameplay")
	local function sound(parent, name, id, vol, maxDist, looped, kind)
		local s = Instance.new("Sound") s.Name = name s.SoundId = "rbxassetid://" .. id s.Volume = vol s.Looped = looped s.Playing = false
		s.RollOffMode = Enum.RollOffMode.InverseTapered s.RollOffMinDistance = 8 s.RollOffMaxDistance = maxDist or 60 s.SoundGroup = group
		s:SetAttribute("Vol", vol) if kind then s:SetAttribute("Kind", kind) end
		s.Parent = parent
		return s
	end
	sound(F.Sounds, "Bed", 140114823578125, 0.16, nil, true) -- not on a part: the room tone, the same everywhere
	local function at(name, pos) local p = spot(name, pos) p.Parent = F.Sounds return p end
	sound(at("Hum", Vector3.new(211, -19, 138)), "Hum", 97301997504364, 0.22, 55, true)
	sound(at("Water", poolCF.Position + Vector3.new(0, 1, 0)), "Water", 111764548849942, 0.3, 32, true)
	sound(at("Fire", Vector3.new(138, -24, 129)), "Fire", 78012027088438, 0.35, 36, true)
	local drips = { 103690617245061, 98490766757133, 79253307756127 }
	for i, pos in { poolCF.Position + Vector3.new(0, 1, 0), Vector3.new(95, -13, 138), Vector3.new(190, -13, 152) } do
		sound(at("Drip" .. i, pos), "Drip", drips[i], 0.4, 45, false, "Drip")
	end
	sound(at("Clink1", Vector3.new(72, -20, 98)), "Clink", 104298530537899, 0.22, 140, false, "Clink")
	sound(at("Clink2", Vector3.new(210, -20, 164)), "Clink", 106862889646591, 0.22, 140, false, "Clink")

	-- glints (few and slow: under 25 particles on screen in all; no dust across the room, no rays)
	local glintTex = "rbxasset://textures/particles/sparkles_main.dds"
	local xg = gym:FindFirstChild("Xmas") and gym.Xmas:FindFirstChild("Tree") and gym.Xmas.Tree:FindFirstChild("Glint")
	local xe = xg and xg:FindFirstChildOfClass("ParticleEmitter")
	if xe then glintTex = xe.Texture end
	local function glint(name, pos, size, color, rate, big)
		local p = spot(name, pos) p.Size = size p.Parent = F.FX
		local e = Instance.new("ParticleEmitter") e.Name = "Glint" e.Texture = glintTex e.Color = ColorSequence.new(Color3.fromHex(color))
		e.LightEmission = 0.8 e.Rate = rate e.Lifetime = NumberRange.new(0.9, 1.4) e.Speed = NumberRange.new(0.15, 0.5) e.SpreadAngle = Vector2.new(180, 180)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.4, big), NumberSequenceKeypoint.new(1, 0) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.1), NumberSequenceKeypoint.new(1, 1) })
		e.Rotation = NumberRange.new(0, 360) e.RotSpeed = NumberRange.new(-40, 40) e.Parent = p
	end
	glint("GeodeSparkle", Vector3.new(211.4, -15.5, 138), Vector3.new(1, 14, 9), "#B0F9FF", 2, 0.6)
	glint("GeodeGlintMag", Vector3.new(211.6, -13, 138), Vector3.new(1, 18, 22), "#F49DFF", 0.8, 0.45)
	glint("ShelfEast", wallCF("S", 199, 8.5).Position + Vector3.new(0, 0, -1.3), Vector3.new(3, 3, 1), "#83F7FF", 0.5, 0.35)
	glint("ShelfWest", wallCF("W", 122.5, 12).Position + Vector3.new(1.3, 0, 0), Vector3.new(1, 3, 3), "#F49DFF", 0.5, 0.35)
	glint("GoldSparkle", Vector3.new(168.2, floorY(168.2, 109.4) + 2.3, 109.4), Vector3.new(1.4, 0.6, 1.4), "#FFE783", 0.5, 0.35)
	glint("PoolGlint", poolCF.Position + Vector3.new(0, 0.4, 0), Vector3.new(5, 0.2, 2.6), "#B0F9FF", 0.6, 0.3)

	root.Parent = gym
	local parts, lights = 0, 0
	for _, d in root:GetDescendants() do if d:IsA("BasePart") then parts += 1 elseif d:IsA("Light") then lights += 1 end end
	local s = {} for k, v in count do table.insert(s, k .. "x" .. v) end table.sort(s)
	return ("RoomDress: %d triangles, %d parts, %d lights | %s"):format(tris, parts, lights, table.concat(s, " "))
end

-- Terrain + old rock meshes to the violet palette. Old values stay in attributes (GemRoom_*).
function M.Rock()
	assert(game.PlaceId == 80031260599632)
	local MS = game:GetService("MaterialService")
	-- Cobblestone (walls), Sandstone (floor) and Salt (ceiling) are used nowhere else in the place (checked 30 Nov), so only
	-- the cave changes. Maps: vault GYM ARC/Art/GemMine/room/make_facet_rock.py. Undo: all three -> Slate in this box.
	local function variant(name, base, id)
		local v = MS:FindFirstChild(name) or Instance.new("MaterialVariant")
		v.Name = name v.BaseMaterial = base v.ColorMap = "rbxassetid://" .. id v.RoughnessMap = "rbxassetid://127437539431558" v.StudsPerTile = 32 v.Parent = MS -- (a white roughness map: matte rock)
		MS:SetBaseMaterialOverride(base, name)
		local key = "GemRoom_" .. base.Name .. "Color"
		if T:GetAttribute(key) == nil then T:SetAttribute(key, T:GetMaterialColor(base)) end
		T:SetMaterialColor(base, Color3.new(1, 1, 1))
	end
	variant("GemMine_FacetRock", Enum.Material.Cobblestone, "83496215806653")
	variant("GemMine_FacetFloor", Enum.Material.Sandstone, "76993229028738")
	variant("GemMine_FacetCeil", Enum.Material.Salt, "139499670869116")
	local function swap(lo, hi, from, to) T:ReplaceMaterial(Region3.new(lo, hi):ExpandToGrid(4), 4, from, to) end
	for _, m in { Enum.Material.Slate, Enum.Material.Rock, Enum.Material.Basalt } do swap(Vector3.new(60, -36, 86), Vector3.new(222, -4, 176), m, Enum.Material.Cobblestone) end
	swap(Vector3.new(60, -4, 86), Vector3.new(222, 16, 176), Enum.Material.Slate, Enum.Material.Cobblestone) -- the dome over the stage (Rock up there is the hill outside)
	swap(Vector3.new(72, -36, 96), Vector3.new(208, -24, 164), Enum.Material.Cobblestone, Enum.Material.Sandstone) -- the floor (the strips against the walls keep the wall map)
	swap(Vector3.new(60, -12, 86), Vector3.new(222, 16, 176), Enum.Material.Cobblestone, Enum.Material.Salt) -- the ceiling and the dome
end

-- Old grey rock pieces and the three white chandelier lamps join the palette and the three zones. Old values in attributes.
local OLD = { -- folder / model, part name, new hex
	{ "CeilPanels", "Rock", "#38363E" }, { "CeilPanels", "RockDark", "#302E35" }, { "CeilingRock", "Rock", "#45434D" }, { "CeilingRock", "RockDark", "#2F2E37" },
	{ "Rubble", "Rock", "#45434D" }, { "Descent", "UnderStairs", "#45434D" }, { "FlintStage", "RimRock", "#45434D" }, { "FlintStage", "Step", "#4D4B56" },
}
local RUBBLE = { ["2f2c36"] = "#2F2E37", ["3b3742"] = "#3A3842", ["4a4553"] = "#45434D", ["55505c"] = "#5A5862" }
local LAMPS = { { 85, "#F2F7FF", 1.6, 46 }, { 150, "#F2F7FF", 1.6, 46 }, { 196, "#F2F7FF", 1.6, 46 } } -- x of the lamp, colour, brightness, range: neutral light on the machines
function M.Recolour()
	assert(game.PlaceId == 80031260599632)
	local gym = workspace.Town.GemMineGym
	local n = 0
	local function set(p: BasePart, hex: string)
		if p:GetAttribute("GemRoom_OldColor") == nil then p:SetAttribute("GemRoom_OldColor", p.Color) p:SetAttribute("GemRoom_OldMat", p.Material.Name) end
		p.Color = Color3.fromHex(hex) p.Material = Enum.Material.SmoothPlastic n += 1
	end
	for _, o in OLD do
		for _, d in gym[o[1]]:GetDescendants() do if d:IsA("BasePart") and d.Name == o[2] then set(d, o[3]) end end
	end
	for _, d in gym.Rubble:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Rubble" then
			local old = d:GetAttribute("GemRoom_OldColor") or d.Color
			local to = RUBBLE[old:ToHex()] if to then set(d, to) end
		end
	end
	for _, d in gym.Chandeliers:GetDescendants() do
		if d:IsA("PointLight") then
			for _, l in LAMPS do
				if math.abs(d.Parent.Position.X - l[1]) < 3 then
					if d:GetAttribute("GemRoom_Old") == nil then d:SetAttribute("GemRoom_Old", ("#%s b%.2f r%d"):format(d.Color:ToHex(), d.Brightness, d.Range)) end
					d.Color = Color3.fromHex(l[2]) d.Brightness = l[3] d.Range = l[4]
				end
			end
		end
	end
	-- machines read against the rock (both reviewers): frames a step lighter, the pads' purple rim dimmer
	local frames, trims, cores = 0, 0, 0
	for _, d in gym.Machines:GetDescendants() do
		if d:IsA("BasePart") and (d:GetAttribute("GemRoom_OldColor") or d.Color):ToHex() == "30313e" then
			if d:GetAttribute("GemRoom_OldColor") == nil then d:SetAttribute("GemRoom_OldColor", d.Color) end
			d.Color = Color3.fromHex("#454A5E") frames += 1
		end
	end
	for _, d in gym.Mats:GetChildren() do
		if d:IsA("BasePart") and d.Name:find("Trim") then
			if d:GetAttribute("GemRoom_OldColor") == nil then d:SetAttribute("GemRoom_OldColor", d.Color) end
			if d:GetAttribute("GemRoom_OldMat") == nil then d:SetAttribute("GemRoom_OldMat", d.Material.Name) end
			d.Color = Color3.fromHex("#6A2FE0") d.Material = Enum.Material.Neon trims += 1 -- (owner, 30 Nov: energy, not cozy: the pads glow again, a step more vivid than the old #5A27B5; #7A3DF0 bloomed pink)
		end
	end
	-- the old crystals' white glow strips ("futuristic batteries"): hidden, the faceted body stays
	for _, f in { gym.CrystalsInside, gym.CrystalMachines, gym.Rubble } do
		for _, d in f:GetDescendants() do
			if d:IsA("MeshPart") and d.Name == "Core" and d.Transparency < 1 then d:SetAttribute("GemRoom_OldTransparency", d.Transparency) d.Transparency = 1 cores += 1 end
		end
	end
	-- the old crystal lights (6, wide and pale) join the energy palette and the client's wave
	for _, d in gym.CrystalsInside:GetDescendants() do
		if d:IsA("PointLight") then
			if d:GetAttribute("GemRoom_Old") == nil then d:SetAttribute("GemRoom_Old", ("#%s b%.2f r%d"):format(d.Color:ToHex(), d.Brightness, d.Range)) end
			local old = d:GetAttribute("GemRoom_Old")
			local cyan = old:sub(2, 3) < "70" -- the two cyan ones had little red
			d.Color = Color3.fromHex(if cyan then "#24DFFF" else "#8054FF") d.Brightness = if cyan then 1.8 else 1.4 d.Range = 18
			d:SetAttribute("Base", d.Brightness) d:SetAttribute("Pulse", (d.Parent.Position.X - 70) / 142)
		end
	end
	-- the ceiling: every second old panel parked (the rock itself is faceted now; the panels on top of it were noise)
	local backup = game:GetService("ServerStorage").RemodelBackup
	if not backup:FindFirstChild("GemRoom_CeilPanels") then
		local park = Instance.new("Folder") park.Name = "GemRoom_CeilPanels" park.Parent = backup
		local kids = gym.CeilPanels:GetChildren()
		table.sort(kids, function(a, b) local pa, pb = a:GetPivot().Position, b:GetPivot().Position return pa.X * 1000 + pa.Z < pb.X * 1000 + pb.Z end)
		for i, k in kids do if i % 2 == 0 then k.Parent = park end end
	end
	return ("%d old rock parts re-tinted, %d machine frame parts lighter, %d pad rims dimmer, %d glow strips hidden"):format(n, frames, trims, cores)
end

-- The four carts on the loop: one welded assembly each (root = CartFloor, anchored), plus where each starts on the loop.
-- GemMineLifeClient moves the root; nothing else changes. Old state: every part was anchored (attribute GemRoom_WasAnchored).
function M.Carts()
	assert(game.PlaceId == 80031260599632)
	local segs, LEN = {}, 0
	for i, a in LOOP do
		local b = LOOP[i % #LOOP + 1]
		local A, B = Vector3.new(a[1], 0, a[2]), Vector3.new(b[1], 0, b[2])
		table.insert(segs, { a = A, b = B, s0 = LEN, len = (B - A).Magnitude }) LEN += (B - A).Magnitude
	end
	local function at(s) s %= LEN for _, g in segs do if s <= g.s0 + g.len then return g.a:Lerp(g.b, (s - g.s0) / g.len) end end return segs[1].a end
	local group = game:GetService("SoundService"):FindFirstChild("Gameplay")
	local n = 0
	for _, c in workspace.Town.GemMineGym.Track:GetChildren() do
		if c:IsA("Model") and c.Name == "Cart" then
			local root = c:FindFirstChild("CartFloor")
			assert(root and root:IsA("BasePart"), "cart without CartFloor")
			c.PrimaryPart = root root.Anchored = true
			for _, d in c:GetDescendants() do
				if d:IsA("BasePart") and d ~= root and not d:FindFirstChild("LoopWeld") then
					d:SetAttribute("GemRoom_WasAnchored", d.Anchored)
					local w = Instance.new("WeldConstraint") w.Name = "LoopWeld" w.Part0 = root w.Part1 = d w.Parent = d
					d.Anchored = false
				end
			end
			local best, bs = math.huge, 0
			for s = 0, LEN, 0.25 do local p = at(s) local dd = (Vector3.new(p.X, root.Position.Y, p.Z) - root.Position).Magnitude if dd < best then best, bs = dd, s end end
			local a, b = at(bs - 1.3), at(bs + 1.3)
			local p = Vector3.new((a.X + b.X) / 2, root.Position.Y, (a.Z + b.Z) / 2)
			c:SetAttribute("LoopS", bs) c:SetAttribute("LoopY", root.Position.Y) c:SetAttribute("LoopOff", CFrame.lookAt(p, p + (b - a)):ToObjectSpace(root.CFrame))
			n += 1
			if n % 2 == 1 and not root:FindFirstChild("Wheels") then
				local s = Instance.new("Sound") s.Name = "Wheels" s.SoundId = "rbxassetid://101123804122798" s.Volume = 0.22 s.Looped = true s.Playing = false
				s.RollOffMode = Enum.RollOffMode.InverseTapered s.RollOffMinDistance = 6 s.RollOffMaxDistance = 38 s.SoundGroup = group s:SetAttribute("Vol", 0.22) s.Parent = root
			end
		end
	end
	return n .. " carts on a " .. math.floor(LEN) .. " stud loop"
end

return M
