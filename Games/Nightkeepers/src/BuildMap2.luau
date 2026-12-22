-- NIGHTKEEPERS BuildMap2: the free-roam map (see ROAM.md). Re-runnable Edit-mode builder, never run in a live server.
-- RUN.parent = workspace replaces Workspace.Map and SpawnLocation. Any other folder + origin = a preview that touches nothing else.
-- Returns { summary = string, blocks = "Config.Blocks = {...}" }. It does NOT set Lighting: wanted numbers are at the bottom.
local RUN = { parent = workspace, origin = Vector3.new(0, 0, 0) }

local V, C, A, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local PI, rad = math.pi, math.rad
local MAT, N = Enum.Material, Enum.NormalId
local LIVE = RUN.parent == workspace
local HOME = C(RUN.origin)

-- numbers from ROAM.md; Config wins as soon as it carries the free-roam values (it has Bushes then)
local M: any = {
	PathWidth = 12,
	Path = { V(-100, 0, -30), V(-40, 0, -30), V(-40, 0, 30), V(5, 0, 30), V(5, 0, -35), V(50, 0, -35), V(50, 0, 15), V(85, 0, 15) },
	Trees = { V(-70, 0, -58), V(-18, 0, -2), V(-62, 0, 48), V(28, 0, -4), V(28, 0, 48) },
	Bushes = {
		V(-80, 0, -14), V(-58, 0, -10), V(-24, 0, -40), V(-20, 0, 16), V(-10, 0, 44),
		V(18, 0, 18), V(20, 0, -22), V(34, 0, -50), V(64, 0, -14), V(36, 0, 28),
	},
	Spawn = V(-25, 3, -30),
}
local BX, BZ = 100, 70
do
	local nk = game:GetService("ReplicatedStorage"):FindFirstChild("NK")
	local src = nk and nk:FindFirstChild("Config")
	if src then
		local copy = src:Clone()
		local ok, cfg = pcall(require, copy)
		if ok and type(cfg) == "table" and cfg.Bushes and #cfg.Trees == 5 then
			for k in M do M[k] = cfg[k] or M[k] end
		end
		copy:Destroy()
	end
end
local HALF = M.PathWidth / 2
local rng = Random.new(11)

local old = RUN.parent:FindFirstChild("Map")
if old then old:Destroy() end
local Map = Instance.new("Folder")
Map.Name = "Map"
local function folder(name: string, parent: Instance?): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent or Map
	return f
end
local Trees, Bushes, Bounds, Decor = folder("Trees"), folder("Bushes"), folder("Bounds"), folder("Decor")
local Ground, Road, Forest, Motel, Woods, Toaster, Props =
	folder("Ground", Decor), folder("Road", Decor), folder("Forest", Decor), folder("Motel", Decor), folder("Woods", Decor), folder("Toaster", Decor), folder("Props", Decor)
local Blocks: { { number } } = {}
local function block(x: number, z: number, r: number) table.insert(Blocks, { x, z, r }) end

------------------------------------------------------------------ helpers. o: solid, shadow, mat, tr, shape, class, refl
local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, o: any?): any
	o = o or {}
	local p: any = Instance.new(o.class or "Part")
	p.Name, p.Anchored = name, true
	p.CanCollide, p.CanQuery, p.CanTouch = o.solid == true, o.solid == true, false
	p.CastShadow = o.shadow == true
	p.Material, p.Color, p.Transparency, p.Reflectance = o.mat or MAT.SmoothPlastic, color, o.tr or 0, o.refl or 0
	if o.shape then p.Shape = o.shape end
	p.Size = size
	p.CFrame = HOME * cf
	p.Parent = parent
	return p
end
local NEON = MAT.Neon
local function ball(parent, name, size, cf, color, o) -- any ellipsoid
	local p = part(parent, name, size, cf, color, o)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	return p
end
local function orb(parent, name, d, cf, color, o) -- true ball, keeps its material (leaves)
	o = o or {}
	o.shape = Enum.PartType.Ball
	return part(parent, name, V(d, d, d), cf, color, o)
end
local function cyl(parent, name, h, d, cf, color, o) -- upright cylinder
	o = o or {}
	o.shape = Enum.PartType.Cylinder
	return part(parent, name, V(h, d, d), cf * A(0, 0, PI / 2), color, o)
end
local function disc(name, d, x, z, top, color, mat) return cyl(Ground, name, 0.4, d, C(x, top - 0.2, z), color, { mat = mat }) end
local function rod(parent, name, a: Vector3, b: Vector3, d, color, o) -- cylinder between two points
	o = o or {}
	o.shape = Enum.PartType.Cylinder
	return part(parent, name, V((b - a).Magnitude, d, d), CFrame.lookAt((a + b) / 2, b) * A(0, PI / 2, 0), color, o)
end
local lights = 0
local function light(p, color, bright, range, shadows)
	local l = Instance.new("PointLight")
	l.Color, l.Brightness, l.Range, l.Shadows = color, bright, range, shadows == true
	l.Parent = p
	lights += 1
end
local function label(p, face, text, color, pps, glow)
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, pps or 30
	g.LightInfluence, g.Brightness = 0, glow or 1
	g.Parent = p
	local t = Instance.new("TextLabel")
	t.Size, t.Position = UDim2.fromScale(0.92, 0.92), UDim2.fromScale(0.04, 0.04)
	t.BackgroundTransparency, t.TextScaled, t.Text, t.TextColor3, t.Font = 1, true, text, color, Enum.Font.FredokaOne
	t.Parent = g
end
local function both(p, text, color, pps, glow)
	label(p, N.Front, text, color, pps, glow)
	label(p, N.Back, text, color, pps, glow)
end
local function model(name: string, parent: Instance): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

------------------------------------------------------------------ keep-clear tests for scattered things
local function toSeg(p: Vector3, a: Vector3, b: Vector3): number
	local ab = b - a
	return (a + ab * math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1) - p).Magnitude
end
local function toRoad(p: Vector3): number
	local best = 1e9
	for i = 1, #M.Path - 1 do best = math.min(best, toSeg(p, M.Path[i], M.Path[i + 1])) end
	return best
end
local S0 = V(M.Spawn.X, 0, M.Spawn.Z)
local keep = { { S0, 7 } }
for _, p in M.Trees do table.insert(keep, { p, 9 }) end
for _, p in M.Bushes do table.insert(keep, { p, 5 }) end
for _, k in { { -29.5, 6, 4.5 }, { 8, -50, 12 }, { -6, -50, 8 }, { 22, -50, 8 } } do table.insert(keep, { V(k[1], 0, k[2]), k[3] }) end -- puddle, kitchen floor
local function clear(x: number, z: number, r: number, big: boolean?): boolean
	local p = V(x, 0, z)
	if toRoad(p) < HALF + 2 + r then return false end
	for _, k in keep do
		if (p - k[1]).Magnitude < k[2] + r then return false end
	end
	for _, b in Blocks do
		if (p - V(b[1], 0, b[2])).Magnitude < b[3] + r then return false end
	end
	if big then -- nothing solid on the running lines from spawn to a shaking tree or bush
		for _, t in M.Trees do
			if toSeg(p, S0, t) < r + 4 then return false end
			local near, best = t, 1e9 -- and nothing between a hide tree and the road
			for i = 1, #M.Path - 1 do
				local a, ab = M.Path[i], M.Path[i + 1] - M.Path[i]
				local q = a + ab * math.clamp((t - a):Dot(ab) / ab:Dot(ab), 0, 1)
				if (q - t).Magnitude < best then near, best = q, (q - t).Magnitude end
			end
			if toSeg(p, t, near) < r + 9 then return false end
		end
		for _, t in M.Bushes do if toSeg(p, S0, t) < r + 3 then return false end end
	end
	return true
end

------------------------------------------------------------------ carved shapes (unions made here, no uploads)
local shop = folder("NKBuildTmp", RUN.parent)
local FAR = V(0, -300, 0) -- workbench under the map
local function raw(class: string, size: Vector3, cf: CFrame, shape: any?): any
	local p: any = Instance.new(class)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	if shape then p.Shape = shape end
	p.Size, p.CFrame = size, HOME * C(FAR) * cf
	p.Parent = shop
	return p
end
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball
local function carve(op: string, first: any, rest: { any }, exact: boolean?): any
	local fid = exact and Enum.CollisionFidelity.PreciseConvexDecomposition or Enum.CollisionFidelity.Box
	local u: any
	if op == "sub" then u = first:SubtractAsync(rest, fid)
	elseif op == "and" then u = first:IntersectAsync(rest, fid)
	else u = first:UnionAsync(rest, fid) end
	u.UsePartColor, u.Anchored = true, true
	u.CanCollide, u.CanQuery, u.CanTouch, u.CastShadow = false, false, false, false
	u.Material = MAT.SmoothPlastic
	task.wait()
	return u
end
local function put(u: any, parent: Instance, name: string, cf: CFrame, color: Color3, scale: any?, o: any?): any
	o = o or {}
	local c = u:Clone()
	c.Name, c.Color, c.Material = name, color, o.mat or c.Material
	if scale then c.Size = if typeof(scale) == "Vector3" then scale else c.Size * scale end
	c.CanCollide, c.CanQuery, c.CastShadow = o.solid == true, o.solid == true, o.shadow == true
	c.CFrame = HOME * cf
	c.Parent = parent
	return c
end
-- a union keeps the axes of its first piece (a cylinder on its side), so flat shapes are turned back here. size = width, height, thickness
local function flat(u: any, parent: Instance, name: string, cf: CFrame, color: Color3, size: Vector3, o: any?): any
	return put(u, parent, name, cf * A(0, PI / 2, 0), color, V(size.Z, size.Y, size.X), o)
end
local function dim(u: any, s: number, thick: number): Vector3 return V(u.Size.Z * s, u.Size.Y * s, thick) end
local function pyramid(list, size: number, h: number, y: number, yaw: number)
	for k = 0, 3 do
		table.insert(list, raw("CornerWedgePart", V(size / 2, h, size / 2), C(0, y + h / 2, 0) * A(0, yaw + k * PI / 2, 0) * C(-size / 4, 0, size / 4)))
	end
end
local function joined(list, exact: boolean?) return carve("add", table.remove(list, 1), list, exact) end
-- flat shapes lie in the XY plane, Z is their thickness (1)
local function face(d: number, x: number, y: number, t: number?) return raw("Part", V(t or 1, d, d), C(x, y, 0) * A(0, PI / 2, 0), CYL) end
local function tri(list, base: number, h: number, cf: CFrame) -- isosceles triangle, base centre at cf, tip along +Y
	for _, s in { -1, 1 } do
		table.insert(list, raw("WedgePart", V(1, h, base / 2), cf * C(s * base / 4, h / 2, 0) * A(0, -s * PI / 2, 0)))
	end
