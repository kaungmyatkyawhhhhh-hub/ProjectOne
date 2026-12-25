--[[
	BotataungYard (26 Dec 2026): the ground round Botataung Pagoda, so it stops looking like a snow field.
	Vault note: "City Legends/2026-12-26 Botataung, City Hall, Kaba Aye - photo study.md" (photos, dates, what is a guess).

	Run in Studio Edit: paste the whole file into execute_luau. Change RUN on the last lines:
	  "build"   the yard (safe to run twice: the old yard goes first)
	  "undo"    takes the yard away and gives the floor its old colour back
	  "report"  what stands there now

	What it does
	  * Visual.MAR_botas13 (the whole white floor, one mesh with the pond hole cut out) is NOT resized: a mesh can only be
	    squashed, not cropped, and that would move the pond hole. It keeps its marble and gets the light grey of the real
	    tiles. Old values: attributes Before26DecColor / Material / Variant / Reflectance.
	  * A new Model Landmarks.Botataung.Yard26Dec (undo = delete it): other ground over the places where there are no
	    white tiles, the dark inlay lines, the six maroon covered walks on thin grey posts, the trees, four lamps.
	  * Halls round the court are NOT built: the satellite shows only their roofs, no dated photo shows their walls.
	    Their outlines are in M.HALLS for the day there are photos.

	Uses what the map has: trees = ReplicatedStorage.YgnKit.Templates OKA_ot1 / OKA_ot1v2 / OKA_ot1v3 (BroadleafTrees), or
	ServerStorage.GreenEdgeKit.BANKTREE; lamps = the street kit's twin lamp (Templates SCO_ / SMT_ / SNE_lamp2, its own night
	light); surfaces = the MaterialVariants YgnConcreteBare, YgnDirtPacked, YgnSteelPainted.

	Plan numbers are metres from the stupa's middle: x east, y north. 1 m = 3 studs (geo.py, YANGON_SCALE=1to1).
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local rgb = Color3.fromRGB

local M = {}

M.X0, M.Z0 = 40224.41, 47091.69 -- the game stupa's middle (build/landmarks/botataung/place.json)
M.FLOOR = 19.61 -- top of the tiles
M.S = 3
M.NAME = "Yard26Dec"
M.FLOOR_PART = "MAR_botas13"
M.FLOOR_AT = Vector3.new(40188.7, 20.06, 47208.0)
M.TILE = rgb(212, 215, 221) -- times the marble's own 232,230,224 = the grey-white of the tiles (photo June 2026)

-- ground that is not white tile: x0, y0, x1, y1 (metres), height of its top over the tiles (studs), look
-- (satellite 8 Feb 2026: roofs and tree crowns cover these places, so the ground under them is a GUESS: bare concrete
--  under the halls, packed earth under the grove)
M.GROUND = {
	{ "West halls", -57, -137.4, -37, 61, 0.06, "concrete" },
	{ "South-west corner", -57, -145.6, -38.5, -137.4, 0.06, "concrete" },
	{ "North-west hall", -37, 39, -2.5, 58.4, 0.06, "concrete" },
	{ "North edge", -37, 58.4, -8, 67.4, 0.06, "concrete" },
	{ "North-east hall", 8, 41, 38.5, 61, 0.06, "concrete" },
	{ "South halls", -37, -137.4, 26.7, -131, 0.06, "concrete" },
	{ "Grove", -1, -131, 27, -100.5, 0.06, "earth" },
}
-- the slanting strip along the west edge: from, to (the compound's edge), how wide
M.WEST = { ax = -58.2, ay = 61.3, bx = -63.2, by = -145.5, wide = 6, top = 0.12 }

-- dark lines in the tiles (satellite; the photos of June 2026 show the same dark lines): x0, y0, x1, y1
M.LINES = {
	{ -36, -67.25, 15, -66.95 },
	{ -30.4, -84.05, 27.8, -83.75 },
	{ -30.4, -86.75, 27.8, -86.45 },
	{ -30.4, -99.35, 27.4, -99.05 },
	{ 28.05, -97, 28.35, -76 },
}

-- covered walks: name, the way they run, from, to, middle across, width (all from the satellite), where the pairs of posts
-- stand (the real posts stand about every 3 m: fewer here, to save parts; the gaps leave the paths to the stupa open)
M.WALKS = {
	{ "North", "x", -32, 22, 34.15, 5.3, { -31.5, -22.4, -13.2, -3.9, 3.9, 12.8, 21.5 } },
	{ "West", "y", -30, 30, -31.65, 4.7, { -29.5, -21, -12.4, -3.8, 3.8, 12.4, 21, 29.5 } },
	{ "East, north part", "y", 8.7, 31.2, 24.25, 5.3, { 9.2, 16.4, 23.6, 30.7 } },
	{ "East, south part", "y", -26, -11.3, 23.8, 5.2, { -25.5, -18.6, -11.8 } },
	{ "Middle", "y", -80.4, -42.8, -5.8, 5.2, { -79.9, -72.6, -65, -57.8, -50.4, -43.3 } },
	{ "South-west", "y", -98.4, -71, -33.75, 5.4, { -97.9, -89, -80, -71.5 } },
}
M.EAVE, M.RISE = 8.7, 1.8 -- studs: about 2.9 m to the eave (people in the photo), a low ridge
M.ROOF = rgb(150, 78, 74) -- sun-faded maroon sheet
M.FASCIA = rgb(142, 62, 68)
M.POST = rgb(162, 163, 164)

-- trees: x, y, crown across (metres). The single ones are where the satellite shows them; in the grove and in the street
-- row the crowns touch, so there the place of each tree is about right, not exact.
M.TREES = {
	{ -19.4, -46, 18 }, -- the big tree south-west of the stupa
	{ -32.8, -44.6, 4.5 }, { -32.5, -52.7, 4.5 }, { -32.2, -59, 4.5 },
	{ -20, -58.5, 4.5 }, { -13, -58.5, 4.5 },
	{ 24, -32.4, 9.5 }, -- by the pond
	-- the grove in the south-east
	{ 7, -103, 11 }, { 17, -102.5, 11 }, { 25.5, -104, 9 }, { 4.5, -113, 10 }, { 14.5, -113, 11 }, { 24.5, -114, 10 },
	{ 12, -123, 10 }, { 22.5, -123.5, 10 }, { 1.4, -128.5, 10 },
}
-- the clipped round trees between the north wall and the Strand Road footpath (open in front of the gate)
M.STREET = { y = 72.2, crown = 5.5, x = { -53, -47.5, -41.5, -35.5, -29.5, -22.5, -17.5, -10.5, 11, 17, 23, 29, 35 } }

-- two-arm grey lamps: the type is in a photo of June 2026 (south court), the four places are a GUESS
M.LAMPS = { { -28.3, -75 }, { 17.5, -75 }, { -28.3, -93 }, { 17.5, -92 } }

-- NOT built (roof outlines on the satellite of 8 Feb 2026, about 1 m exact): x0, y0, x1, y1, what the roof looks like
M.HALLS = {
	{ "entrance hall to the east street", 17.6, -6.4, 36.7, 7.9, "red ridges" },
	{ "north-west hall", -30.4, 39, -1.9, 60, "red ridge east-west + a lower aisle on the east" },
	{ "north-east hall", 7.8, 40, 41.3, 60.5, "red ridge east-west, a small garden court at x 10..18, y 47..56" },
	{ "small hall south of the stupa", -29.3, -33, -10.2, -27.8, "red; a tiered spire roof at (-13,-37)" },
	{ "west row of halls", -56.5, -99, -39, 60, "grey, pink and red" },
	{ "south-west hall", -57, -136.5, -36, -101, "brown ridge north-south" },
	{ "marble arch pavilion with glass", -28.5, -116.5, -15.5, -103.5, "pale green, turned 45 degrees" },
	{ "small red spire roof", -18, -108, -10, -100, "red, turned 45 degrees" },
	{ "south halls", -32, -137, 36.7, -128, "red" },
	{ "round planter or basin", -30.5, -126.5, -25.5, -121.5, "unknown" },
}

local function landmark(): Instance
	local at: Instance = workspace
	for _, n in { "Yangon1to1", "Landmarks", "Botataung" } do
		local c = at:FindFirstChild(n)
		if not c then
			error("BotataungYard: missing " .. at:GetFullName() .. "." .. n .. " (is this the Myanmar City place, in Edit?)", 0)
		end
		at = c
	end
	return at
end

local function floorPart(): BasePart
	local visual = landmark():FindFirstChild("Visual")
	local p = visual and visual:FindFirstChild(M.FLOOR_PART, true)
	if not (p and p:IsA("BasePart")) then
		error("BotataungYard: missing Landmarks.Botataung.Visual." .. M.FLOOR_PART .. " (the white floor)", 0)
	end
	if (p.Position - M.FLOOR_AT).Magnitude > 3 then
		error(string.format("BotataungYard: %s is at %s, not at %s: the pagoda was moved, change X0 / Z0 first", M.FLOOR_PART, tostring(p.Position), tostring(M.FLOOR_AT)), 0)
	end
	return p
end

-- metres -> world; h = studs over the tiles
local function at(x: number, y: number, h: number): Vector3
	return Vector3.new(M.X0 + M.S * x, M.FLOOR + h, M.Z0 - M.S * y)
end

local function text(c: Color3): string
	return string.format("%d,%d,%d", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material, variant: string?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat
	if variant then
		p.MaterialVariant = variant
	end
	p.Parent = parent
	return p
end

local LOOK = {
	-- (these two pictures carry their own colour: the part's colour stays white)
	concrete = { Enum.Material.Concrete, "YgnConcreteBare", rgb(255, 255, 255) },
	earth = { Enum.Material.Ground, "YgnDirtPacked", rgb(255, 255, 255) },
}

local THICK = 0.3 -- of a ground piece: most of it hides under the tiles

local function ground(parent: Instance): number
	local n = 0
	for _, g in M.GROUND do
		local look = LOOK[g[7]]
		local size = Vector3.new((g[4] - g[2]) * M.S, THICK, (g[5] - g[3]) * M.S)
		part(parent, "Ground " .. g[1], size, CFrame.new(at((g[2] + g[4]) / 2, (g[3] + g[5]) / 2, g[6] - THICK / 2)), look[3], look[1], look[2])
		n += 1
	end
	local w = M.WEST
	local dx, dy = w.bx - w.ax, w.by - w.ay
	local len = math.sqrt(dx * dx + dy * dy)
	-- into the compound (east): the strip runs south, so its left side is east
	local ex, ey = -dy / len, dx / len
	local mid = at((w.ax + w.bx) / 2 + ex * w.wide / 2, (w.ay + w.by) / 2 + ey * w.wide / 2, w.top - THICK / 2)
	local look = LOOK.concrete
	-- (local Z along the edge: world direction of the edge is dx east, dy north = -Z)
	part(parent, "Ground West edge", Vector3.new(w.wide * M.S, THICK, len * M.S), CFrame.new(mid) * CFrame.Angles(0, math.atan2(dx, -dy), 0), look[3], look[1], look[2])
	return n + 1
end

local function lines(parent: Instance): number
	for i, l in M.LINES do
		part(parent, "Inlay" .. i, Vector3.new((l[3] - l[1]) * M.S, 0.2, (l[4] - l[2]) * M.S), CFrame.new(at((l[1] + l[3]) / 2, (l[2] + l[4]) / 2, 0.07 - 0.1)), rgb(88, 90, 92), Enum.Material.SmoothPlastic)
	end
	return #M.LINES
end

-- something solid of the pagoda (its invisible Collision blocks) or another builder's part in the way?
local function blocked(cf: CFrame, size: Vector3, yard: Instance): string?
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { yard, floorPart(), workspace.Terrain }
	for _, q in workspace:GetPartBoundsInBox(cf, size, op) do
		return q:GetFullName()
	end
	return nil
end

local function walks(parent: Instance, yard: Instance, out: { string }): number
	local n = 0
	for _, w in M.WALKS do
		local mid = (w[3] + w[4]) / 2
		local len = (w[4] - w[3]) * M.S
		local base: CFrame
		if w[2] == "x" then
			base = CFrame.new(at(mid, w[5], 0)) -- local X = east
		else
			base = CFrame.new(at(w[5], mid, 0)) * CFrame.Angles(0, math.pi / 2, 0) -- local X = north
		end
		local hw = w[6] * M.S / 2
		local slope = math.atan2(M.RISE, hw)
		local steel = Enum.Material.Metal
		for _, s in { -1, 1 } do
			-- (one half is 0.12 shorter: at the ridge the two ends would lie in the same plane)
			local roof = part(parent, "WalkRoof", Vector3.new(len - (if s > 0 then 0.12 else 0), 0.25, hw / math.cos(slope)), base * CFrame.new(0, M.EAVE + M.RISE / 2 + 0.125 / math.cos(slope), s * hw / 2) * CFrame.Angles(s * slope, 0, 0), M.ROOF, steel, "YgnSteelPainted")
			roof.CastShadow = true
			part(parent, "WalkFascia", Vector3.new(len + 0.12, 1.2, 0.15), base * CFrame.new(0, M.EAVE - 0.3, s * (hw + 0.14)), M.FASCIA, steel, "YgnSteelPainted")
			n += 2
		end
		for _, a in w[7] do
			for _, s in { -1, 1 } do
				local cf = base * CFrame.new((a - mid) * M.S, M.EAVE / 2 + 0.05, s * (hw - 0.9))
				local hit = blocked(cf, Vector3.new(0.6, M.EAVE - 1.5, 0.6), yard)
				if hit then
					table.insert(out, string.format("left out: a post of the walk %s at %.1f, inside %s", w[1], a, hit))
				else
					local post = part(parent, "WalkPost", Vector3.new(0.4, M.EAVE + 0.1, 0.4), cf, M.POST, steel, nil)
					post.CanCollide = true
					n += 1
				end
			end
		end
	end
	return n
end

-- the tree meshes: the three broadleaf shapes of 24 Dec (no flame trees: none seen in the photos)
local function treeKit(): { { part: MeshPart, turn: CFrame } }
	local kit = {}
	local yk = ReplicatedStorage:FindFirstChild("YgnKit")
	local tp = yk and yk:FindFirstChild("Templates")
	for _, name in { "OKA_ot1", "OKA_ot1v2", "OKA_ot1v3" } do
		local q = tp and tp:FindFirstChild(name)
		if q and q:IsA("MeshPart") then
			local r = q:GetAttribute("R")
			table.insert(kit, { part = q, turn = if typeof(r) == "CFrame" then r.Rotation else CFrame.identity })
		end
	end
	if #kit == 0 then
		local green = ServerStorage:FindFirstChild("GreenEdgeKit")
		local bank = green and green:FindFirstChild("BANKTREE")
		local q = bank and bank:FindFirstChild("Tree", true)
		if q and q:IsA("MeshPart") then
			table.insert(kit, { part = q, turn = q.CFrame.Rotation })
		end
	end
	return kit
end

local function tree(parent: Instance, kit, i: number, x: number, y: number, crown: number, foot: number)
	local t = kit[(i - 1) % #kit + 1]
	local q = t.part:Clone()
	local s = q.Size
	local k = crown * M.S / ((s.X + s.Z) / 2)
	q.Name = "Tree"
	q.Anchored = true
	q.CanCollide = false
	q.CanTouch = false
	q.CanQuery = false
	q.CastShadow = crown >= 9
	q.Size = s * k
	-- (a little into the ground, so no gap shows under the roots)
	q.CFrame = CFrame.new(M.X0 + M.S * x, foot + s.Y * k / 2 - 0.15, M.Z0 - M.S * y) * CFrame.Angles(0, i * 2.4, 0) * t.turn
	q.Parent = parent
end

local function trees(parent: Instance, yard: Instance, out: { string }): number
	local kit = treeKit()
	if #kit == 0 then
		table.insert(out, "MISSING: no tree mesh (YgnKit.Templates.OKA_ot1 or GreenEdgeKit.BANKTREE): the trees are left out")
		return 0
	end
	local n = 0
	for i, t in M.TREES do
		local hit = blocked(CFrame.new(at(t[1], t[2], 4)), Vector3.new(2, 5, 2), yard)
		if hit then
			table.insert(out, string.format("left out: the tree at (%.1f, %.1f), inside %s", t[1], t[2], hit))
		else
			tree(parent, kit, i, t[1], t[2], t[3], M.FLOOR)
			n += 1
		end
	end
	-- the street row stands on whatever ground is there
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { yard }
	for i, x in M.STREET.x do
		local top = at(x, M.STREET.y, 30)
		local hit = workspace:Raycast(top, Vector3.new(0, -60, 0), rp)
		if hit and math.abs(hit.Position.Y - M.FLOOR) < 4 then
			tree(parent, kit, i + 1, x, M.STREET.y, M.STREET.crown, hit.Position.Y)
			n += 1
		else
			table.insert(out, string.format("left out: the street tree at x %.1f (%s)", x, if hit then hit.Instance:GetFullName() .. " at height " .. math.floor(hit.Position.Y) else "no ground"))
		end
	end
	return n
end

local function lamps(parent: Instance, yard: Instance, out: { string }): (number, number)
	local yk = ReplicatedStorage:FindFirstChild("YgnKit")
	local tp = yk and yk:FindFirstChild("Templates")
	local kit = {}
	for _, q in if tp then tp:GetChildren() else {} do
		if q:IsA("BasePart") and string.match(q.Name, "^%u+_lamp2$") and typeof(q:GetAttribute("C")) == "Vector3" then
			table.insert(kit, q)
		end
	end
	if #kit == 0 then
		table.insert(out, "MISSING: no twin lamp in YgnKit.Templates (SMT_lamp2 ...): the lamps are left out")
		return 0, 0
	end
	local n, parts = 0, 0
	for _, l in M.LAMPS do
		local cf = CFrame.new(at(l[1], l[2], 0))
		local hit = blocked(cf * CFrame.new(0, 5, 0), Vector3.new(2, 8, 2), yard)
		if hit then
			table.insert(out, string.format("left out: the lamp at (%.1f, %.1f), inside %s", l[1], l[2], hit))
			continue
		end
		local m = Instance.new("Model")
		m.Name = "YardLamp"
		for _, tpl in kit do
			local q = tpl:Clone() -- (keeps the kit's tags: WorldFx lights it at night)
			q.Anchored = true
			q.CFrame = cf * CFrame.new(tpl:GetAttribute("C"))
			q.Parent = m
			parts += 1
		end
		m.Parent = parent
		n += 1
	end
	return n, parts
end

function M.build(): string
	assert(not RunService:IsRunning(), "BotataungYard: run this in Edit, not in Play")
	local lm = landmark()
	local floor = floorPart()
	local out = {}
	local old = lm:FindFirstChild(M.NAME)
	if old then
		old:Destroy()
	end
	-- 1. the floor
	local was = floor.Color
	if floor:GetAttribute("Before26DecColor") == nil then
		floor:SetAttribute("Before26DecColor", floor.Color)
		floor:SetAttribute("Before26DecMaterial", floor.Material.Name)
		floor:SetAttribute("Before26DecVariant", floor.MaterialVariant)
		floor:SetAttribute("Before26DecReflectance", floor.Reflectance)
	end
	floor.Material = Enum.Material.Marble
	floor.MaterialVariant = "YgnMarbleWhite"
	floor.Reflectance = 0
	floor.Color = M.TILE
	table.insert(out, string.format("floor %s: colour %s -> %s", M.FLOOR_PART, text(was), text(M.TILE)))
	-- 2. the yard
	local yard = Instance.new("Model")
	yard.Name = M.NAME
	yard:SetAttribute("From", "BotataungYard 26Dec")
	yard.Parent = lm
	local function folder(name: string): Folder
		local f = Instance.new("Folder")
		f.Name = name
		f.Parent = yard
		return f
	end
	local g = ground(folder("Ground"))
	local l = lines(folder("Inlay"))
	local w = walks(folder("Walks"), yard, out)
	local t = trees(folder("Trees"), yard, out)
	local nl, pl = lamps(folder("Lamps"), yard, out)
	table.insert(out, string.format("new parts: %d ground + %d inlay lines + %d covered walks + %d trees + %d in %d lamps = %d", g, l, w, t, pl, nl, g + l + w + t + pl))
	if lm:IsA("Model") and lm.ModelStreamingMode == Enum.ModelStreamingMode.Persistent then
		table.insert(out, "note: Landmarks.Botataung is Persistent, so every phone keeps this yard loaded from anywhere. Move Yard26Dec next to it (Landmarks) if that is not wanted.")
	end
	return "BotataungYard: built\n" .. table.concat(out, "\n")
end

function M.undo(): string
	assert(not RunService:IsRunning(), "BotataungYard: run this in Edit, not in Play")
	local lm = landmark()
	local out = {}
	local old = lm:FindFirstChild(M.NAME)
	if old then
		table.insert(out, string.format("%s deleted (%d things)", M.NAME, #old:GetDescendants()))
		old:Destroy()
	else
		table.insert(out, "no " .. M.NAME .. " there")
	end
	local floor = floorPart()
	local c = floor:GetAttribute("Before26DecColor")
	if c then
		floor.Material = (Enum.Material :: any)[floor:GetAttribute("Before26DecMaterial")]
		floor.MaterialVariant = floor:GetAttribute("Before26DecVariant")
		floor.Reflectance = floor:GetAttribute("Before26DecReflectance")
		floor.Color = c
		for _, a in { "Color", "Material", "Variant", "Reflectance" } do
			floor:SetAttribute("Before26Dec" .. a, nil)
		end
		table.insert(out, "the floor has its old look again")
	end
	return "BotataungYard: undo\n" .. table.concat(out, "\n")
end

function M.report(): string
	local floor = floorPart()
	local yard = landmark():FindFirstChild(M.NAME)
	local n = 0
	for _, d in if yard then yard:GetDescendants() else {} do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return string.format("BotataungYard: floor %s %s %s colour %s; yard %s", floor.Name, floor.Material.Name, floor.MaterialVariant, text(floor.Color), if yard then n .. " parts" else "not built")
end

local RUN = "build" -- "build" | "undo" | "report"
local said = M[RUN]()
print(said)
return said
