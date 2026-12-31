--!nocheck
--[[ The outside of the Novotel Yangon Max after real photos of 2025 and 2026: glass box on four bronze columns, panel walls, second door, tower over the lobby.
Made by build/swarm31/hotels/luau31.py, 31 Dec 2026. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.look())                 -- what stands there now and what go() would move (changes nothing)
	print(M.go(modelId, { gla = 0, gla_r = 0, gol = 0, gol_m = 0, gol_r = 0, hdg = 0, lit = 0, pan = 0, sof = 0, sof_e = 0, tow = 0, white = 0 }))   -- picture ids; the model = new.glb uploaded
	print(M.undo())                 -- everything back as it was
Old parts are never deleted: they wait in ServerStorage.Novotel31Old. ]]
local M = {}
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, HOME = "Novotel31", function() return workspace.Yangon1to1.Landmarks:FindFirstChild("NovotelYangonMax") end
-- mesh: middle, size (map studs)
local NEW = {
	GLA = { { 27486.182, 96.150, 30017.384 }, { 98.337, 67.300, 162.584 } },
	GOL = { { 27509.755, 75.054, 30046.428 }, { 41.386, 20.792, 50.661 } },
	HDG = { { 27581.145, 60.795, 30043.427 }, { 6.690, 2.789, 6.690 } },
	LET = { { 27504.404, 100.030, 30021.869 }, { 64.425, 42.403, 79.263 } },
	LIT = { { 27349.040, 117.621, 30029.943 }, { 375.508, 133.376, 206.370 } },
	NVY = { { 27504.164, 100.030, 30021.995 }, { 64.905, 42.403, 79.514 } },
	PAN = { { 27448.689, 126.000, 30018.332 }, { 177.181, 146.000, 208.449 } },
	SOF = { { 27506.586, 85.500, 30047.347 }, { 60.564, 0.000, 65.065 } },
	TOW = { { 27310.095, 123.500, 30027.157 }, { 301.123, 151.000, 220.157 } },
}
-- walls the player touches: middle, size, turn (radians round Y)
local BOX = {
	{ { 27517.136, 73.479, 30023.047 }, { 3.600, 24.042, 3.600 }, 0.28224, "Col" },
	{ { 27528.499, 73.989, 30062.233 }, { 3.600, 23.022, 3.600 }, 0.28224, "Col" },
	{ { 27491.012, 74.513, 30030.622 }, { 3.600, 21.975, 3.600 }, 0.28224, "Col" },
	{ { 27502.375, 75.023, 30069.808 }, { 3.600, 20.955, 3.600 }, 0.28224, "Col" },
	{ { 27448.769, 115.900, 30003.619 }, { 39.900, 14.000, 45.800 }, 0.28224, "Wall" },
	{ { 27474.682, 115.900, 30024.217 }, { 1.000, 14.000, 8.200 }, 0.28224, "WallS" },
	{ { 27451.500, 58.750, 29945.352 }, { 1.600, 9.500, 64.600 }, 0.28224, "WallN" },
	{ { 27451.692, 97.250, 29945.297 }, { 2.000, 23.500, 64.600 }, 0.28224, "Bay" },
	{ { 27452.280, 74.500, 29948.042 }, { 1.600, 22.000, 70.200 }, 0.28224, "NorthLow" },
	{ { 27471.413, 74.500, 30014.024 }, { 1.600, 22.000, 29.600 }, 0.28224, "MidLow" },
	{ { 27468.016, 99.200, 30002.307 }, { 1.600, 47.600, 54.000 }, 0.28224, "OverDoor" },
	{ { 27469.716, 77.000, 29989.319 }, { 8.900, 3.200, 31.200 }, 0.28224, "Canopy" },
	{ { 27469.441, 84.200, 30071.133 }, { 36.000, 60.400, 95.000 }, 0.28224, "Behind" },
	{ { 27506.586, 86.750, 30047.347 }, { 47.400, 2.500, 54.000 }, 0.28224, "BoxFloor" },
	{ { 27528.580, 105.750, 30040.969 }, { 1.600, 35.500, 54.000 }, 0.28224, "BoxE" },
	{ { 27499.233, 105.750, 30021.991 }, { 47.400, 35.500, 1.200 }, 0.28224, "BoxN" },
	{ { 27513.939, 105.750, 30072.702 }, { 47.400, 35.500, 1.200 }, 0.28224, "BoxS" },
	{ { 27504.775, 84.200, 30093.164 }, { 18.400, 60.400, 33.000 }, 0.28224, "Left" },
	{ { 27513.034, 117.700, 30090.769 }, { 1.200, 7.400, 33.000 }, 0.28224, "LeftE" },
	{ { 27508.435, 117.700, 30108.658 }, { 20.000, 7.400, 1.200 }, 0.28224, "LeftS" },
	{ { 27405.328, 149.000, 29975.713 }, { 74.000, 80.000, 88.000 }, 0.28224, "Tower" },
	{ { 27449.999, 147.500, 29968.902 }, { 15.600, 77.000, 25.800 }, 0.28224, "Slab" },
	{ { 27434.402, 150.500, 29928.758 }, { 8.000, 83.000, 22.000 }, 0.28224, "North" },
}
local MAT = {
	PAN = { tex = "pan", shadow = true, thin = true },
	TOW = { tex = "tow", shadow = true },
	GLA = { sa = { C = "gla", R = "gla_r" }, thin = true },
	LIT = { sa = { C = "lit", E = "white" }, nightonly = true, thin = true },
	GOL = { sa = { C = "gol", R = "gol_r", M = "gol_m" }, thin = true, shadow = true },
	SOF = { sa = { C = "sof", E = "sof_e" }, glow = 1.6, thin = true },
	LET = { sa = { C = "white", E = "white" }, glow = 1.6, thin = true },
	NVY = { tex = "white", thin = true },
	HDG = { tex = "hdg" },
}
local FR = CFrame.fromMatrix(V(27215.6, 0, 30211.9), V(0.96044, 0, -0.27851), Vector3.yAxis) -- a = X, b = Z of this frame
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
	local MA, PAVE = Enum.Material, C(67, 66, 69)
	local M0, F0, L0, P0 = home.Massing, home.Forecourt, home.Lobby, home.PoolDeck
	local R0 = home.Markers
	-- 1. the drawn shell of the old hotel: walls, windows, box, towers
	for _, n in { "TowerW1", "TowerW2", "TowerN" } do T.away(M0:FindFirstChild(n)) end
	T.each(M0, { "TowerLink", "FrontBlock", "FrontBlockW", "EntranceBox", "BoxFloor", "BoxHead", "BoxFrame", "BoxJoint", "NameBand", "BoxGlass", "BoxMullion", "FinWall", "BoxFin",
		"BoxFinLight", "BoxSideS", "LeftBlock", "FrontSlot", "SlotFin", "PanelJoint", "Parapet", "ParapetE", "FrontSkirtN", "FrontSkirtE", "PoolPodiumEast", "PodiumFace", "Pilaster", "PodiumLedge", "PodiumCornice" }, T.away)
	T.each(M0, { "ParapetW" }, function(p) T.span(p, 214.5, 215, 117.5, 120.9, -130, -112) end)
	T.each(M0, { "FrontRoof" }, function(p) T.span(p, 215.5, 262, 117.5, 117.6, -130, -126) end)
	T.each(M0, { "SouthSkirt" }, function(p) T.span(p, 62, 300, 53, 114.5, -17, -6) end)
	T.new(M0, "FrontFill", 227, 262, 85.5, 117.5, -130, -112, { Color = C(214, 212, 206), Material = MA.SmoothPlastic })
	T.new(M0, "FrontFillW", 215, 227, 85.5, 117.5, -130, -125.6, { Color = C(214, 212, 206), Material = MA.SmoothPlastic })
	-- 2. the pool deck follows the new edge: narrower south of the glass box
	local function deck(n, a0, a1, b0, b1) T.each(P0, { n }, function(p) T.span(p, a0, a1, 114.5, 117.5, b0, b1) end) end
	T.each(P0, { "DeckN" }, function(p) T.span(p, 232, 300.5, 114.5, 117.5, -112, -78) end)
	T.new(P0, "DeckNE", 300.5, 347.3, 114.5, 117.5, -102.7, -78, { Color = C(230, 214, 200), Material = MA.WoodPlanks })
	deck("DeckE", 340, 347.3, -78, -51.3)
	deck("DeckS", 232, 318.7, -34, -18.3)
	deck("DeckS2", 232, 300, -18.3, -6)
	deck("DeckSE", 290, 318.7, -52, -34)
	T.new(P0, "DeckLip", 318.7, 340, 114.5, 117.5, -52, -51.3, { Color = C(236, 214, 204), Material = MA.Brick })
	T.each(P0, { "Rail" }, function(p, a, _, b)
		if a > 340 or b < -100 then T.away(p) else T.span(p, 232, 300, 117.5, 121.3, -6.3, -6) end
	end)
	T.each(P0, { "Planter", "Soil", "ShrubRow", "Shrub", "BUSH" }, function(p, a, _, b) if a > 303 and b < -104 then T.away(p) end end)
	for _, d in P0:GetChildren() do -- whatever else stands on what is gone (green, cabana, palm planter, table)
		if d.Name ~= "Rail" and (d:IsA("BasePart") or d:IsA("Model")) then
			local q = FR:PointToObjectSpace(d:GetPivot().Position)
			if (q.X > 319 and q.Z > -50 or q.X > 303 and q.Z < -103.5 or q.X > 301 and q.Z > -17) and math.abs(q.Y - 120) < 14 and not d.Name:match("^Deck") then T.away(d) end
		end
	end
	-- 3. the way in: the real second door under its canopy (b -143) instead of the old opening (b -192)
	T.each(L0, { "GlassE" }, function(p, _, _, b) if b < -190 then T.span(p, 299.5, 299.8, 63.5, 85.5, -221, -152) else T.span(p, 299.5, 299.8, 63.5, 85.5, -134, -113) end end)
	T.each(L0, { "GlassHead" }, function(p) T.span(p, 299.5, 299.8, 75.4, 85.5, -152, -134) end)
	local mu = { [-200] = -186, [-184] = -169, [-160] = -152, [-136] = -134 }
	T.each(L0, { "Mullion" }, function(p, _, _, b) local n = mu[math.round(b)] if n then T.span(p, 299.4, 299.9, 63.5, 85.5, n - 0.25, n + 0.25) end end)
	T.each(L0, { "Transom" }, function(p) T.span(p, 299.4, 299.9, 75.4, 75.8, -221, -113) end)
	T.each(L0, { "Mat" }, function(p) T.span(p, 289, 299, 63.62, 63.7, -150, -136) end)
	local function mark(n, a, y, b) local p = R0:FindFirstChild(n) if p then T.alter(p, { CFrame = put(a, y, b) * (FR.Rotation:Inverse() * p.CFrame.Rotation) }) end end
	mark("ValetBay", 320, 62.1, -174)
	mark("Entrance", 304.5, 63.5, -143)
	mark("ValetStand", 304.6, 63.4, -160)
	mark("Route1", 322, 62.6, -140)
	mark("Route2", 346, 61.7, -118)
	-- 4. the court: one dark asphalt yard right up to the walls; fountains, sign block, old columns and small canopy go
	T.each(F0, { "BlackStrip", "ColumnDrum", "Column", "ColumnRing", "ColumnUplight", "Soffit", "SoffitRing", "SoffitRingGlow", "SoffitLattice", "SoffitDisc", "Chandelier", "Downlight", "CanopyLight", "ScannerArch",
		"SideDoorWall", "SideDoorGlass", "SideDoorFrame", "SideCanopy", "EntranceSign", "BasinStep", "Basin", "BasinWater", "Jet", "SignBlock", "SignBox", "LampPole", "LampDisc" }, T.away)
	T.each(F0, { "Paving", "PavingN", "PavingNW" }, function(p) T.alter(p, { Material = MA.Asphalt, MaterialVariant = "", Color = PAVE }) end)
	local xv, zv = FR:VectorToWorldSpace(V(1, -0.076, 0).Unit), FR:VectorToWorldSpace(V(0, 0.025, 1).Unit)
	local yv = zv:Cross(xv).Unit
	local function slab(a0, a1, b0, b1)
		local a, b = (a0 + a1) / 2, (b0 + b1) / 2
		local c = T.new(F0, "Paving", a0, a1, 0, 1, b0, b1, { Material = MA.Asphalt, Color = PAVE })
		c.CFrame = CFrame.fromMatrix(put(a, 63.6 - 0.076 * (a - 300) + 0.025 * (b + 180), b).Position - yv * 0.5, xv, yv)
	end
	slab(301.7, 349, -108, -50)
	slab(320.1, 349, -50, -8)
	slab(300.2, 320.1, -16.9, -8)
	T.new(F0, "Fill", 300, 349, 54, 58.6, -108, -8, { Color = C(110, 110, 112), Material = MA.Concrete })
	T.save(346, 410, 50, 72, -250, -8)
	T.paint(349, 390, 50, 72, -250, -8, { MA.Grass, MA.LeafyGrass, MA.Pavement, MA.Ground }, MA.Asphalt)
	T.paint(390, 409, 50, 72, -96, -8, { MA.Grass, MA.LeafyGrass, MA.Ground }, MA.Pavement)
	-- 5. the palm row: a square clipped hedge box round every palm at the road edge, instead of the long thin hedge
	local tpl = m:FindFirstChild("HDG")
	if tpl then
		tpl.Parent = nil
		T.each(F0, { "Hedge" }, T.away)
		local seen, n = {}, 0
		local ex = { home, m }
		for _, d in workspace.Yangon1to1:GetDescendants() do
			local nm = d.Name:lower()
			if (d:IsA("Model") or d:IsA("MeshPart")) and nm:match("palm") and not d:IsDescendantOf(P0) and not d:IsDescendantOf(L0) then
				local q = FR:PointToObjectSpace(d:GetPivot().Position)
				local key = math.round(q.Z / 5)
				if q.X > 384 and q.X < 412 and q.Z > -250 and q.Z < 0 and not seen[key] then
					local y = T.top(q.X + 3.4, q.Z, ex)
					if y and y > 50 and y < 70 then
						seen[key] = true
						local h = tpl:Clone()
						h.CFrame = CFrame.new(put(q.X, y + 0.75, q.Z).Position) -- (the mesh itself is already turned)
						h.Parent = m
						n += 1
					end
				end
			end
		end
		print(NAME, "hedge boxes round palms:", n)
	end
	-- the hotel is one piece for streaming: collision boxes and pictures arrive together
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
		local k = d:IsA("MeshPart") and d.Name:match("^NOVO31_(%u+)")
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
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	m.Parent = home
	local bad = {}
	for k in miss do table.insert(bad, k) end
	return ("%s: %d of 9 meshes in%s; %d old pieces put away, %d changed"):format(NAME, n, #bad > 0 and ", MISSING " .. table.concat(bad, " ") or "", T.n - T.m, T.m)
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
