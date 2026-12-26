--[[ Road you can see but fall through (26 Dec 2026). Studio, Edit. The drawn road reached 1 to 6 studs past its invisible driving
boxes, so wheels dropped into a slot of up to 7 studs along the edges (208,041 squares of 4 studs, 2.8% of the road).
	local Q = <this text>()
	Q.start()            every drawn road point, 4 studs apart: what is solid under it? wait for Q.fin (~70 s), then Q.say()
	Q.find()             the driving box beside each gap, and how far it must reach
	Q.stretch()          makes those boxes longer (no new parts); Q.undo[box] = { Size, CFrame }
	then RoadPoke26 clean on the roads, and Q.start() again.
Tried and dropped: raising the ground to just under the asphalt. Narrow strips jump with their neighbours (40,000 squares ended over the
road). Where no box stands near (streets with pits), 2,882 flat boxes went in by hand: neighbouring squares of Q.col on one slope joined into
rectangles, 1 stud thick, top on the road -> Roads.CollideFix_Pits26Dec (RCol, RoadBox R). ]]
local AS, T = game:GetService("AssetService"), workspace.Terrain
local Q = { col = {}, fin = true, n = 0, err = 0, low = 0, hist = {}, need = {}, left = {}, undo = {} }
local last = os.clock()
local function rest() if os.clock() - last > 0.09 then task.wait() last = os.clock() end end
local kinds = { RMeshR = true, RMeshRC = true, RMeshRA = true, RMeshRU = true }
function Q.start()
	Q.col, Q.fin, Q.n, Q.err, Q.low, Q.hist = {}, false, 0, 0, 0, {}
	local rp = RaycastParams.new()
	rp.RespectCanCollide = true
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { workspace.CurrentCamera, workspace.Yangon1to1.Roads.Meshes }
	local l, at, left, step = {}, 0, 10, 4
	for _, m in workspace.Yangon1to1.Roads.Meshes:GetChildren() do for _, p in m:GetChildren() do if kinds[p.Name] then table.insert(l, p) end end end
	local function test(x, y, z)
		Q.n += 1
		local h = workspace:Raycast(Vector3.new(x, y + 1.2, z), Vector3.new(0, -40, 0), rp)
		local d = h and y - h.Position.Y or 40
		if d > 0.75 then
			Q.low += 1
			local b = d < 1.5 and "a 0.75-1.5" or d < 3 and "b 1.5-3" or d < 8 and "c 3-8" or "d 8+"
			Q.hist[b] = (Q.hist[b] or 0) + 1
			local k = (x // 4) * 100000 + z // 4
			local q = Q.col[k]
			if q then q[1] = math.min(q[1], y) q[2] = math.max(q[2], d) else Q.col[k] = { y, d, h and h.Instance } end
		end
		if Q.n % 200 == 0 then rest() end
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
					if n.Y > 0.5 * n.Magnitude and n.Magnitude > 1 then
						local x0, x1 = math.min(a.X, b.X, c.X), math.max(a.X, b.X, c.X)
						local z0, z1 = math.min(a.Z, b.Z, c.Z), math.max(a.Z, b.Z, c.Z)
						local d = (b.Z - c.Z) * (a.X - c.X) + (c.X - b.X) * (a.Z - c.Z)
						for x = math.ceil((x0 - 2) / step) * step + 2, x1, step do for z = math.ceil((z0 - 2) / step) * step + 2, z1, step do
							local u = ((b.Z - c.Z) * (x - c.X) + (c.X - b.X) * (z - c.Z)) / d
							local v = ((c.Z - a.Z) * (x - c.X) + (a.X - c.X) * (z - c.Z)) / d
							if u >= 0 and v >= 0 and u + v <= 1 then test(x, u * a.Y + v * b.Y + (1 - u - v) * c.Y, z) end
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
function Q.say(top)
	local c, o, by, l = 0, {}, {}, {}
	for k, v in Q.hist do table.insert(o, k .. ": " .. v) end
	table.sort(o)
	for k, q in Q.col do
		c += 1
		local x, z = (k // 100000) * 4, (k % 100000) * 4
		local g = (x // 100) .. "," .. (z // 100)
		local b = by[g] or { 0, 0, x, q[1], z, q[3] }
		b[1] += 1
		b[2] = math.max(b[2], q[2])
		by[g] = b
	end
	for _, b in by do table.insert(l, b) end
	table.sort(l, function(a, b) return a[1] > b[1] end)
	table.insert(o, 1, string.format("points %d, too low on %d squares in %d places, not read %d", Q.n, c, #l, Q.err))
	for i = 1, math.min(top or 20, #l) do
		local b = l[i]
		table.insert(o, string.format("%d squares, drop up to %.1f at %.0f,%.0f,%.0f on %s", b[1], b[2], b[3], b[4], b[5], b[6] and b[6].Name or "nothing"))
	end
	return table.concat(o, "\n")
end
local FAR = 7
function Q.find()
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Include
	op.FilterDescendantsInstances = { workspace.Yangon1to1.Roads.Collide }
	op.MaxParts = 60
	Q.need, Q.left = {}, {}
	local got, none = 0, 0
	for k, q in Q.col do
		local x, z, y = (k // 100000) * 4 + 2, (k % 100000) * 4 + 2, q[1]
		local best, bd, bs
		for _, b in workspace:GetPartBoundsInBox(CFrame.new(x, y, z), Vector3.new(FAR * 2, 3, FAR * 2), op) do
			local a, up = b:GetAttribute("RoadBox"), b.CFrame.UpVector
			if (a == "R" or a == "D") and up.Y > 0.9 then
				local top = b.Position + up * (b.Size.Y / 2)
				local py = top.Y - ((x - top.X) * up.X + (z - top.Z) * up.Z) / up.Y
				if math.abs(py - y) < 0.45 then
					local l = b.CFrame:PointToObjectSpace(Vector3.new(x, py, z))
					local ox, oz = math.abs(l.X) - b.Size.X / 2, math.abs(l.Z) - b.Size.Z / 2
					if ox <= 0 and oz <= 0 then best, bd, bs = b, -1, nil break end
					local d, side
					if oz <= 0.5 and ox > 0 then d, side = ox, l.X > 0 and 1 or 2
					elseif ox <= 0.5 and oz > 0 then d, side = oz, l.Z > 0 and 3 or 4 end
					if d and (not bd or d < bd) then best, bd, bs = b, d, side end
				end
			end
		end
		if best and bs and bd <= FAR - 1 then
			got += 1
			local e = Q.need[best] or { 0, 0, 0, 0 }
			e[bs] = math.max(e[bs], bd + 1.3)
			Q.need[best] = e
		elseif bd ~= -1 then
			none += 1
			Q.left[k] = q
		end
		rest()
	end
	return got .. " squares with a box beside them, " .. none .. " without"
end
function Q.stretch()
	local n = 0
	for b, a in Q.need do
		local s, cf = b.Size, b.CFrame
		Q.undo[b] = Q.undo[b] or { s, cf }
		b.Size = Vector3.new(s.X + a[1] + a[2], s.Y, s.Z + a[3] + a[4])
		b.CFrame = cf * CFrame.new((a[1] - a[2]) / 2, 0, (a[3] - a[4]) / 2)
		n += 1
		rest()
	end
	return n .. " boxes stretched"
end
return Q
