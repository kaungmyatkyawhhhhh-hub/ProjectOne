--[[ Ground brought up to just under the pavements, kerbs and grass strips (28 Dec 2026). Studio, Edit. Owner: "some things like grass and
stuff is uncollidable and i just went straight into the ground and stuck". PaveSink28 found 285,000 squares (4 studs) where the drawn
pavement hangs 1.4 to 14 studs over the ground. Boxes would be 334,000 new parts; the ground is there already and costs nothing.
	local Q = <PaveSink28>   Q.start(), wait for Q.fin
	local G = <this text>(Q)
	G.run()            all, or G.run({ ["117_176"] = true }) ; wait for G.fin, G.say()
Rules: the ground ends DOWN studs under the drawn surface (a road is 0.5 under its pavement, so it never comes through the road); a square
where the ground came out over a road or pavement is lowered again. ]]
local Q = ...
local T = workspace.Terrain
local AIR = Enum.Material.Air
local DOWN = 1
local G = { fin = true, done = 0, total = 0, squares = 0, poke = 0, left = 0, err = {} }
local solid = RaycastParams.new()
solid.RespectCanCollide = true
local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Include
ground.FilterDescendantsInstances = { T }
local last = os.clock()
local function rest()
	if os.clock() - last > 0.08 then
		task.wait()
		last = os.clock()
	end
end
function G.run(only)
	G.fin, G.done, G.squares, G.poke, G.left, G.err = false, 0, 0, 0, 0, {}
	local chunks = {}
	for k, q in Q.col do
		if q[2] > 1.4 and q[2] <= 14 and q[3] and q[3]:IsA("Terrain") then
			local x, z = k // 100000, k % 100000
			local c = (x // 64) .. "_" .. (z // 64)
			if not only or only[c] then
				chunks[c] = chunks[c] or { x // 64, z // 64, {} }
				table.insert(chunks[c][3], { x, z, q[1] - DOWN, q[1] })
			end
		end
	end
	local list = {}
	for _, c in chunks do
		table.insert(list, c)
	end
	G.total = #list
	local function one(c)
		local lo, hi = 1e9, -1e9
		for _, q in c[3] do
			lo, hi = math.min(lo, q[3] - 16), math.max(hi, q[3] + 8)
		end
		local y0, y1 = math.floor(lo / 4) * 4, math.ceil(hi / 4) * 4
		local x0, z0 = c[1] * 256, c[2] * 256
		local reg = Region3.new(Vector3.new(x0, y0, z0), Vector3.new(x0 + 256, y1, z0 + 256))
		local nY = (y1 - y0) / 4
		for _, q in c[3] do
			q.aim = q[3]
			-- what a car stands on beside this square now (a road next to it must stay on top)
			q.near = {}
			for _, d in { { 3, 0 }, { -3, 0 }, { 0, 3 }, { 0, -3 }, { 3, 3 }, { -3, 3 }, { 3, -3 }, { -3, -3 } } do
				local p = Vector3.new(q[1] * 4 + 2 + d[1], q[4] + 1.5, q[2] * 4 + 2 + d[2])
				local h = workspace:Raycast(p, Vector3.new(0, -8, 0), solid)
				if h and not h.Instance:IsA("Terrain") then
					table.insert(q.near, { p, h.Position.Y })
				end
			end
		end
		for round = 1, 4 do
			local mat, occ = T:ReadVoxels(reg, 4)
			local touched = false
			for _, q in c[3] do
				local x, z = q[1] * 4 + 2, q[2] * 4 + 2
				if round > 1 then
					local h = workspace:Raycast(Vector3.new(x, q[4] + 6, z), Vector3.new(0, -24, 0), ground)
					local y = if h then h.Position.Y else q[3] - 3
					local poke = 0
					for _, n in q.near do
						local g = workspace:Raycast(n[1] + Vector3.new(0, 3, 0), Vector3.new(0, -14, 0), ground)
						if g and g.Position.Y > n[2] - 0.1 then
							poke = math.max(poke, g.Position.Y - n[2] + 0.35)
						end
					end
					q.poke = poke
					if poke > 0 then
						q.aim -= poke * 1.6
					elseif math.abs(y - q[3]) > 0.25 then
						q.aim = math.min(q.aim + (q[3] - y) * 0.8, q[3] + 2)
					else
						continue
					end
				end
				touched = true
				local i, j = q[1] - c[1] * 64 + 1, q[2] - c[2] * 64 + 1
				local top = (q.aim - y0) / 4
				local v = math.clamp(math.floor(top) + 1, 1, nY)
				local stuff = Enum.Material.Ground
				for k = v, 1, -1 do
					if mat[i][k][j] ~= AIR then
						stuff = mat[i][k][j]
						break
					end
				end
				for k = nY, 1, -1 do
					if k > v then
						if round > 1 and k <= v + 2 then
							mat[i][k][j], occ[i][k][j] = AIR, 0
						end
					elseif k == v then
						local o = math.clamp(top - math.floor(top), 0.02, 1)
						mat[i][k][j], occ[i][k][j] = stuff, o
					elseif occ[i][k][j] >= 1 and mat[i][k][j] ~= AIR then
						break
					else
						mat[i][k][j], occ[i][k][j] = stuff, 1
					end
				end
			end
			if not touched then
				break
			end
			T:WriteVoxels(reg, 4, mat, occ)
			task.wait()
			task.wait()
			last = os.clock()
		end
		for _, q in c[3] do
			G.squares += 1
			local h = workspace:Raycast(Vector3.new(q[1] * 4 + 2, q[4] + 6, q[2] * 4 + 2), Vector3.new(0, -24, 0), ground)
			if not h or q[4] - h.Position.Y > 1.9 then
				G.left += 1
			end
			for _, n in q.near do
				local g = workspace:Raycast(n[1] + Vector3.new(0, 3, 0), Vector3.new(0, -14, 0), ground)
				if g and g.Position.Y > n[2] + 0.02 then
					G.poke += 1
				end
			end
		end
	end
	local at, live = 0, 6
	for _ = 1, 6 do
		task.spawn(function()
			while at < #list and not G.stop do
				at += 1
				local ok, e = pcall(one, list[at])
				if not ok then
					table.insert(G.err, tostring(e))
				end
				G.done += 1
				rest()
			end
			live -= 1
			G.fin = live == 0
		end)
	end
end
function G.say()
	return string.format("%d of %d places, %d squares, %d still deep, %d points over a road, errors %d %s", G.done, G.total, G.squares, G.left, G.poke, #G.err, tostring(G.err[1]))
end
return G
