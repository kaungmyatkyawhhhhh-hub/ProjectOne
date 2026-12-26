--[[ Holes in the road (26 Dec 2026): places where cars drive (box with RoadBox = "R") but no road, kerb, pavement or median is drawn.
Studio, Edit. Reads the real triangles of every placed mesh, so nothing is guessed. Whole map: 5 minutes.
	local H = <this text>()            -- needs Roads.Meshes.Cell_*
	H.start()                          -- or H.start({ ["26x23"] = true }) ; wait for H.fin
	H.patches(16)                      -- { {sq studs, middle}, ... } biggest first
	H.boxes()                          -- the driving boxes over the holes as text: save as <work dir>/hole_boxes.txt, then hole_fill.py ]]
local AS = game:GetService("AssetService")
local H = { out = {}, done = 0, total = 0, err = {}, fin = false, pts = 0 }
local N, ST, CELL = 768, 2, 1536
local KIND = { R = true, RC = true, RA = true, RU = true, K = true, P = true, MG = true, MC = true }
local function roads() return workspace.Yangon1to1.Roads end
function H.start(only)
	H.out, H.done, H.err, H.fin, H.pts = {}, 0, {}, false, 0
	local by, last = {}, os.clock()
	local function rest() if os.clock() - last > 0.08 then task.wait() last = os.clock() end end
	for _, b in roads().Collide:GetChildren() do
		if b:GetAttribute("RoadBox") == "R" then
			local s, p = b.Size, b.Position
			local r = math.sqrt(s.X * s.X + s.Z * s.Z) / 2
			for i = (p.X - r) // CELL, (p.X + r) // CELL do for k = (p.Z - r) // CELL, (p.Z + r) // CELL do
				local a = i .. "x" .. k
				by[a] = by[a] or {}
				table.insert(by[a], b)
			end end
		end
		rest()
	end
	local cells = {}
	for a in by do if not only or only[a] then table.insert(cells, a) end end
	H.total = #cells
	local at, left = 0, 6
	local function mesh(p, x0, z0, lo, hi)
		local em
		for _ = 1, 4 do
			local ok, e = pcall(function() return AS:CreateEditableMeshAsync(p.MeshContent) end)
			if ok and e then em = e break end
			task.wait(1)
		end
		if not em then table.insert(H.err, p:GetFullName()) return end
		local pos, o = {}, p.Position - Vector3.new(x0, 0, z0)
		for _, id in em:GetVertices() do pos[id] = em:GetPosition(id) + o end
		for _, id in em:GetFaces() do
			local w = em:GetFaceVertices(id)
			local A, B, C = pos[w[1]], pos[w[2]], pos[w[3]]
			local ax, az, bx, bz, qx, qz = A.X, A.Z, B.X, B.Z, C.X, C.Z
			local d = (bz - qz) * (ax - qx) + (qx - bx) * (az - qz)
			if math.abs(d) > 0.02 then
				for ix = math.max(0, math.floor(math.min(ax, bx, qx) / ST)), math.min(N - 1, math.floor(math.max(ax, bx, qx) / ST)) do
					for iz = math.max(0, math.floor(math.min(az, bz, qz) / ST)), math.min(N - 1, math.floor(math.max(az, bz, qz) / ST)) do
						local x, z = ix * ST + 1, iz * ST + 1
						local u = ((bz - qz) * (x - qx) + (qx - bx) * (z - qz)) / d
						local v = ((qz - az) * (x - qx) + (ax - qx) * (z - qz)) / d
						if u >= -0.001 and v >= -0.001 and u + v <= 1.001 then
							local y = A.Y * u + B.Y * v + C.Y * (1 - u - v) + 500
							local j = (ix * N + iz) * 4
							local l0 = buffer.readf32(lo, j)
							if l0 == 0 or y < l0 then buffer.writef32(lo, j, y) end
							if y > buffer.readf32(hi, j) then buffer.writef32(hi, j, y) end
						end
					end
				end
				rest()
			end
		end
		em:Destroy()
	end
	local function work()
		while at < #cells do
			at += 1
			local a = cells[at]
			local cx, cz = a:match("(-?%d+)x(-?%d+)")
			local x0, z0 = cx * CELL, cz * CELL
			local lo, hi = buffer.create(N * N * 4), buffer.create(N * N * 4)
			local m = roads().Meshes:FindFirstChild("Cell_" .. a)
			for _, p in m and m:GetChildren() or {} do
				if KIND[p.Name:sub(6)] then mesh(p, x0, z0, lo, hi) end
			end
			local seen = {}
			for _, b in by[a] do
				local s, cf = b.Size, b.CFrame
				local nx, nz = math.max(1, math.floor((s.X - 2) / 2)), math.max(1, math.floor((s.Z - 2) / 2))
				for i = 0, nx do for j = 0, nz do
					local w = cf * Vector3.new((i / nx - 0.5) * math.max(0, s.X - 2), s.Y / 2, (j / nz - 0.5) * math.max(0, s.Z - 2))
					local ix, iz = math.floor((w.X - x0) / ST), math.floor((w.Z - z0) / ST)
					if ix >= 2 and iz >= 2 and ix < N - 2 and iz < N - 2 then
						local q = (ix * N + iz) * 4
						H.pts += 1
						local y, l0, h0 = w.Y + 500, buffer.readf32(lo, q), buffer.readf32(hi, q)
						if (l0 == 0 or math.abs(l0 - y) > 3) and (h0 == 0 or math.abs(h0 - y) > 3) and not seen[q] then
							seen[q] = true
							table.insert(H.out, Vector3.new(x0 + ix * ST + 1, w.Y, z0 + iz * ST + 1))
						end
					end
				end end
				rest()
			end
			H.done += 1
		end
		left -= 1
		if left == 0 then H.fin = true end
	end
	for _ = 1, 6 do task.spawn(work) end
