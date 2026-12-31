--!nocheck
--[[ Rider Auto, second round (JUDGE_2.md): matt fence along the whole front with one opening, flat concrete corner over the trench, one tree, darker and bluer metal, new emblem of our own.
Made by build/swarm31/hotels/luau31b.py, 31 Dec 2026. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.check())                -- the ground as it is; run it again after go()
	print(M.look())                 -- what stands there now and what go() would move (changes nothing)
	print(M.go(modelId, { fen = 0, mix = 0, white = 0, yard = 0 }))   -- picture ids; the model = new.glb uploaded
	print(M.undo())                 -- everything back as it was
Old parts are never deleted: they wait in ServerStorage.Rider31bOld. ]]
local M = {}
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, HOME = "Rider31b", function() return workspace.Yangon1to1.Landmarks end
-- mesh: middle, size (map studs)
local NEW = {
	FEN = { { 31636.891, 75.800, 31580.180 }, { 4.422, 6.000, 90.759 } },
	LET = { { 31644.450, 88.928, 31569.490 }, { 0.400, 3.884, 21.103 } },
	MIX = { { 31685.200, 88.100, 31563.500 }, { 102.400, 33.600, 129.800 } },
	YRD = { { 31656.500, 72.313, 31585.673 }, { 65.000, 3.627, 103.347 } },
}
-- walls the player touches: middle, size, turn (radians round Y)
local BOX = {
	{ { 31646.000, 79.800, 31612.200 }, { 2.000, 12.600, 2.000 }, -3.14159, "Column" },
	{ { 31646.000, 79.800, 31597.520 }, { 2.000, 12.600, 2.000 }, -3.14159, "Column" },
	{ { 31646.000, 79.800, 31550.480 }, { 2.000, 12.600, 2.000 }, -3.14159, "Column" },
	{ { 31646.000, 79.800, 31535.800 }, { 2.000, 12.600, 2.000 }, -3.14159, "Column" },
	{ { 31636.400, 77.500, 31616.400 }, { 1.000, 10.000, 1.000 }, -3.14159, "Pole" },
	{ { 31633.921, 72.545, 31606.000 }, { 0.159, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31633.762, 72.499, 31606.000 }, { 0.159, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31633.603, 72.454, 31606.000 }, { 0.159, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31633.445, 72.409, 31606.000 }, { 0.159, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31633.286, 72.364, 31606.000 }, { 0.159, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31633.774, 72.568, 31590.000 }, { 0.451, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31633.323, 72.546, 31590.000 }, { 0.451, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31632.872, 72.524, 31590.000 }, { 0.451, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31632.421, 72.502, 31590.000 }, { 0.451, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31631.970, 72.480, 31590.000 }, { 0.451, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31633.623, 72.600, 31574.000 }, { 0.753, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31632.870, 72.611, 31574.000 }, { 0.753, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31632.117, 72.621, 31574.000 }, { 0.753, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31631.364, 72.631, 31574.000 }, { 0.753, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31630.611, 72.642, 31574.000 }, { 0.753, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31633.480, 72.643, 31558.000 }, { 1.039, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31632.441, 72.697, 31558.000 }, { 1.039, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31631.401, 72.750, 31558.000 }, { 1.039, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31630.362, 72.804, 31558.000 }, { 1.039, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31629.323, 72.857, 31558.000 }, { 1.039, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31633.336, 72.695, 31542.000 }, { 1.327, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31632.009, 72.800, 31542.000 }, { 1.327, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31630.681, 72.904, 31542.000 }, { 1.327, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31629.354, 73.009, 31542.000 }, { 1.327, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31628.027, 73.114, 31542.000 }, { 1.327, 2.000, 16.000 }, -3.14159, "Apron" },
	{ { 31635.400, 75.400, 31561.600 }, { 1.000, 5.800, 53.600 }, -3.14159, "Fence" },
	{ { 31636.950, 75.400, 31619.000 }, { 3.875, 5.800, 13.021 }, -3.14159, "Fence" },
	{ { 31638.900, 76.750, 31534.200 }, { 7.800, 6.500, 0.400 }, -3.14159, "Gate" },
}
local MAT = {
	MIX = { tex = "mix", shadow = true, thin = true },
	YRD = { tex = "yard" },
	LET = { tex = "white", thin = true },
	FEN = { tex = "fen", thin = true, shadow = true },
}
local FR = CFrame.fromMatrix(V(31689.0, 0, 31574.0), V(-1.0, 0, 0.0), Vector3.yAxis) -- a = X, b = Z of this frame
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
-- floors under the drawn sheets: middle of the top (a, y, b), slope along a, slope along b, size
local FLOOR = {
	{ 6.94, 73.189, -59.19, -0.00045, 0.04777, 13.87, 2.0, 7.39 },
	{ 6.94, 73.524, -51.56, -0.00008, 0.03312, 13.87, 2.0, 7.87 },
	{ 6.94, 73.610, -43.69, 0.00000, 0.00000, 13.87, 2.0, 7.87 },
	{ 20.81, 73.179, -59.25, -0.00052, 0.04863, 13.87, 2.0, 7.52 },
	{ 20.81, 73.523, -51.56, -0.00011, 0.03363, 13.87, 2.0, 7.87 },
	{ 20.81, 73.610, -43.69, 0.00000, 0.00000, 13.87, 2.0, 7.87 },
	{ 34.68, 73.169, -59.32, -0.00043, 0.04922, 13.87, 2.0, 7.65 },
	{ 34.68, 73.521, -51.56, -0.00021, 0.03433, 13.87, 2.0, 7.87 },
	{ 34.68, 73.610, -43.69, -0.00000, 0.00000, 13.87, 2.0, 7.87 },
	{ 47.70, 73.146, -59.43, -0.00549, 0.03867, 12.19, 2.0, 7.87 },
	{ 48.14, 73.438, -51.56, -0.02074, 0.03321, 13.06, 2.0, 7.87 },
	{ 48.55, 73.541, -43.69, -0.01767, -0.00007, 13.87, 2.0, 7.87 },
}
-- trees and palms of the game: kind, x, y (foot), z, turn, width, height
local PLANT = {
	{ "Shade", 31644.40, 73.54, 31626.00, 60, 21.5, 33.0 },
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
	local live = home:FindFirstChild("RiderFront31")
	assert(live, "RiderFront31 has to stand in the map first")
	T.away(live) -- waits whole in ServerStorage; its invisible KeepOut box stays
	m.Name = "RiderFront31"
	-- the corner south of the hall: the concrete lid and what stood in the trench (loose map parts only, never roads or the built city)
	local map, gone = workspace.Yangon1to1, {}
	for _, p in workspace:GetPartBoundsInBox(put(27, 73.5, -52), V(56, 9, 22)) do
		local q = FR:PointToObjectSpace(p.Position)
		if p:IsDescendantOf(map) and not p:IsDescendantOf(map.Roads) and not p:GetAttribute("RoadBox") and not p:IsDescendantOf(m) and q.X > 0 and q.X < 54 and q.Z > -64 and q.Z < -40.5
			and math.max(p.Size.X, p.Size.Z) < 70 and p.Position.Y + p.Size.Y / 2 < 80 then
			table.insert(gone, p.Name .. " " .. math.floor(q.X) .. "," .. math.floor(q.Z))
			T.away(p)
		end
	end
	print(NAME, "taken from the corner:", #gone > 0 and table.concat(gone, "; ") or "nothing (then the lid is part of a bigger piece: see check())")
	keep(0, 53, -63, -43)
	T.save(-4, 60, 60, 84, -72, -38)
	cut()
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
		local k = d:IsA("MeshPart") and d.Name:match("^RIDE31_(%u+)")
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
	return ("%s: %d of 4 meshes in%s; %d old pieces put away, %d changed, %d trees or palms"):format(NAME, n, #bad > 0 and ", MISSING " .. table.concat(bad, " ") or "", T.n - T.m, T.m, grown)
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
	local cur = HOME():FindFirstChild("RiderFront31")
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
return M
