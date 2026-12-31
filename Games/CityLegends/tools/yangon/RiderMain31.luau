--!nocheck
--[[ RIDER AUTO Premium Car Sale Center, the first showroom: No. 6/B, Ma Kyee Kyee Street, Sanchaung. An open yard with a black gate, a timber ceiling on a lattice beam, white office. Notes: build/swarm31/rider_main/NOTES.md. NOT the hall on Thanlwin Road (RiderFront31).
Made by build/swarm31/rider_main/spec.py, 31 Dec 2026. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.check())                -- the ground as it is; run it again after go()
	print(M.look())                 -- what stands there now and what go() would move (changes nothing)
	print(M.go(modelId, { con = 0, mix = 0, pav = 0, sgn = 0, sgn_e = 0, sof = 0, sof_e = 0 }))   -- picture ids; the model = new.glb uploaded
	print(M.undo())                 -- everything back as it was
	print(M.done())                 -- only after the yes: deletes the old pieces
Old parts are never deleted: they wait in ServerStorage.RiderMain31Old. ]]
local M = {}
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, HOME = "RiderMain31", function() return workspace.Yangon1to1.Landmarks end
-- mesh: middle, size (map studs)
local NEW = {
	CON = { { 28395.500, 70.055, 33770.056 }, { 47.000, 2.910, 10.113 } },
	MIX = { { 28389.119, 77.650, 33723.108 }, { 59.162, 18.100, 84.585 } },
	PAV = { { 28389.647, 71.000, 33728.539 }, { 58.747, 0.000, 72.921 } },
	SGN = { { 28390.016, 77.200, 33728.512 }, { 53.567, 12.400, 73.476 } },
	SOF = { { 28400.598, 81.800, 33728.894 }, { 33.743, 0.000, 69.381 } },
}
-- walls the player touches: middle, size, turn (radians round Y)
local BOX = {
	{ { 28387.784, 70.000, 33724.926 }, { 39.600, 2.000, 64.800 }, 0.26180, "Floor" },
	{ { 28381.476, 70.000, 33762.583 }, { 7.920, 2.000, 4.683 }, 0.26180, "Floor" },
	{ { 28389.401, 70.000, 33761.558 }, { 7.920, 2.000, 6.805 }, 0.26180, "Floor" },
	{ { 28397.325, 70.000, 33760.533 }, { 7.920, 2.000, 8.927 }, 0.26180, "Floor" },
	{ { 28405.250, 70.000, 33759.508 }, { 7.920, 2.000, 11.049 }, 0.26180, "Floor" },
	{ { 28413.058, 70.000, 33758.048 }, { 7.920, 2.000, 12.271 }, 0.26180, "Floor" },
	{ { 28398.600, 70.000, 33763.050 }, { 40.800, 2.000, 4.100 }, -0.00000, "Floor" },
	{ { 28368.742, 75.000, 33731.520 }, { 0.600, 10.000, 68.883 }, 0.26180, "Wall" },
	{ { 28365.750, 75.000, 33696.976 }, { 11.500, 10.000, 0.600 }, 0.26180, "Wall" },
	{ { 28408.869, 76.000, 33725.954 }, { 0.600, 12.000, 70.300 }, 0.26180, "Wall" },
	{ { 28401.841, 76.390, 33753.046 }, { 0.460, 10.780, 0.460 }, 0.26180, "Post" },
	{ { 28414.495, 76.400, 33749.655 }, { 0.400, 10.800, 0.400 }, 0.26180, "Post" },
	{ { 28398.218, 76.390, 33739.523 }, { 0.460, 10.780, 0.460 }, 0.26180, "Post" },
	{ { 28410.871, 76.400, 33736.132 }, { 0.400, 10.800, 0.400 }, 0.26180, "Post" },
	{ { 28394.594, 76.390, 33726.000 }, { 0.460, 10.780, 0.460 }, 0.26180, "Post" },
	{ { 28407.248, 76.400, 33722.609 }, { 0.400, 10.800, 0.400 }, 0.26180, "Post" },
	{ { 28390.971, 76.390, 33712.477 }, { 0.460, 10.780, 0.460 }, 0.26180, "Post" },
	{ { 28403.625, 76.400, 33709.086 }, { 0.400, 10.800, 0.400 }, 0.26180, "Post" },
	{ { 28387.347, 76.390, 33698.954 }, { 0.460, 10.780, 0.460 }, 0.26180, "Post" },
	{ { 28400.001, 76.400, 33695.563 }, { 0.400, 10.800, 0.400 }, 0.26180, "Post" },
	{ { 28387.127, 76.750, 33689.437 }, { 23.700, 13.500, 11.500 }, 0.26180, "Office" },
	{ { 28372.779, 75.000, 33695.196 }, { 7.000, 10.000, 0.800 }, 0.26180, "Wall" },
	{ { 28369.117, 76.000, 33701.043 }, { 6.700, 10.000, 1.400 }, 0.26180, "Feature" },
	{ { 28364.925, 73.700, 33705.584 }, { 4.000, 5.400, 1.300 }, 0.57596, "Booth" },
	{ { 28379.050, 75.350, 33764.300 }, { 0.900, 9.700, 1.200 }, -0.00000, "Gate" },
	{ { 28396.550, 75.350, 33764.300 }, { 0.900, 9.700, 1.200 }, -0.00000, "Gate" },
	{ { 28387.800, 81.800, 33764.350 }, { 18.400, 3.200, 1.300 }, -0.00000, "Gate" },
	{ { 28398.075, 74.950, 33764.425 }, { 2.050, 8.900, 1.550 }, -0.00000, "Pillar" },
	{ { 28375.250, 75.000, 33764.300 }, { 6.500, 10.000, 0.600 }, -0.00000, "Fence" },
	{ { 28414.300, 75.250, 33761.900 }, { 8.200, 10.500, 5.400 }, -0.00000, "Hut" },
	{ { 28411.247, 71.850, 33748.351 }, { 2.600, 1.700, 4.600 }, 0.26180, "Bench" },
}
local MAT = {
	MIX = { tex = "mix", shadow = true, thin = true },
	PAV = { tex = "pav" },
	CON = { tex = "con" },
	SGN = { sa = { C = "sgn", E = "sgn_e" }, glow = 1.8, thin = true },
	SOF = { sa = { C = "sof", E = "sof_e" }, glow = 2.2, thin = true },
}
local FR = CFrame.fromMatrix(V(28392.0, 0, 33765.0), V(1.0, 0, 0.0), Vector3.yAxis) -- a = X, b = Z of this frame
local function put(a, y, b) return FR * CFrame.new(a, y, b) end

