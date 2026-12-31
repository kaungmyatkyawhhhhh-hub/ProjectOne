--!nocheck
--[[ Waziya (Wazira) theatre, 327 Bogyoke Aung San Road, as reopened in July 2026, and the low house on its left. Notes and photo list: build/swarm31/wazira/NOTES.md.
Made by build/swarm31/wazira/spec.py, 1 Jan 2027. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.check())                -- the ground as it is; run it again after go()
	print(M.look())                 -- what stands there now and what go() would move (changes nothing)
	print(M.go(modelId, { det = 0, lit = 0, lit_e = 0, wal = 0 }))   -- picture ids; the model = new.glb uploaded
	print(M.undo())                 -- everything back as it was
	print(M.done())                 -- only after the yes: deletes the old pieces
Old parts are never deleted: they wait in ServerStorage.Waziya33Old. ]]
local M = {}
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, HOME = "Waziya33", function() return workspace.Yangon1to1.Landmarks end
-- mesh: middle, size (map studs)
local NEW = {
	DET = { { 36328.628, 60.800, 43587.958 }, { 123.752, 54.000, 136.593 } },
	LIT = { { 36329.606, 56.600, 43587.481 }, { 119.588, 40.400, 126.724 } },
	WAL = { { 36329.139, 59.700, 43588.389 }, { 121.278, 51.800, 135.694 } },
}
-- walls the player touches: middle, size, turn (radians round Y)
local BOX = {
	{ { 36359.872, 54.600, 43540.128 }, { 19.800, 40.400, 20.000 }, 3.10440, "Block" },
	{ { 36282.725, 54.600, 43537.258 }, { 19.800, 40.400, 20.000 }, 3.10440, "Block" },
	{ { 36348.205, 42.900, 43530.938 }, { 2.700, 15.000, 2.700 }, 3.10440, "Column" },
	{ { 36340.510, 42.900, 43530.652 }, { 2.700, 15.000, 2.700 }, 3.10440, "Column" },
	{ { 36328.019, 42.900, 43530.187 }, { 2.700, 15.000, 2.700 }, 3.10440, "Column" },
	{ { 36315.228, 42.900, 43529.711 }, { 2.700, 15.000, 2.700 }, 3.10440, "Column" },
	{ { 36302.737, 42.900, 43529.246 }, { 2.700, 15.000, 2.700 }, 3.10440, "Column" },
	{ { 36295.042, 42.900, 43528.960 }, { 2.700, 15.000, 2.700 }, 3.10440, "Column" },
	{ { 36344.326, 42.400, 43523.589 }, { 4.800, 16.000, 2.100 }, 3.10440, "Column" },
	{ { 36329.236, 42.400, 43523.027 }, { 4.800, 16.000, 2.100 }, 3.10440, "Column" },
	{ { 36314.546, 42.400, 43522.481 }, { 4.800, 16.000, 2.100 }, 3.10440, "Column" },
	{ { 36299.457, 42.400, 43521.919 }, { 4.800, 16.000, 2.100 }, 3.10440, "Column" },
	{ { 36321.804, 54.200, 43525.102 }, { 51.800, 7.600, 7.200 }, 3.10440, "Balcony" },
	{ { 36321.549, 52.200, 43531.948 }, { 57.400, 3.600, 6.500 }, 3.10440, "Balcony" },
	{ { 36319.569, 51.550, 43585.161 }, { 57.400, 34.300, 100.000 }, 3.10440, "Hall" },
	{ { 36321.579, 35.400, 43531.148 }, { 57.400, 2.000, 8.100 }, 3.10440, "Step" },
	{ { 36321.748, 35.150, 43526.601 }, { 57.400, 1.500, 1.000 }, 3.10440, "Step" },
	{ { 36281.048, 53.100, 43600.489 }, { 20.450, 37.400, 106.500 }, 3.10440, "Side" },
	{ { 36357.845, 51.550, 43594.591 }, { 19.800, 34.300, 89.000 }, 3.10440, "Hall" },
	{ { 36318.088, 53.900, 43645.147 }, { 58.900, 39.000, 20.000 }, 3.10440, "Hall" },
	{ { 36378.349, 48.700, 43585.447 }, { 18.900, 28.600, 106.800 }, 3.10440, "House" },
}
local MAT = {
	WAL = { tex = "wal", shadow = true, thin = true },
	DET = { tex = "det", shadow = true, thin = true },
	LIT = { sa = { C = "lit", E = "lit_e" }, glow = 1.6, thin = true },
}
local FR = CFrame.fromMatrix(V(36321.67, 0, 43528.7), V(-0.99931, 0, -0.03718), Vector3.yAxis) -- a = X, b = Z of this frame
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
local PLOT = { -68, 48.3, -126, 1.5 }
local GOES = { { 36314.1, 58.83, 43541.7, 53.5 }, { 36309.8, 71.7, 43637.7, 76.3 }, { 36309.5, 66.1, 43651.9, 65 }, { 36365, 67.3, 43623.3, 64.9 } } -- the map's own filler blocks on this plot: x, y, z, height
local KEEP = { { -30.4, 49.6, -126.6, 8.2 }, { -30.3, 48.4, -130.9, -102.1, 0.0231 }, { -69, -30.4, -109.4, 8.2 } } -- the client builds nothing in these boxes: a0, a1, b0, b1
local CUT = { { -28.7, 28.7, -7, 3, 35.8 } } -- no ground above this floor: a0, a1, b0, b1, y
local LAMP = { { -13, 49.4, 3, 26, 1.1, 255, 226, 180, true }, { 13, 49.4, 3, 26, 1.1, 255, 226, 180, false }, { -38.6, 37.4, 4.5, 22, 1, 255, 226, 180, false }, { 38.6, 37.4, 4.5, 22, 1, 255, 226, 180, false } } -- a, y, b, range, brightness, r, g, b, also on weak phones
local function list() -- what stands on the plot: filler blocks and loose pieces, never roads, landmarks or our own
	local map, out, seen, text = workspace.Yangon1to1, {}, {}, {}
	local off = { map:FindFirstChild("Roads"), map:FindFirstChild("Landmarks") }
	local function free(p)
		if seen[p] or not p:IsDescendantOf(map) or p:GetAttribute("RoadBox") ~= nil then return false end
		for _, k in off do if p:IsDescendantOf(k) then return false end end
		return true
	end
	for _, g in GOES do
		local hit = false
		for _, p in workspace:GetPartBoundsInBox(CFrame.new(g[1], g[2], g[3]), V(4, 4, 4)) do
			if free(p) and (p.Position - V(g[1], g[2], g[3])).Magnitude < 2.5 and math.abs(p.Size.Y - g[4]) < 3 then
				seen[p], hit = true, true
				table.insert(out, p)
			end
		end
		table.insert(text, ("block at %.0f, %.0f %s"):format(g[1], g[3], hit and "found" or "NOT FOUND, look at the spot"))
	end
	local a0, a1, b0, b1 = unpack(PLOT)
	for _, p in workspace:GetPartBoundsInBox(put((a0 + a1) / 2, LAMP[1][2] + 20, (b0 + b1) / 2), V(a1 - a0, 90, b1 - b0)) do
		local q = FR:PointToObjectSpace(p.Position)
		if free(p) and q.X > a0 and q.X < a1 and q.Z > b0 and q.Z < b1 and math.max(p.Size.X, p.Size.Z) < 95 then
			seen[p] = true
			table.insert(out, p)
			table.insert(text, ("loose %s %.0f, %.0f"):format(p.Name, p.Position.X, p.Position.Z))
		end
	end
	return out, table.concat(text, "; ")
