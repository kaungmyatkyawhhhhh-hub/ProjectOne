--[[ Ground under the roads cut 14 studs deep (31 Dec 2026). Studio, Edit. Owner: "See the terrain here, its like that when its loading,
it always happens when i go fast with a car and its annoying".
Why: far or freshly loaded ground is drawn coarse (cells of 16 studs and more) and then swells over a road that lies half a stud above it.
Seen in Edit from 1500 studs with a field of view of 6: the whole road in front of City Hall was gone. A trench is not swollen shut.
A floor stays at the bottom (12 studs thick), so a car that comes before the road's boxes doesn't drop out of the world.
	local W = <this text>()
	W.go(x0, z0, x1, z1)    only this area; W.go() = whole map. Wait for W.fin, then W.say()
Only ground that is covered by a carriageway box (RoadBox R, or D = flyover while it is low) and has covered neighbours on all four sides; overhead roads and water are left.
Before: place version 3316 (no other undo). ]]
local T = workspace.Terrain
local AIR, WATER, ASPHALT = Enum.Material.Air, Enum.Material.Water, Enum.Material.Asphalt
local DEPTH, THICK, CELL, TILE = 14, 12, 4, 256
local W = { fin = true, tiles = 0, cut = 0, paved = 0, water = 0, shallow = {}, done = 0, err = {} }
local last = os.clock()
local function rest()
	if os.clock() - last > 0.08 then
		task.wait()
		last = os.clock()
	end
end
local function tile(tx: number, tz: number, boxes: { BasePart })
	local N = TILE / CELL
	local tops, pave, cover, deck, lo, hi = {}, {}, {}, {}, 1e9, -1e9 -- deck: the low end of a flyover, cut only where the ground is less than 6 studs under it
	for _, b in boxes do
		local kind = b:GetAttribute("RoadBox")
		local cf, s = b.CFrame, b.Size
		local up = cf.UpVector
		if up.Y > 0.6 then
			local ex = math.abs(cf.RightVector.X) * s.X / 2 + math.abs(up.X) * s.Y / 2 + math.abs(cf.LookVector.X) * s.Z / 2
			local ez = math.abs(cf.RightVector.Z) * s.X / 2 + math.abs(up.Z) * s.Y / 2 + math.abs(cf.LookVector.Z) * s.Z / 2
			local c = (cf * CFrame.new(0, s.Y / 2, 0)).Position
			for i = math.max(-1, math.floor((c.X - ex - tx) / CELL)), math.min(N, math.floor((c.X + ex - tx) / CELL)) do
				for k = math.max(-1, math.floor((c.Z - ez - tz) / CELL)), math.min(N, math.floor((c.Z + ez - tz) / CELL)) do
					local x, z = tx + i * CELL + 2, tz + k * CELL + 2
					local y = c.Y - (up.X * (x - c.X) + up.Z * (z - c.Z)) / up.Y
					local l = cf:PointToObjectSpace(Vector3.new(x, y, z))
					if math.abs(l.X) <= s.X / 2 + 0.1 and math.abs(l.Z) <= s.Z / 2 + 0.1 then
						local key = i * 1000 + k
						cover[key] = cover[key] or {}
						table.insert(cover[key], y)
						if (kind == "R" or kind == "D") and i >= 0 and k >= 0 and i < N and k < N then
							tops[key] = tops[key] or {}
							if kind == "D" then
								deck[key .. "_" .. y] = true
							end
							table.insert(tops[key], y)
							lo, hi = math.min(lo, y), math.max(hi, y)
						elseif kind == "P" and i >= 0 and k >= 0 and i < N and k < N then
							pave[key] = y
							lo, hi = math.min(lo, y), math.max(hi, y)
						end
					end
				end
			end
		end
	end
	if lo > hi then
		return
	end
	local function covered(key: number, y: number): boolean
		for _, v in cover[key] or {} do
			if math.abs(v - y) < 3 then
				return true
			end
		end
		return false
	end
	local y0, y1 = math.floor((lo - DEPTH - THICK) / CELL) * CELL - 4, math.ceil((hi + 4) / CELL) * CELL
	local reg = Region3.new(Vector3.new(tx, y0, tz), Vector3.new(tx + TILE, y1, tz + TILE))
	local m, o = T:ReadVoxels(reg, CELL)
	local nY, changed = m.Size.Y, false
	for key, ys in tops do
		local i = math.floor(key / 1000)
		local k = key - i * 1000
		for _, y in ys do
			-- the ground right under this road (not under a bridge)
			local j = math.min(nY, math.floor((y + 1 - y0) / CELL) + 1)
			while j > 0 and (o[i + 1][j][k + 1] < 0.05 or m[i + 1][j][k + 1] == AIR) do
				j -= 1
			end
			if j < 1 then
				continue
			end
			local surf = y0 + (j - 1) * CELL + o[i + 1][j][k + 1] * CELL
			if m[i + 1][j][k + 1] == WATER then
				W.water += 1
				continue
			end
			if y - surf > (if deck[key .. "_" .. y] then 6 else 9) then
				continue
			end
			if not (covered(key - 1000, y) and covered(key + 1000, y) and covered(key - 1, y) and covered(key + 1, y)) then
				continue
			end
			if y - surf < -2 then
				table.insert(W.shallow, Vector3.new(tx + i * CELL + 2, y, tz + k * CELL + 2))
			end
			local top = y - DEPTH
			for n = 1, nY do
				local yb = y0 + (n - 1) * CELL
				if yb < y + 1 then
					local f = math.clamp((top - yb) / CELL, 0, 1)
					if yb < top - THICK then
						if o[i + 1][n][k + 1] < 0.05 then
							f = 0
						end
					end
					m[i + 1][n][k + 1] = if f > 0 then ASPHALT else AIR
					o[i + 1][n][k + 1] = f
				end
			end
			W.cut += 1
			changed = true
			break
		end
	end
	-- grass under a pavement becomes asphalt (seen only while the ground is still coarse)
	for key, y in pave do
		local i = math.floor(key / 1000)
		local k = key - i * 1000
		if not tops[key] and covered(key - 1000, y) and covered(key + 1000, y) and covered(key - 1, y) and covered(key + 1, y) then
			for n = math.max(1, math.floor((y - 9 - y0) / CELL)), math.min(nY, math.floor((y + 1 - y0) / CELL) + 1) do
				local now = m[i + 1][n][k + 1]
				if now == Enum.Material.Grass or now == Enum.Material.Pavement then -- (never Pavement: Roblox draws that one as raised blocks)
					m[i + 1][n][k + 1] = ASPHALT
					W.paved += 1
					changed = true
				end
			end
		end
	end
	if changed then
		T:WriteVoxels(reg, CELL, m, o)
		W.done += 1
	end
