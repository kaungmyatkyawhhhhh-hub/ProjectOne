--[[ PrisonPlace (27 Dec 2026): puts the big prison on the map, from the imported models. Edit, in your Studio turn. First insert the
	assets of tools/prison_kit/ids.json (insert_asset, parentPath ServerStorage) as PrisonHold_Cells, _Walls, _Rooms, _Yard, _Bits. Then run
	this. Running it again makes everything anew. Boxes and marks come from plan_*.json (make_place.py writes PrisonPlace.luau).
	Kinds: w = a wall: solid, stops looks and the camera, throws the shadow; s = solid, not seen; c = solid, a look goes through (bars,
	glass, high wire); g = ground; r = a slope. Everything solid is unseen: what you see are the meshes. ]]
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local v, rgb = Vector3.new, Color3.fromRGB
local JD = require(RS.Shared.JailData:Clone())
local F = JD.Frame
local M = Enum.Material
local WHITE = Color3.new(1, 1, 1)
local BOXES = {
--@BOXES
}
local MARKS = {
--@MARKS
}
-- piece = { material, variant, colour, reflectance, transparency }
local PLASTER, BARE, STEEL, PLAIN = { M.Plaster, "YgnRenderPainted" }, { M.Concrete, "YgnConcreteBare" }, { M.Metal, "YgnSteelPainted" }, { M.SmoothPlastic, "" }
local LOOK = {
	Render = PLASTER, InWalls = PLASTER, Ceiling = PLASTER, Brick = { M.Brick, "YgnBrickRed" }, Concrete = BARE,
	ConcreteWall = { M.Concrete, "YgnConcreteStained" }, ConcreteWallIn = { M.Concrete, "YgnConcreteStained" },
	Steel = STEEL, Bars1 = STEEL, Bars2 = STEEL, Bars = STEEL, SteelTop = { M.Metal, "YgnSteelPainted", WHITE, 0.06 }, Fan = PLAIN,
	Glass = { M.SmoothPlastic, "", WHITE, 0.12 }, GlassLit = { M.SmoothPlastic, "", rgb(214, 222, 255) }, Tubes = { M.Neon, "", rgb(255, 236, 204) },
	InFloor = { M.Concrete, "YgnConcreteBare", rgb(150, 190, 198), 0.03 }, Tiles = { M.CeramicTiles, "YgnTilesShophouse" }, Wood = { M.WoodPlanks, "YgnWoodRaw" }, Cloth = { M.Fabric, "YgnCanvas" },
	Roof = STEEL, Tanks = { M.SmoothPlastic, "", WHITE, 0.03 }, Lines = { M.SmoothPlastic, "CL_RoadPaintWorn" }, Things = PLAIN, Wire = PLAIN, Clay = PLAIN, Ball = PLAIN, PunchBag = { M.Fabric, "YgnCanvas" },
	Ground = { M.Asphalt, "YgnAsphaltWorn" }, YardGround = { M.Ground, "YgnDirtPacked" }, YardSand = { M.Ground, "YgnDirtPacked" }, Lawn = { M.Grass, "", rgb(164, 169, 124) },
	DrainBrick = { M.Brick, "YgnBrickRed" }, DrainConcrete = { M.Concrete, "YgnDrainSlab" }, Water = { M.SmoothPlastic, "CL_GlassGloss", rgb(52, 60, 46), 0.05, 0.08 },
	-- bits
	CellDoor = STEEL, Gate = STEEL, MainGate = STEEL, FenceGate = STEEL, Grate = { M.Metal, "YgnSteelRusty" }, WaterGate = { M.Metal, "YgnSteelRusty" }, FuseHandle = PLAIN, CableHandle = STEEL,
	Beacon = PLAIN, BeaconGlass = { M.SmoothPlastic, "", WHITE, 0.1 }, Truck = { M.SmoothPlastic, "", WHITE, 0.05 }, TruckDoorL = { M.SmoothPlastic, "", WHITE, 0.05 }, TruckDoorR = { M.SmoothPlastic, "", WHITE, 0.05 },
	CamArm = PLAIN, CamHead = PLAIN, CamEye = { M.Neon, "", rgb(255, 52, 40) }, LampHead = PLAIN, LampGlass = { M.Neon, "", rgb(255, 242, 208) },
}
local SPECIAL = { Rooms = { Roof = { M.Metal, "YgnCorrugatedZinc" } }, Yard = { Roof = { M.Metal, "YgnCorrugatedRust" } } }
SPECIAL.Yard.Roof[1] = M.CorrodedMetal
local NET = { Fence = true, FenceGateNet = true } -- (a see-through net: a picture on a flat part)