end
local U: any = {}
U.moon = carve("sub", face(5, 0, 0), { face(4.3, 1.5, 0.5, 3) })
U.leaf = carve("and", face(6.4, 1.9, 0), { face(6.4, -1.9, 0, 3) })
do
	local l = { face(2.4, 0, 0) }
	for k = 0, 4 do tri(l, 1.75, 1.9, A(0, 0, k * PI * 0.4) * C(0, 0.9, 0)) end
	U.star = joined(l)
	l = { face(3.6, 0, 0) }
	tri(l, 3.2, 3.4, C(0, 0.85, 0))
	U.drop = joined(l)
	U.mush = carve("sub", face(4.8, 0, 0), { raw("Part", V(6, 3, 3), C(0, -1.5, 0)) })
	U.dome = carve("sub", raw("Part", V(12, 12, 12), C(0, 0, 0), BALL), { raw("Part", V(14, 7, 14), C(0, -3.5, 0)) }, true)
	l = {}
	pyramid(l, 9, 6, 0, 0.35)
	pyramid(l, 7.4, 5.4, 3.2, 0.95)
	pyramid(l, 5.4, 5.6, 6.4, 1.55)
	U.pine1 = joined(l)
	l = {}
	pyramid(l, 7, 7, 0, 0.7)
	pyramid(l, 5.6, 6, 4, 1.2)
	pyramid(l, 4, 6.4, 7.6, 1.9)
	U.pine2 = joined(l)
	l = {}
	pyramid(l, 0.7, 1.7, 0, 0.3)
	for k = 0, 2 do
		local from = #l + 1
		pyramid(l, 0.55, 1.2, 0, 0)
		local base = HOME * C(FAR)
		for i = from, #l do l[i].CFrame = base * A(0, k * 2.1, 0) * C(0.4, 0, 0) * A(0, 0, -0.35) * base:ToObjectSpace(l[i].CFrame) end
	end
	U.tuft = joined(l)
	l = {}
	for k = 0, 2 do table.insert(l, raw("Part", V(2, 1.3 - k * 0.1, 1.7), A(0.25 * k, k * 0.75, 0.3 * k))) end
	U.rock = joined(l, true)
	l = {}
	pyramid(l, 10, 5, 0, 0)
	U.roof = joined(l)
	U.pool = carve("sub", raw("Part", V(2.4, 13, 13), A(0, 0, PI / 2), CYL), { raw("Part", V(4, 11, 11), A(0, 0, PI / 2), CYL) }, true)
	U.log = carve("sub", raw("Part", V(15, 9, 9), C(0, 0, 0), CYL), { raw("Part", V(17, 7.2, 7.2), C(0, 0, 0), CYL) }, true)
end

------------------------------------------------------------------ ground: bright moonlit grass, a different floor in each area
local GRASS = RGB(94, 160, 118)
part(Ground, "Grass", V(520, 4, 420), C(0, -2, 0), GRASS, { solid = true, mat = MAT.Grass })
for i, t in {
	{ -80, 2, 62, 0 }, { -72, 50, 56, 0 }, { -78, -62, 58, 0 }, { -52, -56, 30, 0 }, { -58, 26, 30, 0 }, -- woods: mossy, bluer
	{ -20, -8, 34, 1 }, { -14, 12, 24, 1 }, { 28, 6, 36, 1 }, { 24, -14, 26, 1 }, { -8, 54, 40, 1 }, { 30, 52, 36, 1 }, -- fields: lighter
	{ 76, -42, 44, 0 },
} do
	disc("Tone", t[3], t[1], t[2], 0.012 + i * 0.004, t[4] == 0 and RGB(76, 138, 120) or RGB(108, 176, 122), MAT.Grass)
end

------------------------------------------------------------------ road: round corners, cream arrows pointing at the motel
local ROAD, EDGE, CREAM = RGB(166, 154, 168), RGB(104, 94, 122), RGB(240, 218, 156)
local segs, total = {}, 0
for i = 1, #M.Path - 1 do
	local a, b = M.Path[i], M.Path[i + 1]
	table.insert(segs, { a = a, dir = (b - a).Unit, from = total, len = (b - a).Magnitude })
	total += (b - a).Magnitude
