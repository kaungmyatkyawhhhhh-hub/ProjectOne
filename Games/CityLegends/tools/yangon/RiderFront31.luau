--!nocheck
--[[ The front, roof, yard and white fence of Rider Auto Premium Exclusive on Thanlwin Road after the street photo of August 2026.
Made by build/swarm31/hotels/luau31.py, 31 Dec 2026. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.look())                 -- what stands there now and what go() would move (changes nothing)
	print(M.go(modelId, { mix = 0, white = 0, yard = 0 }))   -- picture ids; the model = new.glb uploaded
	print(M.undo())                 -- everything back as it was
Old parts are never deleted: they wait in ServerStorage.RiderFront31Old. ]]
local M = {}
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, HOME = "RiderFront31", function() return workspace.Yangon1to1.Landmarks end
-- mesh: middle, size (map studs)
local NEW = {
	LET = { { 31644.450, 88.928, 31569.490 }, { 0.400, 3.884, 21.103 } },
	MIX = { { 31685.200, 88.100, 31557.440 }, { 102.400, 33.600, 118.880 } },
	YRD = { { 31639.500, 72.513, 31574.000 }, { 31.000, 3.227, 80.000 } },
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
	{ { 31635.400, 75.800, 31547.900 }, { 0.800, 4.600, 26.200 }, -3.14159, "Fence" },
	{ { 31635.400, 75.800, 31588.500 }, { 0.800, 4.600, 11.000 }, -3.14159, "Fence" },
	{ { 31638.900, 76.750, 31534.200 }, { 7.800, 6.500, 0.400 }, -3.14159, "Gate" },
}
local MAT = {
	MIX = { tex = "mix", shadow = true, thin = true },
	YRD = { tex = "yard" },
	LET = { tex = "white", thin = true },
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
local function old(T, home, m, pic)
	-- nothing of the map is moved: the hall is built by the game, and VenueLooks.lua (apply_code31.py) leaves out its old drawn front.
	-- the client's near houses, fences and trees stay off the yard and off the fence line
	local KO = game:GetService("ReplicatedStorage"):FindFirstChild("YgnKit")
	KO = KO and KO:FindFirstChild("KeepOut")
	if KO then
		local k = Instance.new("Part")
		k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch = NAME, true, 1, false, false, false
		k.Size, k.CFrame = V(20, 60, 86), CFrame.new(31641, 74, 31574)
		CS:AddTag(k, NAME .. "New")
		k.Parent = KO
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
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	m.Parent = home
	local bad = {}
	for k in miss do table.insert(bad, k) end
	return ("%s: %d of 3 meshes in%s; %d old pieces put away, %d changed"):format(NAME, n, #bad > 0 and ", MISSING " .. table.concat(bad, " ") or "", T.n - T.m, T.m)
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