local function look(which: string, name: string)
	local base = string.gsub(name, "%d+$", "")
	local own = SPECIAL[which]
	return (own and (own[name] or own[base])) or LOOK[name] or LOOK[base]
end
local function clean(p: BasePart): string
	return p.Name:match("^(.-)_Node") or p.Name:match("([^%.]+)$") or p.Name
end
local function pieces(which)
	local hold = SS:FindFirstChild("PrisonHold_" .. which)
	assert(hold, "insert PrisonHold_" .. which .. " first")
	local all = {}
	for _, d in hold:GetDescendants() do
		if d:IsA("MeshPart") then all[clean(d)] = d end
	end
	local a, b = all.KitRef, all.KitRefX
	assert(a and b, "no KitRef in " .. which)
	local d = b.Position - a.Position
	assert(math.abs(d.Magnitude - 100) < 0.05, "scale is off: " .. d.Magnitude)
	local origin = CFrame.new(a.Position) * CFrame.Angles(0, math.atan2(-d.Z, d.X), 0) * CFrame.new(0, 30, 0)
	local out = {}
	for name, part in all do
		if name ~= "KitRef" and name ~= "KitRefX" then
			local l = look(which, name)
			if not l and not NET[name] then error("no look for " .. which .. "." .. name) end
			local p = part:Clone()
			p:ClearAllChildren()
			p.Name, p.TextureID = name, ""
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, name == "Ceiling" -- (or the sun shines through the roofs)
			if l then p.Material, p.MaterialVariant, p.Color, p.Reflectance, p.Transparency = l[1], l[2], l[3] or WHITE, l[4] or 0, l[5] or 0 end
			out[name] = { part = p, at = origin:ToObjectSpace(p.CFrame) }
		end
	end
	return out
end

local later = {} -- (fidelity sticks only once the part is in the place)
local map = workspace:FindFirstChild("Yangon") or workspace:FindFirstChild("Yangon1to1")
local old = map:FindFirstChild("Prison")
if old then old:Destroy() end
local prison = Instance.new("Model")
prison.Name = "Prison"
local function group(name, center, range)
	local f = Instance.new("Folder")
	f.Name = name
	if range then
		f:SetAttribute("Center", F:PointToWorldSpace(center))
		f:SetAttribute("Range", range)
		f:AddTag("LOD")
	end
	f.Parent = prison
	return f
end
local solid, clear = group("Solid"), group("Clear")
local shell = group("Shell", v(-265, 12, 200), 1150)
local INSIDE = { Cells = group("InsideCells", v(-350, 10, 156), 330), Rooms = group("InsideRooms", v(-205, 6, 200), 300), Walls = group("Drain", v(-85, -6, 286), 260), Yard = group("YardThings", v(-300, 4, 250), 420) }
local NEAR = { InWalls = true, InFloor = true, Ceiling = true, Bars = true, Tiles = true, Wood = true, Cloth = true, SteelTop = true, Things = true, Tubes = true, Fan = true, Lines = true, DrainBrick = true, Water = true }

-- solids
local function box(b)
	local lo, hi = v(b[3], b[4], b[5]), v(b[6], b[7], b[8])
	local size, mid = hi - lo, (lo + hi) / 2
	local p
	if b[2] == "r" then -- a slope: a wedge whose top goes from the low edge to the high edge
		p = Instance.new("WedgePart")
		local turn = ({ ["+x"] = 90, ["-x"] = -90, ["+z"] = 0, ["-z"] = 180 })[b[9]]
		local along = string.sub(b[9], 2) == "x"
		p.Size = if along then v(size.Z, size.Y, size.X) else size
		p.CFrame = F * CFrame.new(mid) * CFrame.Angles(0, math.rad(turn), 0) -- (a wedge is high at its +Z end)
	else
		p = Instance.new("Part")
		p.Size, p.CFrame = size, F * CFrame.new(mid)
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	end
	p.Name = b[1]
	p.Anchored, p.CanTouch = true, false
	p.Material, p.Color, p.Transparency = M.SmoothPlastic, rgb(196, 190, 176), if b[2] == "w" then 0 else 1
	p.CastShadow = b[2] == "w"
	p.CanQuery = b[2] ~= "c"
	p.Parent = if b[2] == "c" then clear else solid
