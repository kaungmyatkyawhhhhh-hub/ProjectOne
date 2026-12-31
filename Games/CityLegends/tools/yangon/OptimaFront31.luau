--!nocheck
--[[ The front, yard and garden wall of Optima Werkz on Thanlwin Road after street pictures of 2023 and drone pictures of 2018. The four working bays stay where they are.
Made by build/swarm31/hotels/luau31.py, 31 Dec 2026. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.look())                 -- what stands there now and what go() would move (changes nothing)
	print(M.go(modelId, { mix = 0, red = 0, wall = 0, white = 0, wire = 0, yard = 0 }))   -- picture ids; the model = new.glb uploaded
	print(M.undo())                 -- everything back as it was
Old parts are never deleted: they wait in ServerStorage.OptimaFront31Old. ]]
local M = {}
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, HOME = "OptimaFront31", function() return workspace.Yangon1to1.Landmarks end
-- mesh: middle, size (map studs)
local NEW = {
	GLD = { { 31656.450, 97.889, 31456.487 }, { 0.000, 3.080, 37.706 } },
	GSD = { { 31656.700, 97.889, 31456.487 }, { 0.500, 3.080, 37.706 } },
	LMP = { { 31648.725, 92.625, 31455.000 }, { 16.250, 8.590, 53.662 } },
	MIX = { { 31675.200, 90.200, 31450.175 }, { 173.600, 32.600, 100.850 } },
	RED = { { 31664.100, 96.450, 31455.000 }, { 13.800, 7.300, 78.800 } },
	WAL = { { 31593.600, 78.500, 31450.000 }, { 1.700, 10.400, 99.800 } },
	WIR = { { 31593.600, 83.700, 31450.000 }, { 0.000, 1.600, 98.000 } },
	YRD = { { 31647.653, 74.764, 31456.650 }, { 52.694, 3.727, 91.300 } },
}
-- walls the player touches: middle, size, turn (radians round Y)
local BOX = {
	{ { 31633.113, 74.456, 31490.200 }, { 1.774, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31631.339, 74.342, 31490.200 }, { 1.774, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31629.565, 74.228, 31490.200 }, { 1.774, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31627.792, 74.114, 31490.200 }, { 1.774, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31626.018, 74.000, 31490.200 }, { 1.774, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31633.074, 74.517, 31472.600 }, { 1.852, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31631.222, 74.464, 31472.600 }, { 1.852, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31629.370, 74.411, 31472.600 }, { 1.852, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31627.518, 74.359, 31472.600 }, { 1.852, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31625.666, 74.306, 31472.600 }, { 1.852, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31633.035, 74.596, 31455.000 }, { 1.930, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31631.105, 74.621, 31455.000 }, { 1.930, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31629.174, 74.647, 31455.000 }, { 1.930, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31627.244, 74.673, 31455.000 }, { 1.930, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31625.314, 74.699, 31455.000 }, { 1.930, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31632.996, 74.676, 31437.400 }, { 2.008, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31630.987, 74.782, 31437.400 }, { 2.008, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31628.979, 74.888, 31437.400 }, { 2.008, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31626.970, 74.994, 31437.400 }, { 2.008, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31624.962, 75.100, 31437.400 }, { 2.008, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31633.002, 74.755, 31419.800 }, { 1.996, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31631.007, 74.941, 31419.800 }, { 1.996, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31629.011, 75.126, 31419.800 }, { 1.996, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31627.015, 75.311, 31419.800 }, { 1.996, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31625.020, 75.497, 31419.800 }, { 1.996, 2.000, 17.600 }, -3.14159, "Apron" },
	{ { 31636.800, 77.600, 31455.000 }, { 1.400, 4.200, 3.000 }, -3.14159, "Box" },
	{ { 31636.800, 77.600, 31420.200 }, { 1.400, 4.200, 3.000 }, -3.14159, "Box" },
	{ { 31636.000, 80.000, 31472.400 }, { 1.000, 9.000, 1.000 }, -3.14159, "Pole" },
	{ { 31637.400, 80.000, 31471.200 }, { 1.000, 9.000, 1.000 }, -3.14159, "Pole" },
	{ { 31636.000, 80.000, 31412.500 }, { 1.000, 9.000, 1.000 }, -3.14159, "Pole" },
	{ { 31636.000, 80.000, 31498.000 }, { 1.000, 9.000, 1.000 }, -3.14159, "Pole" },
	{ { 31593.600, 78.400, 31478.000 }, { 0.800, 9.000, 42.000 }, -3.14159, "Garden" },
	{ { 31593.600, 78.400, 31424.000 }, { 0.800, 9.000, 46.000 }, -3.14159, "Garden" },
	{ { 31593.600, 78.800, 31499.000 }, { 1.700, 10.600, 1.800 }, -3.14159, "Garden" },
	{ { 31593.600, 78.800, 31457.000 }, { 1.700, 10.600, 1.800 }, -3.14159, "Garden" },
	{ { 31593.600, 78.800, 31447.000 }, { 1.700, 10.600, 1.800 }, -3.14159, "Garden" },
	{ { 31593.600, 78.800, 31401.000 }, { 1.700, 10.600, 1.800 }, -3.14159, "Garden" },
	{ { 31592.100, 78.700, 31452.200 }, { 6.200, 9.600, 7.200 }, -3.14159, "Hut" },
	{ { 31645.500, 81.500, 31414.400 }, { 7.000, 12.000, 6.400 }, -3.14159, "Guard" },
}
local MAT = {
	RED = { tex = "red", shadow = true },
	MIX = { tex = "mix", shadow = true, thin = true },
	YRD = { tex = "yard" },
	WAL = { tex = "wall", shadow = true },
	WIR = { sa = { C = "wire" }, alpha = true, two = true, thin = true },
	LMP = { sa = { C = "white", E = "white" }, glow = 2.4, tint = C(255, 232, 196), thin = true },
	GLD = { tex = "white", thin = true },
	GSD = { tex = "white", thin = true },
}
local FR = CFrame.fromMatrix(V(31699.0, 0, 31455.0), V(-1.0, 0, 0.0), Vector3.yAxis) -- a = X, b = Z of this frame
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
local function old(T, home, m, pic)
	-- the hall behind the front is built by the game (Customs.lua); its old front skin is left out by VenueLooks.lua (apply_code31.py)
	-- 1. the uneven pavement and the white plastic fence on the corner across the road (about 31575, 31515) and what stands in the garden wall
	local spots = { { 31571, 31600, 31496, 31530 }, { 31583, 31601, 31398, 31460 }, { 31583, 31601, 31460, 31500 } }
	for _, q in spots do
		for _, p in workspace:GetPartBoundsInBox(CFrame.new((q[1] + q[2]) / 2, 77, (q[3] + q[4]) / 2), V(q[2] - q[1], 12, q[4] - q[3])) do
			local n = p.Name:lower()
			local inside = p.Position.X > q[1] and p.Position.X < q[2] and p.Position.Z > q[3] and p.Position.Z < q[4]
			local small = math.max(p.Size.X, p.Size.Z) < 60 and not p:IsA("Terrain") and not p:IsDescendantOf(m)
			if inside and small and (n:match("fence") or n:match("hedge") or n:match("wall") or n:match("barrier")) then T.away(p) end
		end
	end
	local KO = game:GetService("ReplicatedStorage"):FindFirstChild("YgnKit")
	KO = KO and KO:FindFirstChild("KeepOut")
	if KO then -- the client builds the near houses' fences and trees: none in the garden wall and none on the workshop's yard
		for _, b in { { 31589, 31450, 14, 104 }, { 31586, 31513, 26, 30 }, { 31640, 31455, 24, 94 } } do
			local k = Instance.new("Part")
			k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch = NAME, true, 1, false, false, false
			k.Size, k.CFrame = V(b[3], 60, b[4]), CFrame.new(b[1], 76, b[2])
			CS:AddTag(k, NAME .. "New")
			k.Parent = KO
		end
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
		local k = d:IsA("MeshPart") and d.Name:match("^OPTI31_(%u+)")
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
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	m.Parent = home
	local bad = {}
	for k in miss do table.insert(bad, k) end
	return ("%s: %d of 8 meshes in%s; %d old pieces put away, %d changed"):format(NAME, n, #bad > 0 and ", MISSING " .. table.concat(bad, " ") or "", T.n - T.m, T.m)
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
return M
