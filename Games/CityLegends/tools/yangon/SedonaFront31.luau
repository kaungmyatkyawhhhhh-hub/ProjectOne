--!nocheck
--[[ Sedona Hotel, the front on Kabar Aye Pagoda Road after pictures of June to December 2026: railing wall, hedge, open gate, sign wall, guard hut. Second model: cut.glb, its id goes into ids.cut.
Made by build/swarm31/hotels/luau31.py, 31 Dec 2026. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.look())                 -- what stands there now and what go() would move (changes nothing)
	print(M.go(modelId, { cut = 0, hed = 0, leaf = 0, mix = 0, wal = 0, white = 0, wire = 0 }))   -- picture ids; the model = new.glb uploaded
	print(M.undo())                 -- everything back as it was
Old parts are never deleted: they wait in ServerStorage.SedonaFront31Old. ]]
local M = {}
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, HOME = "SedonaFront31", function() return workspace.Yangon1to1.Landmarks end
-- mesh: middle, size (map studs)
local NEW = {
	BAR = { { 34756.869, 52.962, 26689.808 }, { 82.784, 7.966, 627.352 } },
	HED = { { 34750.463, 55.813, 26659.601 }, { 46.891, 15.867, 309.581 } },
	LEF = { { 34746.858, 57.156, 26698.934 }, { 61.906, 21.407, 563.252 } },
	LET = { { 34769.073, 55.065, 26487.829 }, { 1.580, 2.611, 12.182 } },
	LMP = { { 34774.736, 55.542, 26460.062 }, { 16.828, 6.561, 57.255 } },
	MIX = { { 34757.263, 53.358, 26689.760 }, { 86.018, 19.415, 631.225 } },
	WAL = { { 34756.896, 50.745, 26689.870 }, { 83.560, 14.178, 628.089 } },
	WIR = { { 34757.547, 56.499, 26689.693 }, { 83.400, 6.295, 628.700 } },
}
-- walls the player touches: middle, size, turn (radians round Y)
local BOX = {
	{ { 34770.323, 54.633, 26474.835 }, { 2.800, 10.600, 2.800 }, -0.12271, "Pier" },
	{ { 34774.632, 54.756, 26439.900 }, { 2.800, 10.600, 2.800 }, -0.12271, "Pier" },
	{ { 34767.165, 50.502, 26489.005 }, { 4.000, 2.548, 24.900 }, -0.12271, "Bed" },
	{ { 34774.735, 50.723, 26427.620 }, { 4.000, 2.519, 20.400 }, -0.12271, "Bed" },
	{ { 34786.700, 54.573, 26435.700 }, { 6.000, 8.000, 6.000 }, -0.12271, "Hut" },
	{ { 34774.280, 54.684, 26474.617 }, { 4.200, 6.700, 0.400 }, -0.12271, "GateLeaf" },
	{ { 34775.993, 54.680, 26475.433 }, { 7.000, 6.700, 0.400 }, -0.12271, "GateLeaf" },
	{ { 34775.931, 54.678, 26475.930 }, { 7.000, 6.700, 0.400 }, -0.12271, "GateLeaf" },
	{ { 34778.417, 54.802, 26441.072 }, { 4.200, 6.700, 0.400 }, -0.12271, "GateLeaf" },
	{ { 34780.277, 54.803, 26440.696 }, { 7.000, 6.700, 0.400 }, -0.12271, "GateLeaf" },
	{ { 34769.635, 53.485, 26490.216 }, { 1.400, 8.400, 27.900 }, -0.12271, "SignWall" },
	{ { 34767.432, 52.585, 26508.086 }, { 1.200, 6.600, 8.110 }, -0.12271, "SideWall" },
	{ { 34764.851, 52.585, 26511.853 }, { 4.200, 6.600, 1.000 }, -0.12271, "Return" },
	{ { 34777.426, 53.585, 26427.045 }, { 1.200, 8.600, 23.400 }, -0.12271, "NorthWall" },
}
local MAT = {
	WAL = { tex = "wal", shadow = true },
	MIX = { tex = "mix", shadow = true, thin = true },
	BAR = { tex = "mix" },
	HED = { tex = "hed", shadow = true },
	LEF = { sa = { C = "leaf" }, alpha = true, two = true, thin = true },
	LET = { tex = "white", thin = true },
	LMP = { sa = { C = "white", E = "white" }, glow = 2.6, tint = C(255, 206, 140), thin = true },
	WIR = { sa = { C = "wire" }, alpha = true, two = true },
}
local FR = CFrame.fromMatrix(V(34769.5, 0, 26457.0), V(0.9924808384481666, 0, 0.12240010340365104), Vector3.yAxis) -- a = X, b = Z of this frame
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
-- the merged Sedona meshes without the old wall (cut.glb, uploaded as a second model: ids.cut)
local CUT = {
	{ k = "DRK", s = { 526.024, 301.349, 715.297 }, c = { 34995.610, 187.890, 26812.370 }, n = "SC31_DRK_0", nc = { 35100.341, 187.890, 26925.726 }, ns = { 316.561, 301.349, 488.585 } },
	{ k = "EAV", s = { 488.426, 39.585, 322.812 }, c = { 35017.530, 72.596, 26566.467 }, n = "SC31_EAV_1", nc = { 35083.840, 79.995, 26615.840 }, ns = { 355.805, 24.787, 224.066 } },
	{ k = "SED", s = { 518.808, 43.819, 559.295 }, c = { 35000.590, 58.711, 26942.659 }, n = "SC31_SED_2", nc = { 35000.590, 58.711, 26942.659 }, ns = { 518.808, 43.819, 559.295 } },
	{ k = "SEW", s = { 474.701, 25.080, 619.718 }, c = { 35020.300, 66.618, 26741.657 }, n = "SC31_SEW_3", nc = { 35100.195, 67.492, 26866.963 }, ns = { 314.911, 23.332, 369.106 } },
	{ k = "BLU", s = { 1.500, 9.229, 27.000 }, c = { 34733.160, 56.080, 26795.620 } },
	{ k = "CRM", s = { 448.846, 293.422, 674.862 }, c = { 34997.760, 193.280, 26741.110 }, n = "SC31_CRM_4", nc = { 34997.760, 193.280, 26741.110 }, ns = { 448.846, 293.422, 674.862 } },
	{ k = "MUW", s = { 318.915, 10.444, 488.695 }, c = { 34874.580, 49.280, 26952.820 }, n = "SC31_MUW_5", nc = { 34916.721, 47.801, 27100.761 }, ns = { 234.633, 7.485, 192.813 } },
	{ k = "MUW", s = { 43.075, 5.691, 334.833 }, c = { 34759.810, 53.860, 26542.630 } },
	{ k = "RED", s = { 3.686, 0.521, 26.798 }, c = { 34773.480, 53.670, 26457.090 } },
	{ k = "RTL", s = { 10.125, 1.612, 10.125 }, c = { 34786.770, 59.360, 26435.620 } },
	{ k = "SED", s = { 548.500, 20.793, 725.589 }, c = { 34988.300, 49.900, 26736.760 }, n = "SC31_SED_6", nc = { 35013.083, 49.119, 26737.100 }, ns = { 498.935, 19.232, 724.909 } },
	{ k = "WLT", s = { 427.601, 285.032, 286.446 }, c = { 34946.060, 195.510, 26926.850 }, n = "SC31_WLT_7", nc = { 35139.316, 333.117, 27023.372 }, ns = { 41.088, 9.819, 93.402 } },
}
local function old(T, home, m, pic)
	local sed = home:FindFirstChild("Sedona")
	assert(sed and pic.cut and pic.cut ~= 0, "Sedona or ids.cut (model id of cut.glb) is missing")
	local cut, done, bad = IS:LoadAsset(pic.cut), 0, {}
	for _, e in CUT do
		local hit
		for _, d in sed:GetDescendants() do
			if d:IsA("MeshPart") and d.Name:match("^%u+") == e.k and (d.Size - V(unpack(e.s))).Magnitude < 0.8 and (d.Position - V(unpack(e.c))).Magnitude < 4 then hit = d break end
		end
		local n = e.n and cut:FindFirstChild(e.n, true)
		if hit and not e.n then T.away(hit) done += 1
		elseif hit and n then
			local c = T.alter(hit, {})
			c:ApplyMesh(n)
			c.Size, c.CFrame = V(unpack(e.ns)), hit.CFrame.Rotation + V(unpack(e.nc))
			done += 1
		else table.insert(bad, e.k) end
	end
	cut:Destroy()
	print(NAME, "old meshes cut:", done, "of", #CUT, "not found:", table.concat(bad, " "))
	-- the board on posts that no picture shows
	local s = home:FindFirstChild("IrlSigns28Nov")
	T.away(s and s:FindFirstChild("Sedona_RoadSign"))
	-- old walls you touch: open where the new wall stands back (b -41..-19 and 19..45), and nothing across the gate
	for _, d in sed:GetDescendants() do
		if d:IsA("BasePart") and not d:IsA("MeshPart") and d.CanCollide and d.Transparency > 0.9 then
			local q, long = FR:PointToObjectSpace(d.Position), math.max(d.Size.X, d.Size.Z)
			local thin = math.min(d.Size.X, d.Size.Z)
			local b0, b1 = q.Z - long / 2, q.Z + long / 2
			local dir = d.Size.X > d.Size.Z and d.CFrame.RightVector or d.CFrame.LookVector
			local along = math.abs(dir:Dot(FR.LookVector)) > 0.97
			if d.Size.Y > 4 and thin < 3.2 and math.abs(q.X) < 3.5 and long < 12 and b0 > -42 and b1 < 46 then T.away(d) -- piers, old sign wall
			elseif d.Size.Y > 4 and thin < 3.2 and math.abs(q.X) < 6 and long >= 12 and along and b1 > -41 and b0 < 45 then
				for _, r in { { b0, math.min(b1, -41) }, { math.max(b0, 54.6), b1 } } do
					if r[2] - r[1] > 1 then T.new(sed, "WallKeep", q.X - thin / 2, q.X + thin / 2, q.Y - d.Size.Y / 2, q.Y + d.Size.Y / 2, r[1], r[2], { Transparency = 1, CastShadow = false }) end
				end
				T.away(d)
			end
		end
	end
	-- trees and palms of December whose trunk stands in a new wall, bed or the hut
	local tr = sed:FindFirstChild("Trees29")
	for _, t in tr and tr:GetChildren() or {} do
		local q = FR:PointToObjectSpace(t:GetPivot().Position)
		if q.X > -1 and q.X < 5.6 and q.Z > -42 and q.Z < 47 or (q.X > 6 and q.X < 20 and math.abs(q.Z + 23) < 5) then T.away(t) end
	end
	-- two lamps in the bed wash the sign, one under the hut's roof; off by day like every lamp
	for _, l in { { 1.6, 53.2, 24.5, 13, 1.1 }, { 1.6, 53.2, 31.5, 13, 1.1 }, { 11, 57.6, -20.5, 15, 0.8 } } do
		local p = T.new(m, "LampPoint", l[1] - 0.1, l[1] + 0.1, l[2] - 0.1, l[2] + 0.1, l[3] - 0.1, l[3] + 0.1, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
		local g = Instance.new("PointLight")
		g.Range, g.Brightness, g.Color, g.Shadows = l[4], l[5], C(255, 210, 150), false
		CS:AddTag(g, "DayOff")
		g.Parent = p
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
		local k = d:IsA("MeshPart") and d.Name:match("^SF31_(%u+)")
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