local T = { n = 0, m = 0 }
local function store()
	local s = SS:FindFirstChild(NAME .. "Old") or Instance.new("Folder")
	s.Name, s.Parent = NAME .. "Old", SS
	return s
end
function T.note(o, key, v)
	local h = Instance.new("ObjectValue")
	h.Name, h.Value, h.Parent = key, v, o
end
function T.away(p) -- out of the world, back with undo()
	if not p then return end
	T.note(p, "Home31", p.Parent)
	p.Parent = store()
	T.n += 1
end
function T.alter(p, props) -- the old one waits in the store, a changed copy stands in its place under the same name
	if not p then return nil end
	local c, home = p:Clone(), p.Parent
	for k, v in props do
		if k == "bare" then for _, x in c:GetChildren() do if x:IsA("Texture") or x:IsA("Decal") or x:IsA("SurfaceGui") then x:Destroy() end end else c[k] = v end
	end
	T.away(p)
	CS:AddTag(c, NAME .. "New")
	c.Parent = home
	T.m += 1
	return c
end
function T.span(p, a0, a1, y0, y1, b0, b1, more) -- the same part with other ends
	local t = more or {}
	t.Size, t.CFrame = V(a1 - a0, y1 - y0, b1 - b0), put((a0 + a1) / 2, (y0 + y1) / 2, (b0 + b1) / 2)
	return T.alter(p, t)
end
function T.each(folder, names, fn) -- fn(part, a, y, b) for every child (deep) with one of the names
	if not folder then return end
	local want = {}
	for _, n in names do want[n] = true end
	for _, d in folder:GetDescendants() do
		if want[d.Name] and (d:IsA("BasePart") or d:IsA("Model")) and d:IsDescendantOf(folder) then
			local q = FR:PointToObjectSpace(d:GetPivot().Position)
			fn(d, q.X, q.Y, q.Z)
		end
	end
