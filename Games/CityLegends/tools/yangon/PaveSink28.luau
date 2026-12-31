--[[ Pavements, kerbs and grass strips you can see but sink into (28 Dec 2026). Studio, Edit. Owner: "some things like grass and stuff is
uncollidable and i just went straight into the ground and stuck in the grass". RoadSink26 looked at the roads only: here 12% of the pavement had
nothing solid under it (1 to 8 studs of drop).
	local Q = <this text>()
	Q.start()     every drawn point, 4 studs apart; wait for Q.fin, then Q.say(20)
	Q.plan()      neighbouring squares on one slope joined into rectangles: Q.rects; wait for Q.planned
	Q.build()     flat boxes, top on the pavement -> Roads.CollideFix_Pave28 (RCol, RoadBox P); wait for Q.built
	Q.remove()    takes them out again ]]
local AS, T = game:GetService("AssetService"), workspace.Terrain
local Q = { col = {}, fin = true, n = 0, err = 0, low = 0, hist = {}, need = {}, left = {}, undo = {} }
local last = os.clock()
local function rest() if os.clock() - last > 0.09 then task.wait() last = os.clock() end end
local kinds = { RMeshP = true, RMeshK = true, RMeshMG = true, RMeshMC = true }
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
		local h = workspace:Raycast(Vector3.new(x, y + 1.2, z), Vector3.new(0, -41.2, 0), rp)
		local d = h and y - h.Position.Y or 40
		if d > 1 then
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

function Q.plan(tol)
	tol = tol or 0.3
	Q.planned, Q.rects = false, {}
	task.spawn(function()
		local keys, used, R = {}, {}, Q.rects
		for k, q in Q.col do
			if q[2] <= 14 then
				table.insert(keys, k)
			end
		end
		table.sort(keys)
		local function y(x, z)
			local k = x * 100000 + z
			local q = Q.col[k]
			return if q and q[2] <= 14 and not used[k] then q[1] else nil
		end
		-- a rectangle from x, z: first along one axis on a straight line, then wider while every square fits the plane
		local function grow(x, z, y0, along)
			local function at(i, j) if along then return y(x + j, z + i) end return y(x + i, z + j) end
			local y1 = at(1, 0)
			local s, n = if y1 then math.clamp(y1 - y0, -1.6, 1.6) else 0, 1
			while n < 24 do
				local h = at(n, 0)
				if not h then break end
				local s2 = (h - y0) / n
				local ok = true
				for i = 1, n do if math.abs((at(i, 0) or 1e9) - y0 - s2 * i) > tol then ok = false break end end
				if not ok then break end
				s, n = s2, n + 1
			end
			if n == 1 then s = 0 end
			local side = at(0, 1)
			local t, w = if side then side - y0 else 0, 1
			if math.abs(t) > 1.6 then t = 0 end
			while w < 24 do
				local ok = true
				for i = 0, n - 1 do
					local h = at(i, w)
					if not h or math.abs(h - y0 - s * i - t * w) > tol then ok = false break end
				end
				if not ok then break end
				w += 1
			end
			if w == 1 then t = 0 end
			return { n = n, w = w, s = s, t = t, along = along }
		end
		for _, k in keys do
			if not used[k] then
				local x, z = k // 100000, k % 100000
				local y0 = Q.col[k][1]
				local a, b = grow(x, z, y0, true), grow(x, z, y0, false)
				local g = if a.n * a.w >= b.n * b.w then a else b
				local nx, nz = if g.along then g.w else g.n, if g.along then g.n else g.w
				local sx, sz = if g.along then g.t else g.s, if g.along then g.s else g.t
				for i = 0, nx - 1 do for j = 0, nz - 1 do used[(x + i) * 100000 + z + j] = true end end
				table.insert(R, { x * 4 + 2, y0, z * 4 + 2, nx, nz, sx / 4, sz / 4 })
				rest()
			end
		end
		Q.planned = true
	end)
end
local THICK = 1.5
function Q.build()
	Q.built = false
	Q.remove()
	task.spawn(function()
		local f = Instance.new("Folder")
		f.Name = "CollideFix_Pave28"
		for _, r in Q.rects do
			local up = Vector3.new(-r[6], 1, -r[7]).Unit
			local right = Vector3.new(1, r[6], 0).Unit
			local back = right:Cross(up).Unit
			local mx, mz = (r[4] - 1) * 2, (r[5] - 1) * 2
			local mid = Vector3.new(r[1] + mx, r[2] + r[6] * mx + r[7] * mz - 0.05, r[3] + mz)
			local p = Instance.new("Part")
			p.Name, p.Anchored, p.CanTouch, p.CanQuery, p.CastShadow, p.Transparency = "RCol", true, false, true, false, 1
			p.Size = Vector3.new(r[4] * 4 + 0.2, THICK, r[5] * 4 + 0.2)
			p.CFrame = CFrame.fromMatrix(mid - up * (THICK / 2), right, up, back)
			p:SetAttribute("RoadBox", "P")
			p.Parent = f
			rest()
		end
		f.Parent = workspace.Yangon1to1.Roads.Collide
		Q.built = true
	end)
end
function Q.remove()
	local f = workspace.Yangon1to1.Roads:FindFirstChild("CollideFix_Pave28", true)
	if f then f:Destroy() end
end
return Q
