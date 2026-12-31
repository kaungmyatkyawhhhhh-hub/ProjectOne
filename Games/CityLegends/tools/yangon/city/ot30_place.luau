--!nonstrict
--[[ @NAME@ (Edit; 31 Dec 2026). @WORDS@. Written by tools/yangon/city/ot30_luau.py, do not edit by hand.
	W = loadstring(text)()   W.look()   W.go(newModelId, { @IDS@ })   W.undo()
	go() checks everything first and changes nothing when a mesh or a picture is missing. Old model, loose things in the footprint and the
	ground go to ServerStorage.@NAME@Old; undo() brings them back. ]]
local CS, IS, SS, RS = game:GetService("CollectionService"), game:GetService("InsertService"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local V, C = Vector3.new, Color3.fromRGB
local NAME, STORE, FLOOR = "@NAME@", "@NAME@Old", @FLOOR@
-- middle and size of every mesh; y counts from the floor
local NEW = {
@NEW@}
local TEX = @TEX@
local OLD = { @OLD@ }
-- invisible solids: name, middle, size (all turned with the building)
local BOX = {
@BOX@}
-- ground you stand on: 9 numbers a triangle, the same as drawn
local TRIS = {
@TRIS@}
-- boxes in the building's own frame (u0, u1, v0, v1, height): what is cleared, where the ground is cut under the floor, where the client builds nothing
local CLEAR = {
@CLEAR@}
local CUT = {
@CUT@}
local KEEP = {
@KEEP@}
-- lamps: x, y from the floor, z, range, brightness, 1 = off by day
local LAMPS = {
@LAMPS@}
local M = {}
local FR = CFrame.new(@OX@, FLOOR, @OZ@) * CFrame.Angles(0, math.rad(@YAW@), 0)
local TURN = CFrame.Angles(0, math.rad(@YAW@), 0)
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
		local d = got["@PRE@_" .. k]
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
	for _, k in { @IDL@ } do if not (ids and tonumber(ids[k])) then return "STOP, nothing changed: no picture id " .. k end end
	local old = {}
	for _, n in OLD do
		local o = marks():FindFirstChild(n)
		if not o then return "STOP, nothing changed: Landmarks." .. n .. " is missing" end
		table.insert(old, o)
	end
	local a, got, miss = IS:LoadAsset(id), {}, {}
	for _, d in a:GetDescendants() do if d:IsA("MeshPart") then got[d.Name] = d end end
	for k in NEW do if not got["@PRE@_" .. k] then table.insert(miss, k) end end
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