end
function T.new(parent, name, a0, a1, y0, y1, b0, b1, props)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanTouch, p.TopSurface, p.BottomSurface = name, true, false, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.CFrame = V(a1 - a0, y1 - y0, b1 - b0), put((a0 + a1) / 2, (y0 + y1) / 2, (b0 + b1) / 2)
	for k, v in props or {} do p[k] = v end
	CS:AddTag(p, NAME .. "New")
	p.Parent = parent
	return p
end
function T.save(a0, a1, y0, y1, b0, b1) -- keeps the ground of this box for undo()
	local lo, hi = V(1e9, y0, 1e9), V(-1e9, y1, -1e9)
	for _, a in { a0, a1 } do for _, b in { b0, b1 } do local q = put(a, 0, b).Position lo, hi = V(math.min(lo.X, q.X), y0, math.min(lo.Z, q.Z)), V(math.max(hi.X, q.X), y1, math.max(hi.Z, q.Z)) end end
	local r0, r1 = V(lo.X // 4 - 1, lo.Y // 4 - 1, lo.Z // 4 - 1), V(hi.X // 4 + 1, hi.Y // 4 + 1, hi.Z // 4 + 1)
	local s = workspace.Terrain:CopyRegion(Region3int16.new(Vector3int16.new(r0.X, r0.Y, r0.Z), Vector3int16.new(r1.X, r1.Y, r1.Z)))
	s.Name = "Ground"
	s:SetAttribute("Corner", r0)
	s.Parent = store()
end
function T.paint(a0, a1, y0, y1, b0, b1, from, to) -- other ground material inside this turned box (call T.save first)
	for a = a0 + 2, a1 - 2, 4 do
		for b = b0 + 2, b1 - 2, 4 do
			local c = put(a, 0, b).Position
			local x, z = c.X // 4 * 4, c.Z // 4 * 4
			for _, f in from do workspace.Terrain:ReplaceMaterial(Region3.new(V(x, y0 // 4 * 4, z), V(x + 4, y1 // 4 * 4 + 4, z + 4)), 4, f, to) end
		end
	end
end
function T.top(a, b, ex) -- height of what lies under a point (parts of `ex` do not count)
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, ex or {}
	local h = workspace:Raycast(put(a, 200, b).Position, V(0, -190, 0), rp)
	return h and h.Position.Y
end
local function look(p, t, pic)
	local s = Instance.new("SurfaceAppearance")
	local W = { C = "ColorMap", N = "NormalMap", R = "RoughnessMap", M = "MetalnessMap" }
	for k, n in t do
		if k == "E" then s.EmissiveMaskContent = Content.fromUri("rbxassetid://" .. pic[n]) else s[W[k]] = "rbxassetid://" .. pic[n] end
	end
	s.EmissiveStrength = 0
	s.Parent = p
	return s
end
local function dress(d, k, e, pic)
	for _, x in d:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
	local t = MAT[k]
	d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = k, true, false, false, false
	d.CollisionFidelity, d.RenderFidelity = Enum.CollisionFidelity.Box, t.thin and Enum.RenderFidelity.Precise or Enum.RenderFidelity.Automatic
	d.DoubleSided, d.TextureID, d.Size, d.CFrame = t.two == true, "", V(unpack(e[2])), CFrame.new(unpack(e[1]))
	-- (Fabric is matte: SmoothPlastic mirrors the sun and headlights as a white glare on flat walls and floors)
	d.Material, d.Color, d.CastShadow = t.tex and Enum.Material.Fabric or Enum.Material.SmoothPlastic, C(255, 255, 255), t.shadow == true
	if t.tex then d.TextureID = "rbxassetid://" .. pic[t.tex] end
	if t.sa then
		local s = look(d, t.sa, pic)
		if t.alpha then s.AlphaMode = Enum.AlphaMode.Transparency end
		if t.tint then s.EmissiveTint = t.tint end
		if t.color then s.Color = t.color end
	end
	if t.glow then d:SetAttribute("Glow", t.glow) end
	if t.glow or t.nightonly then CS:AddTag(d, "FacadeNight") end -- (without Glow the game hides it by day)
end
local TURN = math.rad(15) -- the yard is turned against the street
local YD = FR * CFrame.Angles(0, TURN, 0) -- frame of the yard: a = across, b = to the street
local function inYard(p, more) -- middle of a part inside the plot
	local q = YD:PointToObjectSpace(p)
	return q.X > -14.5 - more and q.X < 27.5 + more and q.Z > -81 - more and q.Z < 0.27 * q.X + 0.5
end
-- floors under the drawn sheets: middle of the top (a, y, b), slope along a, slope along b, size
local FLOOR = {
	{ -17.00, 70.809, 2.42, 0.00861, -0.07050, 6.00, 2.0, 4.85 },
	{ -10.50, 70.881, 2.39, 0.01321, -0.04126, 7.00, 2.0, 4.79 },
	{ -10.50, 70.783, 6.75, 0.02643, 0.00000, 7.00, 2.0, 3.93 },
	{ -10.50, 70.461, 9.40, 0.02643, -0.47304, 7.00, 2.0, 1.36 },
	{ -3.50, 70.957, 2.36, 0.00857, -0.00953, 7.00, 2.0, 4.72 },
	{ -3.50, 70.935, 6.69, 0.01714, 0.00000, 7.00, 2.0, 3.93 },
	{ -3.50, 70.615, 9.33, 0.01774, -0.46998, 7.00, 2.0, 1.36 },
	{ 3.50, 71.024, 2.33, 0.01048, 0.01896, 7.00, 2.0, 4.66 },
	{ 3.50, 71.068, 6.62, 0.02095, 0.00000, 7.00, 2.0, 3.93 },
	{ 3.50, 70.752, 9.27, 0.02126, -0.46532, 7.00, 2.0, 1.36 },
	{ 9.50, 71.094, 2.30, 0.01333, 0.04961, 5.00, 2.0, 4.60 },
	{ 9.50, 71.208, 6.57, 0.02667, -0.00000, 5.00, 2.0, 3.93 },
	{ 9.50, 70.893, 9.21, 0.02683, -0.46311, 5.00, 2.0, 1.36 },
	{ 14.50, 71.143, 2.28, 0.00625, 0.07160, 5.00, 2.0, 4.56 },
	{ 14.50, 71.306, 6.52, 0.01250, 0.00000, 5.00, 2.0, 3.93 },
	{ 14.50, 70.987, 9.16, 0.01075, -0.46893, 5.00, 2.0, 1.36 },
	{ 19.50, 71.179, 2.26, 0.00792, 0.08803, 5.00, 2.0, 4.51 },
	{ 24.50, 71.217, 2.23, 0.00733, 0.10602, 5.00, 2.0, 4.46 },
}
-- trees and palms of the game: kind, x, y (foot), z, turn, width, height
local PLANT = {
	{ "Shade", 28375.00, 70.60, 33760.40, 40, 36.0, 40.0 },
}
local SRC = { -- (assets that are in the game already: Palms.luau, Trees31.luau)
	ToddyPalm = { model = 71632052131304, atlas = "rbxassetid://86989180507805", size = V(18.871, 64.621, 18.966), mid = V(0.122, 31.860, 0.369) },
	Shade = { model = 91489683436845, atlas = "rbxassetid://131985179606788" },
	RainA = { model = 91489683436845, atlas = "rbxassetid://131985179606788" },
	RainB = { model = 91489683436845, atlas = "rbxassetid://131985179606788" },
}
local function tilt(f, dy) -- frame of a floor: x and z along its slopes
	local x = FR:VectorToWorldSpace(V(1, f[4], 0)).Unit
	local z = FR:VectorToWorldSpace(V(0, f[5], 1)).Unit
	local y = z:Cross(x).Unit
	return CFrame.fromMatrix(put(f[1], f[2], f[3]).Position + y * dy, x, y)
end
local function floors(m)
	for _, f in FLOOR do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanTouch, p.CastShadow, p.Transparency = "Wall_Floor", true, false, false, 1
		p.Size, p.CFrame = V(f[6], f[7], f[8]), tilt(f, -f[7] / 2)
		p.Parent = m
	end
end
local function cut() -- (T.save first) no ground above 1.6 under a sheet
	for _, f in FLOOR do workspace.Terrain:FillBlock(tilt(f, -1.6 + 9), V(f[6], 18, f[8]), Enum.Material.Air) end
end
local function plants(m)
	local got, n = {}, 0
	for _, e in PLANT do
		local s = SRC[e[1]]
		got[s.model] = got[s.model] or IS:LoadAsset(s.model)
		local q = got[s.model]:FindFirstChild(e[1], true):Clone()
		local size, mid = s.size or q.Size, s.mid or q.Position
		local k = V(e[6] / math.max(size.X, size.Z), e[7] / size.Y, e[6] / math.max(size.X, size.Z))
		for _, x in q:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
		q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.CastShadow, q.DoubleSided = true, false, false, false, true, e[1] == "ToddyPalm"
		q.Material, q.Color, q.CollisionFidelity, q.RenderFidelity = Enum.Material.Plastic, C(255, 255, 255), Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
		q.Size, q.CFrame = size * k, CFrame.new(e[2], e[3], e[4]) * CFrame.Angles(0, math.rad(e[5]), 0) * CFrame.new(mid * k)
		local a = Instance.new("SurfaceAppearance")
		a.ColorMap, a.RoughnessMap, a.AlphaMode = s.atlas, "rbxassetid://129339459957618", Enum.AlphaMode.Transparency
		a.Parent = q
		q.Parent = m
		if e[1] ~= "ToddyPalm" then -- (a palm's drum has its own box)
			local p = Instance.new("Part")
			p.Name, p.Anchored, p.CanTouch, p.Transparency, p.Size, p.CFrame = "Wall_Trunk", true, false, 1, V(1.8, 12, 1.8), CFrame.new(e[2], e[3] + 6, e[4])
			p.Parent = m
		end
		n += 1
	end
	for _, a in got do a:Destroy() end
	return n
end
local function keep(a0, a1, b0, b1, turn) -- the client builds none of its trees, fences or houses in this box
	local KO = game:GetService("ReplicatedStorage"):FindFirstChild("YgnKit")
	KO = KO and KO:FindFirstChild("KeepOut")
	if not KO then return end
	local k = Instance.new("Part")
	k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch = NAME, true, 1, false, false, false
	k.Size, k.CFrame = V(a1 - a0, 60, b1 - b0), put((a0 + a1) / 2, 70, (b0 + b1) / 2) * CFrame.Angles(0, turn or 0, 0)
	CS:AddTag(k, NAME .. "New")
	k.Parent = KO
end
local function old(T, home, m, pic)
	-- the four-storey filler block of the map stands on this plot (shell at 28385, 33716), with it everything loose inside the plot; never roads or landmarks
	local map, gone, seen = workspace.Yangon1to1, {}, {}
	local keepOff = { map:FindFirstChild("Roads"), map:FindFirstChild("Landmarks") }
	for _, p in workspace:GetPartBoundsInBox(YD * CFrame.new(6.5, 95, -38), V(60, 70, 100)) do
		local bad = not p:IsDescendantOf(map) or p:GetAttribute("RoadBox") ~= nil or seen[p]
		for _, k in keepOff do bad = bad or p:IsDescendantOf(k) end
		if not bad and inYard(p.Position, 0) and math.max(p.Size.X, p.Size.Z) < 95 then
			seen[p] = true
			table.insert(gone, ("%s %.0f,%.0f"):format(p.Name, p.Position.X, p.Position.Z))
			T.away(p)
		end
	end
	print(NAME, "taken from the plot:", #gone > 0 and table.concat(gone, "; ") or "nothing: is the filler block part of a bigger piece? see M.look()")
	-- the client's detail of that block (its 256-stud kit tile), its trees and its walls
	keep(0, 1, 0, 1)
	for _, k in CS:GetTagged(NAME .. "New") do
		if k.Parent and k.Parent.Name == "KeepOut" then k.Size, k.CFrame = V(52, 90, 88), YD * CFrame.new(9.5, 85, -43.5) end
	end
	T.save(-45, 40, 60, 84, -92, 12)
	cut()
	workspace.Terrain:FillBlock(YD * CFrame.new(6.5, 69.8 + 9, -36), V(40.5, 18, 73), Enum.Material.Air) -- no grass through the pavers
	-- three lamps under the ceiling: night only, no shadows
	for _, b in { -14, -34, -54 } do
		local p = T.new(m, "CeilingLamp", 0, 1, 80.6, 81, 0, 1, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
		p.CFrame = YD * CFrame.new(17, 80.6, b)
		local l = Instance.new("PointLight")
		l.Range, l.Brightness, l.Color, l.Shadows, l.Parent = 32, 1.4, C(255, 236, 212), false, p
		CS:AddTag(l, "DayOff")
	end
end
function M.look()
	local seen, o = {}, {}
	for _, b in BOX do
		for _, p in workspace:GetPartBoundsInBox(CFrame.new(unpack(b[1])) * CFrame.Angles(0, b[3], 0), V(unpack(b[2]))) do seen[p:GetFullName()] = (seen[p:GetFullName()] or 0) + 1 end
	end
	for k, n in seen do table.insert(o, k .. " x" .. n) end
	table.sort(o)
	return "in the way of the new walls now:\n" .. table.concat(o, "\n")
end
function M.go(id, pic)
	M.undo()
	local home = HOME()
	assert(home, NAME .. ": the old place is not there")
	local a, m, n, miss = IS:LoadAsset(id), Instance.new("Model"), 0, {}
	m.Name = NAME
	for k in MAT do if NEW[k] then miss[k] = true end end
	for _, d in a:GetDescendants() do
		local k = d:IsA("MeshPart") and d.Name:match("^RIDM31_(%u+)")
		if k and NEW[k] then
			dress(d, k, NEW[k], pic)
			d.Parent, miss[k] = m, nil
			n += 1
		end
	end
	a:Destroy()
	for _, b in BOX do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanTouch, p.CastShadow, p.Transparency = "Wall_" .. b[4], true, false, false, 1
		p.Size, p.CFrame = V(unpack(b[2])), CFrame.new(unpack(b[1])) * CFrame.Angles(0, b[3], 0)
		p.Parent = m
	end
	T.n, T.m = 0, 0
	old(T, home, m, pic)
	floors(m)
	local grown = plants(m)
	CS:AddTag(m, NAME .. "New")
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	m.Parent = home
	local bad = {}
	for k in miss do table.insert(bad, k) end
	return ("%s: %d of 5 meshes in%s; %d old pieces put away, %d changed, %d trees or palms"):format(NAME, n, #bad > 0 and ", MISSING " .. table.concat(bad, " ") or "", T.n - T.m, T.m, grown)
end
function M.undo()
	local n = 0
	for _, p in CS:GetTagged(NAME .. "New") do p:Destroy() end
	local home = HOME()
	local cur = home and home:FindFirstChild(NAME)
	if cur then cur:Destroy() end
	local s = SS:FindFirstChild(NAME .. "Old")
	if s then
		for _, d in s:GetChildren() do
			local h = d:FindFirstChild("Home31")
			if d:IsA("TerrainRegion") then
				local c = d:GetAttribute("Corner")
				workspace.Terrain:PasteRegion(d, Vector3int16.new(c.X, c.Y, c.Z), true)
			elseif h then
				d.Parent = h.Value
				h:Destroy()
				n += 1
			end
		end
		s:Destroy()
	end
	return NAME .. ": " .. n .. " old pieces back"
end
function M.check() -- before go(): what is wrong now; after go(): must say "floors fine"
	local bad, o = 0, {}
	for _, f in FLOOR do
		local top = tilt(f, 0).Position
		local h = workspace:Raycast(top + V(0, 9, 0), V(0, -16, 0))
		local d = h and h.Position.Y - top.Y
		if not d or math.abs(d) > 0.3 then
			bad += 1
			if #o < 14 then table.insert(o, ("  a %.0f b %.0f: %s"):format(f[1], f[3], d and ("%s %+.1f"):format(h.Instance:GetFullName(), d) or "nothing")) end
		end
	end
	local cur = HOME():FindFirstChild("RiderMain31")
	local t = { cur and "stands in the map" or "not in the map", bad == 0 and ("floors fine (%d)"):format(#FLOOR) or ("%d of %d floor points are not on the sheet"):format(bad, #FLOOR) }
	if cur then
		local n, p, blank = 0, 0, {}
		for _, d in cur:GetChildren() do
			if d:IsA("MeshPart") then
				if SRC[d.Name] then
					p += 1
				else
					n += 1
				end
				if d.TextureID == "" and not d:FindFirstChildWhichIsA("SurfaceAppearance") then table.insert(blank, d.Name) end
			end
		end
		table.insert(t, ("%d meshes, %d trees or palms, without a picture: %s"):format(n, p, #blank > 0 and table.concat(blank, " ") or "none"))
	end
	return NAME .. ": " .. table.concat(t, "; ") .. (#o > 0 and "\n" .. table.concat(o, "\n") or "")
end
function M.done() -- after the owner's yes: the old pieces go for good (then undo() can only take the new ones away)
	local f = SS:FindFirstChild(NAME .. "Old")
	if f then f:Destroy() end
	return NAME .. ": old pieces deleted"
end
return M