end
function W.go(x0: number?, z0: number?, x1: number?, z1: number?)
	W.fin, W.tiles, W.cut, W.paved, W.water, W.done, W.shallow, W.err = false, 0, 0, 0, 0, 0, {}, {}
	task.spawn(function()
		local by = {}
		for _, f in workspace.Yangon1to1.Roads:GetChildren() do
			if f.Name:find("^Collide") then
				for _, b in f:GetDescendants() do
					if b:IsA("BasePart") and b:GetAttribute("RoadBox") and b:GetAttribute("RoadBox") ~= "W" then
						local p, r = b.Position, b.Size.Magnitude / 2 + CELL
						for tx = math.floor((p.X - r) / TILE), math.floor((p.X + r) / TILE) do
							for tz = math.floor((p.Z - r) / TILE), math.floor((p.Z + r) / TILE) do
								if not x0 or ((tx + 1) * TILE > x0 and tx * TILE < x1 :: number and (tz + 1) * TILE > z0 :: number and tz * TILE < z1 :: number) then
									local key = tx .. "_" .. tz
									by[key] = by[key] or { tx, tz, {} }
									table.insert(by[key][3], b)
								end
							end
						end
					end
					rest()
				end
			end
		end
		local n = 0
		for _ in by do
			n += 1
		end
		W.total = n
		for _, t in by do
			local ok, e = pcall(tile, t[1] * TILE, t[2] * TILE, t[3])
			if not ok then
				table.insert(W.err, e)
			end
			W.tiles += 1
			rest()
		end
		W.fin = true
	end)
end
function W.say(): string
	return string.format("fin %s, tiles %d of %s, changed %d, columns cut %d, paved %d, over water %d, ground was above the road %d, errors %d %s", tostring(W.fin), W.tiles, tostring(W.total), W.done, W.cut, W.paved, W.water, #W.shallow, #W.err, tostring(W.err[1]))
end
return W
