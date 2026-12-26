--[[ Grass or earth sticking up through roads and pavements (26 Dec 2026). Studio, Edit.
Tests the ground against the real triangles of the placed meshes (boxes miss pavements without boxes).
	local Q = <this text>()
	Q.clean({ RMeshP = true, RMeshK = true, RMeshMC = true }, 2)                 pavements, kerbs, narrow medians
	Q.clean({ RMeshR = true, RMeshRC = true, RMeshRA = true, RMeshRU = true }, 3)  road surfaces
	Q.start(kinds, step, only) only counts ("only" = set of Cell_ names); wait for Q.fin, then Q.say().
Q.col[square] = { lowest surface, worst poke, points }; squares are the ground's own 4 studs, a cut works best along them. ]]
local AS, T = game:GetService("AssetService"), workspace.Terrain
local Q = { col = {}, fin = true, n = 0, err = 0 }
function Q.start(kinds, step, only)
	Q.col, Q.fin, Q.n, Q.err = {}, false, 0, 0
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { T }
	local l, at, left, last = {}, 0, 10, os.clock()
	for _, m in workspace.Yangon1to1.Roads.Meshes:GetChildren() do
		if not only or only[m.Name] then for _, p in m:GetChildren() do if kinds[p.Name] then table.insert(l, p) end end end
	end
	local function test(x, y, z)
		Q.n += 1
		local h = workspace:Raycast(Vector3.new(x, y + 5, z), Vector3.new(0, -5.02, 0), rp)
		if h and h.Position.Y > y + 0.02 then
			local k = (x // 4) * 100000 + z // 4
			local q = Q.col[k]
			if q then q[1] = math.min(q[1], y) q[2] = math.max(q[2], h.Position.Y - y) q[3] += 1
			else Q.col[k] = { y, h.Position.Y - y, 1 } end
		end
		if Q.n % 200 == 0 and os.clock() - last > 0.08 then task.wait() last = os.clock() end
	end
	local function work()
		while at < #l do
			at += 1
			local p, em = l[at], nil
			for _ = 1, 4 do
				local ok, e = pcall(function() return AS:CreateEditableMeshAsync(p.MeshContent) end)
				if ok and e then em = e break end
				task.wait(1)
			end
			if em then
				local pos = {}
				for _, id in em:GetVertices() do pos[id] = em:GetPosition(id) + p.Position end
				for _, id in em:GetFaces() do
					local w = em:GetFaceVertices(id)
					local a, b, c = pos[w[1]], pos[w[2]], pos[w[3]]
					local n = (b - a):Cross(c - a)
					if n.Y > 0.5 * n.Magnitude then
						local s = math.max(1, math.ceil(math.max((b - a).Magnitude, (c - a).Magnitude, (c - b).Magnitude) / step))
						for i = 0, s do for j = 0, s - i do
							local v = a + (b - a) * (i / s) + (c - a) * (j / s)
							test(v.X, v.Y, v.Z)
						end end
					end
				end
				em:Destroy()
			else
				Q.err += 1
			end
		end
		left -= 1
		if left == 0 then Q.fin = true end
	end
	for _ = 1, 10 do task.spawn(work) end
end
function Q.say()
	local c, p, w = 0, 0, 0
	for _, q in Q.col do c += 1 p += q[3] w = math.max(w, q[2]) end
	return string.format("%d points tested, %d poke through on %d squares, worst %.1f, meshes not read %d", Q.n, p, c, w, Q.err), p
end
function Q.clean(kinds, step)
	local only, log = nil, {}
	for round = 0, 4 do
		Q.start(kinds, step, only)
		repeat task.wait(0.5) until Q.fin
		local s, p = Q.say()
		table.insert(log, s)
		if p < 100 or round == 4 then break end
		local cells, n = {}, 0
		for k, q in Q.col do
			local x, z = (k // 100000) * 4 + 2, (k % 100000) * 4 + 2
			T:FillBlock(CFrame.new(x, q[1] - 0.9 - 0.8 * round + 6, z), Vector3.new(4 + round, 12, 4 + round), Enum.Material.Air)
			for i = -1, 1 do for j = -1, 1 do cells["Cell_" .. ((x + i * 30) // 1536) .. "x" .. ((z + j * 30) // 1536)] = true end end
			n += 1
			if n % 500 == 0 then task.wait() end
		end
		only = cells
		task.wait(1)          -- the ground answers one frame late
	end
	return table.concat(log, "\n")
end
return Q