end
-- floors under the drawn sheets: middle of the top (a, y, b), slope along a, slope along b, size
local FLOOR = {
}
-- trees and palms of the game: kind, x, y (foot), z, turn, width, height
local PLANT = {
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
	local out, text = list()
	print(NAME, text)
	for _, p in out do T.away(p) end
	for _, k in KEEP do keep(unpack(k)) end
	T.save(-74, 54, 20, 60, -132, 12)
	cut()
	for _, c in CUT do workspace.Terrain:FillBlock(put((c[1] + c[2]) / 2, c[5] + 8, (c[3] + c[4]) / 2), V(c[2] - c[1], 16, c[4] - c[3]), Enum.Material.Air) end
	for _, l in LAMP do -- small lamps: night only, off when far away, no shadows
		local p = T.new(m, "NightLamp", l[1] - 0.5, l[1] + 0.5, l[2] - 0.2, l[2] + 0.2, l[3] - 0.5, l[3] + 0.5, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
		local q = Instance.new("PointLight")
		q.Range, q.Brightness, q.Color, q.Shadows = l[4], l[5], C(l[6], l[7], l[8]), false
		CS:AddTag(q, "DayOff")
		CS:AddTag(q, "LODLight")
		if l[9] then CS:AddTag(q, "LowKeep") end
		q.Parent = p
	end
end
function M.look() -- reads only: what would go
	local out, text = list()
	return ("%s: %d parts would go. %s"):format(NAME, #out, text)
end
function M.go(id, pic)
	M.undo()
	local home = HOME()
	assert(home, NAME .. ": the old place is not there")
	local a, m, n, miss = IS:LoadAsset(id), Instance.new("Model"), 0, {}
	m.Name = NAME
	for k in MAT do if NEW[k] then miss[k] = true end end
	for _, d in a:GetDescendants() do
		local k = d:IsA("MeshPart") and d.Name:match("^WAZI33_(%u+)")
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
	return ("%s: %d of 3 meshes in%s; %d old pieces put away, %d changed, %d trees or palms"):format(NAME, n, #bad > 0 and ", MISSING " .. table.concat(bad, " ") or "", T.n - T.m, T.m, grown)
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
	local bad, o, skip = 0, {}, {} -- (our own walls, engines and pots stand on the floor: they are not counted)
	for _, d in HOME():FindFirstChild(NAME) and HOME():FindFirstChild(NAME):GetChildren() or {} do if d.Name ~= "Wall_Floor" then table.insert(skip, d) end end
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, skip
	for _, f in FLOOR do
		local top = tilt(f, 0).Position
		local h = workspace:Raycast(top + V(0, 9, 0), V(0, -16, 0), rp)
		local d = h and h.Position.Y - top.Y
		if not d or math.abs(d) > 0.3 then
			bad += 1
			if #o < 14 then table.insert(o, ("  a %.0f b %.0f: %s"):format(f[1], f[3], d and ("%s %+.1f"):format(h.Instance:GetFullName(), d) or "nothing")) end
		end
	end
	local cur = HOME():FindFirstChild("Waziya33")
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
function M.done() -- only after the owner's yes: the old pieces go for good
	local f = SS:FindFirstChild(NAME .. "Old")
	if f then f:Destroy() end
	return NAME .. ": old pieces deleted"
end
return M