end
for i, b in BOXES do
	box(b)
	if i % 200 == 0 then task.wait() end
end

-- what you see
local parts = 0
for _, which in { "Cells", "Walls", "Rooms", "Yard" } do
	for name, q in pieces(which) do
		if NET[name] then
			q.part:Destroy()
			continue
		end
		local base = string.gsub(name, "%d+$", "")
		q.part.CFrame = F * q.at
		q.part.Parent = if which == "Yard" or (NEAR[base] and not (which == "Walls" and (base == "Lines" or base == "Things" or base == "Wood"))) then INSIDE[which] else shell
		if base == "GlassLit" or (base == "Tubes" and which ~= "Walls") then q.part:AddTag("LampGlow") end -- (client/WorldFx: Neon at night, plain by day)
		table.insert(later, q.part)
		parts += 1
	end
	task.wait()
end

-- the chain-link fence: flat parts with a picture of the net on both sides
local NETPIC = "rbxassetid://--@NET"
local function net(name, lo, hi, home)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, hi - lo, F * CFrame.new((lo + hi) / 2)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
	for _, face in if p.Size.X < p.Size.Z then { Enum.NormalId.Left, Enum.NormalId.Right } else { Enum.NormalId.Front, Enum.NormalId.Back } do
		local t = Instance.new("Texture")
		t.Texture, t.Face, t.StudsPerTileU, t.StudsPerTileV = NETPIC, face, 4, 4
		t.Color3 = rgb(168, 172, 172)
		t.Parent = p
	end
	p.Parent = home
