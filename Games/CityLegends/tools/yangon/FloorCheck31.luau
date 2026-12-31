--[[ FloorCheck31 (Studio, Edit or Play; only reads; at most 18 s): does what you see carry a wheel? Random road and pavement pieces, random spots on
them, a ray from above against everything solid. One text back. return loadstring(text of this file)()          ...(seed) for the same spots again ]]
local seed = ... or os.time()
local AS = game:GetService("AssetService")
local rng, t0, LIMIT = Random.new(seed), os.clock(), 16
local roads = workspace.Yangon1to1.Roads
local KIND = { RMeshR = "road", RMeshRA = "road", RMeshRC = "road", RMeshRU = "road", RMeshP = "pavement", RMeshK = "kerb", RMeshMC = "median" }
local by = { road = {}, pavement = {}, kerb = {}, median = {} }
for _, c in roads.Meshes:GetChildren() do
	for _, p in c:GetChildren() do
		if KIND[p.Name] then table.insert(by[KIND[p.Name]], p) end
	end
end
local rp = RaycastParams.new()
rp.RespectCanCollide = true
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = { workspace.CurrentCamera, roads.Meshes }
local res, at, waiting, covered = {}, {}, 0, 0
for k in by do res[k] = { n = 0, none = 0, low = 0, high = 0 } end
local function piece(kind)
	local l = by[kind]
	if #l == 0 then return end
	local p = l[rng:NextInteger(1, #l)]
	local ok, em = pcall(function() return AS:CreateEditableMeshAsync(p.MeshContent) end)
	if not ok or not em then return end
	local size = p.Size / p.MeshSize
	local faces, r = em:GetFaces(), res[kind]
	for _ = 1, 400 do
		local v = em:GetFaceVertices(faces[rng:NextInteger(1, #faces)])
		local a, b, c = p.CFrame * (em:GetPosition(v[1]) * size), p.CFrame * (em:GetPosition(v[2]) * size), p.CFrame * (em:GetPosition(v[3]) * size)
		local n = (b - a):Cross(c - a)
		if n.Y > 0.5 * n.Magnitude and n.Magnitude > 1 then
			local u, w = rng:NextNumber(), rng:NextNumber()
			if u + w > 1 then u, w = 1 - u, 1 - w end
			local q = a + (b - a) * u + (c - a) * w
			local h = workspace:Raycast(q + Vector3.new(0, 1.5, 0), Vector3.new(0, -5.5, 0), rp)
			local d = h and h.Position.Y - q.Y
			if d and d > 0.3 and kind == "road" and h.Instance:GetAttribute("RoadBox") == "P" then covered += 1 continue end      -- road that runs on under a pavement: nobody sees it
			r.n += 1
			local bad = (not d and "none") or (d < -0.12 and "low") or (d > 0.12 and "high")
			if bad then
				r[bad] += 1
				table.insert(at, { d and math.abs(d) or 4, string.format("%s %s %.2f at %.0f, %.1f, %.0f on %s", kind, bad, d or 0, q.X, q.Y, q.Z, h and h.Instance.Name or "nothing") })
			end
		end
	end
	em:Destroy()
end
for _ = 1, 8 do
	waiting += 1
	task.spawn(function()
		while os.clock() - t0 < LIMIT do
			local x = rng:NextNumber()
			pcall(piece, x < 0.45 and "road" or x < 0.8 and "pavement" or x < 0.95 and "kerb" or "median")
			task.wait()
		end
		waiting -= 1
	end)
end
repeat task.wait(0.1) until waiting == 0 or os.clock() - t0 > LIMIT + 2
local o = { "FloorCheck31 seed " .. seed .. ", road spots with a pavement box over them (not counted) " .. covered }
for _, k in { "road", "pavement", "kerb", "median" } do
	local r = res[k]
	table.insert(o, string.format("%s: %d spots, no floor %.1f%%, over 0.12 low %.1f%%, over 0.12 high %.1f%%", k, r.n, 100 * r.none / math.max(r.n, 1), 100 * r.low / math.max(r.n, 1), 100 * r.high / math.max(r.n, 1)))
end
table.sort(at, function(a, b) return a[1] > b[1] end)
for i = 1, math.min(12, #at) do table.insert(o, at[i][2]) end
return table.concat(o, "\n")
