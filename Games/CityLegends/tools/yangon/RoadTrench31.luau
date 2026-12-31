--[[ Ground under the roads cut 14 studs deep (31 Dec 2026). Studio, Edit. Owner: "See the terrain here, its like that when its loading,
it always happens when i go fast with a car and its annoying".
Why: far or freshly loaded ground is drawn coarse (cells of 16 studs and more) and then swells over a road that lies half a stud above it.
Seen in Edit from 1500 studs with a field of view of 6: the whole road in front of City Hall was gone. A trench is not swollen shut.
A floor stays at the bottom (12 studs thick), so a car that comes before the road's boxes doesn't drop out of the world.
	local W = <this text>()
	W.go(x0, z0, x1, z1)    only this area; W.go() = whole map. Wait for W.fin, then W.say()
Only ground that is covered by a carriageway box (RoadBox R, or D = flyover while it is low) and has covered neighbours on all four sides; overhead roads and water are left.
Before: place version 3316 (no other undo).
(31 Dec, evening; owner: "in some pllaces i keep falling into the ground") Ground next to a cut slopes down into it: a ditch along road edges that you slip
into, under the road. So a cut needs RIM covered neighbours all round, and W.go(x0, z0, x1, z1, true) = W.mend() fills the cuts nearer to an edge
than that, up to LIP under the road (a cut is known by its floor: asphalt, DEPTH under the road).
(31 Dec, night) The coarse ground also buried pavements and forecourts for 10 to 25 seconds. W.walks = true cuts under pavements too;
W.also = { instances } takes the invisible floor parts (flat, solid) of a place as road boxes: W.also = { Landmarks.JunctionCity31 }. ]]
local T = workspace.Terrain
local AIR, WATER, ASPHALT = Enum.Material.Air, Enum.Material.Water, Enum.Material.Asphalt
local DEPTH, THICK, CELL, TILE = 14, 12, 4, 256
local RIM = 2 -- cells
-- how far under the road the ground is written. Roblox draws a cell that is only a quarter full up to 1.7 studs HIGHER than its number:
-- 1.2 stuck out of the road (31 Dec, seen by the check), so 3.2, and a top cell under a third full is left empty
local LIP, OLDLIP = 3.2, 1.2
local mending = false
local solid = RaycastParams.new()
local floorRay = RaycastParams.new()
floorRay.RespectCanCollide = true
floorRay.IgnoreWater = false
solid.FilterType = Enum.RaycastFilterType.Include
local W = { fin = true, back = 0, slits = 0, cellar = 0, lowered = 0, tiles = 0, cut = 0, paved = 0, water = 0, shallow = {}, done = 0, err = {} }
local last = os.clock()
local function rest()
	if os.clock() - last > 0.08 then
		task.wait()
		last = os.clock()
	end
