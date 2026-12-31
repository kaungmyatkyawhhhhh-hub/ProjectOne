--!nocheck
--[[ Atm33: the real cash machines of Yangon (K = CB Bank kiosk, B = red glass booth, C = teal portal). Made by build/swarm31/atm/spec.py, 1 Jan 2027.
Study: City Legends/2027-01-01 ATMs - study of the real ones.md. Steps: build/swarm31/atm/HANDOVER.md. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.count())     -- reads only: the ten places, the ground under each, what stands in the way
	print(M.go({ model = , c = , n = , r = , m = , e = }))   -- new.glb as one model and the five pictures. Safe to run again
	print(M.show())      -- puts a copy at every place, to look at in Edit;   print(M.hide()) takes them out again: ALWAYS before a save
	print(M.show("open")) -- the same, robbed
	print(M.undo())      -- the new ones out: the game builds the old ATM again
The street ATMs are built by server/Crime when the server starts, from ServerStorage.VenueKit.StreetATM_<kind>; the CB Bank lobby takes K too.
The old VenueKit.ATM is never touched. ]]
local M = {}
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local PREVIEW = "Atm33Preview"
-- a = right for who looks at it, y = over the ground, b = out to the road. mesh: middle, size. walls: a0, a1, y0, y1, b0, b1
local KIND = {
	B = {
		mesh = {
			BODY = { { -0.725, 3.83, -0.1 }, { 6.45, 9.06, 4.44 } },
			GLASS = { { 0.04, 3.685, -0.2 }, { 4.16, 6.13, 3.64 } },
			LIT = { { 0, 5.76, 0.528 }, { 4.95, 4.98, 3.055 } },
			OPEN = { { -0.035, 1.31, 0.128 }, { 3.23, 1.78, 1.957 } },
			SHUT = { { 0.72, 1.31, 0.145 }, { 1.72, 1.78, 0.13 } },
		},
		box = { 0.72, 3, -1.1, 2.04, 6, 2 }, -- the machine: middle, size. The notes fly out 1.35 before and 0.4 under its middle
		walls = { { -2.3, 2.3, -0.7, 0.32, -2.2, 1.82 }, { -2.2, 2.2, 0.32, 8.3, -2.2, -2 }, { -2.2, -2, 0.32, 8.3, -2, 1.7 }, { 2, 2.2, 0.32, 8.3, -2, 1.7 }, { -2.2, -0.46, 0.32, 8.3, 1.3, 1.7 }, { -3.95, -2.4, -0.6, 1.62, -0.9, -0.1 } },
		ped = { -3.95, 2.3, -2.2, 1.82 }, lamp = { 0.72, 6.3, 0.9 },
	},
	C = {
		mesh = {
			BODY = { { 0, 3.51, -0.025 }, { 3.8, 8.22, 2.85 } },
			LIT = { { 0, 4.472, 0.79 }, { 3.91, 7.443, 1.78 } },
			OPEN = { { -0.276, 1.31, 1.008 }, { 2.272, 1.78, 2.677 } },
			SHUT = { { 0, 1.31, 0.665 }, { 1.72, 1.78, 0.13 } },
		},
		box = { 0, 3, -0.58, 2.04, 6, 2 }, -- the machine: middle, size. The notes fly out 1.35 before and 0.4 under its middle
		walls = { { -1.85, 1.85, -0.6, 7.6, -1.4, -0.45 }, { -1.88, -1.05, -0.6, 7.6, -0.45, 0.95 }, { 1.05, 1.88, -0.6, 7.6, -0.45, 0.95 } },
		ped = { -1.88, 1.88, -1.4, 0.95 }, lamp = { 0, 5.2, 1.5 },
	},
	K = {
		mesh = {
			BODY = { { 0, 3.56, -0.02 }, { 3.84, 8.32, 2.88 } },
			LIT = { { 0, 4.185, 0.638 }, { 3.83, 6.87, 1.475 } },
			OPEN = { { -0.276, 1.31, 1.368 }, { 2.272, 1.78, 2.677 } },
			SHUT = { { 0, 1.31, 1.025 }, { 1.72, 1.78, 0.13 } },
		},
		box = { 0, 3, -0.22, 2.04, 6, 2 }, -- the machine: middle, size. The notes fly out 1.35 before and 0.4 under its middle
		walls = { { -1.7, 1.7, -0.6, 7.6, -1.4, -0.1 }, { -1.75, -1.05, -0.6, 7.6, -0.1, 0.8 }, { 1.05, 1.75, -0.6, 7.6, -0.1, 0.8 } },
		ped = { -1.75, 1.75, -1.4, 0.8 }, lamp = { 0, 5.2, 1.5 },
	},
}
local TURN = CFrame.Angles(0, math.pi, 0) -- (a model's front is -Z)
local function kit() return assert(SS:FindFirstChild("VenueKit"), "Atm33: ServerStorage.VenueKit is not there") end
local function places()
	local cd = game:GetService("ReplicatedStorage"):FindFirstChild("CrimeData", true)
	assert(cd, "Atm33: CrimeData not found")
	return require(cd:Clone()).Atms -- (a copy: Studio keeps the first require)
end
local function part(name, a0, a1, y0, y1, b0, b1, m, touch)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.Transparency, p.CastShadow, p.CanTouch, p.CanCollide, p.CanQuery = name, true, 1, false, false, touch, touch
	p.Size = V(a1 - a0, y1 - y0, b1 - b0)
	p.CFrame = TURN * CFrame.new((a0 + a1) / 2, (y0 + y1) / 2, (b0 + b1) / 2) * TURN -- (its front looks to the road too)
	p.Parent = m
	return p
end
local function build(k, src, ids)
	local e, m = KIND[k], Instance.new("Model")
	m.Name = "StreetATM_" .. k
	for name, g in e.mesh do
		local d = src[k .. "_" .. name]:Clone()
		d:ClearAllChildren()
		d.Name = name:sub(1, 1) .. name:sub(2):lower()
		d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.TextureID = true, false, false, false, ""
		d.CollisionFidelity, d.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
		d.Size, d.CFrame = V(unpack(g[2])), TURN * CFrame.new(unpack(g[1]))
		d.Color, d.Material, d.CastShadow = C(255, 255, 255), Enum.Material.SmoothPlastic, name == "BODY"
		if name == "GLASS" then
			d.Material, d.Color, d.Transparency, d.DoubleSided = Enum.Material.Glass, C(196, 216, 212), 0.68, true
		else
			local s = Instance.new("SurfaceAppearance")
			s.ColorMap, s.NormalMap, s.RoughnessMap, s.MetalnessMap = ids.c, ids.n, ids.r, ids.m
			if name == "LIT" then
				s.EmissiveMaskContent, s.EmissiveStrength = Content.fromUri(ids.e), 0
				d:SetAttribute("Glow", 1.5) -- (client/WorldFx: shines while the street lamps are on)
				CS:AddTag(d, "FacadeNight")
			end
			s.Parent = d
			if name == "LIT" or name == "SHUT" then d:SetAttribute("Show", "shut") end
			if name == "OPEN" then
				d:SetAttribute("Show", "open")
				d.Transparency = 1
			end
		end
		d.Parent = m
	end
	local x, y, b, w, h, t = unpack(e.box)
	local box = part("Box", x - w / 2, x + w / 2, y - h / 2, y + h / 2, b - t / 2, b + t / 2, m, true)
	for _, q in e.walls do part("Wall", q[1], q[2], q[3], q[4], q[5], q[6], m, true):SetAttribute("Wall", true) end
	part("Ped", e.ped[1], e.ped[2], 0, 6, e.ped[3], e.ped[4], m, false)
	local lamp = part("Lamp", e.lamp[1] - 0.2, e.lamp[1] + 0.2, e.lamp[2] - 0.2, e.lamp[2] + 0.2, e.lamp[3] - 0.2, e.lamp[3] + 0.2, m, false)
	local l = Instance.new("PointLight")
	l.Range, l.Brightness, l.Color, l.Shadows = 9, 0.8, C(236, 244, 255), false
	l.Parent = lamp
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	m.WorldPivot = CFrame.identity
	return m
end
local function down(at) -- like server/Crime does it
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { workspace:FindFirstChild(PREVIEW) }
	return workspace:Raycast(at + V(0, 5, 0), V(0, -12, 0), rp)
end
function M.count()
	local o, n = {}, 0
	for k in KIND do if kit():FindFirstChild("StreetATM_" .. k) then n += 1 end end
	table.insert(o, ("%d of 3 new kinds in VenueKit; old ATM %s; preview %s"):format(n, kit():FindFirstChild("ATM") and "there" or "MISSING", workspace:FindFirstChild(PREVIEW) and "STANDS: M.hide() before a save" or "out"))
	for _, a in places() do
		local e, hit, t = KIND[a.kind or ""], down(a.pos), {}
		if not e then
			table.insert(o, a.id .. ": no kind: CrimeData is the old one, the old ATM stands here")
			continue
		end
		local at = hit and hit.Position or a.pos
		local fr = CFrame.lookAt(at, at + a.face) * TURN
		table.insert(t, ("%s %s on %s y %.2f"):format(a.name, a.kind, hit and hit.Instance.Name or "NOTHING", at.Y))
		local q = e.ped
		for _, p in { { q[1], q[3], "back left" }, { q[2], q[3], "back right" }, { q[1], q[4], "front left" }, { q[2], q[4], "front right" } } do
			local g = down((fr * CFrame.new(p[1], 0, p[2])).Position)
			local dy = g and g.Position.Y - at.Y
			if not dy or dy < -0.55 or dy > 0.2 then table.insert(t, ("LOOK: ground %s %s"):format(p[3], dy and ("%+.2f"):format(dy) or "not there")) end
		end
		local seen = {}
		local op = OverlapParams.new()
		op.FilterType, op.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { workspace.Terrain, workspace:FindFirstChild(PREVIEW) }
		for _, p in workspace:GetPartBoundsInBox(fr * CFrame.new((q[1] + q[2]) / 2, 4.6, (q[3] + q[4]) / 2), V(q[2] - q[1], 7.6, q[4] - q[3]), op) do
			if p.Transparency < 1 and not seen[p.Name] then
				seen[p.Name] = true
				table.insert(t, "LOOK: in the way " .. p:GetFullName():sub(-70))
			end
		end
		table.insert(o, a.id .. ": " .. table.concat(t, "; "))
	end
	return table.concat(o, "\n")
end
function M.go(ids)
	for _, k in { "model", "c", "n", "r", "m", "e" } do assert(ids and ids[k], "Atm33: go({ model = , c = , n = , r = , m = , e = }), missing: " .. k) end
	local pic = {}
	for _, k in { "c", "n", "r", "m", "e" } do pic[k] = "rbxassetid://" .. tostring(ids[k]):match("%d+") end
	local a, src = IS:LoadAsset(tonumber(ids.model)), {}
	for _, d in a:GetDescendants() do
		local k = d:IsA("MeshPart") and d.Name:match("ATM33_(%u_%u+)")
		if k then src[k] = d end
	end
	for k, e in KIND do for name in e.mesh do assert(src[k .. "_" .. name], "Atm33: mesh missing in the model: " .. k .. "_" .. name) end end -- (nothing changed yet)
	M.undo()
	local n = 0
	for k in KIND do
		build(k, src, pic).Parent = kit()
		n += 1
	end
	a:Destroy()
	return ("Atm33: %d kinds in VenueKit. Look: M.show(), then M.hide()"):format(n)
end
function M.hide()
	local f = workspace:FindFirstChild(PREVIEW)
	if f then f:Destroy() end
	return "Atm33: preview out"
end
function M.show(state)
	M.hide()
	local f, n = Instance.new("Folder"), 0
	f.Name = PREVIEW
	for _, a in places() do
		local t = kit():FindFirstChild("StreetATM_" .. (a.kind or ""))
		if t then
			local hit = down(a.pos)
			local at = hit and hit.Position or a.pos
			local m = t:Clone()
			m.Name = a.id
			m:PivotTo(CFrame.lookAt(at, at + a.face))
			for _, d in m:GetDescendants() do
				local s = d:GetAttribute("Show")
				if s then d.Transparency = ((s == "open") == (state == "open")) and 0 or 1 end
			end
			m.Parent = f
			n += 1
		end
	end
	f.Parent = workspace
	return ("Atm33: %d stand as a preview. M.hide() before a save"):format(n)
end
function M.undo()
	M.hide()
	local n = 0
	for k in KIND do
		local t = kit():FindFirstChild("StreetATM_" .. k)
		if t then
			t:Destroy()
			n += 1
		end
	end
	return ("Atm33: %d new kinds out, the old ATM is used again"):format(n)
end
return M
