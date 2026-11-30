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
local PROPS = { "Frame", "Lantern", "SeamA", "SeamB", "SeamC", "Stalac", "Geode", "LedgeA", "LedgeB", "Buttress", "Pillar", "ClusterL",
	"ClusterS", "StalagA", "StalagB", "Crate", "CrateOre", "OrePile", "Barrel", "PlanksA", "PlanksB", "RubbleA", "RubbleB", "Pool" }
local TRIS = { Frame = 242, Lantern = 96, SeamA = 72, SeamB = 48, SeamC = 96, Stalac = 84, Geode = 993, LedgeA = 28, LedgeB = 36, Buttress = 94,
	Pillar = 140, ClusterL = 110, ClusterS = 54, StalagA = 56, StalagB = 52, Crate = 164, CrateOre = 334, OrePile = 96, Barrel = 132,
	PlanksA = 56, PlanksB = 70, RubbleA = 144, RubbleB = 56, Pool = 270 }
local PAL = { RockL = "#51466F", RockM = "#382E53", RockD = "#211A38", GRockM = "#493260", Inner = "#163A54", Inner2 = "#1F2547", Crevice = "#171326",
	Timber = "#96512C", TimberL = "#B86A37", TimberD = "#542B23", Iron = "#343044", Bolt = "#777181",
	Cyan = "#27DFFF", CyanD = "#168BBE", CyanL = "#B0F9FF", Mag = "#D83BFF", MagD = "#8225BA", MagL = "#F49DFF",
	Cry = "#27DFFF", CryD = "#168BBE", CryL = "#B0F9FF", Glow = "#FFD475", LBody = "#30232B", SeamGlow = "#B52DF2", SeamGlowL = "#F18AFF",
	Tip = "#C53DFF", Gold = "#FFCC42", GoldL = "#FFE783", Basin = "#10344D", Water = "#159ABD", WaterL = "#75F4FF" }