end
local function strip(name, width, top, color, mat)
	for i, s in segs do
		local a = i == 1 and s.a - s.dir * 40 or s.a -- comes out of the dark forest
		local b = s.a + s.dir * (s.len + (i == #segs and 0.6 or 0))
		local mid = (a + b) / 2
		local y = top - 0.2 + (i % 2) * 0.012
		part(Road, name, V(width, 0.4, (b - a).Magnitude), CFrame.lookAt(mid + V(0, y, 0), mid + V(0, y, 0) + s.dir), color, { mat = mat })
		if i > 1 then cyl(Road, name .. "Corner", 0.4, width, C(s.a.X, top - 0.206, s.a.Z), color, { mat = mat }) end
	end
end
strip("Edge", M.PathWidth + 2, 0.09, EDGE)
strip("Road", M.PathWidth, 0.15, ROAD, MAT.Concrete)
for _, s in segs do
	local n = math.floor((s.len - 14) / 8)
	for k = 0, n do
		local d = s.len / 2 + (k - n / 2) * 8
		local cf = CFrame.lookAt(s.a + s.dir * d + V(0, 0.15, 0), s.a + s.dir * (d + 1) + V(0, 0.15, 0))
		if k % 2 == 0 then
			for _, sx in { -1, 1 } do part(Road, "Arrow", V(0.9, 0.1, 3.8), cf * C(sx * 1.2, sx * 0.004, 0) * A(0, sx * PI / 4, 0), CREAM) end
		else
			part(Road, "Dash", V(0.7, 0.1, 2.6), cf, CREAM)
		end
	end
end

------------------------------------------------------------------ carved wooden signs
local WOOD, WOOD2, WOOD3 = RGB(150, 112, 88), RGB(110, 80, 78), RGB(206, 164, 118)
local function shape(kind: string, parent: Instance, cf: CFrame, color: Color3, s: number) -- goes through the board, so it reads from both sides
	if kind == "Moon" then flat(U.moon, parent, kind, cf * A(0, 0, 0.3), color, dim(U.moon, s * 1.1, 1.3))
	elseif kind == "Leaf" then
		flat(U.leaf, parent, kind, cf * A(0, 0, -0.6), color, dim(U.leaf, s * 1.1, 1.3))
		part(parent, "Vein", V(0.3, 6 * s, 1.5), cf * A(0, 0, -0.6) * C(0, -0.5 * s, 0), WOOD2)
	elseif kind == "Star" then flat(U.star, parent, kind, cf, color, dim(U.star, s, 1.3))
	elseif kind == "Drop" then
		flat(U.drop, parent, kind, cf, color, dim(U.drop, s, 1.3))
		ball(parent, "Shine", V(0.7, 1.3, 1.6), cf * C(-0.8 * s, -0.8 * s, 0) * A(0, 0, -0.4), RGB(206, 236, 250))
	else
		flat(U.mush, parent, kind, cf * C(0, 1 * s, 0), color, dim(U.mush, s, 1.3))
		part(parent, "Stem", V(1.5 * s, 2 * s, 1.3), cf * C(0, -1.1 * s, 0), RGB(250, 232, 204))
		for _, d in { { -1.2, 0.8 }, { 0.2, 1.5 }, { 1.3, 0.7 } } do ball(parent, "Dot", V(0.8, 0.8, 1.6), cf * C(d[1] * s, d[2] * s, 0), RGB(250, 232, 204)) end
	end
end
local function treeSign(m: Model, kind: string, color: Color3, at: Vector3, toward: Vector3, lean: number)
	local cf = CFrame.lookAt(at, at + toward) * A(0, 0, lean)
	for _, x in { -2.9, 2.9 } do part(m, "SignPost", V(0.9, 9.4, 0.8), cf * C(x, 4.2, 0.1), WOOD2, { mat = MAT.Wood }) end
	for k, x in { -2.35, 0, 2.35 } do -- three planks of different height look cut by hand
		part(m, "SignPlank", V(2.3, 7 + (k % 2) * 0.8, 0.7), cf * C(x, 6, 0) * A(0, 0, (k - 2) * 0.025), k == 2 and WOOD3 or RGB(194, 150, 106), { mat = MAT.Wood })
	end
	for _, y in { 2.7, 9.6 } do part(m, "SignRim", V(8.2, 0.6, 1), cf * C(0, y, 0) * A(0, 0, lean), WOOD2, { mat = MAT.Wood }) end
	shape(kind, m, cf * C(0, 6.1, 0), color, 1.12)
end

------------------------------------------------------------------ the five hide trees
local LEAFY = { mat = MAT.LeafyGrass, shadow = true }
local LOOK = {
	{ "Moon", RGB(168, 104, 236), RGB(202, 150, 250), RGB(112, 84, 122), V(0.5, 0, 1), V(9, 0, 6) },
	{ "Leaf", RGB(246, 134, 52), RGB(255, 178, 84), RGB(140, 92, 76), V(-1, 0, -0.5), V(-7, 0, 6) },
	{ "Star", RGB(238, 92, 160), RGB(255, 148, 196), RGB(126, 82, 104), V(0.8, 0, -0.7), V(9, 0, -4) },
	{ "Drop", RGB(64, 156, 240), RGB(126, 204, 255), RGB(94, 98, 128), V(-0.8, 0, -0.6), V(-9, 0, -7) },
	{ "Mushroom", RGB(232, 62, 70), RGB(255, 236, 208), RGB(236, 216, 196), V(-0.5, 0, -1), V(-8, 0, -6) },
}
for i, pos in M.Trees do
	local L = LOOK[i]
	local kind, c1, c2, bark = L[1], L[2], L[3], L[4]
	local m = model(tostring(i), Trees)
	local leaves = model("Leaves", m)
	local th = kind == "Mushroom" and 13 or 12
	local trunk = cyl(m, "Trunk", th, kind == "Mushroom" and 7 or 5.4, C(pos + V(0, th / 2, 0)), bark, { solid = true, shadow = true, mat = kind ~= "Mushroom" and MAT.Wood or nil })
	trunk.PivotOffset = trunk.CFrame:ToObjectSpace(HOME * C(pos))
	m.PrimaryPart = trunk
	for k = 0, 5 do
		local a = k * PI / 3 + i
		local dir = V(math.cos(a), 0, math.sin(a))
		local at = pos + dir * (kind == "Mushroom" and 4.3 or 3.5) + V(0, 1.3, 0)
		part(m, "Root", V(1.7, 2.6, 3.2), CFrame.lookAt(at, at + dir) * A(0, PI, 0), bark:Lerp(RGB(60, 44, 70), 0.25), { class = "WedgePart" })
	end
	local face0 = CFrame.lookAt(pos, pos + L[5].Unit) -- -Z looks at the people
	local front = kind == "Mushroom" and -3.2 or -2.5
	ball(m, "HollowRim", V(3.2, 3.9, 1), face0 * C(0, 5, front), bark:Lerp(RGB(60, 44, 70), 0.35))
	ball(m, "Hollow", V(2.4, 3, 1), face0 * C(0, 5, front - 0.18), RGB(38, 24, 48))
	if kind == "Moon" then -- a crown that IS a crescent
		for k = 0, 8 do
			local a, s = rad(62 + k * 29.5), 5 + 6 * math.sin(PI * k / 8)
			orb(leaves, "Crown", s, face0 * C(math.cos(a) * 8, 19.5 + math.sin(a) * 8, (k % 2) * 0.7), k % 2 == 0 and c1 or c2, LEAFY)
		end
	elseif kind == "Leaf" then -- wide layered umbrella
		for k, b in { { 0, 15.6, 0, 18.5, 6 }, { -3, 19, 1, 15, 5.5 }, { 3.6, 20.4, -1.6, 13, 5 }, { 0.5, 23.6, 0, 10.5, 5.5 } } do
			ball(leaves, "Crown", V(b[4], b[5], b[4]), face0 * C(b[1], b[2], b[3]), k % 2 == 1 and c1 or c2, { shadow = true })
		end
		for k = 1, 7 do -- leaves on the grass
			local a = k * 0.9
			flat(U.leaf, m, "Fallen", C(pos + V(math.cos(a) * (6 + k % 3 * 2), 0.12, math.sin(a) * (6 + k % 3 * 2))) * A(PI / 2, 0, a * 3), k % 2 == 0 and c1 or c2, V(1, 2, 0.12))
		end
		for k = 1, 9 do -- big leaves hang from the rim
			local a = k * PI / 4.5
			flat(U.leaf, leaves, "Hanging", C(pos + V(0, 14.8 - k % 3 * 0.5, 0)) * A(0, a, 0) * C(0, 0, 8.4) * A(-0.25, 0, (k % 3 - 1) * 0.3), k % 2 == 0 and c1 or c2, V(2.6, 4.4, 0.4))
		end
	elseif kind == "Star" then -- stacked eight-point stars
		for k, b in { { 12, 22 }, { 15.8, 18 }, { 19.4, 14 }, { 22.8, 10 }, { 25.8, 6 } } do
			for q = 0, 1 do
				flat(U.star, leaves, "Crown", C(pos + V(0, b[1] - q * 1.5, 0)) * A(0, q * PI / 5 + k * PI / 5, 0) * A(PI / 2, 0, 0), q == 0 and c2 or c1, V(b[2], b[2], 2.2 - q * 0.2), { shadow = true })
			end
		end
		flat(U.star, leaves, "TopStar", face0 * C(0, 29.6, 0), RGB(255, 206, 80), dim(U.star, 1.05, 1.2), { mat = NEON })
	elseif kind == "Drop" then -- weeping: long hanging drops
		orb(leaves, "Crown", 15, C(pos + V(0, 17.5, 0)), c1, { shadow = true })
		ball(leaves, "Crown", V(9, 6, 9), C(pos + V(1, 24.4, 0)), c2, { shadow = true })
		for k = 0, 11 do
			local a = k * PI / 6
			local r, len = 7.6 + (k % 2) * 1.6, 11 - (k % 3) * 1.8
			ball(leaves, "Strand", V(4, len, 4), C(pos + V(math.cos(a) * r, 17.6 - len / 2 + 1, math.sin(a) * r)), k % 2 == 0 and c1 or c2)
		end
	else -- one giant toadstool
		cyl(leaves, "Gills", 1.2, 21, C(pos + V(0, 12.6, 0)), RGB(250, 214, 190))
		put(U.dome, leaves, "Cap", C(pos + V(0, 18.9, 0)), c1, V(25, 12, 25), { shadow = true, solid = true })
		cyl(leaves, "Skirt", 1, 10, C(pos + V(0, 10.4, 0)), RGB(255, 246, 230))
		for _, d in { { 0, 0, 5.5 }, { 0.6, 0.95, 4.4 }, { 1.9, 0.8, 3.6 }, { 3, 1.05, 4.6 }, { 4.1, 0.75, 3.8 }, { 5.2, 1.1, 4.4 } } do
			local n = V(math.sin(d[2]) * math.cos(d[1]), math.cos(d[2]), math.sin(d[2]) * math.sin(d[1]))
			local at = pos + V(0, 12.9, 0) + V(n.X * 12.4, n.Y * 11.9, n.Z * 12.4)
			ball(leaves, "Spot", V(d[3], d[3], 0.9), CFrame.lookAt(at, at + n), c2)
		end
	end
	leaves.WorldPivot = HOME * C(pos)
	treeSign(m, kind, c1, pos + L[6], L[5].Unit, (i % 2 == 0 and 1 or -1) * 0.03)
	block(pos.X, pos.Z, 6.5)
	block(pos.X + L[6].X, pos.Z + L[6].Z, 4)
end

------------------------------------------------------------------ ten sneak bushes: lime, round, two leaf ears, a dark way in, one flower colour each
local FLOWER = {
	RGB(255, 120, 180), RGB(255, 214, 84), RGB(150, 214, 255), RGB(255, 150, 80), RGB(214, 150, 255),
	RGB(255, 250, 230), RGB(255, 96, 110), RGB(255, 176, 210), RGB(130, 240, 226), RGB(255, 232, 130),
}
for i, pos in M.Bushes do
	local m = model(tostring(i), Bushes)
	local near, best = V(0, 0, 1), 1e9
	for _, s in segs do -- the opening looks at the road
		local q = s.a + s.dir * math.clamp((pos - s.a):Dot(s.dir), 0, s.len)
		if (q - pos).Magnitude < best then near, best = q, (q - pos).Magnitude end
	end
	local f = CFrame.lookAt(pos, near)
	local core = ball(m, "Core", V(5.6, 4, 4.6), f * C(0, 1.7, 0.4), RGB(34, 58, 52))
	core.CanQuery = true
	core.PivotOffset = core.CFrame:ToObjectSpace(HOME * f)
	m.PrimaryPart = core
	ball(m, "Gap", V(2.6, 2.4, 1.6), f * C(0, 0.8, -1.25), RGB(26, 32, 46))
	local leaves = model("Leaves", m)
	local g1, g2 = RGB(176, 255, 92), RGB(212, 255, 126)
	for k, b in { { 0, 3.3, 0.7, 5.4 }, { -2.8, 1.8, 0.2, 4.4 }, { 2.8, 1.9, 0.3, 4.2 }, { -1.5, 1.9, 2.4, 4.2 }, { 1.7, 1.7, 2.3, 4 } } do
		orb(leaves, "Leaf", b[4], f * C(b[1], b[2], b[3]), k % 2 == 1 and g1 or g2, { mat = MAT.LeafyGrass })
	end
	for _, sx in { -1, 1 } do orb(leaves, "Fringe", 2.6, f * C(sx, 3.2, -1.5), g2, { mat = MAT.LeafyGrass }) end
	for _, sx in { -1, 1 } do flat(U.leaf, leaves, "Ear", f * C(sx * 1.25, 6.6, 0.5) * A(0, 0, -sx * (0.25 + i % 3 * 0.1)), RGB(186, 240, 104), V(1.7, 3.4, 0.5)) end
	for _, b in { { -2.6, 3.6, -1.1 }, { 2.3, 3.4, -1.5 }, { 0.4, 5.6, -0.9 }, { 3.9, 2.3, -1.2 }, { -4, 1.8, -1.4 } } do
		ball(leaves, "Flower", V(0.95, 0.95, 0.95), f * C(b[1], b[2], b[3]), FLOWER[i])
	end
	leaves.WorldPivot = HOME * f
	block(pos.X, pos.Z, 5)
end

------------------------------------------------------------------ AREA 1: the motel
local PINK, WARM, NAVY = RGB(255, 84, 156), RGB(255, 204, 128), RGB(54, 38, 88)
local WALL, TEAL, PURPLE, ROOFC = RGB(232, 178, 154), RGB(66, 146, 150), RGB(122, 86, 164), RGB(98, 68, 140)
local last = M.Path[#M.Path]
local FX, DZ = last.X + 1.2, last.Z -- front wall x, door z
local function box(name, x1, x2, y1, y2, z1, z2, color, o)
	return part(Motel, name, V(x2 - x1, y2 - y1, z2 - z1), C((x1 + x2) / 2, (y1 + y2) / 2, (z1 + z2) / 2), color, o)
end
local SOLID, BIG = { solid = true }, { solid = true, shadow = true }
-- reception: tall pointed roof, the door monsters want
box("Office", FX, 99, 0, 13, DZ - 8, DZ + 8, WALL, BIG)
box("OfficeBase", FX - 0.15, 99, 0, 1.6, DZ - 8.1, DZ + 8.1, TEAL)
for _, s in { -1, 1 } do
	part(Motel, "RoofSlab", V(18, 1, 15), C(FX + 4.6, 17.2, DZ + s * 5.7) * A(s * rad(38), 0, 0), PURPLE, BIG)
	part(Motel, "RoofNeon", V(0.5, 0.6, 15.2), C(FX - 4.5, 17.2, DZ + s * 5.75) * A(s * rad(38), 0, 0), PINK, { mat = NEON })
	part(Motel, "Gable", V(1, 7.4, 8.8), C(FX + 0.5, 16.6, DZ + s * 4.4) * A(0, s == 1 and 0 or PI, 0) * A(0, PI, 0), RGB(250, 212, 170), { class = "WedgePart" })
	part(Motel, "Pillar", V(1.1, 13.6, 1.1), C(FX - 3.4, 6.6, DZ + s * 7.6), TEAL, SOLID)
end
flat(U.star, Motel, "GableStar", C(FX - 0.3, 16.4, DZ) * A(0, PI / 2, 0), RGB(255, 206, 80), dim(U.star, 0.85, 1), { mat = NEON })
box("DoorFrame", FX - 0.3, FX + 0.1, 0, 10.4, DZ - 4.2, DZ + 4.2, RGB(206, 66, 92))
local door = part(Map, "Door", V(0.6, 9, 6.4), C(FX - 0.35, 4.5, DZ), RGB(255, 200, 112), { mat = NEON })
door.CanQuery = true
light(door, RGB(255, 190, 110), 1.6, 30, true)
box("DoorPanel", FX - 0.8, FX - 0.6, 0.8, 3.6, DZ - 2.4, DZ + 2.4, RGB(226, 132, 78))
box("DoorBar", FX - 0.85, FX - 0.6, 4.4, 5, DZ - 3.2, DZ + 3.2, RGB(206, 66, 92))
ball(Motel, "Knob", V(0.8, 0.8, 0.8), C(FX - 1, 4.7, DZ + 2.3), RGB(255, 226, 140))
box("Mat", FX - 4.4, FX - 1.2, 0.1, 0.35, DZ - 3, DZ + 3, RGB(190, 70, 96), { mat = MAT.Fabric })
-- rooms: every door and window its own colours
local function room(z, y, n, color, lit, x)
	box("Frame", x - 0.25, x + 0.1, y, y + 7, z - 2, z + 2, RGB(255, 238, 214))
	box("RoomDoor", x - 0.45, x, y, y + 6.5, z - 1.6, z + 1.6, color)
	local num = box("Number", x - 0.6, x - 0.4, y + 4.2, y + 5.8, z - 0.8, z + 0.8, RGB(255, 238, 214))
	label(num, N.Left, tostring(n), RGB(80, 50, 90))
	box("WinFrame", x - 0.25, x + 0.1, y + 2.2, y + 6.6, z + 2.8, z + 6.4, RGB(255, 238, 214))
	box("Window", x - 0.4, x, y + 2.6, y + 6.2, z + 3.2, z + 6, lit and RGB(255, 206, 124) or RGB(64, 78, 128), { mat = lit and NEON or MAT.Glass })
	box("WinBar", x - 0.5, x, y + 2.6, y + 6.2, z + 4.45, z + 4.75, RGB(255, 238, 214))
end
local WX = 88
box("SouthWing", WX, 99, 0, 17.4, DZ + 8, 55, RGB(240, 192, 160), BIG)
box("SouthBase", WX - 0.12, 99.1, 0, 1.4, DZ + 8, 55.1, TEAL)
box("SouthRoof", WX - 5, 99.6, 17.4, 18.6, DZ + 7, 56.4, ROOFC, BIG)
box("SouthNeon", WX - 5.3, WX - 5, 17.7, 18.3, DZ + 7, 56.4, PINK, { mat = NEON })
box("SouthNeonEnd", WX - 5, 99.6, 17.7, 18.3, 56.4, 56.7, PINK, { mat = NEON })
box("Balcony", WX - 4.4, WX, 8, 8.8, DZ + 8, 55, RGB(206, 150, 138), BIG)
for _, y in { 10.2, 11.6 } do box("BalconyRail", WX - 4.4, WX - 4.1, y, y + 0.35, DZ + 8, 55, TEAL) end
for k = 0, 4 do
	local z = DZ + 8.6 + k * 7.8
	box("Post", WX - 4.5, WX - 3.9, 0, 17.4, z - 0.3, z + 0.3, TEAL, SOLID)
end
box("BalconyWall", WX - 4.35, WX - 4.15, 8.8, 11.6, DZ + 8, 55, WALL, { solid = true, tr = 1 })
for k, r in { { 26, 1, RGB(236, 92, 104), true }, { 35.4, 2, RGB(70, 158, 200), false }, { 45, 3, RGB(250, 180, 70), true } } do
	room(r[1], 0, r[2], r[3], r[4], WX)
	room(r[1], 8.8, r[2] + 3, ({ RGB(120, 190, 96), RGB(196, 110, 210), RGB(240, 122, 150) })[k], k ~= 3, WX)
end
for _, s in { -0.7, 0.7 } do -- somebody is awake in room 5
	ball(Motel, "Peeker", V(0.3, 1.1, 1), C(WX - 0.55, 13.2, 40 + s), RGB(255, 250, 230))
	ball(Motel, "Pupil", V(0.3, 0.55, 0.5), C(WX - 0.72, 13, 40.1 + s), RGB(40, 26, 50))
end
for k = 0, 7 do box("Step", WX - 4.4, WX - 0.4, k * 1.1, (k + 1) * 1.1, 65 - (k + 1) * 1.25, 65 - k * 1.25, k % 2 == 0 and RGB(206, 150, 138) or RGB(190, 134, 128), SOLID) end
box("NorthWing", WX, 99, 0, 9.4, DZ - 30, DZ - 8, RGB(240, 192, 160), BIG)
box("NorthBase", WX - 0.12, 99.1, 0, 1.4, DZ - 30.1, DZ - 8, TEAL)
box("NorthRoof", WX - 3.6, 99.6, 9.4, 10.6, DZ - 31.4, DZ - 7, ROOFC, BIG)
box("NorthNeon", WX - 3.9, WX - 3.6, 9.7, 10.3, DZ - 31.4, DZ - 7, PINK, { mat = NEON })
room(DZ - 26, 0, 7, RGB(94, 170, 160), true, WX)
room(DZ - 16, 0, 8, RGB(236, 132, 72), false, WX)
box("NorthPost", WX - 3.4, WX - 2.8, 0, 9.4, DZ - 30, DZ - 29.4, TEAL, SOLID)
do -- a very asleep cat on the low roof
	local c = C(93, 10.6, DZ - 20)
	ball(Motel, "Cat", V(3, 2.2, 4.6), c * C(0, 1, 0), RGB(70, 60, 104))
	ball(Motel, "CatHead", V(2.2, 2, 2.2), c * C(-1, 1.3, 2.6), RGB(84, 72, 122))
	for _, s in { -0.6, 0.6 } do part(Motel, "CatEar", V(0.4, 0.9, 0.8), c * C(-1 + s, 2.5, 2.7), RGB(84, 72, 122), { class = "WedgePart" }) end
	rod(Motel, "CatTail", V(92, 12, DZ - 22), V(88.6, 10.3, DZ - 23), 0.8, RGB(70, 60, 104))
end
local vend = box("Vending", WX - 3, WX - 0.6, 0, 7, 42, 44.4, RGB(222, 58, 88), BIG)
local glass = box("VendingGlass", WX - 3.15, WX - 3, 2.6, 6.2, 42.3, 43.6, RGB(130, 232, 250), { mat = NEON })
box("VendingSlot", WX - 3.15, WX - 3, 0.8, 1.8, 42.4, 44, RGB(60, 36, 62))
light(glass, RGB(130, 226, 250), 1, 16)
label(vend, N.Right, "SODA", RGB(255, 255, 255))
for _, z in { DZ - 22, DZ - 8, DZ, DZ + 8, 30, 38, 46, 53, 60 } do block(93, z, math.abs(z - DZ) < 9 and 11 or 10.5) end
-- parking lot
part(Ground, "Lot", V(26, 0.4, 32), C(70, -0.125, 38), RGB(116, 106, 136), { mat = MAT.Concrete })
for k = 0, 4 do part(Ground, "LotLine", V(8, 0.1, 0.5), C(78, 0.06, 28 + k * 6), RGB(236, 230, 214)) end
local function wheel(m, cf) cyl(m, "Wheel", 0.9, 2.2, cf * A(PI / 2, 0, 0), RGB(48, 42, 62)) end
do -- the yellow car
	local m, cf = model("Car", Motel), C(76.6, 0.1, 43) * A(0, 0.06, 0)
	part(m, "Body", V(10.4, 2, 5), cf * C(0, 2, 0), RGB(250, 186, 66), BIG)
	part(m, "Hood", V(3.4, 0.5, 4.6), cf * C(3.3, 3.2, 0), RGB(255, 206, 96), SOLID)
	part(m, "Cabin", V(4.6, 2, 4.4), cf * C(-0.8, 4, 0), RGB(130, 186, 220), { solid = true, refl = 0.1 })
	part(m, "Top", V(4.9, 0.5, 4.7), cf * C(-0.8, 5.2, 0), RGB(255, 206, 96), SOLID)
	part(m, "Bumper", V(11, 0.7, 4.6), cf * C(0, 1.3, 0), RGB(206, 204, 220))
	for _, z in { -1.6, 1.6 } do
		ball(m, "Headlight", V(0.6, 1, 1), cf * C(5.2, 2.4, z), RGB(255, 246, 214))
		for _, x in { -3.2, 3.2 } do wheel(m, cf * C(x, 1.1, z * 1.45)) end
	end
	part(m, "Suitcase", V(2.6, 1.2, 1.8), cf * C(-0.8, 6, 0.3) * A(0, 0.3, 0), RGB(196, 84, 98))
	block(76.6, 43, 7)
end
do -- the little camper
	local m, cf = model("Camper", Motel), C(60, 0, 61) * A(0, -0.35, 0)
	part(m, "Body", V(11, 5, 6), cf * C(0, 4, 0), RGB(248, 238, 220), BIG)
	part(m, "Stripe", V(11.1, 1.3, 6.1), cf * C(0, 3.4, 0), RGB(74, 178, 180))
	part(m, "Roof", V(9.6, 1, 5.4), cf * C(0, 6.9, 0), RGB(74, 178, 180), SOLID)
	part(m, "Door", V(2.4, 4.2, 0.3), cf * C(2.6, 3.8, -3.1), RGB(240, 108, 120))
	part(m, "Window", V(3, 1.8, 0.3), cf * C(-2, 5, -3.1), RGB(255, 210, 134), { mat = NEON })
	part(m, "Awning", V(4.6, 0.3, 2.6), cf * C(-2, 6.2, -4.2) * A(0.35, 0, 0), RGB(255, 150, 170), SOLID)
	for _, z in { -2.8, 2.8 } do wheel(m, cf * C(-0.6, 1.1, z)) end
	rod(m, "Hitch", (cf * C(5.4, 1.6, 0)).Position, (cf * C(8.4, 0.7, 0)).Position, 0.5, RGB(120, 112, 144))
	block(60, 61, 8)
end
do -- paddling pool with a rubber ring
	local p = V(44, 0, 60)
	put(U.pool, Motel, "Pool", C(p + V(0, 1.2, 0)) * A(0, 0, PI / 2), RGB(255, 142, 178), nil, { solid = true })
	cyl(Motel, "PoolBand", 0.7, 13.3, C(p + V(0, 0.6, 0)), RGB(255, 232, 140))
	cyl(Motel, "Water", 1.7, 11, C(p + V(0, 0.95, 0)), RGB(86, 208, 236), { mat = MAT.Glass, tr = 0.1 })
	local duck = p + V(1.6, 2.2, -1.2)
	ball(Motel, "Duck", V(2.8, 1.6, 2.2), C(duck), RGB(255, 220, 74))
	ball(Motel, "DuckHead", V(1.5, 1.5, 1.5), C(duck + V(-1, 1.2, 0)), RGB(255, 220, 74))
	ball(Motel, "Beak", V(0.9, 0.4, 0.8), C(duck + V(-1.9, 1.1, 0)), RGB(255, 140, 60))
	block(44, 60, 8)
end
do -- LANDMARK: the big neon sign, seen from the monsters' gate
	local cf = CFrame.lookAt(V(73, 0, -29), V(-26, 0, -14))
	for _, x in { -6, 6 } do
		part(Motel, "SignPole", V(1.3, 26, 1.3), cf * C(x, 13, 1), TEAL, SOLID)
		local q = cf * V(x, 0, 1)
		block(q.X, q.Z, 2.5)
	end
	part(Motel, "SignRim", V(25, 10.6, 1), cf * C(0, 23, 0.1), PINK, { mat = NEON })
	local board = part(Motel, "SignBoard", V(23.6, 9.2, 1.5), cf * C(0, 23, 0), NAVY)
	both(board, "MOTEL", RGB(255, 190, 220), 12, 1.7)
	light(board, RGB(255, 110, 176), 2, 34)
	flat(U.moon, Motel, "SignMoon", cf * C(-7.4, 32, 0) * A(0, 0, 0.35), RGB(255, 206, 80), V(7.4, 8, 1.4), { mat = NEON })
	for k, b in { { 0.4, 30.6, 0.55 }, { 5.4, 31.6, 0.75 } } do flat(U.star, Motel, "SignStar", cf * C(b[1], b[2], 0) * A(0, 0, k * 0.4), RGB(110, 224, 250), dim(U.star, b[3], 1), { mat = NEON }) end
	local sub = part(Motel, "SignSub", V(17, 3.4, 1), cf * C(0, 15.4, 0), RGB(255, 226, 150))
	both(sub, "NO MONSTERS PLEASE", RGB(90, 40, 96), 24)
end

------------------------------------------------------------------ AREA 2: the woods (lookout + campfire) and the monsters' gate
local TX, TZ = -86, 8
do -- LANDMARK: lookout on a small hill, climb the ladder
	part(Woods, "Hill", V(60, 60, 60), C(TX, -27, TZ), RGB(90, 154, 118), { solid = true, mat = MAT.Grass, shape = BALL })
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do rod(Woods, "Leg", V(TX + x * 5.6, 1.5, TZ + z * 5.6), V(TX + x * 4.2, 18, TZ + z * 4.2), 1.1, WOOD2, { solid = true, mat = MAT.Wood }) end
		rod(Woods, "Brace", V(TX - 5, 5, TZ + x * 5.2), V(TX + 4.6, 14, TZ + x * 4.6), 0.6, WOOD)
		rod(Woods, "Brace", V(TX + 5, 5, TZ + x * 5.25), V(TX - 4.6, 14, TZ + x * 4.65), 0.6, WOOD)
	end
	part(Woods, "Deck", V(12, 0.9, 12), C(TX, 18, TZ), WOOD3, { solid = true, shadow = true, mat = MAT.WoodPlanks })
	part(Woods, "Ladder", V(2, 18, 2), C(TX + 7, 10, TZ), RGB(230, 176, 96), { class = "TrussPart", solid = true })
	for _, r in { { 0, -5.8, 12, 0.5 }, { 0, 5.8, 12, 0.5 }, { -5.8, 0, 0.5, 12 }, { 5.8, 4, 0.5, 4 }, { 5.8, -4, 0.5, 4 } } do
		part(Woods, "Rail", V(r[3], 0.6, r[4]), C(TX + r[1], 21.6, TZ + r[2]), WOOD)
		part(Woods, "RailWall", V(r[3], 2.2, r[4]), C(TX + r[1], 19.7, TZ + r[2]), RGB(196, 84, 98), { solid = true })
	end
	for _, x in { -5.3, 5.3 } do
		for _, z in { -5.3, 5.3 } do part(Woods, "RoofPost", V(0.6, 8, 0.6), C(TX + x, 22.4, TZ + z), WOOD2) end
	end
	put(U.roof, Woods, "Roof", C(TX, 29.4, TZ), RGB(226, 78, 92), V(17, 6.4, 17), { solid = true, shadow = true })
	local lamp = ball(Woods, "Lantern", V(2.4, 2.8, 2.4), C(TX, 24.6, TZ), WARM, { mat = NEON })
	light(lamp, WARM, 1.8, 34)
	rod(Woods, "Telescope", V(TX + 3.4, 21.8, TZ - 3), V(TX + 7, 22.8, TZ - 4.4), 1.1, RGB(255, 206, 96))
	rod(Woods, "FlagPole", V(TX, 32, TZ), V(TX, 38, TZ), 0.35, WOOD3)
	part(Woods, "Flag", V(0.2, 2.4, 4.4), C(TX, 36.6, TZ + 2.2), RGB(255, 214, 84), { class = "WedgePart" })
	block(TX, TZ, 13)
end
do -- campfire
	local p = V(-65, 0, 9)
	disc("Ash", 13, p.X, p.Z, 0.09, RGB(132, 112, 104))
	for k = 0, 8 do put(U.rock, Woods, "Stone", C(p + V(math.cos(k * 0.7) * 2.6, 0.4, math.sin(k * 0.7) * 2.6)) * A(0, k * 1.3, 0), RGB(140 - k % 3 * 12, 136 - k % 3 * 10, 160), 0.62) end
	for k = 0, 2 do rod(Woods, "FireLog", p + V(math.cos(k * 2.1) * 2, 0.3, math.sin(k * 2.1) * 2), p + V(-math.cos(k * 2.1) * 0.5, 2.2, -math.sin(k * 2.1) * 0.5), 0.7, WOOD2) end
	local glow = ball(Woods, "Flame", V(2, 4.4, 2), C(p + V(0, 2.4, 0)), RGB(240, 92, 24), { mat = NEON })
	ball(Woods, "FlameTip", V(1.2, 3, 1.2), C(p + V(0.7, 3.2, 0.3)) * A(0, 0, -0.2), RGB(255, 176, 40), { mat = NEON })
	ball(Woods, "FlameTip", V(1, 2.4, 1), C(p + V(-0.8, 2.7, -0.3)) * A(0, 0, 0.25), RGB(250, 132, 30), { mat = NEON })
	light(glow, RGB(255, 160, 72), 2.4, 34, true)
	rod(Woods, "LogSeat", p + V(-6.6, 0.9, -3), p + V(-6, 0.9, 4), 1.9, WOOD, { solid = true, mat = MAT.Wood })
	cyl(Woods, "StumpSeat", 1.8, 3, C(p + V(1, 0.9, 6.6)), WOOD3, { solid = true, mat = MAT.Wood })
	rod(Woods, "Stick", p + V(1.4, 1.9, 6), p + V(0.5, 3.8, 2.2), 0.22, WOOD2)
	ball(Woods, "Marshmallow", V(1, 0.9, 1), C(p + V(0.5, 3.8, 2.1)), RGB(255, 246, 232))
	block(p.X, p.Z, 7.5)
	-- tent, two wedges back to back
	local t = C(-81, 0, 31) * A(0, 2.2, 0)
	for _, s in { -1, 1 } do part(Woods, "Tent", V(9, 6.4, 4.6), t * C(s * 2.3, 3.2, 0) * A(0, s * -PI / 2, 0), s == 1 and RGB(255, 160, 74) or RGB(255, 190, 100), { class = "WedgePart", solid = true, shadow = true }) end
	part(Woods, "TentFlap", V(3, 4.6, 0.2), t * C(0, 2.3, -4.5), RGB(70, 44, 84))
	block(-81, 31, 7.5)
	-- a hollow log to run through
	put(U.log, Woods, "HollowLog", C(-84, 3.3, 52) * A(0, 0.5, 0), WOOD, nil, { solid = true, shadow = true, mat = MAT.Wood })
	ball(Woods, "LogMoss", V(7, 1.6, 6), C(-85, 7.8, 52.4) * A(0, 0.5, 0), RGB(112, 178, 92))
	block(-84, 52, 9)
	-- boulders to hop up, and the gnome who sleeps on top
	for k, b in { { -50, -62, 3.4, 0 }, { -45, -60, 5.2, 1 }, { -39.4, -62, 7.6, 2 } } do
		local size = V(b[3] * 1.5, b[3], b[3] * 1.4)
		put(U.rock, Woods, "Boulder", C(b[1], b[3] * 0.36, b[2]) * A(0, b[4] * 1.4, 0), RGB(136 + k * 6, 134 + k * 6, 166 + k * 5), size, { solid = true, shadow = true, mat = MAT.Slate })
		block(b[1], b[2], b[3] * 0.8 + 1)
	end
	local g = C(-39.4, 6.1, -62) * A(0, 2.5, 0)
	ball(Woods, "Gnome", V(2.2, 2.6, 2), g * C(0, 1, 0), RGB(70, 130, 200))
	ball(Woods, "GnomeFace", V(1.7, 1.5, 1.6), g * C(0, 2.5, 0), RGB(255, 206, 170))
	ball(Woods, "GnomeBeard", V(1.6, 1.8, 0.9), g * C(0, 1.7, -0.7), RGB(250, 244, 236))
	put(U.roof, Woods, "GnomeHat", g * C(0, 4.1, 0) * A(0, 0, 0.15), RGB(232, 74, 84), V(1.9, 2.8, 1.9))
end
do -- where the monsters come in: a crooked gate in the dark trees, somebody is looking
	local x, z = M.Path[1].X + 3, M.Path[1].Z
	local BARK = RGB(98, 72, 116)
	for _, s in { -1, 1 } do
		local a, b, c = V(x, -0.5, z + s * 10), V(x + 1, 10, z + s * 11.4), V(x - 0.4, 18.5, z + s * 6)
		rod(Woods, "Gate", a, b, 3.4, BARK, { solid = true, shadow = true, mat = MAT.Wood })
		orb(Woods, "GateKnot", 3.5, C(b), BARK, { mat = MAT.Wood })
		rod(Woods, "Gate", b, c, 2.5, BARK, { shadow = true, mat = MAT.Wood })
		rod(Woods, "Twig", b, b + V(0, 5, s * 4), 1, BARK)
		rod(Woods, "Twig", c, V(x + 0.6, 21.5, z - s * 1.5), 1.7, BARK)
		orb(Woods, "GateKnot", 2.6, C(c), BARK, { mat = MAT.Wood })
		block(x, z + s * 10.6, 3.5)
	end
	local board = part(Woods, "GateSign", V(12, 3.8, 0.7), CFrame.lookAt(V(x + 1.6, 14.4, z), V(x + 11, 13.6, z)) * A(0, 0, -0.07), WOOD3, { mat = MAT.Wood })
	label(board, N.Front, "TO THE MOTEL", RGB(84, 40, 92), 22)
	for _, dz in { -4.4, 4.4 } do rod(Woods, "Rope", V(x + 1.5, 16, z + dz), V(x + 0.4, 20, z + dz * 0.8), 0.3, RGB(230, 206, 160)) end
	for _, b in { { -40, 6, 0, 26 }, { -34, 9, -14, 22 }, { -34, 8, 14, 22 }, { -38, 20, -8, 20 }, { -38, 21, 8, 21 }, { -20, 5, -17, 14 }, { -20, 4, 17.5, 13 } } do -- a tunnel of black bushes
		orb(Woods, "Dark", b[4], C(x + b[1], b[2], z + b[3]), RGB(40, 44, 92), { mat = MAT.LeafyGrass })
	end
	local mist = ball(Woods, "Mist", V(12, 5, 13), C(x - 18, 1.5, z), RGB(150, 110, 226), { tr = 0.55 })
	light(mist, RGB(176, 110, 255), 2.6, 40)
	ball(Woods, "Mist", V(9, 3.4, 15), C(x - 9, 0.8, z), RGB(132, 210, 190), { tr = 0.72 })
	for k, e in { { -20, 5.6, -8, 1.7, 1 }, { -24, 10, 6.5, 2.5, 2 }, { -17, 3, 7.6, 1.1, 3 }, { -22, 14.6, -5, 1.4, 1 } } do -- pairs of eyes in the dark
		local col = ({ RGB(255, 226, 92), RGB(140, 255, 150), RGB(255, 160, 210) })[e[5]]
		for _, s in { -0.65, 0.65 } do
			ball(Woods, "Eye", V(0.5, e[4], e[4] * 0.8), C(x + e[1], e[2], z + e[3] + s * e[4]), col, { mat = NEON })
			ball(Woods, "Pupil", V(0.4, e[4] * 0.5, e[4] * 0.3), C(x + e[1] + 0.25, e[2], z + e[3] + s * e[4] + 0.1 * k), RGB(30, 20, 44))
		end
	end
end

------------------------------------------------------------------ AREA 3: BIG TOASTY, the world's sleepiest toaster
do
	local X, Z = 8, -58
	local T = C(X, 0, Z)
	local MINT, MINT2, DARK = RGB(128, 220, 200), RGB(92, 184, 176), RGB(62, 44, 84)
	local function t(name, size, cf, color, o) return part(Toaster, name, size, T * cf, color, o) end
	-- kitchen floor
	part(Ground, "Tiles", V(40, 0.4, 24), C(X, -0.1, Z + 3), RGB(248, 232, 206))
	for gx = 0, 9 do
		for gz = 0, 5 do
			if (gx + gz) % 2 == 0 then part(Ground, "Tile", V(4, 0.1, 4), C(X - 18 + gx * 4, 0.1, Z - 7 + gz * 4), RGB(238, 146, 150)) end
		end
	end
	-- body: rounded along the top
	t("Body", V(24, 9, 11), C(0, 5.5, 0), MINT, BIG)
	t("BodyTop", V(24, 3, 5), C(0, 11.5, 0), MINT, BIG)
	for _, z in { -2.5, 2.5 } do t("Round", V(24, 6, 6), C(0, 10, z), MINT, { shape = CYL, solid = true, shadow = true }) end
	for _, x in { -12.2, 12.2 } do
		t("End", V(1, 8.4, 10), C(x, 5.4, 0), MINT2)
		t("EndTop", V(1, 5.4, 5.4), C(x, 9.8, 0), MINT2, { shape = CYL })
	end
	t("Belt", V(24.2, 1.2, 11.2), C(0, 1.9, 0), RGB(255, 244, 222))
	for _, x in { -9.5, 9.5 } do
		for _, z in { -4, 4 } do cyl(Toaster, "Foot", 1.2, 2.4, T * C(x, 0.6, z), DARK) end
	end
	t("LeverSlot", V(0.3, 6, 1), C(12.75, 6.6, 0), DARK)
	t("Lever", V(2.6, 1, 2.6), C(13.6, 8.6, 0), RGB(255, 96, 110), SOLID)
	for _, x in { -5.8, 5.8 } do t("Slot", V(9.8, 0.3, 2.2), C(x, 13, 0), RGB(255, 140, 48), { mat = NEON }) end
	-- toast
	local function toast(x, y, tilt, color)
		local cf = C(x, y, 0) * A(0, 0, tilt)
		t("Crust", V(8.8, 8, 1.7), cf, RGB(188, 116, 60), BIG)
		t("Crumb", V(7.6, 7.4, 1.9), cf * C(0, 0.1, 0), color)
		for _, s in { -1, 1 } do
			t("CrustTop", V(1.68, 5, 5), cf * C(s * 2.2, 3.7, 0) * A(0, PI / 2, 0), RGB(188, 116, 60), { shape = CYL, solid = true })
			t("CrumbTop", V(1.88, 3.9, 3.9), cf * C(s * 2.1, 3.7, 0) * A(0, PI / 2, 0), color, { shape = CYL })
		end
		return cf
	end
	local t1 = toast(-5.8, 16.4, 0.05, RGB(244, 190, 118))
	local t2 = toast(5.8, 14.6, -0.06, RGB(250, 206, 140))
	for _, s in { -1.7, 1.7 } do -- the short slice only pretends to sleep
		ball(Toaster, "ToastEye", V(1.9, s > 0 and 2.3 or 0.6, 0.5), T * t2 * C(s, 2.2, 1.05), s > 0 and RGB(255, 252, 240) or DARK)
	end
	ball(Toaster, "ToastPupil", V(1, 1.2, 0.5), T * t2 * C(1.4, 2.1, 1.2), DARK)
	-- the sleepy face
	for _, s in { -1, 1 } do
		for k = -2, 2 do t("Lid", V(1.15, 0.6, 0.5), C(s * 5 + k * 0.95, 7.2 + math.abs(k) ^ 1.6 * 0.33, 5.62) * A(0, 0, k * 0.36), DARK) end
		ball(Toaster, "Cheek", V(2.8, 1.8, 0.6), T * C(s * 7.6, 4.8, 5.5), RGB(255, 150, 170))
	end
	ball(Toaster, "Mouth", V(2, 2.4, 0.6), T * C(0, 4.6, 5.55), DARK)
	ball(Toaster, "Tongue", V(1.3, 1, 0.5), T * C(0, 4, 5.75), RGB(255, 120, 140))
	ball(Toaster, "SnoreBubble", V(3.4, 3.4, 3.4), T * C(2.4, 6.2, 7.2), RGB(170, 226, 255), { tr = 0.45, refl = 0.15 })
	-- nightcap on the tall slice
	local cap = T * t1 * C(-0.4, 6.4, 0) * A(0, 0, 0.1)
	cyl(Toaster, "CapBrim", 2, 7.6, cap, RGB(255, 246, 232), { mat = MAT.Fabric })
	for k, w in { 6.6, 5.6, 4.6, 3.6, 2.6 } do
		cap = cap * C(0, 1, 0) * A(0, 0, k == 1 and 0.05 or 0.36) * C(0, 1, 0)
		cyl(Toaster, "Cap", 2.7, w, cap, k % 2 == 1 and RGB(84, 104, 226) or RGB(255, 210, 92), { mat = MAT.Fabric, shadow = true })
	end
	orb(Toaster, "Pompom", 3.2, cap * C(0, 2.2, 0), RGB(255, 246, 232), { mat = MAT.Fabric })
	-- Z Z Z
	for k, z in { { 13, 21, 2.4 }, { 16.6, 26, 3.4 }, { 21, 32, 4.6 } } do
		local s = z[3]
		local cf = C(z[1], z[2], 1) * A(0, 0, k % 2 == 0 and 0.15 or -0.12)
		for _, y in { -0.5, 0.5 } do t("Z", V(s, s * 0.24, 0.6), cf * C(0, y * s, 0), RGB(255, 226, 120), { mat = NEON }) end
		t("Z", V(s * 0.24, s * 1.25, 0.58), cf * A(0, 0, -0.8), RGB(255, 226, 120), { mat = NEON })
	end
	local hot = t("SlotGlow", V(1, 0.4, 1), C(0, 13.1, 0), RGB(255, 140, 48))
	light(hot, RGB(255, 150, 70), 2.2, 36)
	-- way up: giant butter knife (ramp) on the left, jam jar and butter on the right
	t("Knife", V(26.4, 0.8, 5.4), C(-23, 6.35, 0) * A(0, 0, rad(30)), RGB(208, 218, 236), { solid = true, shadow = true, mat = MAT.Metal })
	t("KnifeHandle", V(10, 1.6, 3.4), C(-38.4, 0.8, 0), RGB(226, 78, 92), SOLID)
	cyl(Toaster, "Jam", 4, 6.6, T * C(23.6, 2, 2.4), RGB(196, 40, 78), { solid = true, shadow = true })
	cyl(Toaster, "JamLid", 1, 7, T * C(23.6, 4.5, 2.4), RGB(255, 240, 216), SOLID)
	t("JamLabel", V(4, 2.4, 0.4), C(23.6, 2, 5.7), RGB(255, 240, 216))
	t("ButterDish", V(8.4, 0.6, 8), C(17.6, 0.3, -2.4), RGB(150, 190, 236), SOLID)
	t("Butter", V(5.6, 8.4, 6), C(17.2, 4.8, -2.4), RGB(255, 224, 108), BIG)
	t("ButterPaper", V(5.8, 3, 6.2), C(17.2, 2, -2.4), RGB(236, 240, 250))
	-- cord to a plug that fell out
	local pts = { V(20, 0.5, -63), V(29, 0.5, -66), V(39, 0.5, -63), V(47, 0.6, -65) }
	for k = 1, 3 do
		rod(Toaster, "Cord", pts[k], pts[k + 1], 1, DARK)
		orb(Toaster, "CordBend", 1, C(pts[k + 1]), DARK)
	end
	local plug = C(50, 2, -65.4) * A(0, 0.25, 0)
	part(Toaster, "Plug", V(6, 4, 4.4), plug, RGB(255, 244, 222), BIG)
	for _, s in { -1.1, 1.1 } do part(Toaster, "Prong", V(3, 0.5, 1), plug * C(4.4, 0, s), RGB(208, 218, 236), { mat = MAT.Metal, solid = true }) end
	-- poster
	local post = CFrame.lookAt(V(-14, 0, -45.6), V(-22, 0, -28))
	for _, x in { -4, 4 } do part(Toaster, "PosterLeg", V(0.7, 7.6, 0.7), post * C(x, 3.8, 0.3), WOOD2, { mat = MAT.Wood }) end
	local poster = part(Toaster, "Poster", V(10.4, 5, 0.6), post * C(0, 6.2, 0) * A(0, 0, 0.04), RGB(255, 232, 170))
	both(poster, "WORLD'S SLEEPIEST TOASTER", RGB(196, 56, 84), 30)
	block(-14, -45.6, 5)
	for _, b in { { -1, 9 }, { 8, 10 }, { 17, 9 }, { 28, 8 }, { -11, 6 }, { -18, 5 }, { -26, 5 }, { 50, 5.5 }, { 39, 3 } } do block(b[1], b[2] == 5.5 and -65 or Z, b[2]) end
end

------------------------------------------------------------------ things to touch: pond, picnic, bench, puddle, socks, lamps
do
	local p = V(2, 0, 59)
	disc("PondEdge", 21, p.X, p.Z, 0.1, RGB(196, 178, 150))
	disc("Pond", 18.6, p.X, p.Z, 0.17, RGB(58, 132, 190), MAT.Glass).Reflectance = 0.12
	ball(Ground, "MoonShine", V(5, 0.3, 3.4), C(p + V(3.4, 0.1, -3.4)), RGB(206, 226, 250))
	for k, s in { { -5.6, -3.6, 3.6, 1 }, { -0.6, 0, 4, 1.7 }, { 4.6, 3.4, 3.2, 2.4 } } do
		cyl(Props, "StepStone", s[4], s[3], C(p + V(s[1], s[4] / 2, s[2])), RGB(150 + k * 8, 148 + k * 8, 176), { solid = true, mat = MAT.Slate })
	end
	for _, l in { { -4, 5, 3 }, { 6.4, -1.4, 2.4 }, { 0.6, -6.2, 2.6 } } do cyl(Props, "LilyPad", 0.2, l[3], C(p + V(l[1], 0.2, l[2])), RGB(120, 206, 110)) end
	flat(U.star, Props, "LilyFlower", C(p + V(-4, 0.6, 5)) * A(PI / 2, 0, 0), RGB(255, 170, 210), V(1.8, 1.8, 0.7))
	for k, r in { { 10, 3 }, { 9.4, 5 }, { 8.2, 6.6 } } do
		rod(Props, "Reed", p + V(r[1], 0, r[2]), p + V(r[1] + 0.3, 4 + k * 0.5, r[2]), 0.3, RGB(120, 190, 100))
		ball(Props, "ReedTop", V(0.8, 1.8, 0.8), C(p + V(r[1] + 0.3, 4.4 + k * 0.5, r[2])), RGB(140, 90, 76))
	end
	block(p.X, p.Z, 11)
end
do -- picnic table with a forgotten melon
	local cf = C(-30, 0, 57) * A(0, 0.4, 0)
	part(Props, "Table", V(9, 0.7, 4), cf * C(0, 3.3, 0), RGB(232, 116, 96), { solid = true, shadow = true, mat = MAT.WoodPlanks })
	for _, z in { -3.6, 3.6 } do part(Props, "TableBench", V(9, 0.6, 1.7), cf * C(0, 1.7, z), RGB(250, 176, 104), { solid = true, mat = MAT.WoodPlanks }) end
	for _, x in { -3, 3 } do part(Props, "TableLeg", V(0.8, 1.4, 8.4), cf * C(x, 0.8, 0), WOOD2); part(Props, "TableLeg", V(0.8, 3, 1), cf * C(x, 1.7, 0), WOOD2) end
	ball(Props, "Melon", V(3, 2, 2), cf * C(1.4, 4.5, 0.2), RGB(76, 170, 92))
	block(-30, 57, 6.5)
end
do -- bench beside the road, somebody left a teddy
	local cf = CFrame.lookAt(V(-20, 0, 39.6), V(-20, 0, 30))
	part(Props, "Bench", V(7, 0.6, 2.2), cf * C(0, 1.9, 0), RGB(76, 176, 172), { solid = true, mat = MAT.WoodPlanks })
	part(Props, "BenchBack", V(7, 2, 0.5), cf * C(0, 3.7, 1.2) * A(-0.15, 0, 0), RGB(76, 176, 172), { solid = true, mat = MAT.WoodPlanks })
	for _, x in { -2.8, 2.8 } do part(Props, "BenchLeg", V(0.7, 1.7, 2), cf * C(x, 0.85, 0), RGB(70, 60, 96)) end
	local tb = RGB(206, 142, 92)
	ball(Props, "Teddy", V(1.3, 1.5, 1.1), cf * C(1.8, 2.9, 0.2), tb)
	ball(Props, "TeddyHead", V(1.3, 1.2, 1.2), cf * C(1.8, 4, 0.1), tb)
	for _, s in { -0.55, 0.55 } do ball(Props, "TeddyEar", V(0.5, 0.5, 0.4), cf * C(1.8 + s, 4.6, 0.1), tb) end
	block(-20, 39.6, 4.5)
end
for _, d in { { -30, 5, 6, 0.1 }, { -28, 7.4, 4, 0.106 } } do -- puddle
	disc("PuddleEdge", d[3] + 1, d[1], d[2], d[4] - 0.03, RGB(62, 112, 100))
	disc("Puddle", d[3], d[1], d[2], d[4], RGB(96, 170, 214), MAT.Glass).Reflectance = 0.2
end
do -- lost sock line
	local a, b = V(66, 0, -56), V(88, 0, -50)
	for _, p in { a, b } do part(Props, "LinePost", V(0.8, 11, 0.8), C(p + V(0, 5.5, 0)), WOOD2, { solid = true, mat = MAT.Wood }); block(p.X, p.Z, 2.5) end
	rod(Props, "Line", a + V(0, 10, 0), b + V(0, 10, 0), 0.25, RGB(240, 232, 214))
	local dir = (b - a).Unit
	for k, c in { RGB(255, 112, 140), RGB(110, 210, 240), RGB(255, 204, 84), RGB(150, 226, 120) } do
		local f = CFrame.lookAt(a + dir * (k * 4.6 - 0.4) + V(0, 9.8, 0), a + dir * 40 + V(0, 9.8, 0)) * A(0, PI / 2, 0) * A(0, 0, (k % 2 - 0.5) * 0.16)
		part(Props, "Sock", V(1.8, 4.6, 0.7), f * C(0, -2.4, 0), c, { mat = MAT.Fabric })
		part(Props, "SockToe", V(3.2, 1.7, 0.72), f * C(0.7, -5, 0), c, { mat = MAT.Fabric })
		part(Props, "SockCuff", V(2, 0.9, 0.8), f * C(0, -0.5, 0), RGB(255, 246, 232), { mat = MAT.Fabric })
	end
end
-- road lamps: same family, each with its own accident
for i, p in { V(-84, 0, -39.4), V(-30.6, 0, 20.6), V(-4.2, 0, 8), V(14.4, 0, -25.6), V(59, 0, 5.6) } do
	local lean = ({ 0.1, -0.06, 0.14, -0.1, 0.05 })[i]
	local cf = C(p) * A(lean * 0.6, i, lean)
	local post = ({ TEAL, RGB(196, 92, 104), RGB(108, 92, 150), RGB(92, 128, 180), RGB(214, 148, 76) })[i]
	cyl(Props, "LampFoot", 1, 2.4, C(p + V(0, 0.4, 0)), post:Lerp(RGB(40, 30, 60), 0.35))
	cyl(Props, "LampPost", 10, 0.8, cf * C(0, 5, 0), post, { solid = true })
	local g = ball(Props, "LampGlow", V(2.4, 2.6, 2.4), cf * C(0, 11, 0), WARM, { mat = NEON })
	put(U.dome, Props, "LampHat", cf * C(0, 12.4, 0) * A(0, 0, i == 3 and 0.5 or 0), post, V(4, 1.6, 4))
	light(g, WARM, 1.4, 30, false)
	if i == 1 or i == 4 then -- an owl, a crow
		local c = i == 1 and RGB(190, 140, 104) or RGB(74, 70, 120)
		ball(Props, "Bird", V(1.6, 2.2, 1.5), cf * C(0, 14.1, 0), c)
		for _, s in { -0.4, 0.4 } do ball(Props, "BirdEye", V(0.7, 0.7, 0.4), cf * C(s, 14.6, -0.65), RGB(255, 240, 190)) end
	elseif i == 2 then
		rod(Props, "Scarf", (cf * C(-0.8, 7, 0)).Position, (cf * C(0.8, 7, 0)).Position, 1.5, RGB(255, 214, 92), { mat = MAT.Fabric })
		part(Props, "ScarfEnd", V(0.8, 2.6, 0.3), cf * C(0.6, 5.6, -0.6), RGB(255, 214, 92), { mat = MAT.Fabric })
	end
	block(p.X, p.Z, 2.5)
end
-- arrow boards at three corners
for i, a in { { V(-50, 0, -39.5), V(-40, 0, 0), "MOTEL" }, { V(-4, 0, 39.6), V(5, 0, 0), "BEDS" }, { V(59.5, 0, -36), V(50, 0, 15), "ZZZ" } } do
	local at = a[1]
	local cf = C(at) * A(0, ({ PI, PI, PI / 2 })[i], 0)
	part(Props, "ArrowPost", V(0.8, 4.6, 0.8), cf * C(0, 2.3, 0), WOOD2, { mat = MAT.Wood })
	local col = ({ RGB(255, 206, 96), RGB(130, 214, 220), RGB(255, 150, 180) })[i]
	local b = part(Props, "ArrowBoard", V(6, 2.6, 0.5), cf * C(0, 5.6, 0) * A(0, 0, (i - 2) * 0.06), col)
	both(b, a[3], RGB(80, 44, 96), 30)
	block(at.X, at.Z, 2.5)
end

------------------------------------------------------------------ forest: wall of trees outside the fence, a few inside the woods
local PINE = { RGB(38, 92, 96), RGB(46, 106, 98), RGB(34, 80, 98), RGB(56, 114, 102) }
local placed = {}
local function tree(x: number, z: number, s: number, inside: boolean?)
	for _, q in placed do if (q - V(x, 0, z)).Magnitude < 6.2 * s then return false end end
	table.insert(placed, V(x, 0, z))
	local th = rng:NextNumber(2.6, 4.4) * s
	cyl(Forest, "Trunk", th + 2, 1.7 * s, C(x, (th + 2) / 2, z), RGB(86, 68, 90), { solid = inside })
	local pick = rng:NextNumber()
	local col = PINE[rng:NextInteger(1, #PINE)]
	if pick < 0.2 then
		orb(Forest, "Puff", 8.4 * s, C(x, th + 3.6 * s, z), col:Lerp(RGB(60, 90, 140), 0.25), { mat = MAT.LeafyGrass, shadow = inside })
	else
		local u = pick < 0.62 and U.pine1 or U.pine2
		put(u, Forest, "Pine", C(x, th + u.Size.Y * s / 2, z) * A(rng:NextNumber(-0.04, 0.04), rng:NextNumber(0, 6), rng:NextNumber(-0.04, 0.04)), col, s, { shadow = inside })
	end
	return true
end
local function atGate(x, z) return x < -95 and math.abs(z - M.Path[1].Z) < 13 end
for x = -108, 108, 9 do -- tight front rows, so the edge reads as a wall
	tree(x + rng:NextNumber(-2, 2), -BZ - 6 + rng:NextNumber(-2, 1), rng:NextNumber(1.2, 1.7))
	tree(x + rng:NextNumber(-2, 2), BZ + 6 + rng:NextNumber(-1, 2), rng:NextNumber(1, 1.4))
end
for z = -64, 64, 9 do
	if not atGate(-BX - 6, z) then tree(-BX - 6 + rng:NextNumber(-2, 1), z, rng:NextNumber(1.2, 1.7)) end
	tree(BX + 7, z, rng:NextNumber(1.2, 1.6))
end
for _, b in { { 34, -135, 135, -112, -84, 1.6, 2.4 }, { 24, -130, 130, 84, 106, 1.3, 1.9 }, { 26, -142, -114, -76, 76, 1.5, 2.3 }, { 18, 116, 140, -76, 76, 1.5, 2.2 } } do
	for _ = 1, b[1] do
		local x, z = rng:NextNumber(b[2], b[3]), rng:NextNumber(b[4], b[5])
		if not atGate(x, z) then tree(x, z, rng:NextNumber(b[6], b[7])) end
	end
end
do -- inside: only where nobody has to run and nobody wants to build
	local n, tries = 0, 0
	while n < 15 and tries < 3000 do
		tries += 1
		local x, z = rng:NextNumber(-96, 82), rng:NextNumber(-67, 67)
		local ok = (x < -46 and (z > 38 or z < -42)) or (x < -90) or (x > 56 and z < -62)
		if ok and clear(x, z, 3, true) and tree(x, z, rng:NextNumber(0.9, 1.35), true) then
			n += 1
			block(x, z, 3)
		end
	end
end
for _, h in { { -190, 20, 90, 60, 170 }, { -150, -170, 150, 74, 90 }, { 0, -200, 210, 62, 90 }, { 160, -170, 140, 84, 90 }, { 200, 10, 90, 58, 190 }, { 80, 190, 200, 52, 80 }, { -110, 185, 170, 60, 80 } } do
	ball(Forest, "Hill", V(h[3], h[4], h[5]), C(h[1], -4, h[2]), RGB(44, 72, 108), { mat = MAT.Grass })
end

------------------------------------------------------------------ the edge: a low crooked fence you can see, a wall you cannot
local function fence(x1, z1, x2, z2)
	local a, b = V(x1, 0, z1), V(x2, 0, z2)
	local n = math.floor((b - a).Magnitude / 11 + 0.5)
	local dir, step = (b - a).Unit, (b - a).Magnitude / n
	for i = 0, n do
		local p = a + dir * step * i
		part(Props, "FencePost", V(0.9, 4, 0.9), C(p + V(0, 1.8, 0)) * A(rng:NextNumber(-0.09, 0.09), 0, rng:NextNumber(-0.09, 0.09)), WOOD2)
		if i < n and rng:NextNumber() > 0.12 then
			for _, y in { 1.3, 2.8 } do
				local m = p + dir * step / 2 + V(0, y, 0)
				part(Props, "FenceRail", V(0.35, 0.8, step), CFrame.lookAt(m, m + dir) * A(rng:NextNumber(-0.05, 0.05), 0, 0), WOOD)
			end
		end
	end
end
fence(-BX - 1, -BZ - 1, BX, -BZ - 1)
fence(-BX - 1, BZ + 1, BX, BZ + 1)
fence(-BX - 1, -BZ - 1, -BX - 1, M.Path[1].Z - 12)
fence(-BX - 1, M.Path[1].Z + 12, -BX - 1, BZ + 1)
fence(BX, -BZ - 1, BX, DZ - 31)
for _, w in { { 0, -BZ - 1, 204, 2 }, { 0, BZ + 1, 204, 2 }, { -BX - 1, 0, 2, 144 }, { BX + 1, 0, 2, 144 } } do
	part(Bounds, "Wall", V(w[3], 44, w[4]), C(w[1], 22, w[2]), RGB(255, 255, 255), { tr = 1, solid = true })
end

------------------------------------------------------------------ small dressing: thick at the edges and in the woods, thin where people build
local function scatter(n: number, r: number, field: boolean, fn)
	local made, tries = 0, 0
	while made < n and tries < 5000 do
		tries += 1
		local x, z = rng:NextNumber(-98, 84), rng:NextNumber(-68, 68)
		local open = x > -54 and x < 58 and z > -40 and z < 40
		if open == field and not (x > 55 and z > 20 and z < 56) and clear(x, z, r) then
			fn(x, z)
			made += 1
			table.insert(keep, { V(x, 0, z), r + 1.5 })
		end
	end
end
local GREENS = { RGB(104, 184, 126), RGB(88, 164, 126), RGB(122, 196, 120) }
local function tuft(x, z)
	local s = rng:NextNumber(0.6, 1.15)
	put(U.tuft, Props, "Tuft", C(x, U.tuft.Size.Y * s / 2 - 0.05, z) * A(0, rng:NextNumber(0, 6), 0), GREENS[rng:NextInteger(1, 3)], s)
end
local function flowers(x, z)
	local c = FLOWER[rng:NextInteger(1, #FLOWER)]
	for k = 1, 3 do
		local a = k * 2.1 + x
		ball(Props, "Bloom", V(0.8, 0.5, 0.8), C(x + math.cos(a) * 0.9, 0.35 + k * 0.12, z + math.sin(a) * 0.9), c)
	end
end
scatter(44, 1, true, tuft)
scatter(16, 1, true, flowers)
scatter(90, 1, false, tuft)
scatter(24, 1, false, flowers)
scatter(14, 1.6, false, function(x, z)
	local s = rng:NextNumber(0.8, 1.7)
	put(U.rock, Props, "Rock", C(x, U.rock.Size.Y * s * 0.3, z) * A(0, rng:NextNumber(0, 6), 0), RGB(140, 142, 172), s, { mat = MAT.Slate })
end)
scatter(14, 1.8, false, function(x, z) -- plain dark shrub, on purpose nothing like a sneak bush
	local s = rng:NextNumber(2, 3)
	orb(Props, "Shrub", s * 1.4, C(x, s * 0.15, z), RGB(70, 140, 150), { mat = MAT.LeafyGrass })
end)
scatter(12, 1, false, function(x, z)
	local s = rng:NextNumber(1, 1.8)
	cyl(Props, "Stem", s, s * 0.45, C(x, s / 2, z), RGB(240, 230, 220))
	put(U.dome, Props, "GlowCap", C(x, s * 1.2, z), rng:NextNumber() < 0.5 and RGB(96, 220, 206) or RGB(240, 130, 184), V(s * 1.6, s * 0.8, s * 1.6), { mat = NEON })
end)
shop:Destroy()
for _, u in U do u:Destroy() end

------------------------------------------------------------------ spawn: beside the road, looking at the gate
local spawnHome: Instance = RUN.parent
local sp: any = spawnHome:FindFirstChild("SpawnLocation")
if not sp then
	sp = Instance.new("SpawnLocation")
	sp.Name = "SpawnLocation"
end
sp:ClearAllChildren()
sp.Anchored, sp.Neutral, sp.Duration, sp.Enabled = true, true, 0, LIVE
sp.CanCollide, sp.CanTouch, sp.CanQuery, sp.CastShadow = false, false, false, false
sp.Transparency, sp.Size = 1, V(8, 0.2, 8)
sp.CFrame = HOME * CFrame.lookAt(V(S0.X, 0.1, S0.Z), V(S0.X - 1, 0.1, S0.Z))
sp.Parent = spawnHome
if LIVE then
	local base = workspace:FindFirstChild("Baseplate")
	if base then base:Destroy() end
end

-- the calm pass: smooth surfaces beside the smooth characters, and scenery a little duller than the monsters (hide trees keep their colours)
local QUIET = { [MAT.LeafyGrass] = true, [MAT.Fabric] = true, [MAT.Grass] = true, [MAT.Slate] = true, [MAT.Wood] = true, [MAT.WoodPlanks] = true, [MAT.Concrete] = true }
for _, p in Map:GetDescendants() do
	if p:IsA("BasePart") then
		if QUIET[p.Material] then p.Material = MAT.SmoothPlastic end
		if p.Material ~= MAT.Neon and not (Map:FindFirstChild("Trees") and p:IsDescendantOf(Map.Trees)) then
			local h, sat, v = p.Color:ToHSV()
			p.Color = Color3.fromHSV(h, sat * 0.86, v * 0.9)
		end
	elseif p:IsA("PointLight") then
		p.Brightness *= 0.6
	end
end
-- a quiet bush is plain green; NKWorld.Stage lights it up lime while somebody hides in it
local QUIET_LEAF = { Leaf = RGB(70, 140, 76), Fringe = RGB(92, 160, 88), Ear = RGB(110, 176, 96) }
for _, p in Bushes:GetDescendants() do
	if p:IsA("BasePart") and QUIET_LEAF[p.Name] then p.Color = QUIET_LEAF[p.Name] end
end
Map:SetAttribute("Calm", true)
Map.Parent = RUN.parent
local count = 0
for _, x in Map:GetDescendants() do if x:IsA("BasePart") then count += 1 end end
local out = {}
for _, b in Blocks do table.insert(out, ("{ x = %g, z = %g, r = %g }"):format(math.round(b[1] * 10) / 10, math.round(b[2] * 10) / 10, b[3])) end
-- Lighting wanted (not set here): as in BuildMap.luau, except Brightness 3, OutdoorAmbient 200,210,245, ExposureCompensation 0.1, Bloom 0.18 / 16 / 2,
-- FogStart 230, FogEnd 620, Atmosphere Density 0.16. Taps: leave Map.Bounds out of ground raycasts, the walls are 44 high.
return { summary = ("parts %d lights %d blocks %d"):format(count, lights, #Blocks), blocks = "Config.Blocks = {\n\t" .. table.concat(out, ",\n\t") .. ",\n}" }
