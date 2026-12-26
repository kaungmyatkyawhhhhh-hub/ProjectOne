--[[ Concrete ground in front of shops (26 Dec 2026, owner: "so many things still look unrealistic"). Studio, Edit.
Our shops stood on lawn. In Yangon a shop has a concrete forecourt (photo survey of 16 Nov, part 1C). Only the ground's material
changes (Grass -> Concrete): no parts, no triangles, no height.
	local G = <this text>()
	G.find()            reads every shop sign (Yangon1to1.ShopSigns): where the shop front is and which way it looks; from there to the
	                    pavement or road, at most G.FAR studs, 8 studs if there is none. Wait for G.fin; G.say()
	G.paint()           does it (G.undo() puts the grass back while this Studio is open) ]]
local AS, T = game:GetService("AssetService"), workspace.Terrain
local G = { cells = {}, fin = true, fronts = 0, err = 0, old = {}, FAR = 26 }
local FROM = { [Enum.Material.Grass] = true, [Enum.Material.LeafyGrass] = true, [Enum.Material.Ground] = true }
function G.find()
	G.cells, G.fin, G.fronts, G.err = {}, false, 0, 0
	local Y = workspace.Yangon1to1
	local ground = RaycastParams.new()
	ground.FilterType = Enum.RaycastFilterType.Include
	ground.FilterDescendantsInstances = { T, Y.Roads.Collide }
	local l, at, left, last = Y.ShopSigns:GetChildren(), 0, 8, os.clock()
	local function mark(x, z, y)
		local k = (x // 4) * 100000 + z // 4
		if not G.cells[k] then G.cells[k] = y end
	end
	local function front(p, n)
		G.fronts += 1
		local s = p + n * 3
		local h = workspace:Raycast(Vector3.new(s.X, p.Y, s.Z), Vector3.new(0, -26, 0), ground)
		if not h then return end
		local y0, y, stop = h.Position.Y, h.Position.Y, 8
		local way = { { -5, y0 }, { -2, y0 }, { 1, y0 } }
		for d = 3, G.FAR, 2 do
			local q = p + n * d
			local g = workspace:Raycast(Vector3.new(q.X, y + 4, q.Z), Vector3.new(0, -9, 0), ground)
			if not g then stop = math.min(stop, d - 2) break end
			if g.Instance ~= T then stop = d + 3 table.insert(way, { d, y }) table.insert(way, { d + 2, y }) break end
			y = g.Position.Y
			table.insert(way, { d, y })
		end
		for _, w in way do
			if w[1] <= stop then mark(p.X + n.X * w[1], p.Z + n.Z * w[1], w[2]) end
		end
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
				local sc = p.Size / p.MeshSize
				local pos = {}
				for _, id in em:GetVertices() do pos[id] = p.CFrame * (em:GetPosition(id) * sc) end
				for _, id in em:GetFaces() do
					local w = em:GetFaceVertices(id)
					local a, b, c = pos[w[1]], pos[w[2]], pos[w[3]]
					local n = (b - a):Cross(c - a)
					local s = n.Magnitude / 2
					if s > 1.5 and math.abs(n.Y) < 0.6 * n.Magnitude then
						local f = Vector3.new(n.X, 0, n.Z).Unit
						-- the longest level edge is the width of the sign
						local e1, e2, best = a, b, 0
						for _, e in { { a, b }, { b, c }, { c, a } } do
							local d = e[2] - e[1]
							local len = math.sqrt(d.X * d.X + d.Z * d.Z)
							if len > best then e1, e2, best = e[1], e[2], len end
						end
						if best > 3 then
							local dir = Vector3.new(e2.X - e1.X, 0, e2.Z - e1.Z).Unit
							for t = -2, best + 2, 2 do
								local q = Vector3.new(e1.X, math.min(e1.Y, e2.Y), e1.Z) + dir * t
								front(q, f)
							end
						end
					end
					if os.clock() - last > 0.08 then task.wait() last = os.clock() end
				end
				em:Destroy()
			else
				G.err += 1
			end
		end
		left -= 1
		if left == 0 then G.fin = true end
	end
	for _ = 1, 8 do task.spawn(work) end
end
local function each(k, y, f)
	local x, z = (k // 100000) * 4, (k % 100000) * 4
	local y0 = (y - 10) // 4 * 4
	local r = Region3.new(Vector3.new(x, y0, z), Vector3.new(x + 4, y0 + 20, z + 4))
	local m, o = T:ReadVoxels(r, 4)
	local ch = f(m, o)
	if ch then T:WriteVoxels(r, 4, m, o) end
	return ch
end
function G.say()
	local n, g, i = 0, 0, 0
	for k, y in G.cells do
		n += 1
		each(k, y, function(m, o)
			for j = 5, 1, -1 do if o[1][j][1] > 0.02 then if FROM[m[1][j][1]] then g += 1 end break end end
			return false
		end)
		i += 1
		if i % 3000 == 0 then task.wait() end
	end
	return string.format("%d front points, %d ground squares (%d sq studs), %d of them grass now, meshes not read %d", G.fronts, n, n * 16, g, G.err)
end
function G.paint()
	local n, i = 0, 0
	for k, y in G.cells do
		if each(k, y, function(m, o)
			local ch
			for j = 1, 5 do
				if o[1][j][1] > 0 and FROM[m[1][j][1]] then
					G.old[k] = G.old[k] or { y, m[1][j][1] }
					m[1][j][1] = Enum.Material.Concrete
					ch = true
				end
			end
			return ch
		end) then n += 1 end
		i += 1
		if i % 1500 == 0 then task.wait() end
	end
	return n .. " squares painted"
end
function G.undo()
	local i = 0
	for k, q in G.old do
		each(k, q[1], function(m, o)
			for j = 1, 5 do if m[1][j][1] == Enum.Material.Concrete then m[1][j][1] = q[2] end end
			return true
		end)
		i += 1
		if i % 1500 == 0 then task.wait() end
	end
	G.old = {}
	return i .. " squares back"
end
return G
