--[[ The road in front of City Hall like the photos (31 Dec 2026). Studio, Edit. Owner: "in the yangon city hall thing, the roads dont look exact
same as real life, almost all the roads look different from real life".
Measured against 7 photos (build/famous30/cityhall/real 16, 19, 20, 30, 44, 50, 61): real asphalt is warm (red over blue by 4 to 27, ours
4 the other way) and its lines are 1.4 to 2.2 times as bright as the road (ours 2.6).
	local W = <this text>()
	W.look()    whole map: asphalt a warm grey of the same brightness, white lines worn;  W.look(true) = back
	W.kerb()    red and white kerb round the City Hall block and Sule's island, 3 studs a block, dull and dirty;  W.kerb(true) = away
(27 Nov the owner called the old shiny red and white kerbs on EVERY road unrealistic: only where photos show them.) ]]
local AS = game:GetService("AssetService")
local W = {}
local ROAD0, ROAD1 = Color3.fromRGB(110, 110, 112), Color3.fromRGB(113, 110, 106)
local LINE0, LINE1 = Color3.fromRGB(178, 174, 166), Color3.fromRGB(142, 137, 126)
function W.look(back: boolean?): string
	local a, b = 0, 0
	for _, d in workspace.Yangon1to1:GetDescendants() do
		if d:IsA("BasePart") then
			if d.MaterialVariant == "YgnRoadAsphalt" and d.Color == (if back then ROAD1 else ROAD0) then
				d.Color = if back then ROAD0 else ROAD1
				a += 1
			elseif d.Name == "RMeshL" and d.Color == (if back then LINE1 else LINE0) then
				d.Color = if back then LINE0 else LINE1
				b += 1
			end
		end
	end
	return string.format("asphalt %d, lines %d", a, b)
end
local RED = { Color3.fromRGB(128, 44, 37), Color3.fromRGB(116, 42, 36), Color3.fromRGB(136, 52, 43) }
local WHITE = { Color3.fromRGB(196, 189, 176), Color3.fromRGB(182, 175, 161), Color3.fromRGB(204, 198, 186) }
local STEP = 3
function W.kerb(back: boolean?): string
	local home = workspace.Yangon1to1.Landmarks
	local old = home:FindFirstChild("CityHallKerb31")
	if old then
		old:Destroy()
	end
	if back then
		return "away"
	end
	local out = Instance.new("Folder")
	out.Name = "CityHallKerb31"
	-- the outer top edges of the drawn kerb, joined end to end
	local from, starts, ends = {}, {}, {}
	local function key(v: Vector3): string
		return math.round(v.X * 5) .. "_" .. math.round(v.Z * 5)
	end
	local cell = workspace.Yangon1to1.Roads.Meshes.Cell_23x29
	for _, p in cell:GetChildren() do
		if p.Name ~= "RMeshK" then
			continue
		end
		local em = AS:CreateEditableMeshAsync(p.MeshContent)
		for _, id in em:GetFaces() do
			local w = em:GetFaceVertices(id)
			local v = {}
			for i = 1, 3 do
				v[i] = em:GetPosition(w[i]) + p.Position
			end
			local n = (v[2] - v[1]):Cross(v[3] - v[1]).Unit
			local m = (v[1] + v[2] + v[3]) / 3
			local hall = m.X > 36172 and m.X < 36476 and m.Z > 45063 and m.Z < 45131 and not (m.Z < 45078 and m.X > 36181 and m.X < 36465)
			local ring = math.abs((Vector3.new(m.X, 0, m.Z) - Vector3.new(35996, 0, 45118)).Magnitude - 142.4) < 1.5
			if math.abs(n.Y) < 0.3 and (hall or ring) then
				table.sort(v, function(q, r)
					return q.Y > r.Y
				end)
				if math.abs(v[1].Y - v[2].Y) < 0.35 and v[1].Y - v[3].Y > 0.4 then
					local s, t = v[1], v[2]
					if (t - s):Cross(Vector3.yAxis):Dot(n) < 0 then
						s, t = t, s
					end
					if (t - s).Magnitude > 0.3 then
						from[key(s)] = { s, t }
						ends[key(t)] = true
					end
				end
			end
		end
		em:Destroy()
	end
	for k in from do
		if not ends[k] then
			table.insert(starts, k)
		end
	end
	local rng, n, runs = Random.new(31), 0, 0
	local function walk(k: string)
		local red, left = true, STEP
		runs += 1
		while from[k] do
			local e = from[k]
			from[k] = nil
			local s, t = e[1], e[2]
			local dir, len, at = (t - s).Unit, (t - s).Magnitude, 0
			local side = dir:Cross(Vector3.yAxis).Unit
			local up = side:Cross(dir).Unit
			while at < len - 0.02 do
				local l = math.min(left, len - at)
				local p = Instance.new("Part")
				p.Name, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = "Kerb", true, false, false, false, false
				p.Material, p.MaterialVariant = Enum.Material.Concrete, "YgnKerb"
				p.Color = (if red then RED else WHITE)[rng:NextInteger(1, 3)]
				p.Size = Vector3.new(1.0, 1.05, l + 0.02)
				-- top 0.06 over the grey kerb, front 0.08 before it
				p.CFrame = CFrame.fromMatrix(s + dir * (at + l / 2) + side * (0.08 - 0.5) + up * (0.06 - 0.525), side, up, -dir)
				p.Parent = out
				n += 1
				at += l
				left -= l
				if left < 0.05 then
					red, left = not red, STEP
				end
			end
			k = key(t)
		end
	end
	for _, k in starts do
		walk(k)
	end
	local k = next(from)
	while k do
		walk(k)
		k = next(from)
	end
	out.Parent = home
	return string.format("kerb blocks %d in %d runs", n, runs)
