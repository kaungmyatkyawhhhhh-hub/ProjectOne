--[[
	NightRooms (26 Dec 2026, judge: "City Hall's windows are blank wall", "the Strand's windows are flat orange"):
	1. City Hall: the back wall of every window opening (IrlNight21Nov.luau put it 1.06-1.7 behind the wall face) moves 0.35
	   further in, so the dark glass mesh (drawn 1 behind) really shows. The stain, streak and roof-edge layers STN, STK, GR2
	   (hard grey boxes, a see-through dark band) are off there and much fainter (0.84) on the other old buildings.
	2. The Strand Hotel: no glowing layer over every window any more; about a third of the windows get their own warm or
	   white lit pane (folder Rooms26Dec, tag FacadeNight: only at night), the rest stays dark glass.
	Run in Edit. Undo: attributes In26Dec / Before26DecT / Night26Dec, delete the folder Rooms26Dec.
]]
local L = workspace.Yangon1to1.Landmarks
local out = {}

-- 1. City Hall
local hall = L.city_hall
local moved = 0
for _, p in hall.Rebuild21Nov:GetDescendants() do
	if p:IsA("BasePart") and p.Name == "Wall" and math.abs(p.Size.Z - 0.64) < 0.02 and p.Size.Y > 40 and not p:GetAttribute("In26Dec") then
		for _, q in hall.Rebuild21Nov:GetDescendants() do -- a front strip of the same wall tells which side is outside
			if q:IsA("BasePart") and q.Name == "Wall" and math.abs(q.Size.Z - 0.92) < 0.02 and math.abs(q.CFrame.LookVector:Dot(p.CFrame.LookVector)) > 0.999 then
				local r = p.CFrame:PointToObjectSpace(q.Position)
				if math.abs(r.X) < p.Size.X / 2 and math.abs(r.Z) > 0.3 and math.abs(r.Z) < 1.6 then
					local side = math.sign(r.Z)
					p.CFrame *= CFrame.new(0, 0, -side * 0.35)
					p:SetAttribute("In26Dec", side)
					moved += 1
					break
				end
			end
		end
	end
end
table.insert(out, "City Hall backs moved " .. moved)
local layers = 0
for _, m in L:GetChildren() do
	for _, p in m:GetDescendants() do
		if p:IsA("MeshPart") and (p.Name == "STN" or p.Name == "STK" or (p.Name == "GR2" and m == hall)) and not p:GetAttribute("Before26DecT") then
			p:SetAttribute("Before26DecT", p.Transparency)
			p.Transparency = if m == hall then 1 else math.max(p.Transparency, 0.84)
			layers += 1
		end
	end
end
table.insert(out, "stain layers " .. layers)

-- 2. the Strand
local h = L.strand_hotel
local glass, nit
for _, d in h:GetDescendants() do
	if d.Name == "GLW" then
		glass = d
	elseif d.Name == "NIT" then
		nit = d
	end
end
nit:RemoveTag("FacadeNight")
nit.Transparency = 1
nit:SetAttribute("Night26Dec", "off")
local old = h:FindFirstChild("Rooms26Dec")
if old then
	old:Destroy()
end
local em = game:GetService("AssetService"):CreateEditableMeshAsync(Content.fromUri(glass.MeshId), { FixedSize = true })
local sc = glass.Size / glass.MeshSize
local parent, tris = {}, {}
local function find(a)
	while parent[a] ~= a do
		parent[a] = parent[parent[a]]
		a = parent[a]
	end
	return a
end
for _, fid in em:GetFaces() do
	local v = em:GetFaceVertices(fid)
	local p, k = {}, {}
	for i = 1, 3 do
		p[i] = glass.CFrame:PointToWorldSpace(em:GetPosition(v[i]) * sc)
		k[i] = string.format("%.1f,%.1f,%.1f", p[i].X, p[i].Y, p[i].Z)
		parent[k[i]] = parent[k[i]] or k[i]
	end
	local n = (p[2] - p[1]):Cross(p[3] - p[1])
	if n.Magnitude > 0.01 then
		parent[find(k[1])] = find(k[2])
		parent[find(k[2])] = find(k[3])
		table.insert(tris, { p, n.Unit, k[1] })
	end
end
em:Destroy()
local panes = {}
for _, t in tris do
	local r = find(t[3])
	panes[r] = panes[r] or { n = t[2], p = {} }
	for _, q in t[1] do
		table.insert(panes[r].p, q)
	end
end
local F = Instance.new("Folder")
F.Name = "Rooms26Dec"
local lit = 0
for _, g in panes do
	if math.abs(g.n.Y) < 0.2 then
		local right = g.n:Cross(Vector3.yAxis).Unit
		local a0, a1, b0, b1 = math.huge, -math.huge, math.huge, -math.huge
		for _, q in g.p do
			local s = q:Dot(right)
			a0, a1, b0, b1 = math.min(a0, s), math.max(a1, s), math.min(b0, q.Y), math.max(b1, q.Y)
		end
		local mid = right * ((a0 + a1) / 2) + g.n * (g.p[1]:Dot(g.n) + 0.06)
		mid = Vector3.new(mid.X, (b0 + b1) / 2, mid.Z)
		local hash = math.abs(math.sin(mid.X * 12.9898 + mid.Y * 78.233 + mid.Z * 37.719) * 43758.5453) % 1
		if hash < 0.3 and a1 - a0 < 14 and b1 - b0 < 22 then
			local p = Instance.new("Part")
			p.Name = "Room"
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Material = Enum.Material.Neon
			p.Transparency = 1
			p.Color = if hash < 0.21 then Color3.fromRGB(138, 118, 88) else Color3.fromRGB(128, 128, 120)
			p.Size = Vector3.new(a1 - a0, b1 - b0, 0.05)
			p.CFrame = CFrame.lookAlong(mid, g.n)
			p:AddTag("FacadeNight")
			p.Parent = F
			lit += 1
		end
	end
end
F.Parent = h
table.insert(out, "Strand rooms lit " .. lit)
return table.concat(out, "; ")