-- (ChatGPT: "keep at least 85% of the environment non-emissive") only the lightest crystal facets, seam cores and lantern cores glow
local NEON = { Glow = true, SeamGlow = true, SeamGlowL = true, Tip = true, CyanL = true, MagL = true, CryL = true, WaterL = true }
local GEM = {
	mag = { CryL = "#F49DFF", Cry = "#D83BFF", CryD = "#8225BA", SeamGlow = "#B52DF2", SeamGlowL = "#F18AFF", Tip = "#C53DFF", Gold = "#D83BFF", GoldL = "#F49DFF" },
	cyan = { CryL = "#B0F9FF", Cry = "#27DFFF", CryD = "#168BBE", SeamGlow = "#20CFFF", SeamGlowL = "#8CF5FF", Tip = "#38DEFF", Gold = "#27DFFF", GoldL = "#B0F9FF" },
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
local FRAMES = { -- side, along, lantern light brightness (nil = the lantern glows but has no light: 6 lantern lights in all)
	{ "S", 92, 0.85 }, { "S", 124, 1.2 }, { "S", 154, 1.2 }, { "S", 184, 0.65 }, { "N", 92 }, { "N", 177, 0.65 }, { "N", 206 },
	{ "W", 115, 0.85 }, { "W", 160 },
}
local SEAMS = { -- prop, side, along, height, roll, colour
	{ "SeamB", "S", 75, 9, 12, "mag" }, { "SeamA", "S", 131.5, 11.5, 6, "mag" }, { "SeamB", "S", 169, 6.2, -10, "cyan" }, { "SeamA", "S", 199, 12.5, 8, "cyan" },
	{ "SeamB", "N", 75, 12, -10, "mag" }, { "SeamA", "N", 108, 11, 6, "mag" }, { "SeamA", "N", 196, 8, -6, "cyan" },
	{ "SeamB", "W", 100, 11.5, -15, "mag" }, { "SeamA", "W", 130, 12, 10, "mag" }, { "SeamC", "W", 137.5, 9.5, 0, "mag" },
	{ "SeamB", "E", 104, 11, 15, "cyan" }, { "SeamC", "E", 124.5, 8.5, 0, "cyan" }, { "SeamC", "E", 151.5, 8.5, 180, "cyan" },
}
local CEIL_SEAMS = { -- prop, x, z, yaw, colour (skipped where an old ceiling panel hangs in front)
	{ "SeamA", 88, 122, 30, "mag" }, { "SeamA", 101, 146, -45, "mag" }, { "SeamB", 84, 150, 75, "mag" }, { "SeamB", 118, 128, 15, "mag" },
	{ "SeamA", 112, 156, -15, "mag" }, { "SeamB", 128, 152, 60, "mag" }, { "SeamA", 192, 150, -30, "cyan" }, { "SeamB", 196, 112, 45, "cyan" },
	{ "SeamA", 190, 128, 75, "cyan" }, { "SeamB", 100, 108, 0, "mag" },
}
local LEDGES = { -- prop, side, along, height of the top, what stands on it, its colour
	{ "LedgeA", "S", 107, 7, "ClusterL", "mag" }, { "LedgeA", "S", 139, 8, "OrePile", "mag" }, { "LedgeB", "S", 169, 10.5, "ClusterL", "cyan" },
	{ "LedgeA", "S", 199, 7, "ClusterL", "cyan" }, { "LedgeA", "N", 163, 7, "ClusterL", "mag" }, { "LedgeB", "N", 188, 10.5, "ClusterS", "cyan" },
	{ "LedgeB", "W", 107.5, 7, "ClusterS", "mag" }, { "LedgeA", "W", 122.5, 10.5, "ClusterL", "mag" }, { "LedgeB", "W", 145, 10, "ClusterS", "mag" },
	{ "LedgeB", "E", 117, 10.5, "ClusterS", "cyan" }, { "LedgeA", "E", 158, 9, "ClusterL", "cyan" },
}
local BUTTRESS = { { "S", 116.8, 1 }, { "S", 192, 0.9 }, { "N", 101, 1 } } -- side, along, scale
local STALAG = { -- prop, x, z, yaw
	{ "StalagA", 176.5, 164.6, 0 }, { "StalagA", 86.8, 97.5, 90 }, { "StalagA", 71.4, 104.8, 45 }, { "StalagA", 210.4, 154.6, 180 },
	{ "StalagB", 120.9, 164.9, 30 }, { "StalagB", 104.8, 97.3, 0 }, { "StalagB", 210.5, 126, 90 }, { "StalagB", 196.3, 165, -45 }, { "StalagB", 71.2, 149.5, 120 },
	{ "StalagB", 158, 97.4, 60 },
}
local STALAC = { -- x, z, tip colour
	{ 95, 138, "mag" }, { 110, 125, "mag" }, { 88, 108, "mag" }, { 120, 158, "mag" }, { 104, 160, "mag" },
	{ 190, 152, "cyan" }, { 200, 118, "cyan" }, { 186, 108, "cyan" }, { 176, 158, "cyan" },
}
local FLOOR = { -- prop, x, z, yaw, options
	-- plank crossings where the walkways cross the rails (two side by side = 5 studs wide)
	{ "PlanksA", 146.0, 145, 0 }, { "PlanksA", 148.6, 145, 0 }, { "PlanksA", 122, 129.0, 90 }, { "PlanksA", 122, 131.6, 90 },
	{ "PlanksA", 160.0, 114.5, 0 }, { "PlanksA", 162.6, 114.5, 0 }, { "PlanksA", 184, 133.0, 90 }, { "PlanksA", 184, 135.6, 90 },
	{ "PlanksB", 111, 113, 15 }, { "PlanksB", 166.8, 107.4, 30 }, { "PlanksB", 189.6, 125, -15 },
	-- mining props, in four small groups (never in an aisle)
	{ "Crate", 106, 110.2, 15, { solid = Vector3.new(1.8, 1.8, 1.8) } }, { "Crate", 106.2, 110.3, 45, { lift = 1.8, scale = 0.85 } }, { "Barrel", 108.6, 108.4, 0, { solid = Vector3.new(1.3, 2, 1.3) } },
	{ "Crate", 165.6, 108.6, 30, { solid = Vector3.new(1.8, 1.8, 1.8) } }, { "CrateOre", 168.2, 109.4, -15, { solid = Vector3.new(1.9, 1.9, 1.9) } }, { "OrePile", 167.2, 111.4, 60 },
	{ "CrateOre", 189.2, 123, 15, { ore = "cyan", solid = Vector3.new(1.9, 1.9, 1.9) } }, { "Barrel", 191.2, 124.6, 30, { solid = Vector3.new(1.3, 2, 1.3) } },
	{ "CrateOre", 82, 97.6, -15, { ore = "mag", solid = Vector3.new(1.9, 1.9, 1.9) } }, { "Crate", 84.3, 97.8, 15, { solid = Vector3.new(1.8, 1.8, 1.8) } },
	{ "Barrel", 113, 164.8, 0, { solid = Vector3.new(1.3, 2, 1.3) } },
	-- rubble under the rock it fell from
	{ "RubbleA", 121.2, 163.6, 30 }, { "RubbleA", 196.2, 163.8, -60 }, { "RubbleA", 105.6, 98.2, 120 }, { "RubbleA", 178.6, 164.4, 75 }, { "RubbleA", 198, 121.6, 0 },
	{ "RubbleB", 99.4, 165.2, 0 }, { "RubbleB", 71.4, 137.6, 90 }, { "RubbleB", 210.6, 121, 45 }, { "RubbleB", 155.6, 97.4, 30 }, { "RubbleB", 71.3, 124.8, -30 },
	{ "RubbleB", 87.6, 165.3, 150 },
	-- the big cluster under the stairs
	{ "ClusterL", 131.5, 110.8, 30, { gem = "mag", scale = 1.3 } },
}
local LIGHTS = { -- name, position, colour, brightness, range (ChatGPT's hierarchy; no shadows)
	{ "GeodeCore", Vector3.new(210.2, -19.5, 138), "#27DFFF", 2.0, 22 }, { "GeodeRim", Vector3.new(210.6, -13.5, 138), "#D83BFF", 0.9, 15 },
	{ "WestViolet", Vector3.new(88, -13.5, 131), "#AD70F5", 0.55, 20 }, { "WestShelf", Vector3.new(72.6, -14.2, 122.5), "#D83BFF", 0.5, 11 },
	{ "EastShelf", Vector3.new(199, -17.6, 163.6), "#37DFFF", 0.55, 11 },
}

local function tint(m: Model, key: string?)
	local set = key and GEM[key]
	if not set then return end
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") and set[p.Name] then
			p.Color = Color3.fromHex(set[p.Name])
			if p.Name == "GoldL" then p.Material = Enum.Material.Neon end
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
	if not T:GetAttribute("GemRoom_GeodeAlcove") then
		T:FillBlock(CFrame.new(214, -19.3, 138), Vector3.new(4, 14, 16), Enum.Material.Air)
		T:SetAttribute("GemRoom_GeodeAlcove", "FillBlock Air at (214,-19.3,138) size (4,14,16); refill with Cobblestone to undo")
	end
	local gp = Vector3.new(215, floorY(208, 138), 138)
	put(F.Geode, "Geode", CFrame.lookAt(gp, gp + Vector3.xAxis))
	solid(CFrame.new(212.4, gp.Y + 7, 138), Vector3.new(1.2, 14, 15), "GeodeBlock")

	-- frames + lanterns
	for _, f in FRAMES do
		local cf = wallCF(f[1], f[2], 0)
		put(F.Frames, "Frame", cf)
		local lan = put(F.Frames, "Lantern", cf * CFrame.new(0, 12.3, 0.8), { floating = true })
		lan:SetAttribute("Lit", f[3] ~= nil)
		if f[3] then light(lan.Glow, "#FFBC58", f[3], 14, "LanternLight") end
		for _, sx in { -4.2, 4.2 } do solid(cf * CFrame.new(sx, 6.3, 0.8), Vector3.new(1, 12.6, 1), "PostBlock") end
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
		put(F.Ledges, l[1], cf, { floating = true })
		put(F.Ledges, l[5], cf * CFrame.new(if l[5] == "OrePile" then -1 else 0, 0, 1.25) * CFrame.Angles(0, math.rad((i * 75) % 360), 0), { gem = l[6], floating = true })
		if l[5] == "OrePile" then put(F.Ledges, "ClusterS", cf * CFrame.new(1.6, 0, 1.1), { gem = l[6], floating = true }) end
		local w = if l[1] == "LedgeA" then 6 else 3.8
		solid(cf * CFrame.new(0, -0.6, 1.1), Vector3.new(w, 1.2, 2.2), "LedgeBlock") -- a ledge you can jump onto
	end

	-- wall rock masses, pillar, stalagmites, stalactites
	for _, b in BUTTRESS do
		local cf = wallCF(b[1], b[2], 0)
		put(F.Rocks, "Buttress", cf, { scale = b[3] })
		solid(cf * CFrame.new(0, 3, 1.6), Vector3.new(6 * b[3], 6, 3.4), "ButtressBlock")
	end
	local pcf = floorCF(193.5, 118, 30)
	put(F.Rocks, "Pillar", pcf, { scale = 0.8 })
	local pb = solid(pcf * CFrame.new(0, 7.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Vector3.new(15, 4.8, 4.8), "PillarBlock") pb.Shape = Enum.PartType.Cylinder
	put(F.Rocks, "ClusterL", floorCF(196.6, 116.4, 60), { gem = "cyan" })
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
	local poolCF = floorCF(131.5, 163.5, 0)
	put(F.Floor, "Pool", poolCF, { scale = 0.85 })

	-- lights (GymLightsClient switches every Light in the gym off while you are in another gym)
	for _, l in LIGHTS do
		local p = spot(l[1], l[2]) p.Parent = F.Lights
		light(p, l[3], l[4], l[5], "Light")
	end
	local pl = spot("Pool", poolCF.Position + Vector3.new(0, 0.5, 0)) pl.Parent = F.Lights
	light(pl, "#27DFFF", 0.35, 7, "Light")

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
	local v = MS:FindFirstChild("GemMine_FacetRock") or Instance.new("MaterialVariant")
	v.Name = "GemMine_FacetRock" v.BaseMaterial = Enum.Material.Cobblestone v.ColorMap = "rbxassetid://111082794233708" v.StudsPerTile = 28 v.Parent = MS
	MS:SetBaseMaterialOverride(Enum.Material.Cobblestone, "GemMine_FacetRock")
	if T:GetAttribute("GemRoom_CobbleColor") == nil then T:SetAttribute("GemRoom_CobbleColor", T:GetMaterialColor(Enum.Material.Cobblestone)) end
	T:SetMaterialColor(Enum.Material.Cobblestone, Color3.new(1, 1, 1))
	-- Cobblestone is used nowhere else in the place (checked 30 Nov), so only the cave changes. Undo: Cobblestone -> Slate here.
	local reg = Region3.new(Vector3.new(60, -36, 86), Vector3.new(222, -4, 176)):ExpandToGrid(4)
	for _, m in { Enum.Material.Slate, Enum.Material.Rock, Enum.Material.Basalt } do T:ReplaceMaterial(reg, 4, m, Enum.Material.Cobblestone) end
end

return M
