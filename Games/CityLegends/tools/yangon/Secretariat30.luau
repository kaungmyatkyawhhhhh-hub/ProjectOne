--!nonstrict
--[[ Secretariat30 (Edit; 31 Dec 2026). The Secretariat, 1902 (tools/yangon/city/secretariat30.py). Written by tools/yangon/city/ot30_luau.py, do not edit by hand.
	W = loadstring(text)()   W.look()   W.go(newModelId, { art=, brk=, cut=, lit=, litE=, rof= })   W.undo()
	go() checks everything first and changes nothing when a mesh or a picture is missing. Old model, loose things in the footprint and the
	ground go to ServerStorage.Secretariat30Old; undo() brings them back. ]]
local CS, IS, SS, RS = game:GetService("CollectionService"), game:GetService("InsertService"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local V, C = Vector3.new, Color3.fromRGB
local NAME, STORE, FLOOR = "Secretariat30", "Secretariat30Old", 23
-- middle and size of every mesh; y counts from the floor
local NEW = {
	ARTA = { 38103.83, 27.569, 44976.205, 338.659, 65.661, 351.483 },
	ARTB = { 38415.007, 26.638, 44985.181, 367.622, 67.523, 336.38 },
	ARTC = { 38269.236, 39.9, 44635.532, 738.116, 97.8, 377.181 },
	BRKA = { 38092.271, 33.45, 44738.141, 382.466, 84.9, 580.68 },
	BRKB = { 38432.673, 32.2, 44750.539, 409.523, 87.4, 561.945 },
	CUT = { 38255.741, 25.135, 44873.526, 839.982, 65.092, 654.123 },
	LIT = { 38261.049, 29.4, 44739.488, 717.022, 67.8, 583.114 },
	ROF = { 38269.236, 34.5, 44739.252, 733.915, 49, 580.421 },
}
local TEX = { ARTA = "art", ARTB = "art", ARTC = "art", BRKA = "brk", BRKB = "brk", ROF = "rof" }
local OLD = { "secretariat" }
-- invisible solids: name, middle, size (all turned with the building)
local BOX = {
	{ "Drive", 38249.03, -5.47, 44975.92, 14.2, 7.06, 104.3 },
	{ "Middle", 38224.69, 21.5, 44975.25, 34.9, 61, 102.6 },
	{ "Middle", 38274.4, 21.5, 44977.34, 37, 61, 102.6 },
	{ "Middle", 38249.02, 32.3, 44976.27, 13.8, 39.4, 102.6 },
	{ "Gate", 38245.69, 1.8, 44925.49, 2.9, 21.6, 1.4 },
	{ "Gate", 38257.58, 1.8, 44925.99, 0.9, 21.6, 1.4 },
	{ "Corner", 38390.97, 11, 44942.19, 14.8, 40, 16.6 },
	{ "Corner", 38112.02, 11, 44929.24, 16.5, 40, 17.1 },
	{ "Wing", 38151.71, 11, 44969.64, 111.4, 40, 60.3 },
	{ "Wing", 38348.39, 11, 44980.14, 111.1, 40, 62.8 },
	{ "Wing", 38079.55, 11, 44862.03, 54, 40, 114.5 },
	{ "Wing", 38089.33, 11, 44661.11, 57.9, 40, 118.4 },
	{ "Wing", 38429.48, 11, 44878.29, 56.8, 40, 114.3 },
	{ "Wing", 38438.62, 11, 44678.05, 56.1, 40, 114.4 },
	{ "Tower", 38060.5, 36.15, 44523.88, 17.2, 72.3, 17.2 },
	{ "Tower", 38057.7, 36.15, 44590.72, 17.2, 72.3, 17.2 },
	{ "Tower", 38128.84, 36.15, 44526.75, 17.2, 72.3, 17.2 },
	{ "Tower", 38126.04, 36.15, 44593.59, 17.2, 72.3, 17.2 },
	{ "Tower", 38410.74, 36.15, 44544.57, 17.2, 72.3, 17.2 },
	{ "Tower", 38408.01, 36.15, 44609.71, 17.2, 72.3, 17.2 },
	{ "Tower", 38477.68, 36.15, 44547.37, 17.2, 72.3, 17.2 },
	{ "Tower", 38474.95, 36.15, 44612.52, 17.2, 72.3, 17.2 },
	{ "Block", 38083.2, 21.5, 44737.97, 90.3, 61, 35.7 },
	{ "Block", 38080.9, 21.5, 44792.87, 90.3, 61, 23.8 },
	{ "Over", 38081.93, 36.75, 44768.39, 90.3, 30.5, 25.2 },
	{ "Block", 38433.43, 21.5, 44750.6, 83, 61, 31 },
	{ "Block", 38431, 21.5, 44808.5, 83, 61, 25.3 },
	{ "Over", 38432.16, 32.6, 44780.97, 83, 38.8, 29.8 },
	{ "Range", 38182.79, 10, 44479.96, 151.7, 38, 25.6 },
	{ "Range", 38347.2, 10, 44486.86, 151.8, 38, 25.6 },
	{ "Over", 38264.97, 29, 44483.41, 12.8, 26, 25.6 },
	{ "Range", 37964.53, 12.5, 44466.11, 125.4, 38, 31 },
	{ "Range", 38578.81, 7.5, 44496.11, 115.8, 38, 27.3 },
	{ "Hall", 38276.44, 1.5, 44615.81, 72, 21, 106 },
	{ "Hall", 38188.88, 1.5, 44627.15, 34, 21, 136 },
	{ "Hall", 38339.75, 0.5, 44633.47, 32, 19, 136 },
	{ "Trunk", 37944.82, 5.5, 45077.32, 3.4, 13, 3.4 },
	{ "Trunk", 38027.99, 5.5, 45122.85, 3.4, 13, 3.4 },
	{ "Trunk", 38124.75, 5.5, 45082.86, 3.4, 13, 3.4 },
	{ "Trunk", 38194.67, 5.5, 45133.84, 3.4, 13, 3.4 },
	{ "Trunk", 38304.58, 5.5, 45138.44, 3.4, 13, 3.4 },
	{ "Trunk", 38374.53, 5.5, 45093.33, 3.4, 13, 3.4 },
	{ "Trunk", 38587.19, 5.5, 45034.19, 3.4, 13, 3.4 },
	{ "Trunk", 38582.22, 5.5, 44913.87, 3.4, 13, 3.4 },
	{ "Trunk", 37962.83, 5.5, 44647.7, 3.4, 13, 3.4 },
	{ "Trunk", 38327.38, 5.5, 44833.13, 3.4, 13, 3.4 },
	{ "Trunk", 38183, 5.5, 44839.09, 3.4, 13, 3.4 },
}
-- ground you stand on: 9 numbers a triangle, the same as drawn
local TRIS = {
}
-- boxes in the building's own frame (u0, u1, v0, v1, height): what is cleared, where the ground is cut under the floor, where the client builds nothing
local CLEAR = {
	{ -216, 217.5, -36, 68, 60 },
	{ -222, -131, -351, -198, 60 },
	{ -222, -131, -171, -33, 60 },
	{ 133, 217, -347, -202.5, 60 },
	{ 133, 217, -171, -32, 60 },
	{ -218, -129, -438, -351, 60 },
	{ 133, 220.2, -432, -346, 60 },
	{ -163, 153, -490, -464, 50 },
	{ -369, -243, -497, -466, 40 },
	{ 251, 367, -491, -464, 40 },
	{ -95, 95, -400, -260, 40 },
}
local CUT = {
}
local KEEP = {
	{ -236, 236, -500, 72 },
	{ -372, -236, -500, -462 },
	{ 236, 370, -494, -460 },
	{ -352, 352, 98, 196 },
}
-- lamps: x, y from the floor, z, range, brightness, 1 = off by day
local LAMPS = {
	{ 38247.91, 10, 45009.96, 40, 1.4, 1 },
	{ 38249.79, 10, 44965, 40, 1.4, 1 },
	{ 38057.88, 17, 44767.79, 40, 1.3, 1 },
	{ 38105.84, 17, 44769.8, 40, 1.3, 1 },
	{ 38452.7, 9, 44780.33, 40, 1.3, 1 },
	{ 38409.57, 9, 44782.53, 40, 1.3, 1 },
}
local M = {}
local FR = CFrame.new(38250, FLOOR, 44960) * CFrame.Angles(0, math.rad(-2.4), 0)
local TURN = CFrame.Angles(0, math.rad(-2.4), 0)
local function marks() return workspace.Yangon1to1.Landmarks end
local function box(q, y0, y1) return FR * CFrame.new((q[1] + q[2]) / 2, (y0 + y1) / 2, (q[3] + q[4]) / 2), V(q[2] - q[1], y1 - y0, q[4] - q[3]) end
-- loose things standing in the footprint: small ones go to storage, big ones are only named
local function inside()
	local op, small, big, seen = OverlapParams.new(), {}, {}, {}
	local skip = { workspace.Terrain, workspace.Yangon1to1.Roads }
	for _, n in { NAME, unpack(OLD) } do table.insert(skip, marks():FindFirstChild(n)) end
	op.FilterType, op.MaxParts, op.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, 9000, skip
	for _, q in CLEAR do
		local cf, s = box(q, 1, q[5])
		for _, p in workspace:GetPartBoundsInBox(cf, s, op) do
			if not seen[p] and (p.Transparency < 1 or p.CanCollide) and p.Archivable then
				seen[p] = true
				table.insert(if math.max(p.Size.X, p.Size.Z) > 120 then big else small, p)
			end
		end
	end
	return small, big
end
local function names(l)
	local o = {}
	for i, p in l do if i <= 40 then table.insert(o, p:GetFullName() .. " " .. tostring(p.Position)) end end
	return #l .. (if #l > 0 then "\n" .. table.concat(o, "\n") else "")
end
function M.look()
	local small, big = inside()
	local rp, lo, hi = RaycastParams.new(), 1e9, -1e9
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	for _, q in CLEAR do
		for u = q[1], q[2], 12 do
			for v = q[3], q[4], 12 do
				local h = workspace:Raycast((FR * CFrame.new(u, 60, v)).Position, V(0, -120, 0), rp)
				if h then lo, hi = math.min(lo, h.Position.Y), math.max(hi, h.Position.Y) end
			end
		end
	end
	return string.format("floor %.2f, ground under it %.2f to %.2f\nto storage: %s\ntoo big to move, look at them: %s", FLOOR, lo, hi, names(small), names(big))
end
local function solid(m, n, s, cf, wedge)
	local p = Instance.new(if wedge then "WedgePart" else "Part")
	p.Name, p.Anchored, p.Transparency, p.CastShadow, p.CanTouch, p.Size, p.CFrame, p.Parent = n, true, 1, false, false, s, cf, m
	return p
end
-- a triangle as two wedges, its top face exactly on the drawn one
local function slope(m, a, b, c)
	local ab, ac, bc = b - a, c - a, c - b
	if ab:Dot(ab) > ac:Dot(ac) and ab:Dot(ab) > bc:Dot(bc) then c, a = a, c elseif ac:Dot(ac) > bc:Dot(bc) and ac:Dot(ac) > ab:Dot(ab) then a, b = b, a end
	ab, ac, bc = b - a, c - a, c - b
	local n = ac:Cross(ab)
	if n.Magnitude < 0.02 then return end
	local right, back = n.Unit, bc.Unit
	local up = back:Cross(right).Unit
	local h, t = math.abs(ab:Dot(up)), 1
	local dn = if right.Y > 0 then -right * t / 2 else right * t / 2
	for _, w in { { ab, (a + b) / 2, 1 }, { ac, (a + c) / 2, -1 } } do
		local s = V(t, h, math.abs(w[1]:Dot(back)))
		if s.Z > 0.05 then solid(m, "Ground", s, CFrame.fromMatrix(w[2] + dn, right * w[3], up, back * w[3]), true) end
	end
end
local function dress(m, got, ids)
	local function url(k) return "rbxassetid://" .. string.format("%d", ids[k]) end
	for k, e in NEW do
		local d = got["SE30_" .. k]
		for _, x in d:GetChildren() do x:Destroy() end
		d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = k, true, false, false, false
		d.CollisionFidelity, d.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
		d.Size, d.CFrame, d.Transparency, d.DoubleSided = V(e[4], e[5], e[6]), CFrame.new(e[1], e[2] + FLOOR, e[3]), 0, k == "CUT"
		d.Material, d.Color, d.CastShadow = Enum.Material.Fabric, C(255, 255, 255), k ~= "LIT" -- (Fabric is matte: SmoothPlastic glares in the sun)
		if TEX[k] then
			d.TextureID = url(TEX[k])
		else -- only the see-through and the night picture need a SurfaceAppearance (it hides the baked shadow)
			local s = Instance.new("SurfaceAppearance")
			d.TextureID, s.ColorMap = "", url(string.lower(k))
			if k == "CUT" then s.AlphaMode = Enum.AlphaMode.Transparency else s.EmissiveMaskContent, s.EmissiveStrength, d.Transparency = Content.fromUri(url("litE")), 0, 1 end
			s.Parent = d
		end
		d.Parent = m
		if k == "LIT" then CS:AddTag(d, "FacadeNight") end
	end
	for _, b in BOX do solid(m, b[1], V(b[5], b[6], b[7]), CFrame.new(b[2], b[3] + FLOOR, b[4]) * TURN) end
	for _, b in LAMPS do
		local p, l = solid(m, "Lamp", V(0.4, 0.4, 0.4), CFrame.new(b[1], b[2] + FLOOR, b[3])), Instance.new("PointLight")
		p.CanCollide, p.CanQuery = false, false
		l.Range, l.Brightness, l.Color, l.Shadows, l.Parent = b[4], b[5], C(255, 222, 176), false, p
		CS:AddTag(l, "LODLight") -- the game switches these: near players only
		if b[6] == 1 then CS:AddTag(l, "DayOff") end
	end
	for i = 1, #TRIS - 8, 9 do
		local p = {}
		for j = 0, 6, 3 do table.insert(p, V(TRIS[i + j], TRIS[i + j + 1] + FLOOR, TRIS[i + j + 2])) end
		slope(m, p[1], p[2], p[3])
	end
end
-- the ground of the game lower than our floor, a copy kept for undo()
local function dig(store)
	local lo, hi = V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9)
	for _, q in CUT do
		for _, u in { q[1], q[2] } do for _, v in { q[3], q[4] } do local p = (FR * CFrame.new(u, 0, v)).Position lo, hi = lo:Min(p), hi:Max(p) end end
	end
	if #CUT == 0 then return end
	local a, b = V(lo.X // 4 - 2, (FLOOR - 16) // 4, lo.Z // 4 - 2), V(hi.X // 4 + 2, (FLOOR + 44) // 4, hi.Z // 4 + 2)
	local r = workspace.Terrain:CopyRegion(Region3int16.new(Vector3int16.new(a.X, a.Y, a.Z), Vector3int16.new(b.X, b.Y, b.Z)))
	r.Name = "Ground"
	r:SetAttribute("Corner", a)
	r.Parent = store
	for _, q in CUT do
		local cf, s = box(q, q[5], 40)
		workspace.Terrain:FillBlock(cf, s, Enum.Material.Air)
	end
end
function M.undo()
	local store = SS:FindFirstChild(STORE)
	if not store then return "nothing to undo" end
	local cur, ko = marks():FindFirstChild(NAME), RS.YgnKit.KeepOut
	if cur then cur:Destroy() end
	for _, k in ko:GetChildren() do if k.Name == string.lower(NAME) then k:Destroy() end end
	local r = store:FindFirstChild("Ground")
	if r then
		local c = r:GetAttribute("Corner")
		workspace.Terrain:PasteRegion(r, Vector3int16.new(c.X, c.Y, c.Z), true)
		r:Destroy()
	end
	for _, d in store:GetChildren() do
		local h = d:FindFirstChild("Home30")
		if h then d.Parent = h.Value h:Destroy() end
	end
	if #store:GetChildren() > 0 then return "back, but something stayed in ServerStorage." .. STORE .. ": look" end
	store:Destroy()
	return "the old place is back"
end
function M.go(id, ids)
	if SS:FindFirstChild(STORE) then return "STOP: it is in already, W.undo() first" end
	for _, k in { "art", "brk", "cut", "lit", "litE", "rof" } do if not (ids and tonumber(ids[k])) then return "STOP, nothing changed: no picture id " .. k end end
	local old = {}
	for _, n in OLD do
		local o = marks():FindFirstChild(n)
		if not o then return "STOP, nothing changed: Landmarks." .. n .. " is missing" end
		table.insert(old, o)
	end
	local a, got, miss = IS:LoadAsset(id), {}, {}
	for _, d in a:GetDescendants() do if d:IsA("MeshPart") then got[d.Name] = d end end
	for k in NEW do if not got["SE30_" .. k] then table.insert(miss, k) end end
	if #miss > 0 then a:Destroy() return "STOP, nothing changed: not in the model: " .. table.concat(miss, " ") end
	local m = Instance.new("Model")
	m.Name, m.ModelStreamingMode = NAME, old[1].ModelStreamingMode
	m:SetAttribute("Source", "tools/yangon/" .. NAME .. ".luau")
	dress(m, got, ids)
	a:Destroy()
	local small, big = inside()
	local store = Instance.new("Folder")
	store.Name, store.Parent = STORE, SS
	local function away(p)
		if not p.Parent or p:IsDescendantOf(store) then return end
		local h = Instance.new("ObjectValue")
		h.Name, h.Value, h.Parent = "Home30", p.Parent, p
		p.Parent = store
	end
	for _, o in old do away(o) end
	for _, p in small do away(p) end
	dig(store)
	m.Parent = marks()
	for _, q in KEEP do -- the client builds no kit houses, trees or poles in this box
		local k = Instance.new("Part")
		k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch = string.lower(NAME), true, 1, false, false, false
		k.Size, k.CFrame, k.Parent = V(q[2] - q[1], 400, q[4] - q[3]), FR * CFrame.new((q[1] + q[2]) / 2, 200, (q[3] + q[4]) / 2), RS.YgnKit.KeepOut
	end
	return string.format("in: floor %.2f, %d things to storage; too big to move, look at them: %s", FLOOR, #small, names(big))
end
return M
