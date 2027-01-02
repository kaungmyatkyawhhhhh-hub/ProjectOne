--[[
	Merge37 (Studio, Edit; 2 Jan 2027, owner: "from the road under the flyover, u are suppose to be able to merge to the big road, but in
	here, its blocked off"): north foot of the Kabar Aye flyover by Myanmar Plaza, northbound. The kerb island between the side road and the
	main road goes out (cut from the road sheets), a strip of the same asphalt and its paint go over it, the lamp moves to the right kerb.
	M.look() says what would go, M.go() does it, M.undo() puts everything back (attribute Was37, folder Merge37). Places in world studs.
]]
local AS = game:GetService("AssetService")
local V = Vector3.new
local map = workspace.Yangon1to1
local cell = map.Roads.Meshes.Cell_22x18
local M = {}
-- the lane, south to north: z, left, right, height of the road there
local ROW = {
	{ 28026, 34561, 34563.2, 40.34 }, { 28015, 34557, 34566, 40.30 }, { 28008, 34555, 34566.8, 40.27 }, { 28000, 34553.6, 34568, 40.24 },
	{ 27994, 34554, 34569, 40.23 }, { 27988, 34553.5, 34570.2, 40.21 }, { 27980, 34556, 34571.5, 40.17 }, { 27965, 34560, 34573, 40.12 },
	{ 27950, 34565, 34574.5, 40.075 }, { 27935, 34567.5, 34576, 40.01 }, { 27921, 34570, 34577, 39.97 }, { 27910, 34574, 34577.8, 39.95 },
	{ 27903, 34577.3, 34578, 39.93 },
}
local UP = 0.11
local LAMP = V(19, 0.3, 0)
local function row(z: number): (number, number, number)
	for i = 1, #ROW - 1 do
		local a, b = ROW[i], ROW[i + 1]
		if z <= a[1] and z >= b[1] then
			local t = (a[1] - z) / (a[1] - b[1])
			return a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t, a[4] + (b[4] - a[4]) * t
		end
	end
	return 0, 0, 0
end
-- does this spot belong to the island? (the corner kerb of the driveway, z > 28003 on the right, stays)
local function island(c: Vector3, name: string): boolean
	if c.Z > 28022 or c.Z < 27905 then
		return false
	end
	if c.Z > 28003 then
		return name == "Kerb" and c.X < 34556 and c.X > 34548
	end
	local l, r = row(c.Z)
	return c.X > math.min(l, 34553) - (if c.Z < 27990 then 3 else 0) and c.X < r + 0.6 and c.X > l - 5
end
local function cutList(): { MeshPart }
	return { cell.RMeshP, cell.RMeshK, cell.RMeshLY, cell.RMeshW, map.Landmarks.StreetDress31.melia.Kerb }
end
local function upload(em, name: string): string
	local res, id = AS:CreateAssetAsync(em, Enum.AssetType.Mesh, { Name = name, Description = name, CreatorId = 33151111, CreatorType = Enum.AssetCreatorType.Group })
	assert(res == Enum.CreateAssetResult.Success, "upload: " .. tostring(res))
	return "rbxassetid://" .. id
end
local function swap(p: MeshPart, id: string)
	local cf, size, tex = p.CFrame, p.Size, p.TextureID
	p:ApplyMesh(AS:CreateMeshPartAsync(Content.fromUri(id), { CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }))
	p.Size, p.CFrame, p.TextureID = size, cf, tex
end
local function cut(p: MeshPart, write: boolean): string
	local em = AS:CreateEditableMeshAsync(p.MeshContent)
	local lo, hi, at = Vector3.one * 1e9, Vector3.one * -1e9, {}
	for _, v in em:GetVertices() do
		local q = em:GetPosition(v)
		at[v] = q
		lo, hi = lo:Min(q), hi:Max(q)
	end
	local s, gone, all = p.Size / p.MeshSize, {}, em:GetFaces()
	for i, f in all do
		local w = em:GetFaceVertices(f)
		if island(p.CFrame * ((at[w[1]] + at[w[2]] + at[w[3]]) / 3 * s), p.Name) then
			table.insert(gone, f)
		end
		if i % 5000 == 0 then
			task.wait()
		end
	end
	local said = p.Name .. ": " .. #gone .. " of " .. #all
	if write and #gone > 0 then
		for _, f in gone do
			em:RemoveFace(f)
		end
		em:RemoveUnused()
		for _, c in { lo, hi } do -- (two hair-thin triangles keep the sheet's box, so size and place stay)
			local d = if c == lo then 1 else -1
			em:AddTriangle(em:AddVertex(c), em:AddVertex(c + V(0.002 * d, 0, 0)), em:AddVertex(c + V(0, 0.002 * d, 0)))
		end
		if not p:GetAttribute("Was37") then
			p:SetAttribute("Was37", p.MeshId)
		end
		local id = upload(em, "Merge37 " .. p.Name)
		swap(p, id)
		said ..= " -> " .. id
	end
	em:Destroy()
	return said
end
local function strip(name: string, like: MeshPart, quads: { { Vector3 } }, folder: Instance): string
	local em = AS:CreateEditableMesh()
	local lo, hi = Vector3.one * 1e9, Vector3.one * -1e9
	for _, q in quads do
		for _, v in q do
			lo, hi = lo:Min(v), hi:Max(v)
		end
	end
	local mid = (lo + hi) / 2
	for _, q in quads do -- corners: south left, south right, north right, north left (seen from above)
		local id = {}
		for i, v in q do
			id[i] = em:AddVertex(v - mid)
		end
		em:AddTriangle(id[1], id[2], id[3])
		em:AddTriangle(id[1], id[3], id[4])
	end
	local mesh = upload(em, "Merge37 " .. name)
	local p = AS:CreateMeshPartAsync(Content.fromUri(mesh), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise })
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = name, true, false, false, false, false
	p.Material, p.MaterialVariant, p.Color, p.Reflectance = like.Material, like.MaterialVariant, like.Color, like.Reflectance
	p.CFrame = CFrame.new(mid)
	for _, t in like:GetTags() do
		p:AddTag(t)
	end
	p.Parent = folder
	em:Destroy()
	return name .. " " .. mesh
end
local function ribbon(a: Vector3, b: Vector3, w: number): { Vector3 }
	local r = (b - a).Unit:Cross(Vector3.yAxis) * w / 2
	return { a - r, a + r, b + r, b - r }
end
local function solids(): { BasePart } -- the island's kerb in the collision boxes
	local out, seen = {}, {}
	local rp = RaycastParams.new()
	rp.RespectCanCollide = true
	for z = 28002, 27906, -1 do
		local l, r, y = row(z)
		for x = l - 2, r, 0.75 do
			local h = workspace:Raycast(V(x, y + 0.95, z), V(0, -3, 0), rp)
			if h and h.Position.Y > y + 0.25 and not seen[h.Instance] and h.Instance:IsDescendantOf(map.Roads.Collide) then
				seen[h.Instance] = true
				table.insert(out, h.Instance)
			end
		end
	end
	return out
end
function M.look(): string
	local o = {}
	for _, p in cutList() do
		table.insert(o, cut(p, false))
	end
	for _, s in solids() do
		table.insert(o, string.format("solid %s %s %s", s.Parent.Name, tostring(s.Position), tostring(s.Size)))
	end
	return table.concat(o, "\n")
end
function M.go(): string
	local o = {}
	local f = Instance.new("Folder")
	f.Name = "Merge37"
	local quads = {}
	for i = 1, #ROW - 1 do
		local a, b = ROW[i], ROW[i + 1]
		table.insert(quads, { V(a[2], a[4] + UP, a[1]), V(a[3], a[4] + UP, a[1]), V(b[3], b[4] + UP, b[1]), V(b[2], b[4] + UP, b[1]) })
	end
	table.insert(o, strip("Asphalt", cell.RMeshR, quads, f))
	local yellow, last = {}, nil
	for z = 27984, 27907, -7 do -- the right edge, on to the main road's own yellow line
		local _, r, y = row(z)
		local at = V(r - 1.2, y + UP + 0.06, z)
		if last then
			table.insert(yellow, ribbon(last, at, 0.5))
		end
		last = at
	end
	table.insert(o, strip("Yellow", cell.RMeshLY, yellow, f))
	local white = {}
	local way = { V(34556.5, 0, 27985), V(34562, 0, 27968), V(34567.5, 0, 27947), V(34570.5, 0, 27926), V(34573, 0, 27911) }
	for i = 1, #way - 1 do -- the merge: short white dashes where the kerb stood
		local d = way[i + 1] - way[i]
		for _, t in { 0, 0.5 } do
			local a, b = way[i] + d * t, way[i] + d * (t + 0.24)
			local _, _, ya = row(a.Z)
			local _, _, yb = row(b.Z)
			table.insert(white, ribbon(V(a.X, ya + UP + 0.06, a.Z), V(b.X, yb + UP + 0.06, b.Z), 0.5))
		end
	end
	table.insert(o, strip("White", cell.RMeshL, white, f))
	for _, p in cutList() do
		table.insert(o, cut(p, true))
	end
	local low = {}
	for _, s in solids() do -- (sunk just under the road, not deleted)
		local _, _, y = row(s.Position.Z)
		local down = s.Position.Y + s.Size.Y / 2 - y + 0.1
		s:SetAttribute("Down37", down)
		s.Position -= V(0, down, 0)
		table.insert(low, tostring(s.Position))
	end
	table.insert(o, "sunk " .. #low)
	for _, p in map.Landmarks.JudgeFix31_night:GetChildren() do
		if p:IsA("BasePart") and (p.Position - V(34567, p.Position.Y, 27935)).Magnitude < 6 then
			p.Position += LAMP
			p:SetAttribute("Lamp37", true)
			table.insert(o, "lamp " .. p.Name)
		end
	end
	f.Parent = map.Landmarks
	return table.concat(o, "\n")
end
function M.undo()
	for _, p in cutList() do
		if p:GetAttribute("Was37") then
			swap(p, p:GetAttribute("Was37"))
			p:SetAttribute("Was37", nil)
		end
	end
	for _, s in map.Roads.Collide:GetDescendants() do
		if s:GetAttribute("Down37") then
			s.Position += V(0, s:GetAttribute("Down37"), 0)
			s:SetAttribute("Down37", nil)
		end
	end
	for _, p in map.Landmarks.JudgeFix31_night:GetChildren() do
		if p:GetAttribute("Lamp37") then
			p.Position -= LAMP
			p:SetAttribute("Lamp37", nil)
		end
	end
	local f = map.Landmarks:FindFirstChild("Merge37")
	if f then
		f:Destroy()
	end
end
return M
