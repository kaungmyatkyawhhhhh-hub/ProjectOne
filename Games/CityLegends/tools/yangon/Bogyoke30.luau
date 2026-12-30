--!nonstrict
--[[ Bogyoke30 (Edit; 31 Dec 2026). The 146 m front of Bogyoke Aung San Market (tools/yangon/city/bogyoke30.py) on Bogyoke Road.
	W = loadstring(text)()   W.look()   W.go(newModelId, hallsModelId, ids)   W.undo()
	new.glb and halls.glb: imports/sync/landmarks/bg30. ids = pictures of build/famous30/bogyoke/tex: { wall=, roof=, art=, rail=, lit=, litE= }
	go() measures the ground itself, keeps the four walkable halls but makes them 17% shorter (the front needs the room) and without the old
	thin tower, and moves what stands in the footprint to ServerStorage.BogyokeOld30. It changes nothing when a mesh or a picture is missing. ]]
local CS, IS, SS, RS = game:GetService("CollectionService"), game:GetService("InsertService"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local V, C = Vector3.new, Color3.fromRGB
-- numbers from place.json (build/famous30/bogyoke/work/fill.py): middle and size, y counts from the floor
local NEW = --[[NEW]] {
	ART = { 34982.846, 39.813, 43367.649, 439.676, 79.027, 56.095 },
	LIT = { 34982.823, 26.950, 43367.136, 439.635, 53.300, 54.680 },
	RAL = { 34983.314, 30.700, 43368.536, 439.996, 25.400, 56.378 },
	ROF = { 34983.253, 45.250, 43368.011, 447.630, 37.300, 65.185 },
	WAL1 = { 34874.206, 40.125, 43363.558, 229.536, 92.250, 56.278 },
	WAL2 = { 35092.523, 40.125, 43368.573, 229.090, 92.250, 64.061 },
}
local BOX = --[[BOX]] {
	{ 35107.28, 17.00, 43371.77, 192.00, 46.00, 36.60 }, { 34859.49, 17.00, 43361.67, 192.00, 46.00, 36.60 }, { 35002.46, 26.00, 43365.19, 18.00, 64.00, 48.00 },
	{ 34964.49, 26.00, 43363.65, 18.00, 64.00, 48.00 }, { 34983.48, 42.75, 43364.42, 20.00, 54.50, 48.00 }, { 34805.05, 17.00, 43379.77, 46.80, 46.00, 4.00 },
	{ 35160.06, 17.00, 43394.24, 46.80, 46.00, 4.00 }, { 34952.74, 1.95, 43385.54, 3.70, 15.90, 3.50 }, { 34938.25, 1.95, 43384.95, 7.30, 15.90, 3.50 },
	{ 34927.06, 1.95, 43384.49, 7.30, 15.90, 3.50 }, { 34910.78, 1.95, 43383.83, 7.30, 15.90, 3.50 }, { 34899.76, 1.95, 43383.38, 6.95, 15.90, 3.50 },
	{ 34883.22, 1.95, 43382.70, 6.95, 15.90, 3.50 }, { 34872.21, 1.95, 43382.25, 7.30, 15.90, 3.50 }, { 34855.92, 1.95, 43381.59, 7.30, 15.90, 3.50 },
	{ 34844.73, 1.95, 43381.13, 7.30, 15.90, 3.50 }, { 34830.24, 1.95, 43380.54, 3.70, 15.90, 3.50 }, { 34891.49, 14.05, 43383.04, 126.30, 8.30, 3.50 },
	{ 34772.24, 6.10, 43378.18, 19.00, 24.20, 3.50 }, { 35012.39, 1.95, 43387.97, 3.70, 15.90, 3.50 }, { 35026.88, 1.95, 43388.56, 7.30, 15.90, 3.50 },
	{ 35038.07, 1.95, 43389.01, 7.30, 15.90, 3.50 }, { 35054.36, 1.95, 43389.68, 7.30, 15.90, 3.50 }, { 35065.37, 1.95, 43390.13, 6.95, 15.90, 3.50 },
	{ 35081.91, 1.95, 43390.80, 6.95, 15.90, 3.50 }, { 35092.93, 1.95, 43391.25, 7.30, 15.90, 3.50 }, { 35109.21, 1.95, 43391.91, 7.30, 15.90, 3.50 },
	{ 35120.40, 1.95, 43392.37, 7.30, 15.90, 3.50 }, { 35134.89, 1.95, 43392.96, 3.70, 15.90, 3.50 }, { 35073.64, 14.05, 43390.46, 126.30, 8.30, 3.50 },
	{ 35192.89, 6.10, 43395.32, 19.00, 24.20, 3.50 },
}
-- the old meshes that held a piece of the tower: old name, old middle, new mesh, its middle and size; GONE = only tower
local HALL = --[[HALL]] {
	{ "CRW", V(34912.770, 58.790, 43148.170), "BGH30_CRW0", V(34912.770, 58.790, 43148.170), V(416.022, 52.585, 552.599) },
	{ "CRW", V(35126.380, 56.510, 43157.590), "BGH30_CRW1", V(35126.380, 56.510, 43157.590), V(275.693, 50.040, 548.344) },
	{ "GLD", V(34845.410, 76.670, 43147.330), "BGH30_GLD2", V(34771.669, 47.283, 43143.157), V(111.267, 2.400, 512.327) },
	{ "GLW", V(34984.500, 60.100, 43151.820), "BGH30_GLW3", V(34984.500, 52.085, 43151.820), V(556.934, 31.800, 557.278) },
	{ "GRL", V(34984.500, 66.850, 43151.820), "BGH30_GRL4", V(34984.500, 56.393, 43151.820), V(557.174, 23.175, 557.518) },
	{ "NIT", V(34984.500, 58.600, 43151.820), "BGH30_NIT5", V(34984.500, 50.585, 43151.820), V(557.107, 28.620, 557.450) },
	{ "WTR", V(34913.250, 58.830, 43148.930), "BGH30_WTR6", V(34913.250, 58.830, 43148.930), V(419.979, 52.516, 557.115) },
	{ "WTR", V(35113.710, 61.480, 43157.590), "BGH30_WTR7", V(35127.287, 56.638, 43157.590), V(276.894, 49.783, 551.342) },
}
local GONE = --[[GONE]] {
	{ "GR2", V(34974.100, 92.830, 43407.340) },
	{ "SLB", V(34974.100, 91.350, 43407.340) },
	{ "STK", V(34974.110, 85.660, 43407.270) },
	{ "STN", V(34974.110, 86.360, 43407.340) },
	{ "WAL", V(34974.100, 67.920, 43407.340) },
}
local TURN, SQUEEZE, Z0 = -2.3340, 0.830, 42869.06 --[[NUM]]
local PIC = { WAL = "wall", ROF = "roof", ART = "art", RAL = "rail", LIT = "lit" }
local ORIGIN = V(34982.5, 0, 43388.4)
local M = {}
local function frame(y) return CFrame.new(ORIGIN + V(0, y, 0)) * CFrame.Angles(0, math.rad(TURN), 0) end -- x along the front, z to the road
local function marks() return workspace.Yangon1to1.Landmarks end
-- the drawn ground along the front: high end of the samples, so the pavement never covers the doors
local function ground()
	local rp, d = RaycastParams.new(), {}
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain, workspace.Yangon1to1.Roads }
	for u = -216, 216, 12 do
		for _, v in { 2, 5, 8 } do
			local p = (frame(0) * CFrame.new(u, 0, v)).Position
			local h = workspace:Raycast(V(p.X, 60, p.Z), V(0, -60, 0), rp)
			if h then table.insert(d, h.Position.Y) end
		end
	end
	if #d < 20 then return nil, #d end
	table.sort(d)
	return d[math.ceil(#d * 0.9)], #d, d[1], d[math.ceil(#d / 2)], d[#d]
end
-- what stands in the footprint: small things (they go to storage) and big ones (only named)
local function inside(y)
	local op, small, big = OverlapParams.new(), {}, {}
	op.FilterType, op.MaxParts = Enum.RaycastFilterType.Exclude, 5000
	op.FilterDescendantsInstances = { workspace.Terrain, workspace.Yangon1to1.Roads, marks():FindFirstChild("bogyoke_market"), marks():FindFirstChild("Bogyoke30") }
	for _, p in workspace:GetPartBoundsInBox(frame(y) * CFrame.new(0, 45.6, -24), V(444, 90, 55), op) do
		if p.Transparency < 1 or p.CanCollide then table.insert(if math.max(p.Size.X, p.Size.Z) > 120 then big else small, p) end
	end
	return small, big
end
local function names(l)
	local o = {}
	for i, p in l do if i <= 40 then table.insert(o, p:GetFullName() .. " " .. tostring(p.Position)) end end
	return #l .. (if #l > 0 then "\n" .. table.concat(o, "\n") else "")
end
function M.look()
	local y, n, lo, mid, hi = ground()
	if not y then return "no ground found (" .. n .. " hits)" end
	local small, big = inside(y)
	return string.format("floor %.2f; ground %.2f to %.2f, middle %.2f, %d points\nto storage: %s\ntoo big to move, look at them: %s", y, lo, hi, mid, n, names(small), names(big))
end
local function load(id, want)
	local a, got, miss = IS:LoadAsset(id), {}, {}
	for _, d in a:GetDescendants() do if d:IsA("MeshPart") then got[d.Name] = d end end
	for _, k in want do if not got[k] then table.insert(miss, k) end end
	return a, got, miss
end
local function oldPart(vis, k, c)
	for _, d in vis:GetChildren() do if d:IsA("MeshPart") and d.Name == k and (d.Position - c).Magnitude < 3 then return d end end
	return nil
end
local function tower(p) return p.X > 34958.8 and p.X < 34989.5 and p.Z > 43380 end
-- shorter along z, from the north end; a turned box keeps its line
local function shorten(p)
	local cf, s = p.CFrame, p.Size
	if cf.UpVector.Y < 0.99 then p.Position = V(cf.X, cf.Y, Z0 + (cf.Z - Z0) * SQUEEZE) return end
	local alongX = math.abs(cf.RightVector.Z) > math.abs(cf.LookVector.Z)
	local a = if alongX then cf.RightVector else -cf.LookVector
	local len = if alongX then s.X else s.Z
	local d = V(a.X, a.Y, a.Z * SQUEEZE) * len
	local at = V(cf.X, cf.Y, Z0 + (cf.Z - Z0) * SQUEEZE)
	if d.Magnitude < 0.001 then return end
	p.Size = if alongX then V(d.Magnitude, s.Y, s.Z) else V(s.X, s.Y, d.Magnitude)
	local x = if alongX then d.Unit else cf.UpVector:Cross(d.Unit).Unit
	p.CFrame = CFrame.fromMatrix(at, x, cf.UpVector)
end
local function dress(m, got, ids, y)
	local function url(k) return "rbxassetid://" .. string.format("%d", ids[k]) end
	for k, e in NEW do
		local d, kind = got["BG30_" .. k], string.sub(k, 1, 3)
		for _, x in d:GetChildren() do x:Destroy() end
		d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = k, true, false, false, false
		d.CollisionFidelity, d.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
		d.Size, d.CFrame = V(e[4], e[5], e[6]), CFrame.new(e[1], e[2] + y, e[3])
		d.Material, d.Color, d.Transparency, d.CastShadow = Enum.Material.SmoothPlastic, if kind == "ROF" then C(196, 186, 184) else C(255, 255, 255), 0, kind ~= "LIT" and kind ~= "ART"
		d.DoubleSided, d.TextureID = kind == "RAL", if kind == "RAL" or kind == "LIT" then "" else url(PIC[kind])
		if d.TextureID == "" then -- only the see-through rail and the night picture need a SurfaceAppearance (it hides the baked shadow)
			local s = Instance.new("SurfaceAppearance")
			s.ColorMap = url(PIC[kind])
			if kind == "RAL" then s.AlphaMode = Enum.AlphaMode.Transparency end
			if kind == "LIT" then s.EmissiveMaskContent, s.EmissiveStrength, d.Transparency = Content.fromUri(url("litE")), 0, 1 end
			s.Parent = d
		end
		d.Parent = m
		if kind == "LIT" then CS:AddTag(d, "FacadeNight") end
	end
	for _, b in BOX do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.Transparency, p.CastShadow, p.CanTouch = "Solid", true, 1, false, false
		p.Size, p.CFrame, p.Parent = V(b[4], b[5], b[6]), CFrame.new(b[1], b[2] + y, b[3]) * CFrame.Angles(0, math.rad(TURN), 0), m
	end
end
function M.undo()
	local box = SS:FindFirstChild("BogyokeOld30")
	if not box then return "nothing to undo" end
	local L, old = marks(), box:FindFirstChild("bogyoke_market")
	for _, n in { "Bogyoke30", "bogyoke_market" } do
		local x = L:FindFirstChild(n)
		if x and (n == "Bogyoke30" or old) then x:Destroy() end
	end
	if old then old.Parent = L end
	for _, d in box:GetChildren() do
		local h = d:FindFirstChild("Home30")
		if h then d.Parent = h.Value h:Destroy() end
	end
	local k = RS.YgnKit.KeepOut:FindFirstChild("bogyoke30")
	if k then k:Destroy() end
	if #box:GetChildren() > 0 then return "back, but something stayed in ServerStorage.BogyokeOld30: look" end
	box:Destroy()
	return "the old market is back"
end
function M.go(newId, hallsId, ids)
	if SS:FindFirstChild("BogyokeOld30") then return "STOP: it is in already, W.undo() first" end
	for _, k in { "wall", "roof", "art", "rail", "lit", "litE" } do if not (ids and tonumber(ids[k])) then return "STOP, nothing changed: no picture id " .. k end end
	local old = marks():FindFirstChild("bogyoke_market")
	local vis = old and old:FindFirstChild("Visual")
	if not vis then return "STOP, nothing changed: Landmarks.bogyoke_market.Visual is missing" end
	local y, hits = ground()
	if not y then return "STOP, nothing changed: no ground found, hits " .. hits end
	for _, h in HALL do if not oldPart(vis, h[1], h[2]) then return "STOP, nothing changed: the old mesh " .. h[1] .. " is not where it was" end end
	for _, h in GONE do if not oldPart(vis, h[1], h[2]) then return "STOP, nothing changed: the old tower mesh " .. h[1] .. " is not where it was" end end
	local want, want2 = {}, {}
	for k in NEW do table.insert(want, "BG30_" .. k) end
	for _, h in HALL do table.insert(want2, h[3]) end
	local a, got, miss = load(newId, want)
	local b, got2, miss2 = load(hallsId, want2)
	if #miss + #miss2 > 0 then a:Destroy() b:Destroy() return "STOP, nothing changed: not in the models: " .. table.concat(miss, " ") .. " " .. table.concat(miss2, " ") end
	-- the halls: a changed copy; the old model itself is not touched
	local halls = old:Clone()
	local v2 = halls:FindFirstChild("Visual")
	for _, h in GONE do oldPart(v2, h[1], h[2]):Destroy() end
	for _, h in HALL do
		local p = oldPart(v2, h[1], h[2])
		local off = p.Position - h[2]
		p:ApplyMesh(got2[h[3]]) -- the mesh only: material, colour, pictures and tags stay
		p.Size, p.Position = h[5], h[4] + off
	end
	local cut = 0
	for _, p in halls:GetDescendants() do
		if p:IsA("BasePart") then
			if not p:IsA("MeshPart") and tower(p.Position) then p:Destroy() cut += 1 else shorten(p) end
		end
	end
	local m = Instance.new("Model")
	m.Name = "Bogyoke30"
	m:SetAttribute("Source", "tools/yangon/Bogyoke30.luau")
	m.ModelStreamingMode = old.ModelStreamingMode
	dress(m, got, ids, y)
	a:Destroy() b:Destroy()
	local small, big = inside(y)
	local box = Instance.new("Folder")
	box.Name, box.Parent = "BogyokeOld30", SS
	old.Parent = box
	for _, p in small do
		if not p:FindFirstAncestor("BogyokeOld30") and p.Parent then
			local h = Instance.new("ObjectValue")
			h.Name, h.Value, h.Parent = "Home30", p.Parent, p
			p.Parent = box
		end
	end
	halls.Parent, m.Parent = marks(), marks()
	local k = Instance.new("Part") -- the client builds no kit houses, trees or poles in this box
	k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch = "bogyoke30", true, 1, false, false, false
	k.Size, k.CFrame, k.Parent = V(444, 400, 58), frame(200) * CFrame.new(0, 0, -23), RS.YgnKit.KeepOut
	return string.format("in: floor %.2f, halls shortened, %d old tower boxes out, %d things to storage; too big to move, look at them: %s", y, cut, #small, names(big))
end
return M
