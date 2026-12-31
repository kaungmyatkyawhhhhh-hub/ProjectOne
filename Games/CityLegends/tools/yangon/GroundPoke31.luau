--[[ Ground that sticks out of a road or pavement, found by feeling and pushed down (31 Dec 2026). Studio, Edit. Run after RoadTrench31.
	local P = <this text>()
	P.go()  P.go(x0, z0, x1, z1)  P.go(x0, z0, x1, z1, true) = only count.   Wait for P.fin, then P.say()
One short ray per 4 studs of every flat R and P box. Where it meets ground, the four cells round that spot go down: under a box to 3.2 under the road,
beside it to 0.9 under it (a bank higher than 3 studs beside the road stays). Never fills anything. ]]
local T = workspace.Terrain
local AIR = Enum.Material.Air
local P = { fin = true, n = 0, hits = 0, moved = 0, boxes = 0, total = 0, top = {}, err = {} }
local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Include
ground.FilterDescendantsInstances = { T }
ground.IgnoreWater = true
local road = RaycastParams.new()
road.FilterType = Enum.RaycastFilterType.Include
local function push(x: number, y: number, z: number)
	local cx, cz = math.floor((x - 2) / 4) * 4, math.floor((z - 2) / 4) * 4
	local y0 = math.floor((y - 8) / 4) * 4
	local box = Region3.new(Vector3.new(cx, y0, cz), Vector3.new(cx + 8, y0 + 16, cz + 8))
	local m, o = T:ReadVoxels(box, 4)
	local changed = false
	for i = 1, 2 do
		for k = 1, 2 do
			local px, pz = cx + i * 4 - 2, cz + k * 4 - 2
			local under = workspace:Raycast(Vector3.new(px, y + 2.5, pz), Vector3.new(0, -5, 0), road)
			local want = if under then under.Position.Y - 3.2 else y - 0.9
			local surf = nil
			for j = 4, 1, -1 do
				if o[i][j][k] > 0 and m[i][j][k] ~= AIR and m[i][j][k] ~= Enum.Material.Water then
					surf = y0 + (j - 1 + o[i][j][k]) * 4
					break
				end
			end
			if surf and surf > want + 0.05 and (under or surf < y + 3) then
				for j = 1, 4 do
					local f = math.clamp((want - (y0 + (j - 1) * 4)) / 4, 0, 1)
					if f < 0.34 then
						f = 0
					end
					if o[i][j][k] > f then
						o[i][j][k] = f
						if f == 0 then
							m[i][j][k] = AIR
						end
						changed = true
					end
				end
			end
		end
	end
	if changed then
		T:WriteVoxels(box, 4, m, o)
		P.moved += 1
	end
end
function P.go(x0: number?, z0: number?, x1: number?, z1: number?, count: boolean?)
	assert(P.fin, "still running")
	P.fin, P.n, P.hits, P.moved, P.boxes, P.top, P.err = false, 0, 0, 0, 0, {}, {}
	local all = workspace.Yangon1to1.Roads.Collide
	road.FilterDescendantsInstances = { all }
	local list = {}
	for _, b in all:GetDescendants() do
		if b:IsA("BasePart") then
			local kind, p = b:GetAttribute("RoadBox"), b.Position
			if (kind == "R" or kind == "P") and b.CFrame.UpVector.Y > 0.9 and (not x0 or (p.X >= x0 and p.X <= x1 and p.Z >= z0 and p.Z <= z1)) then
				table.insert(list, b)
			end
		end
	end
	P.total = #list
	task.spawn(function()
		local ok, e = pcall(function()
			local last = os.clock()
			for _, b in list do
				P.boxes += 1
				local s, cf = b.Size, b.CFrame
				local nx, nz = math.max(1, math.ceil(s.X / 4)), math.max(1, math.ceil(s.Z / 4))
				for i = 1, nx do
					for k = 1, nz do
						local p = (cf * CFrame.new(((i - 0.5) / nx - 0.5) * s.X, s.Y / 2, ((k - 0.5) / nz - 0.5) * s.Z)).Position
						P.n += 1
						local h = workspace:Raycast(p + Vector3.new(0, 2.5, 0), Vector3.new(0, -2.45, 0), ground)
						if h then
							P.hits += 1
							if #P.top < 12 and P.hits % 40 == 1 then
								table.insert(P.top, string.format("%.0f,%.0f +%.1f", p.X, p.Z, h.Position.Y - p.Y))
							end
							if not count then
								push(p.X, p.Y, p.Z)
							end
						end
					end
				end
				if os.clock() - last > 0.08 then
					task.wait()
					last = os.clock()
				end
			end
		end)
		if not ok then
			table.insert(P.err, tostring(e))
		end
		P.fin = true
	end)
end
function P.say(): string
	return string.format("fin %s, boxes %d of %d, points %d, ground above %d (%.2f%%), spots pushed down %d, errors %s | %s", tostring(P.fin), P.boxes, P.total, P.n, P.hits, 100 * P.hits / math.max(1, P.n), P.moved, tostring(P.err[1]), table.concat(P.top, " ; "))
end
return P