end
function H.patches(min)
	local key, id, l = {}, {}, {}
	for i, p in H.out do key[(p.X // 2) * 1000003 + p.Z // 2] = i end
	for i in H.out do
		if not id[i] then
			local st, c, sum = { i }, 0, Vector3.zero
			id[i] = true
			while #st > 0 do
				local q = H.out[table.remove(st)]
				c += 1
				sum += q
				for dx = -1, 1 do for dz = -1, 1 do
					local j = key[((q.X // 2) + dx) * 1000003 + (q.Z // 2) + dz]
					if j and not id[j] and math.abs(H.out[j].Y - q.Y) < 3 then id[j] = true table.insert(st, j) end
				end end
			end
			if c * 4 >= min then table.insert(l, { c * 4, sum / c }) end
		end
	end
	table.sort(l, function(a, b) return a[1] > b[1] end)
	return l
end
function H.boxes()
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Include
	op.FilterDescendantsInstances = { roads().Collide }
	local seen, o = {}, {}
	for i, p in H.out do
		for _, b in workspace:GetPartBoundsInBox(CFrame.new(p), Vector3.new(0.5, 3, 0.5), op) do
			local q = b.CFrame:PointToObjectSpace(p)
			if not seen[b] and b:GetAttribute("RoadBox") == "R" and math.abs(q.X) <= b.Size.X / 2 + 0.5 and math.abs(q.Z) <= b.Size.Z / 2 + 0.5 then
				seen[b] = true
				local t = {}
				for _, c in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
					local w = b.CFrame * Vector3.new(c[1] * b.Size.X / 2, b.Size.Y / 2, c[2] * b.Size.Z / 2)
					table.insert(t, string.format("%d %d %d", math.round(w.X * 20), math.round(w.Y * 50), math.round(w.Z * 20)))
				end
				table.insert(o, table.concat(t, " "))
			end
		end
		if i % 3000 == 0 then task.wait() end
	end
	return table.concat(o, "\n")
end
return H
