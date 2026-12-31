--[[ Ditches beside pavements filled (31 Dec 2026). Studio, Edit. P = loadstring(...)()
	P.find(x0, z0, x1, z1)   looks only (no numbers = the whole map); P.say()
	P.fill()                 fills what find() found; P.say(); after it GroundPoke31 over the same place
	P.undo()                 every changed piece of ground as it was (this session only)
	The road cut of 30 Dec left ditches up to 12 studs deep in narrow grass strips: players fell in.
	Filled is only ground that lies BETWEEN a pavement and something as high as it (ground, floor, wall) at most REACH away.
	A slope that goes on down, a floor lower than the pavement (ramp, underpass) and water stay as they are. ]]
local V, T = Vector3.new, workspace.Terrain
local REACH, DEEP, UNDER = 27, 1.5, 0.55 -- studs: how far to look; how deep counts; how far below the edge the new ground lies
local Y0, NY = -64, 88
local P, st, want, back = {}, { fin = true }, {}, {}

local function ray(x, y, z)
	return workspace:Raycast(V(x, y, z), V(0, -60, 0))
end

local function one(b, x0, z0, x1, z1)
	local p, s = b.Position, b.Size
	if x0 and (p.X < x0 or p.X > x1 or p.Z < z0 or p.Z > z1) then return end
	local cf, y = b.CFrame, p.Y + s.Y / 2
	local across, along, half, len = cf.RightVector, cf.LookVector, s.X / 2, s.Z
	if s.Z < s.X then across, along, half, len = along, across, s.Z / 2, s.X end
	if math.abs(cf.UpVector.Y) < 0.98 then return end
	for side = -1, 1, 2 do
		for i = 0, math.floor(len / 4) do
			local at = p + along * (math.min(i * 4, len) - len / 2)
			local yy = y + (at - p).Y
			local low = false
			for _, o in { 2, 6 } do
				local q = at + across * side * (half + o)
				local h = ray(q.X, yy + 2.5, q.Z)
				if h and h.Instance == T and h.Position.Y < yy - DEEP then low = true end
			end
			if low then
				local way, yb, d = {}, nil, 0
				for o = 1, REACH, 2 do
					local q = at + across * side * (half + o)
					local h = ray(q.X, yy + 2.5, q.Z)
					d = o
					if not h then
						-- the ray began inside something: a wall or a higher floor
						yb = yy
						break
					elseif h.Instance ~= T then
						if h.Position.Y >= yy - 2.5 then yb = math.min(h.Position.Y, yy + 0.5) end
						break
					elseif h.Material == Enum.Material.Water then
						break
					elseif h.Position.Y >= yy - 0.9 and #way > 0 then
						yb = math.min(h.Position.Y, yy + 0.5)
						break
					end
					table.insert(way, { q.X, q.Z, h.Position.Y, o })
				end
				if yb then
					for _, w in way do
						local g = yy + (yb - yy) * w[4] / d - UNDER
						local cx, cz = math.floor(w[1] / 4), math.floor(w[2] / 4)
						local h = ray(cx * 4 + 2, yy + 2.5, cz * 4 + 2)
						if h and (h.Instance == T or h.Instance:GetAttribute("RoadBox") == "P") then
							if h.Instance ~= T then g -= 0.6 end
							local k = cx .. "," .. cz
							if w[3] < g - 0.5 and not (want[k] and want[k][3] <= g) then
								if not want[k] then st.cols += 1 end
								st.deep = math.max(st.deep, g - w[3])
								want[k] = { cx, cz, g }
							end
						end
					end
				end
			end
		end
	end
end

function P.find(x0: number?, z0: number?, x1: number?, z1: number?)
	assert(st.fin, "still running")
	st, want = { fin = false, what = "find", cols = 0, deep = 0, boxes = 0 }, {}
	task.spawn(function()
		local ok, e = pcall(function()
			local t = os.clock()
			for _, d in workspace.Yangon1to1.Roads.Collide:GetDescendants() do
				if d:IsA("BasePart") and d:GetAttribute("RoadBox") == "P" then
					one(d, x0, z0, x1, z1)
					st.boxes += 1
				end
				if os.clock() - t > 0.1 then task.wait() t = os.clock() end
			end
		end)
		st.err, st.fin = not ok and e or nil, true
	end)
end

function P.fill()
	assert(st.fin, "still running")
	st = { fin = false, what = "fill", cols = 0, deep = 0, boxes = 0 }
	local tiles = {}
	for _, w in want do
		local k = math.floor(w[1] / 16) .. "," .. math.floor(w[2] / 16)
		tiles[k] = tiles[k] or {}
		table.insert(tiles[k], w)
	end
	task.spawn(function()
		local ok, e = pcall(function()
			for _, l in tiles do
				local tx, tz = math.floor(l[1][1] / 16) * 16, math.floor(l[1][2] / 16) * 16
				local reg = Region3.new(V(tx * 4, Y0, tz * 4), V(tx * 4 + 64, Y0 + NY * 4, tz * 4 + 64))
				local mat, occ = T:ReadVoxels(reg, 4)
				local m0, o0 = T:ReadVoxels(reg, 4)
				table.insert(back, { reg, m0, o0 })
				for _, w in l do
					local x, z, g = w[1] - tx + 1, w[2] - tz + 1, w[3]
					for y = 1, NY do
						local f = math.clamp((g - (Y0 + (y - 1) * 4)) / 4, 0, 1)
						if f > 0.02 and (mat[x][y][z] == Enum.Material.Air or occ[x][y][z] < f) then
							mat[x][y][z], occ[x][y][z] = Enum.Material.Grass, math.max(f, occ[x][y][z])
						end
					end
					st.cols += 1
				end
				T:WriteVoxels(reg, 4, mat, occ)
				st.boxes += 1
				if st.boxes % 4 == 0 then task.wait() end
			end
		end)
		st.err, st.fin = not ok and e or nil, true
	end)
end

function P.say(): string
	return string.format("%s, fin %s, %d columns, deepest %.1f, %d boxes or tiles, err %s", tostring(st.what), tostring(st.fin), st.cols or 0, st.deep or 0, st.boxes or 0, tostring(st.err))
end

function P.undo(): string
	for i = #back, 1, -1 do T:WriteVoxels(back[i][1], 4, back[i][2], back[i][3]) end
	local n = #back
	back = {}
	return n .. " pieces of ground back"
end

return P
