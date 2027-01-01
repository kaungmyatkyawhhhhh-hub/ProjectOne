--!nocheck
--[[ The whole outside of the Novotel Yangon Max after four photos solved together (1 Jan 2027): glass box, towers, deck at 131, stone court, ramp to the car park along the south wall. Stands on Novotel31 and Novotel31b: undo this one first.
	print(M.way())                  -- what stands on the ramp and the court; run before go()
Made by build/swarm31/hotels/luau31b.py, 31 Dec 2026. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.check())                -- the ground as it is; run it again after go()
	print(M.look())                 -- what stands there now and what go() would move (changes nothing)
	print(M.go(modelId, { dek = 0, fld = 0, glb = 0, gls = 0, gol = 0, gol_m = 0, gol_r = 0, grn = 0, hdg = 0, lit = 0, pan = 0, red = 0, rmp = 0, roo = 0, roo_e = 0, sof = 0, sof_e = 0, til = 0, tow = 0, tow_e = 0, white = 0 }))   -- picture ids; the model = new.glb uploaded
	print(M.undo())                 -- everything back as it was
Old parts are never deleted: they wait in ServerStorage.NovotelMax35Old. ]]
local M = {}
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, HOME = "NovotelMax35", function() return workspace.Yangon1to1.Landmarks:FindFirstChild("NovotelYangonMax") end
-- mesh: middle, size (map studs)
local NEW = {
	DEK = { { 27453.824, 131.000, 30060.291 }, { 162.346, 0.000, 105.758 } },
	FLD = { { 27527.020, 61.735, 30018.229 }, { 147.684, 4.510, 193.864 } },
	GLB = { { 27424.994, 144.400, 30016.657 }, { 221.037, 136.400, 158.726 } },
	GLS = { { 27424.944, 138.300, 30016.680 }, { 220.983, 151.360, 158.726 } },
	GOL = { { 27509.755, 76.404, 30046.428 }, { 41.886, 23.092, 51.161 } },
	GRN = { { 27388.104, 137.200, 30059.092 }, { 279.019, 151.600, 185.913 } },
	HDG = { { 27436.908, 98.000, 30084.333 }, { 181.022, 73.200, 132.609 } },
	LET = { { 27451.715, 150.972, 30017.623 }, { 168.081, 144.197, 81.098 } },
	LIT = { { 27506.586, 113.000, 30047.347 }, { 60.417, 49.800, 65.163 } },
	NVY = { { 27451.589, 150.972, 30017.762 }, { 168.332, 144.197, 81.376 } },
	PAN = { { 27355.398, 140.000, 30046.004 }, { 373.406, 172.000, 263.794 } },
	RED = { { 27323.261, 211.000, 30016.828 }, { 211.186, 30.000, 101.054 } },
	RMP = { { 27453.866, 58.555, 30146.811 }, { 179.161, 7.951, 70.983 } },
	ROO = { { 27423.529, 138.300, 30017.014 }, { 218.637, 151.400, 158.876 } },
	SOF = { { 27506.586, 88.000, 30047.347 }, { 60.564, 0.000, 65.065 } },
	TIL = { { 27467.741, 129.010, 30058.091 }, { 113.226, 4.020, 68.900 } },
	TOW = { { 27356.210, 134.000, 30049.419 }, { 375.029, 168.000, 268.245 } },
	WIN = { { 27314.052, 168.400, 30002.186 }, { 288.062, 88.400, 166.449 } },
}
-- walls the player touches: middle, size, turn (radians round Y)
local BOX = {
	{ { 27517.136, 74.729, 30023.047 }, { 3.800, 26.542, 3.800 }, 0.28224, "Col" },
	{ { 27528.499, 75.239, 30062.233 }, { 3.800, 25.522, 3.800 }, 0.28224, "Col" },
	{ { 27491.012, 75.763, 30030.622 }, { 3.800, 24.475, 3.800 }, 0.28224, "Col" },
	{ { 27502.375, 76.273, 30069.808 }, { 3.800, 23.455, 3.800 }, 0.28224, "Col" },
	{ { 27400.373, 163.500, 29972.985 }, { 104.000, 65.000, 88.000 }, 0.28224, "Front" },
	{ { 27408.843, 163.500, 30020.507 }, { 38.200, 65.000, 8.000 }, 0.28224, "Front" },
	{ { 27359.511, 163.500, 30012.322 }, { 21.600, 65.000, 52.800 }, 0.28224, "Front" },
	{ { 27430.580, 163.500, 30004.624 }, { 12.400, 65.000, 23.200 }, 0.28224, "Front" },
	{ { 27439.396, 155.000, 29927.310 }, { 10.400, 82.000, 22.000 }, 0.28224, "Front" },
	{ { 27449.586, 156.250, 29972.146 }, { 11.000, 88.500, 30.200 }, 0.28224, "Front" },
	{ { 27312.140, 176.000, 30020.593 }, { 30.000, 90.000, 42.300 }, 0.28224, "LiftTower" },
	{ { 27279.895, 172.000, 30006.880 }, { 44.300, 82.000, 72.000 }, 0.28224, "Link" },
	{ { 27203.456, 134.000, 30040.760 }, { 56.000, 168.000, 88.500 }, 0.28224, "Rear" },
	{ { 27246.051, 140.750, 30028.408 }, { 32.700, 154.500, 88.500 }, 0.28224, "Rear" },
	{ { 27303.415, 97.250, 30047.955 }, { 140.000, 67.500, 178.000 }, 0.28224, "Podium" },
	{ { 27352.132, 89.250, 30140.552 }, { 182.000, 51.500, 27.000 }, 0.28224, "Podium" },
	{ { 27377.849, 97.250, 30026.371 }, { 15.000, 67.500, 178.000 }, 0.28224, "Podium" },
	{ { 27441.958, 95.250, 30065.047 }, { 86.600, 63.500, 68.000 }, 0.28224, "Podium" },
	{ { 27434.438, 129.000, 30039.115 }, { 86.600, 4.000, 14.000 }, 0.28224, "Deck" },
	{ { 27449.617, 129.000, 30091.459 }, { 86.600, 4.000, 13.000 }, 0.28224, "Deck" },
	{ { 27408.674, 129.000, 30075.219 }, { 17.000, 4.000, 41.000 }, 0.28224, "Deck" },
	{ { 27468.888, 92.500, 30105.133 }, { 62.000, 77.000, 24.000 }, 0.28224, "South" },
	{ { 27419.831, 99.800, 29971.507 }, { 76.200, 28.400, 96.000 }, 0.28224, "OverLobby" },
	{ { 27413.972, 122.500, 29973.206 }, { 64.000, 17.000, 96.000 }, 0.28224, "OverLobby" },
	{ { 27459.477, 122.500, 29993.329 }, { 12.200, 17.000, 32.000 }, 0.28224, "OverLobby" },
	{ { 27435.149, 108.300, 30024.332 }, { 76.200, 45.400, 14.000 }, 0.28224, "OverLobby" },
	{ { 27378.464, 108.300, 29983.607 }, { 10.000, 45.400, 96.200 }, 0.28224, "OverLobby" },
	{ { 27394.896, 108.300, 30040.273 }, { 10.000, 45.400, 5.800 }, 0.28224, "OverLobby" },
	{ { 27389.277, 108.300, 30034.718 }, { 2.300, 45.400, 8.000 }, 0.28224, "OverLobby" },
	{ { 27506.586, 107.500, 30047.347 }, { 47.400, 39.000, 54.000 }, 0.28224, "Box" },
	{ { 27499.902, 129.000, 30024.296 }, { 47.400, 4.000, 6.000 }, 0.28224, "Deck" },
	{ { 27513.131, 129.000, 30069.917 }, { 47.400, 4.000, 7.000 }, 0.28224, "Deck" },
	{ { 27523.927, 129.000, 30041.798 }, { 11.000, 4.000, 41.000 }, 0.28224, "Deck" },
	{ { 27426.442, 128.200, 30070.066 }, { 20.000, 2.400, 41.000 }, 0.28224, "PoolStep" },
	{ { 27528.580, 134.500, 30040.969 }, { 1.600, 7.000, 54.000 }, 0.28224, "Parapet" },
	{ { 27499.233, 134.500, 30021.991 }, { 47.400, 7.000, 1.200 }, 0.28224, "Parapet" },
	{ { 27515.091, 134.500, 30072.368 }, { 45.000, 7.000, 1.200 }, 0.28224, "Parapet" },
	{ { 27497.346, 133.500, 30093.757 }, { 1.000, 5.000, 30.000 }, 0.28224, "Parapet" },
	{ { 27495.621, 133.500, 30109.354 }, { 13.000, 5.000, 1.000 }, 0.28224, "Parapet" },
	{ { 27486.532, 133.000, 30110.324 }, { 5.000, 4.000, 1.000 }, 0.28224, "Parapet" },
	{ { 27460.244, 138.000, 30107.639 }, { 44.000, 14.000, 24.000 }, 0.28224, "StairHouse" },
	{ { 27462.078, 141.600, 30018.813 }, { 21.000, 21.200, 24.400 }, 0.28224, "GlassHouse" },
	{ { 27297.974, 134.000, 30061.507 }, { 90.000, 6.000, 25.000 }, 0.28224, "GreenRoof" },
	{ { 27348.261, 132.800, 30127.201 }, { 182.000, 3.600, 0.800 }, 0.28224, "DeckWall" },
	{ { 27250.285, 132.800, 30114.641 }, { 0.800, 3.600, 79.500 }, 0.28224, "DeckWall" },
	{ { 27469.322, 134.000, 30006.093 }, { 1.200, 6.000, 46.000 }, 0.28224, "DeckWall" },
	{ { 27367.641, 132.800, 30039.639 }, { 44.000, 3.600, 2.600 }, 0.28224, "Hedge" },
	{ { 27424.307, 132.800, 30023.207 }, { 30.000, 3.600, 2.600 }, 0.28224, "Hedge" },
	{ { 27451.788, 72.050, 29945.269 }, { 1.000, 27.100, 64.600 }, 0.28224, "FrontWall" },
	{ { 27472.565, 72.050, 30016.918 }, { 1.000, 27.100, 23.400 }, 0.28224, "FrontWall" },
	{ { 27476.798, 73.250, 30031.516 }, { 1.000, 29.500, 7.000 }, 0.28224, "FrontWall" },
	{ { 27465.045, 80.500, 29990.986 }, { 1.000, 10.200, 30.600 }, 0.28224, "FrontWall" },
	{ { 27461.564, 66.950, 29978.980 }, { 1.000, 16.900, 5.600 }, 0.28224, "FrontWall" },
	{ { 27468.805, 66.950, 30003.952 }, { 1.000, 16.900, 3.600 }, 0.28224, "FrontWall" },
	{ { 27484.318, 73.250, 30057.448 }, { 1.000, 29.500, 47.000 }, 0.28224, "FrontWall" },
	{ { 27329.448, 67.800, 29947.427 }, { 238.000, 35.600, 0.600 }, 0.28224, "NorthWall" },
	{ { 27469.716, 77.000, 29989.319 }, { 8.900, 3.200, 31.200 }, 0.28224, "Canopy" },
	{ { 27397.598, 59.000, 30175.262 }, { 54.000, 12.000, 1.000 }, 0.28224, "RampWall" },
	{ { 27428.332, 59.000, 30166.350 }, { 10.000, 12.000, 1.000 }, 0.28224, "RampWall" },
	{ { 27452.343, 59.000, 30159.387 }, { 40.000, 12.000, 1.000 }, 0.28224, "RampWall" },
	{ { 27503.727, 58.600, 30144.487 }, { 67.000, 11.200, 1.000 }, 0.28224, "RampWall" },
	{ { 27539.743, 58.200, 30134.043 }, { 8.000, 10.400, 1.000 }, 0.28224, "RampWall" },
	{ { 27366.730, 59.000, 30167.554 }, { 1.000, 12.000, 33.000 }, 0.28224, "RampEnd" },
	{ { 27447.886, 57.700, 30136.836 }, { 112.000, 9.400, 0.800 }, 0.28224, "RampWall" },
	{ { 27364.968, 57.700, 30156.092 }, { 2.000, 9.400, 10.000 }, 0.28224, "Mouth" },
	{ { 27446.494, 57.200, 30132.034 }, { 112.000, 8.400, 9.200 }, 0.28224, "Mouth" },
	{ { 27512.799, 60.950, 30111.141 }, { 27.000, 5.900, 14.000 }, 0.28224, "Bed" },
	{ { 27526.509, 60.950, 30104.562 }, { 3.000, 5.900, 9.000 }, 0.28224, "Bed" },
}
local MAT = {
	PAN = { tex = "pan", shadow = true, thin = true },
	TOW = { tex = "tow", shadow = true, thin = true },
	WIN = { sa = { C = "tow", E = "tow_e" }, glow = 1.5, thin = true },
	ROO = { sa = { C = "roo", E = "roo_e" }, glow = 1.6, thin = true },
	GLS = { tex = "gls", thin = true },
	GLB = { tex = "glb", thin = true },
	LIT = { sa = { C = "lit", E = "lit" }, nightonly = true, thin = true },
	GOL = { sa = { C = "gol", R = "gol_r", M = "gol_m" }, thin = true, shadow = true },
	SOF = { sa = { C = "sof", E = "sof_e" }, glow = 1.6, thin = true },
	LET = { sa = { C = "white", E = "white" }, glow = 1.6, thin = true },
	NVY = { tex = "white", thin = true },
	FLD = { tex = "fld", thin = true },
	RMP = { tex = "rmp", thin = true },
	DEK = { tex = "dek", thin = true },
	TIL = { tex = "til", thin = true },
	GRN = { tex = "grn", thin = true },
	HDG = { tex = "hdg", thin = true, shadow = true },
	RED = { tex = "red", thin = true },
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
local UP, DECK = 13.5, 131 -- the deck stood at 117.5
local YP, YL = 54.5, 63.5
local MO, M1 = 160, 188 -- the new way into the hall, in the south wall
local function shift(d, da, dy, db) -- part or model: a moved copy, the old one waits
	local by = FR:VectorToWorldSpace(V(da, dy, db))
	if d:IsA("BasePart") then return T.alter(d, { CFrame = d.CFrame + by }) end
	local c, home = d:Clone(), d.Parent
	T.away(d)
	CS:AddTag(c, NAME .. "New")
	c:PivotTo(c:GetPivot() + by)
	c.Parent = home
	T.m += 1
	return c
end
local function at(d)
	local q = FR:PointToObjectSpace(d:GetPivot().Position)
	return q.X, q.Y, q.Z
end
local function is(d) return d:IsA("BasePart") or d:IsA("Model") end
local FLOOR
local function sheetTop(a, b) -- height of our own floor boxes at this place
	local best
	for _, f in FLOOR do
		if math.abs(a - f[1]) <= f[6] / 2 and math.abs(b - f[3]) <= f[8] / 2 then
			local y = f[2] + (a - f[1]) * f[4] + (b - f[3]) * f[5]
			if not best or y > best then best = y end
		end
	end
	return best
end
-- invisible road and pavement boxes of the game that stand over the court, the ramp or the way in
local function roadBoxes()
	local o = {}
	local roads = workspace.Yangon1to1:FindFirstChild("Roads")
	if not roads then return o end
	local op = OverlapParams.new()
	op.FilterType, op.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { roads }
	for _, p in workspace:GetPartBoundsInBox(put(280, 62, -85), V(260, 24, 206), op) do
		if p.CanCollide and not p:IsA("MeshPart") then
			local high = false
			for i = -2, 2 do
				for k = -2, 2 do
					local w = (p.CFrame * CFrame.new(p.Size.X * i / 4, p.Size.Y / 2, p.Size.Z * k / 4)).Position
					local q = FR:PointToObjectSpace(w)
					local y = sheetTop(q.X, q.Z)
					if y and q.Y > y + 0.1 then high = true end
				end
			end
			if high then table.insert(o, p) end
		end
	end
	return o
end
function M.way() -- what else stands on the ramp and the court (buildings, trees, poles): look at it before go()
	local home, o, seen = HOME(), {}, {}
	for _, r in { { 157, 337, 52, 75, -7, 16 }, { 302, 402, 64.6, 80, -186, -8 } } do
		for _, p in workspace:GetPartBoundsInBox(put((r[1] + r[2]) / 2, (r[3] + r[4]) / 2, (r[5] + r[6]) / 2), V(r[2] - r[1], r[4] - r[3], r[6] - r[5])) do
			if not (home and p:IsDescendantOf(home)) then local n = p:GetFullName() seen[n] = (seen[n] or 0) + 1 end
		end
	end
	for n, k in seen do table.insert(o, n .. " x" .. k) end
	table.sort(o)
	return #o .. " kinds on the ramp or the court; road boxes that go: " .. #roadBoxes() .. "\n" .. table.concat(o, "\n")
end
-- floors under the drawn sheets: middle of the top (a, y, b), slope along a, slope along b, size
FLOOR = {
	{ 306.89, 62.993, -178.38, -0.06439, 0.00267, 11.19, 2.0, 15.25 },
	{ 306.89, 63.061, -163.12, -0.05412, 0.00828, 11.19, 2.0, 15.25 },
	{ 306.89, 63.189, -147.88, -0.05198, 0.00420, 11.19, 2.0, 15.25 },
	{ 306.89, 63.237, -132.62, -0.04215, 0.00241, 11.19, 2.0, 15.25 },
	{ 306.89, 63.269, -117.38, -0.03503, 0.00193, 11.19, 2.0, 15.25 },
	{ 306.89, 63.297, -102.12, -0.02899, 0.00172, 11.19, 2.0, 15.25 },
	{ 306.89, 63.322, -86.88, -0.02352, 0.00157, 11.19, 2.0, 15.25 },
	{ 306.89, 63.345, -71.62, -0.01857, 0.00139, 11.19, 2.0, 15.25 },
	{ 306.89, 63.364, -56.38, -0.01442, 0.00107, 11.19, 2.0, 15.25 },
	{ 306.89, 63.376, -41.12, -0.01167, 0.00055, 11.19, 2.0, 15.25 },
	{ 306.89, 63.381, -27.25, -0.01073, 0.00009, 11.19, 2.0, 12.50 },
	{ 318.08, 62.212, -178.38, -0.07191, 0.01104, 11.19, 2.0, 15.25 },
	{ 318.08, 62.390, -163.12, -0.06228, 0.01286, 11.19, 2.0, 15.25 },
	{ 318.08, 62.581, -147.88, -0.05395, 0.01147, 11.19, 2.0, 15.25 },
	{ 318.08, 62.731, -132.62, -0.04552, 0.00842, 11.19, 2.0, 15.25 },
	{ 318.08, 62.847, -117.38, -0.03825, 0.00694, 11.19, 2.0, 15.25 },
	{ 318.08, 62.947, -102.12, -0.03172, 0.00625, 11.19, 2.0, 15.25 },
	{ 318.08, 63.039, -86.88, -0.02565, 0.00576, 11.19, 2.0, 15.25 },
	{ 318.08, 63.122, -71.62, -0.01998, 0.00516, 11.19, 2.0, 15.25 },
	{ 318.08, 63.193, -56.38, -0.01505, 0.00405, 11.19, 2.0, 15.25 },
	{ 318.08, 63.241, -41.12, -0.01167, 0.00204, 11.19, 2.0, 15.25 },
	{ 318.08, 63.254, -27.25, -0.01118, -0.00011, 11.19, 2.0, 12.50 },
	{ 329.27, 61.397, -178.38, -0.07410, 0.01677, 11.19, 2.0, 15.25 },
	{ 329.27, 61.688, -163.12, -0.06307, 0.02099, 11.19, 2.0, 15.25 },
	{ 329.27, 61.992, -147.88, -0.05122, 0.01819, 11.19, 2.0, 15.25 },
	{ 329.27, 62.233, -132.62, -0.04339, 0.01368, 11.19, 2.0, 15.25 },
	{ 329.27, 62.425, -117.38, -0.03725, 0.01171, 11.19, 2.0, 15.25 },
	{ 329.27, 62.596, -102.12, -0.03096, 0.01082, 11.19, 2.0, 15.25 },
	{ 329.27, 62.756, -86.88, -0.02492, 0.01014, 11.19, 2.0, 15.25 },
	{ 329.27, 62.905, -71.62, -0.01883, 0.00933, 11.19, 2.0, 15.25 },
	{ 329.27, 63.035, -56.38, -0.01318, 0.00759, 11.19, 2.0, 15.25 },
	{ 329.27, 63.126, -41.12, -0.00849, 0.00407, 11.19, 2.0, 15.25 },
	{ 329.27, 63.133, -25.88, -0.00878, -0.00406, 11.19, 2.0, 15.25 },
	{ 332.93, 62.913, -12.62, -0.00382, -0.02165, 3.87, 2.0, 11.25 },
	{ 340.46, 60.514, -178.38, -0.08692, 0.02038, 11.19, 2.0, 15.25 },
	{ 340.46, 60.983, -163.12, -0.06261, 0.03434, 11.19, 2.0, 15.25 },
	{ 340.46, 61.446, -147.88, -0.04592, 0.02585, 11.19, 2.0, 15.25 },
	{ 340.46, 61.764, -132.62, -0.04039, 0.01726, 11.19, 2.0, 15.25 },
	{ 340.46, 62.012, -117.38, -0.03665, 0.01594, 11.19, 2.0, 15.25 },
	{ 340.46, 62.256, -102.12, -0.02978, 0.01525, 11.19, 2.0, 15.25 },
	{ 340.46, 62.480, -86.88, -0.02446, 0.01455, 11.19, 2.0, 15.25 },
	{ 340.46, 62.702, -71.62, -0.01736, 0.01402, 11.19, 2.0, 15.25 },
	{ 340.46, 62.900, -56.38, -0.01100, 0.01208, 11.19, 2.0, 15.25 },
	{ 340.46, 63.058, -41.12, -0.00362, 0.00839, 11.19, 2.0, 15.25 },
	{ 340.46, 63.109, -25.88, 0.00475, -0.00325, 11.19, 2.0, 15.25 },
	{ 340.46, 62.917, -10.62, 0.01914, -0.01890, 11.19, 2.0, 15.25 },
	{ 351.65, 59.919, -178.38, 0.02298, 0.02980, 11.19, 2.0, 15.25 },
	{ 351.65, 60.531, -163.12, 0.00159, 0.04428, 11.19, 2.0, 15.25 },
	{ 351.65, 61.086, -147.88, -0.00898, 0.03084, 11.19, 2.0, 15.25 },
	{ 351.65, 61.405, -132.62, -0.01562, 0.01935, 11.19, 2.0, 15.25 },
	{ 351.65, 61.671, -117.38, -0.01606, 0.01781, 11.19, 2.0, 15.25 },
	{ 351.65, 61.978, -102.12, -0.01427, 0.01728, 11.19, 2.0, 15.25 },
	{ 351.65, 62.237, -86.88, -0.01395, 0.01718, 11.19, 2.0, 15.25 },
	{ 351.65, 62.537, -71.62, -0.00965, 0.01870, 11.19, 2.0, 15.25 },
	{ 351.65, 62.793, -56.38, -0.00675, 0.01889, 11.19, 2.0, 15.25 },
	{ 351.65, 63.039, -41.12, -0.00025, 0.01794, 11.19, 2.0, 15.25 },
	{ 351.65, 63.233, -25.88, 0.01586, 0.00947, 11.19, 2.0, 15.25 },
	{ 351.65, 63.292, -10.62, 0.04849, 0.00850, 11.19, 2.0, 15.25 },
	{ 362.84, 60.414, -178.38, 0.04040, 0.01542, 11.19, 2.0, 15.25 },
	{ 362.84, 60.738, -163.12, 0.02248, 0.02669, 11.19, 2.0, 15.25 },
	{ 362.84, 61.088, -147.88, 0.00216, 0.02361, 11.19, 2.0, 15.25 },
	{ 362.84, 61.363, -132.62, 0.00130, 0.02016, 11.19, 2.0, 15.25 },
	{ 362.84, 61.625, -117.38, 0.00080, 0.01810, 11.19, 2.0, 15.25 },
	{ 362.84, 61.936, -102.12, 0.00067, 0.01694, 11.19, 2.0, 15.25 },
	{ 362.84, 62.194, -86.88, 0.00050, 0.01694, 11.19, 2.0, 15.25 },
	{ 362.84, 62.506, -71.62, 0.00054, 0.01926, 11.19, 2.0, 15.25 },
	{ 362.84, 62.772, -56.38, 0.00046, 0.02105, 11.19, 2.0, 15.25 },
	{ 362.84, 63.042, -41.12, 0.00058, 0.02263, 11.19, 2.0, 15.25 },
	{ 362.84, 63.317, -25.88, 0.00135, 0.02161, 11.19, 2.0, 15.25 },
	{ 362.84, 63.567, -10.62, 0.00127, 0.01643, 11.19, 2.0, 15.25 },
	{ 374.03, 60.574, -178.38, -0.00013, 0.01310, 11.19, 2.0, 15.25 },
	{ 374.03, 60.884, -163.12, 0.00417, 0.01957, 11.19, 2.0, 15.25 },
	{ 374.03, 61.161, -147.88, 0.01027, 0.01904, 11.19, 2.0, 15.25 },
	{ 374.03, 61.437, -132.62, 0.01084, 0.01829, 11.19, 2.0, 15.25 },
	{ 374.03, 61.705, -117.38, 0.01268, 0.01846, 11.19, 2.0, 15.25 },
	{ 374.03, 61.998, -102.12, 0.01069, 0.01794, 11.19, 2.0, 15.25 },
	{ 374.03, 62.268, -86.88, 0.01297, 0.01798, 11.19, 2.0, 15.25 },
	{ 374.03, 62.562, -71.62, 0.01052, 0.01822, 11.19, 2.0, 15.25 },
	{ 374.03, 62.828, -56.38, 0.01123, 0.01863, 11.19, 2.0, 15.25 },
	{ 374.03, 63.096, -41.12, 0.01062, 0.01945, 11.19, 2.0, 15.25 },
	{ 374.03, 63.369, -25.88, 0.00879, 0.01979, 11.19, 2.0, 15.25 },
	{ 374.03, 63.607, -10.62, 0.00630, 0.01366, 11.19, 2.0, 15.25 },
	{ 385.22, 60.576, -178.38, 0.00215, 0.01743, 11.19, 2.0, 15.25 },
	{ 385.22, 60.960, -163.12, 0.01027, 0.02426, 11.19, 2.0, 15.25 },
	{ 385.22, 61.280, -147.88, 0.01116, 0.01898, 11.19, 2.0, 15.25 },
	{ 385.22, 61.563, -132.62, 0.01149, 0.01818, 11.19, 2.0, 15.25 },
	{ 385.22, 61.841, -117.38, 0.01175, 0.01848, 11.19, 2.0, 15.25 },
	{ 385.22, 62.125, -102.12, 0.01177, 0.01865, 11.19, 2.0, 15.25 },
	{ 385.22, 62.409, -86.88, 0.01234, 0.01863, 11.19, 2.0, 15.25 },
	{ 385.22, 62.692, -71.62, 0.01224, 0.01816, 11.19, 2.0, 15.25 },
	{ 385.22, 62.960, -56.38, 0.01203, 0.01728, 11.19, 2.0, 15.25 },
	{ 385.22, 63.222, -41.12, 0.01140, 0.01703, 11.19, 2.0, 15.25 },
	{ 385.22, 63.478, -25.88, 0.01059, 0.01656, 11.19, 2.0, 15.25 },
	{ 385.22, 63.692, -10.62, 0.01037, 0.00998, 11.19, 2.0, 15.25 },
	{ 396.41, 60.681, -178.38, 0.01835, 0.03543, 11.19, 2.0, 15.25 },
	{ 396.41, 61.121, -163.12, 0.01784, 0.02073, 11.19, 2.0, 15.25 },
	{ 396.41, 61.409, -147.88, 0.01118, 0.01791, 11.19, 2.0, 15.25 },
	{ 396.41, 61.691, -132.62, 0.01112, 0.01818, 11.19, 2.0, 15.25 },
	{ 396.41, 61.968, -117.38, 0.01053, 0.01875, 11.19, 2.0, 15.25 },
	{ 396.41, 62.256, -102.12, 0.01114, 0.01898, 11.19, 2.0, 15.25 },
	{ 396.41, 62.545, -86.88, 0.01165, 0.01896, 11.19, 2.0, 15.25 },
	{ 396.41, 62.832, -71.62, 0.01250, 0.01854, 11.19, 2.0, 15.25 },
	{ 396.41, 63.095, -56.38, 0.01159, 0.01661, 11.19, 2.0, 15.25 },
	{ 396.41, 63.351, -41.12, 0.01144, 0.01602, 11.19, 2.0, 15.25 },
	{ 396.41, 63.602, -25.88, 0.01091, 0.01765, 11.19, 2.0, 15.25 },
	{ 396.41, 63.804, -10.62, 0.00808, 0.00122, 11.19, 2.0, 15.25 },
	{ 333.00, 62.351, 4.00, 0.04000, 0.00000, 8.00, 2.0, 22.00 },
	{ 275.50, 58.585, 4.00, 0.06739, 0.00000, 107.00, 2.0, 22.00 },
	{ 217.00, 54.770, 4.00, 0.04200, 0.00000, 10.00, 2.0, 22.00 },
	{ 185.00, 54.560, 4.00, 0.00000, 0.00000, 54.00, 2.0, 22.00 },
	{ 174.00, 54.560, -12.45, 0.00000, 0.00000, 28.00, 2.0, 10.90 },
	{ 344.50, 62.840, 4.00, 0.05245, 0.00000, 15.00, 2.0, 22.00 },
}
-- trees and palms of the game: kind, x, y (foot), z, turn, width, height
local PLANT = {
	{ "ToddyPalm", 27513.37, 63.90, 30109.52, 40, 8.5, 12.5 },
	{ "ToddyPalm", 27506.49, 63.90, 30111.30, 130, 9.0, 13.5 },
	{ "ToddyPalm", 27490.62, 61.40, 30119.03, 210, 8.5, 13.0 },
	{ "ToddyPalm", 27480.11, 61.40, 30122.29, 300, 8.0, 12.0 },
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
	local M0, F0, P0, K0, CP, R0, LF = home.Massing, home.Forecourt, home.PoolDeck, home.Court, home.CarPark, home.Markers, home.Lift
	-- the panes: half clear, the dark room picture stands behind them
	local g = m:FindFirstChild("GLS")
	if g then g.Material, g.Transparency, g.Reflectance = Enum.Material.SmoothPlastic, 0.5, 0.18 end
	-- 1. the old shell: every block of 29 Nov, the front of 31 Dec (its walls too), the flat grey court
	for _, d in M0:GetChildren() do if is(d) then T.away(d) end end
	T.away(home:FindFirstChild("Novotel31"))
	local b31 = home:FindFirstChild("Novotel31b")
	if b31 then
		for _, d in b31:GetChildren() do if d.Name == "FLD" or d.Name == "GOL" or d.Name == "Wall_Floor" then T.away(d) end end
	end
	for _, d in F0:GetChildren() do
		if d.Name == "Paving" then
			T.away(d)
		elseif d.Name == "KerbN" then
			T.span(d, 330.4, 331, 60.1, YL - 1.6, -214, -186.4)
		end
	end
	-- 2. the pool deck, 13.5 higher: our mesh draws boards, pool and parapets; water, bar, loungers, umbrellas and palms move
	local wet = false
	local lights = 0
	for _, d in P0:GetChildren() do
		if not is(d) then continue end
		local a, _, b = at(d)
		local n = d.Name
		if n == "Water" then
			if wet then T.away(d) else wet = true T.span(d, 232.05, 337.95, DECK - 1.5, DECK - 0.4, -97.95, -57.05) end
		elseif n == "PoolLight" then
			local c = 262 + lights * 22
			lights += 1
			T.span(d, c - 0.6, c + 0.6, DECK - 3.1, DECK - 2.3, -97.95, -97.87)
		elseif n:match("^Bar") or n == "Stool" or n == "PoolSign" or d:GetAttribute("Juice") then
			shift(d, -14, UP, -16)
		elseif (n == "Lounger" or n == "SideTable") and b < -80 then
			if a < 273 then shift(d, 0, UP, -20) elseif a < 297 then shift(d, -72, UP, -20) elseif a < 309 then shift(d, -60, UP, -20) else T.away(d) end
		elseif n == "Lounger" or n == "SideTable" then
			if a < 306 then shift(d, -7, UP, 0) else T.away(d) end
		elseif n == "Parasol" or n == "UmbrellaPole" or n == "Umbrella" then
			if a < 275 then shift(d, 0, UP, -20) elseif a < 299 then shift(d, -76, UP, -20) elseif a < 322 then shift(d, -72, UP, -20) else T.away(d) end
		elseif math.abs(a - 247) < 3 and math.abs(b + 100) < 3 then -- two palms in their planters beside the glass house
			shift(d, 28, UP, -10)
		elseif math.abs(a - 294) < 3 and math.abs(b + 104) < 3 then
			shift(d, -19, UP, -13)
		else
			T.away(d)
		end
	end
	-- 3. the court west of the pool, same size, 16 less run-off on its south side
	for _, d in K0:GetChildren() do
		if not is(d) then continue end
		local a, y, b = at(d)
		local n = d.Name
		if n == "Surround" then
			T.span(d, 92, 196, DECK - 0.05, DECK, -103, -45.4)
		elseif n == "CourtDeckS" then
			T.away(d)
		elseif (n == "Kerb" or n == "Fence" or n == "FenceRail") and d.Size.Z > d.Size.X then
			local h = d.Size / 2
			local b0, b1 = b - h.Z - 31, b + h.Z - 31
			if b1 > -45.8 then b1 = -45.8 end
			T.span(d, a - 36 - h.X, a - 36 + h.X, y + UP - h.Y, y + UP + h.Y, b0, b1)
		elseif b > -14 then
			if n == "FencePost" and b < -6.6 then T.away(d) else shift(d, -36, UP, -39) end
		elseif n == "FencePost" and b > -16 then
			T.away(d)
		else
			shift(d, -36, UP, -31)
		end
	end
	-- 4. the lift: stop 6 and everything at it goes up, the shaft grows
	for _, n in { "DoorL3", "DoorR3", "Call3", "Sign3" } do local d = LF:FindFirstChild(n) if d then shift(d, 0, UP, 0) end end
	local call = LF:FindFirstChild("Call3")
	if call then for _, x in call:GetDescendants() do if x:IsA("BasePart") then x.CFrame += V(0, UP, 0) end end end
	local s3 = LF.Stops:FindFirstChild("Stop3")
	if s3 then shift(s3, 0, UP, 0) end
	for _, d in LF.Shaft:GetChildren() do
		local top, foot = d.Position.Y + d.Size.Y / 2, d.Position.Y - d.Size.Y / 2
		if d.Name == "Roof" or foot > 118 then
			shift(d, 0, UP, 0)
		elseif top > 117 then -- walls, jambs and the long lintel: same foot, higher top
			T.alter(d, { Size = d.Size + V(0, UP, 0), CFrame = d.CFrame + V(0, UP / 2, 0) })
		end
	end
	-- 5. car park: north gate shut, the way in through the south wall
	T.each(CP, { "GateHead", "HeightBar", "GateIsland", "BarrierCabinet", "BarrierArm", "BarrierStripe" }, T.away)
	T.each(CP, { "WallN", "Band" }, function(d, a, y, b)
		if b < -220 and d.Size.X > 20 then
			local h = d.Size / 2
			if a < 150 then T.span(d, 65, 264, y - h.Y, y + h.Y, b - h.Z, b + h.Z) else T.away(d) end
		end
	end)
	T.each(CP, { "WallS", "Band" }, function(d, a, y, b)
		if b > -19 and d.Size.X > 150 then
			local h = d.Size / 2
			T.new(d.Parent, d.Name, M1, 264, y - h.Y, y + h.Y, b - h.Z, b + h.Z, { Color = d.Color, Material = d.Material, MaterialVariant = d.MaterialVariant, CanCollide = d.CanCollide, CanQuery = d.CanQuery, CastShadow = d.CastShadow })
			T.span(d, 65, MO, y - h.Y, y + h.Y, b - h.Z, b + h.Z)
		end
	end)
	T.each(CP, { "ExitSign" }, function(d, _, y) T.alter(d, { CFrame = put(174, y, -18.25) * CFrame.Angles(0, math.pi, 0) }) end)
	-- 6. markers
	local function mark(n, a, y, b, turn)
		local p = R0:FindFirstChild(n)
		if p then T.alter(p, { CFrame = put(a, y, b) * (FR.Rotation:Inverse() * p.CFrame.Rotation) * CFrame.Angles(0, turn or 0, 0) }) end
	end
	mark("ValetBay", 320, 62.25, -174)
	mark("Entrance", 304.5, 63.43, -143)
	mark("ValetStand", 306.4, 63.19, -161)
	mark("Route1", 322, 62.59, -140)
	mark("Route2", 346, 61.91, -118)
	mark("CarParkGate", 174, 54.6, 4, math.pi)
	-- 7. ground: kept for undo(), then cut for court, ramp and way in
	T.save(150, 405, 44, 84, -230, 20)
	cut()
	local air = Enum.Material.Air
	for _, f in FLOOR do
		if f[3] > -18.5 and f[1] < 337 and f[2] < 62.6 and f[3] > -13 then workspace.Terrain:FillBlock(tilt(f, -3 + 11), V(f[6], 22, f[8] + 1), air) end -- the ramp and the way in, 3 deep
	end
	workspace.Terrain:FillBlock(put(244, 60.4 + 9, -12.4), V(112, 18, 9), air) -- planted strip: nothing above 60.4 (the sheet lies at 61.4)
	workspace.Terrain:FillBlock(put(315, 62.9 + 9, -14), V(30, 18, 13), air) -- corner bed
	-- 8. old road boxes that stand over the new floors, and green on the ramp
	for _, p in roadBoxes() do T.away(p) end
	local green = workspace.Yangon1to1:FindFirstChild("Green")
	for _, d in green and green:GetDescendants() or {} do
		if d.Parent and not d:IsDescendantOf(SS) and (d:IsA("Model") or d:IsA("MeshPart") and not d.Parent:IsA("Model")) then
			local s = d:IsA("Model") and d:GetExtentsSize() or d.Size
			local a, _, b = at(d)
			if math.max(s.X, s.Z) < 70 and a > 155 and a < 338 and b > -17 and b < 18 then T.away(d) end
		end
	end
	keep(155, 338, -17, 18)
	-- 9. two lamps: under the glass box, at the foot of the ramp
	for _, l in { { 325, 84, -77, 46, 0.8, C(255, 226, 180) }, { 176, 66, 2, 40, 0.7, C(235, 240, 255) } } do
		local p = T.new(m, "Lamp", l[1] - 0.5, l[1] + 0.5, l[2] - 0.5, l[2] + 0.5, l[3] - 0.5, l[3] + 0.5, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
		local s = Instance.new("PointLight")
		s.Range, s.Brightness, s.Color, s.Shadows, s.Parent = l[4], l[5], l[6], false, p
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
		local k = d:IsA("MeshPart") and d.Name:match("^NOV35_(%u+)")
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
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	m.Parent = home
	local bad = {}
	for k in miss do table.insert(bad, k) end
	return ("%s: %d of 18 meshes in%s; %d old pieces put away, %d changed, %d trees or palms"):format(NAME, n, #bad > 0 and ", MISSING " .. table.concat(bad, " ") or "", T.n - T.m, T.m, grown)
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
	local cur = HOME() and HOME():FindFirstChild(NAME)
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