end
local function tile(tx: number, tz: number, boxes: { BasePart })
	local N = TILE / CELL
	local high = {}
	local tops, pave, cover, deck, lo, hi = {}, {}, {}, {}, 1e9, -1e9 -- deck: the low end of a flyover, cut only where the ground is less than 6 studs under it
	for _, b in boxes do
		local kind = b:GetAttribute("RoadBox") or "R"
		if W.walks and kind == "P" then
			kind = "R"
		end
		local cf, s = b.CFrame, b.Size
		local up = cf.UpVector
		if up.Y > 0.6 then
			local ex = math.abs(cf.RightVector.X) * s.X / 2 + math.abs(up.X) * s.Y / 2 + math.abs(cf.LookVector.X) * s.Z / 2
			local ez = math.abs(cf.RightVector.Z) * s.X / 2 + math.abs(up.Z) * s.Y / 2 + math.abs(cf.LookVector.Z) * s.Z / 2
			local c = (cf * CFrame.new(0, s.Y / 2, 0)).Position
			for i = math.max(-RIM, math.floor((c.X - ex - tx) / CELL)), math.min(N + RIM - 1, math.floor((c.X + ex - tx) / CELL)) do
				for k = math.max(-RIM, math.floor((c.Z - ez - tz) / CELL)), math.min(N + RIM - 1, math.floor((c.Z + ez - tz) / CELL)) do
					local x, z = tx + i * CELL + 2, tz + k * CELL + 2
					local y = c.Y - (up.X * (x - c.X) + up.Z * (z - c.Z)) / up.Y
					local l = cf:PointToObjectSpace(Vector3.new(x, y, z))
					if math.abs(l.X) <= s.X / 2 + 0.1 and math.abs(l.Z) <= s.Z / 2 + 0.1 then
						local key = i * 1000 + k
						cover[key] = cover[key] or {}
						table.insert(cover[key], y)
						if kind == "D" then
							high[key] = true
						end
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
	local function inside(key: number, y: number): boolean -- covered all round, RIM cells wide
		for a = -RIM, RIM do
			for b = -RIM, RIM do
				if not covered(key + a * 1000 + b, y) then
					return false
				end
			end
		end
		-- slits between two boxes: nine rays in the square and its rim
		local ci = math.floor((key + 500) / 1000)
		local cx, cz = tx + ci * CELL + 2, tz + (key - ci * 1000) * CELL + 2
		for a = -1, 1 do
			for b = -1, 1 do
				if not workspace:Raycast(Vector3.new(cx + a * 1.95, y + 3, cz + b * 1.95), Vector3.new(0, -6, 0), solid) then
					return false
				end
			end
		end
		return true
	end
	local y0, y1 = math.floor((lo - DEPTH - THICK) / CELL) * CELL - 4, math.ceil((hi + 4) / CELL) * CELL
	local reg = Region3.new(Vector3.new(tx, y0, tz), Vector3.new(tx + TILE, y1, tz + TILE))
	local m, o = T:ReadVoxels(reg, CELL)
	local nY, changed = m.Size.Y, false
	local seen = {}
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
			if mending then
				if m[i + 1][j][k + 1] == ASPHALT and math.abs(y - DEPTH - surf) < 0.7 and not inside(key, y) then
					for n = j, nY do
						local f = math.clamp((y - LIP - (y0 + (n - 1) * CELL)) / CELL, 0, 1)
						if f > o[i + 1][n][k + 1] then
							m[i + 1][n][k + 1], o[i + 1][n][k + 1] = ASPHALT, f
						end
					end
					W.back += 1
					changed = true
					break
				end
				continue
			end
			if y - surf > (if deck[key .. "_" .. y] then 6 else 9) then
				continue
			end
			if not inside(key, y) then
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
	-- along every edge, and in slits without a box: ground comes up to LIP under the road (never under a bridge, never through a cellar)
	local function fill(y: number, n: number): number
		local f = math.clamp((y - LIP - (y0 + (n - 1) * CELL)) / CELL, 0, 1)
		return if f < 0.34 then 0 else f
	end
	local function lift(at: number, y: number)
		local i = math.floor((at + 500) / 1000)
		local k = at - i * 1000
		if seen[at] or i < 0 or k < 0 or i >= N or k >= N then
			return
		end
		seen[at] = true
		local j = math.min(nY, math.floor((y + 1 - y0) / CELL) + 1)
		while j > 0 and (o[i + 1][j][k + 1] < 0.05 or m[i + 1][j][k + 1] == AIR) do
			j -= 1
		end
		if j < 1 or m[i + 1][j][k + 1] == WATER then
			return
		end
		local surf = y0 + (j - 1) * CELL + o[i + 1][j][k + 1] * CELL
		if m[i + 1][j][k + 1] == ASPHALT and math.abs(surf - (y - OLDLIP)) < 0.4 then
			for n = math.max(1, j - 1), j do
				o[i + 1][n][k + 1] = fill(y, n)
				m[i + 1][n][k + 1] = if o[i + 1][n][k + 1] > 0 then ASPHALT else AIR
			end
			changed = true
			W.lowered += 1
			return
		end
		if surf > y - LIP - 1 or surf < y - DEPTH - 2 then
			return
		end
		local below = workspace:Raycast(Vector3.new(tx + i * CELL + 2, y - 0.5, tz + k * CELL + 2), Vector3.new(0, surf - y + 1, 0), floorRay)
		if below and below.Instance ~= T then
			W.cellar += 1
			return
		end
		for n = j, nY do
			local f = fill(y, n)
			if f > o[i + 1][n][k + 1] then
				m[i + 1][n][k + 1], o[i + 1][n][k + 1] = ASPHALT, f
				changed = true
			end
		end
		W.slits += 1
	end
	for key, ys in if mending then cover else {} do
		local y = math.min(table.unpack(ys))
		if not high[key] then
			if not inside(key, y) then
				lift(key, y)
			end
			for _, d in { 1000, 1 } do
				local far = cover[key + 2 * d]
				if far and not cover[key + d] and math.abs(math.min(table.unpack(far)) - y) < 3 then
					lift(key + d, math.min(y, table.unpack(far)))
				end
			end
		end
	end
	-- grass under a pavement becomes asphalt (seen only while the ground is still coarse)
	for key, y in if mending then {} else pave do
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
function W.go(x0: number?, z0: number?, x1: number?, z1: number?, mend: boolean?)
	mending = mend == true
	local seenBy, floors = { workspace.Yangon1to1.Roads.Collide }, {}
	for _, a in W.also or {} do
		table.insert(seenBy, a)
		for _, b in a:GetDescendants() do
			if b:IsA("Part") and b.CanCollide and (b.Transparency > 0.98 or b.Name == "Floor") and b.Size.Y < 6 and math.min(b.Size.X, b.Size.Z) >= 3 and b.CFrame.UpVector.Y > 0.9 then
				floors[b] = true
			end
		end
	end
	solid.FilterDescendantsInstances = seenBy
	floorRay.FilterDescendantsInstances = { workspace.Yangon1to1.Roads }
	W.back, W.slits, W.cellar, W.lowered = 0, 0, 0, 0
	W.fin, W.tiles, W.cut, W.paved, W.water, W.done, W.shallow, W.err = false, 0, 0, 0, 0, 0, {}, {}
	task.spawn(function()
		local by = {}
		local from = {}
		for _, f in workspace.Yangon1to1.Roads:GetChildren() do
			if f.Name:find("^Collide") then
				table.insert(from, f)
			end
		end
		for _, f in W.also or {} do
			table.insert(from, f)
		end
		for _, f in from do
			if f then
				for _, b in f:GetDescendants() do
					if floors[b] or (b:IsA("BasePart") and b:GetAttribute("RoadBox") and b:GetAttribute("RoadBox") ~= "W") then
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
	return string.format("fin %s, tiles %d of %s, changed %d, columns cut %d, filled back %d, edges and slits filled %d (cellars left alone %d), lowered again %d, paved %d, over water %d, ground was above the road %d, errors %d %s", tostring(W.fin), W.tiles, tostring(W.total), W.done, W.cut, W.back, W.slits, W.cellar, W.lowered, W.paved, W.water, #W.shallow, #W.err, tostring(W.err[1]))
end
return W