end
-- the brown footpath up to the kerb (no grass strip between them), and no ground through it
function W.path(): string
	local garden, kerb = workspace.Yangon1to1.Landmarks.CityHallGarden30, workspace.Yangon1to1.Landmarks.CityHallKerb31
	local longer = 0
	for _, d in garden:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Pavement" then
			local kz = math.huge
			for _, b in kerb:GetChildren() do
				if math.abs(b.Position.X - d.Position.X) < 6.5 and b.Position.Z > 45118 and b.Position.Z < 45135 then
					kz = math.min(kz, b.Position.Z)
				end
			end
			local near, far = d.Position.Z - d.Size.Z / 2, d.Position.Z + d.Size.Z / 2
			if kz < math.huge and far < kz then
				local size = kz - near
				d.CFrame += Vector3.new(0, 0, (kz - far) / 2)
				d.Size = Vector3.new(d.Size.X, d.Size.Y, size)
				longer += 1
			end
		end
	end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	local floors = {}
	for _, d in garden:GetDescendants() do
		if d:IsA("BasePart") and (d.Name == "Pavement" or d.Name == "Floor") then
			table.insert(floors, d)
		end
	end
	rp.FilterDescendantsInstances = floors
	local x0, z0, y0 = 36216, 45056, 0
	local reg = Region3.new(Vector3.new(x0, y0, z0), Vector3.new(36496, 40, 45136))
	local m, o = workspace.Terrain:ReadVoxels(reg, 4)
	local cut = 0
	for i = 1, m.Size.X do
		for k = 1, m.Size.Z do
			local x, z = x0 + i * 4 - 2, z0 + k * 4 - 2
			local top = math.huge
			for _, e in { { 0, 0 }, { 1.9, 1.9 }, { -1.9, 1.9 }, { 1.9, -1.9 }, { -1.9, -1.9 } } do
				local h = workspace:Raycast(Vector3.new(x + e[1], 40, z + e[2]), Vector3.new(0, -40, 0), rp)
				if h then
					top = math.min(top, h.Position.Y - 2)
				end
			end
			if top < math.huge then
				for n = 1, m.Size.Y do
					local yb = y0 + (n - 1) * 4
					local f = math.clamp((top - yb) / 4, 0, 1)
					if o[i][n][k] > f then
						o[i][n][k] = f
						cut += 1
						if f == 0 then
							m[i][n][k] = Enum.Material.Air
						end
					end
					if m[i][n][k] == Enum.Material.Grass then
						m[i][n][k] = Enum.Material.Asphalt
					end
				end
			end
		end
	end
	workspace.Terrain:WriteVoxels(reg, 4, m, o)
	return string.format("footpath pieces longer %d, ground cells lowered %d", longer, cut)
end
return W