end
for _, z in { { 186, 209 }, { 217, 232 }, { 296, 320.4 } } do -- (between them stands the laundry's wall)
	net("FenceNet", v(-188.05, 0.4, z[1]), v(-187.95, 13.6, z[2]), shell)
end
net("FenceNet", v(-188.05, 9, 209), v(-187.95, 13.6, 217), shell)

-- words
local function words(name, size, at, en, my, big, small)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, F * CFrame.new(at) -- (front = -Z, toward the road)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.Brightness, g.MaxDistance = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 24, 0.3, 1.4, 1000
	for _, w in { { "Big", en, big }, { "Small", my, small } } do
		local t = Instance.new("TextLabel")
		t.Name, t.Text, t.BackgroundTransparency, t.TextScaled = w[1], w[2], 1, true
		t.Font, t.TextColor3 = Enum.Font.GothamBold, rgb(246, 248, 250)
		t.Position, t.Size = UDim2.fromScale(w[3][1], w[3][2]), UDim2.fromScale(w[3][3], w[3][4])
		t:SetAttribute("NoTranslate", true)
		t.Parent = g
	end
	g.Parent = p
	p.Parent = shell
end
if MARKS.Sign then words("SignWords", v(30, 5, 0.05), MARKS.Sign.at - v(0, 0, 0.12), "CITY PRISON", "မြို့တော်အကျဉ်းထောင်", { 0.03, 0.04, 0.94, 0.54 }, { 0.12, 0.58, 0.76, 0.38 }) end

-- lights: few, no shadows; inside only near, outside only at night
local function light(name, at, home, kind, props, night)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, v(0.4, 0.4, 0.4), F * CFrame.new(at)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
	local l = Instance.new(kind)
	l.Shadows = false
	for k, x in props do l[k] = x end
	l:AddTag("LODLight")
	l:AddTag("PrisonLight") -- (client/JailClient: off in a blackout)
	if night then l:AddTag("DayOff") else l:SetAttribute("LodRange", 150) end
	l.Parent = p
	p.Parent = home
end
local COLD, WARM = rgb(236, 242, 255), rgb(255, 226, 178)
for i, at in { v(-390, 22, 156), v(-362, 22, 156), v(-334, 22, 156), v(-300, 20, 156) } do light("Hall" .. i, at, INSIDE.Cells, "PointLight", { Color = WARM, Range = 40, Brightness = 1.2 }) end
for i, at in { v(-268, 12, 156), v(-234, 12, 156), v(-198, 12, 156), v(-202, 9, 195), v(-168, 12, 262), v(-136, 12, 268) } do light("Room" .. i, at, INSIDE.Rooms, "PointLight", { Color = WARM, Range = 34, Brightness = 1.1 }) end
for i, at in { v(-122, -4.5, 286), v(-88, -4.5, 286), v(-56, -4.5, 286) } do light("Drain" .. i, at, INSIDE.Walls, "PointLight", { Color = WARM, Range = 26, Brightness = 1.2 }) end
for name, at in { GateL = v(-108, 15, 86), GateR = v(-136, 15, 86), Loading = v(-140, 18, 170), YardA = v(-300, 22, 205), YardB = v(-240, 20, 300), YardC = v(-390, 20, 290), Front = v(-300, 20, 90) } do
	light(name, at, shell, "PointLight", { Color = COLD, Range = 52, Brightness = 1.3 }, true)
end

INSIDE.Cells:SetAttribute("Pieces", #INSIDE.Cells:GetChildren()) -- (client/JailClient waits for all of them before you see the cell)
prison.Parent = map

-- the ground: a hollow under the prison, the open drain behind the wall, the dirt track. From afar Roblox draws the ground coarser and
-- it came up through the floor: 12 studs lower under everything flat
local T = workspace.Terrain
local function dig(x0, x1, z0, z1, top, deep)
	T:FillBlock(F * CFrame.new((x0 + x1) / 2, top - deep / 2, (z0 + z1) / 2), v(x1 - x0, deep, z1 - z0), M.Air)
	T:FillBlock(F * CFrame.new((x0 + x1) / 2, top + 6, (z0 + z1) / 2), v(x1 - x0, 12, z1 - z0), M.Air)
end
dig(-429, -101, 101, 321, -0.8, 12)
dig(-134, -110, 40, 101, -0.8, 10)
dig(-134, -38, 278, 294, -2, 19) -- (the ground is drawn up to 2 studs higher than it was dug: grass lay over the drain's floor)
dig(-40, -5, 277, 295, -0.5, 19)

-- the dirt track beside the open drain, where the getaway car waits: grass turns to earth
do
	local lo, hi = v(1, 1, 1) * 1e9, v(1, 1, 1) * -1e9
	for _, x in { -5, 140 } do
		for _, z in { 288, 312 } do
			local q = F:PointToWorldSpace(v(x, -2, z))
			lo, hi = lo:Min(q), hi:Max(q)
		end
	end
	local region = Region3.new(lo - v(2, 10, 2), hi + v(2, 10, 2)):ExpandToGrid(4)
	local mats, occ = T:ReadVoxels(region, 4)
	local from = region.CFrame.Position - region.Size / 2
	for i = 1, #mats do
		for j = 1, #mats[i] do
			for k = 1, #mats[i][j] do
				if mats[i][j][k] == M.Grass then
					local l = F:PointToObjectSpace(from + v(i - 0.5, j - 0.5, k - 0.5) * 4)
					if l.X > -5 and l.X < 140 and l.Z > 288 and l.Z < 312 then mats[i][j][k] = M.Ground end
				end
			end
		end
	end
	T:WriteVoxels(region, 4, mats, occ)
end

-- the old rain tree in its brick ring (the one by the bank on Thanlwin Road, in our own map)
do
	local src = map.Parks.ThanlwinRoad.BANKTREE.RainTree.Tree
	local tree = src:Clone()
	tree.Name = "RainTree"
	tree.Size = src.Size * 1.2
	tree.CFrame = F * CFrame.new(-262, 0.2 + tree.Size.Y / 2, 280) * CFrame.Angles(0, 1.1, 0)
	local em = game:GetService("AssetService"):CreateEditableMeshAsync(Content.fromUri(src.MeshId), { FixedSize = true })
	local low, all = math.huge, em:GetVertices()
	for _, x in all do low = math.min(low, em:GetPosition(x).Y) end
	local sum, n = Vector3.zero, 0
	for _, x in all do
		local q = em:GetPosition(x)
		if q.Y < low + 1.5 * src.MeshSize.Y / 33 then sum += q n += 1 end
	end
	em:Destroy()
	local foot = sum / n * (tree.Size / src.MeshSize)
	tree.CFrame *= CFrame.new(-foot.X, 0, -foot.Z) -- the trunk, not the middle of the crown, stands in the ring
	tree.Anchored, tree.CanCollide, tree.CanQuery, tree.CanTouch, tree.CastShadow = true, false, false, false, true
	tree.Parent = shell
end

-- the station's old back gate stays shut and still (its yard was the small jail)
do
	local g = RS:FindFirstChild("JailKit") and RS.JailKit:FindFirstChild("YardGate")
	if g then
		local p = g:Clone()
		p.CFrame = F * CFrame.new(74, 0, 64.2) * g:GetAttribute("Off")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.Parent = shell
		box({ "OldYardGate", "w", 61.5, 0, 63.95, 86.5, 12.4, 64.45 })
		solid.OldYardGate.Transparency, solid.OldYardGate.CastShadow = 1, false
	end
end

-- no kit houses, grass tufts or stalls in here (client/YangonKitStream takes out what has its middle in a box)
do
	local keep = RS.YgnKit.KeepOut
	for _, b in { { "prison_yard", -434, 84, -97, 326 }, { "prison_drain", -101, 276, 6, 297 }, { "prison_drive", -134, 40, -110, 90 } } do
		local o = keep:FindFirstChild(b[1])
		if o then o:Destroy() end
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame = b[1], v(b[4] - b[2], 400, b[5] - b[3]), F * CFrame.new((b[2] + b[4]) / 2, 0, (b[3] + b[5]) / 2)
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
		p.Parent = keep
	end
end

-- the wild trees inside the wall, on the drive and on the dirt track go (kit data)
local KD = require(RS.Shared.YangonKitData:Clone())
local away = 0
local AWAY = { { -436, -96, 70, 328 }, { -60, 140, 274, 322 }, { -500, -430, 130, 190 } }
local folder = RS.YgnKit.Data_P1G
local meta = KD.meta(folder)
for i = 134, 141 do
	for j = 105, 112 do
		local t = folder:FindFirstChild(i .. "_" .. j)
		if t then
			local s, keep, p = t.Value, {}, 1
			while p <= #s do
				assert(string.byte(s, p) == 81, t.Name .. ": not a tree record")
				local l = F:PointToObjectSpace(v(KD.num(s, p + 3, 4) / 500 - 16384 + i * meta.tile, 0, KD.num(s, p + 10, 4) / 500 - 16384 + j * meta.tile))
				local out = false
				for _, a in AWAY do out = out or (l.X > a[1] and l.X < a[2] and l.Z > a[3] and l.Z < a[4]) end
				if out then away += 1 else table.insert(keep, string.sub(s, p, p + 26)) end
				p += 27
			end
			local new = table.concat(keep)
			if new ~= s then t.Value = new end
		end
	end
end

-- the moving pieces: client/JailClient clones them
local kit = RS:FindFirstChild("PrisonKit")
if kit then kit:Destroy() end
kit = Instance.new("Folder")
kit.Name = "PrisonKit"
local OFF = {
--@OFF
}
for name, q in pieces("Bits") do
	if NET[name] then
		q.part:Destroy()
		continue
	end
	q.part:SetAttribute("Off", CFrame.new(-OFF[name]) * q.at)
	q.part.CFrame = q.at
	q.part.Parent = kit
	table.insert(later, q.part)
end
kit.Parent = RS
for i, p in later do
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.RenderFidelity = Enum.RenderFidelity.Precise
	if i % 4 == 0 then task.wait() end
end
return ("prison: %d solids, %d clear, %d meshes, %d bits, %d trees away"):format(#solid:GetChildren(), #clear:GetChildren(), parts, #kit:GetChildren(), away)
