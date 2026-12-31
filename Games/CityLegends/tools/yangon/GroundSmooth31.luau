--[[ Lumps, spikes and pits in open ground made flat again (31 Dec 2026). Studio, Edit. S = loadstring(...)()
	S.go(x0, z0, x1, z1)         smooths; S.go(x0, z0, x1, z1, true) only counts. Both work on their own: read S.say().
	S.undo()                     every changed piece of ground as it was (this session only).
	How: the height of every 4-stud column; its place in the median of 13 x 13 neighbours (a slope stays a slope, a lump goes),
	softened once. Left alone: columns under or beside a road, pavement or floor box (their ground is cut on purpose), under a
	building's solid part, near water, and columns less than MIN off. Nothing is moved further than MAX.
	After it: GroundPoke31 over the same square. ]]
local V, T = Vector3.new, workspace.Terrain
local R, MIN, MAX, Y0, NY = 6, 0.7, 14, -64, 88 -- cells each way; studs; studs; lowest layer; layers (up to y 288)
local S, st, back = {}, { fin = true }, {}
local SOLID = Enum.Material

local function tile(tx, tz, n, count)
	-- n x n columns, with R more on each side
	local m = n + 2 * R
	local reg = Region3.new(V(tx - R * 4, Y0, tz - R * 4), V(tx + (n + R) * 4, Y0 + NY * 4, tz + (n + R) * 4))
	local mat, occ = T:ReadVoxels(reg, 4)
	local H, keep, water = {}, {}, {}
	for x = 1, m do
		H[x], keep[x], water[x] = {}, {}, {}
		for z = 1, m do
			for y = NY, 1, -1 do
				local k = mat[x][y][z]
				if k == SOLID.Water then
					water[x][z] = true
				elseif k ~= SOLID.Air and occ[x][y][z] > 0 then
					H[x][z] = Y0 + (y - 1) * 4 + occ[x][y][z] * 4
					break
				end
			end
		end
	end
	-- what has its own floor
	local op = OverlapParams.new()
	op.MaxParts = 6000
	local mid = V(tx + n * 2, 100, tz + n * 2)
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(mid), V(m * 4, 400, m * 4), op) do
		if p.CanCollide and p.Anchored and not p:IsA("Terrain") and p.Size.X * p.Size.Z > 3 then
			local hx, hz = p.Size.X / 2 + 2, p.Size.Z / 2 + 2
			local e = math.sqrt(hx * hx + hz * hz)
			local cx, cz = p.Position.X, p.Position.Z
			for x = math.max(1, math.floor((cx - e - tx) / 4) + R), math.min(m, math.ceil((cx + e - tx) / 4) + R + 1) do
				for z = math.max(1, math.floor((cz - e - tz) / 4) + R), math.min(m, math.ceil((cz + e - tz) / 4) + R + 1) do
					local h = H[x][z]
					local w = V(tx + (x - R - 0.5) * 4, p.Position.Y, tz + (z - R - 0.5) * 4)
					local q = p.CFrame:PointToObjectSpace(w)
					if h and math.abs(q.X) <= hx and math.abs(q.Z) <= hz and p.Position.Y - p.Size.Y / 2 < h + 9 then
						keep[x][z] = true
					end
				end
			end
		end
	end
	local want, n1 = {}, 0
	for x = R + 1, R + n do
		want[x] = {}
		for z = R + 1, R + n do
			local h = H[x][z]
			if h and not keep[x][z] and not water[x][z] then
				local l, wet = {}, false
				for a = x - R, x + R do
					for b = z - R, z + R do
						if water[a][b] then
							wet = true
						elseif H[a][b] and not keep[a][b] then
							table.insert(l, H[a][b])
						end
					end
				end
				if not wet and #l > 40 then
					table.sort(l)
					local g = l[math.ceil(#l / 2)]
					local d = math.abs(g - h)
					if d > MIN and d < MAX then
						want[x][z] = g
						n1 += 1
					end
				end
			end
		end
	end
	st.cols += n * n
	st.off += n1
	if n1 == 0 then return end
	if count then
		if n1 > 25 then table.insert(st.where, string.format("%d,%d (%d)", tx + n * 2, tz + n * 2, n1)) end
		return
	end
	table.insert(back, { reg = reg, mat = mat, occ = occ })
	local mat2, occ2 = T:ReadVoxels(reg, 4)
	for x = R + 1, R + n do
		for z = R + 1, R + n do
			local g = want[x][z]
			if g then
				-- softer: with the wished heights of the neighbours
				local s, k = g * 2, 2
				for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
					local q = want[x + d[1]] and want[x + d[1]][z + d[2]]
					if q then s += q k += 1 end
				end
				g = s / k
				local top = SOLID.Grass
				for y = NY, 1, -1 do
					if mat[x][y][z] ~= SOLID.Air then top = mat[x][y][z] break end
				end
				for y = 1, NY do
					local f = math.clamp((g - (Y0 + (y - 1) * 4)) / 4, 0, 1)
					if f < 0.02 then
						mat2[x][y][z], occ2[x][y][z] = SOLID.Air, 0
					elseif f < 1 or mat2[x][y][z] == SOLID.Air or occ2[x][y][z] < 1 then
						if mat2[x][y][z] == SOLID.Air then mat2[x][y][z] = top end
						occ2[x][y][z] = f
					end
				end
			end
		end
	end
	T:WriteVoxels(reg, 4, mat2, occ2)
	st.changed += n1
end

function S.go(x0: number, z0: number, x1: number, z1: number, count: boolean?)
	assert(st.fin, "still running")
	st = { fin = false, cols = 0, off = 0, changed = 0, where = {}, err = nil }
	x0, z0 = math.floor(x0 / 4) * 4, math.floor(z0 / 4) * 4
	task.spawn(function()
		local ok, e = pcall(function()
			for x = x0, x1 - 1, 128 do
				for z = z0, z1 - 1, 128 do
					tile(x, z, 32, count)
					task.wait()
				end
			end
		end)
		st.err, st.fin = not ok and e or nil, true
	end)
end

function S.say(): string
	return string.format("fin %s, columns %d, off %d (%.2f%%), changed %d, err %s | %s", tostring(st.fin), st.cols or 0, st.off or 0, (st.off or 0) / math.max(1, st.cols or 0) * 100, st.changed or 0, tostring(st.err), table.concat(st.where or {}, " ", 1, math.min(60, #(st.where or {}))))
end

function S.undo(): string
	for i = #back, 1, -1 do
		T:WriteVoxels(back[i].reg, 4, back[i].mat, back[i].occ)
	end
	local n = #back
	back = {}
	return n .. " pieces of ground back"
end

return S
