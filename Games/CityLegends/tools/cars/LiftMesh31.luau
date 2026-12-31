--!nocheck
--[[ LiftMesh31: the measuring half of FlickerLift31 (same folder, required by it): where a car's parts stand, the list of corners, the changed mesh. ]]
local AS = game:GetService("AssetService")
local V, NEAR = Vector3.new, 0.008 -- studs of the car (3 = 1 m): a corner counts when it stands this close to its place in the list

local function boxIn(turn, p)
	local cf, h = turn * p.CFrame, p.Size / 2
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	local e = V(math.abs(r.X) * h.X + math.abs(u.X) * h.Y + math.abs(l.X) * h.Z, math.abs(r.Y) * h.X + math.abs(u.Y) * h.Y + math.abs(l.Y) * h.Z, math.abs(r.Z) * h.X + math.abs(u.Z) * h.Y + math.abs(l.Z) * h.Z)
	return cf.Position - e, cf.Position + e
end
-- turn, middle and scale of a car (as in CarFix27): refs = { name, middle, size }
local function frameOf(model, refs)
	local by = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then by[d.Name] = by[d.Name] or {} table.insert(by[d.Name], d) end
	end
	local best, bestN, bestOff, fit = nil, 0, math.huge, nil
	for yaw = 0, 3 do
		local turn, put = CFrame.Angles(0, yaw * math.pi / 2, 0), {}
		for i, r in refs do
			for _, d in by[r[1]] or {} do
				local lo, hi = boxIn(turn, d)
				table.insert(put, { i = i, at = V(table.unpack(r[2])), want = V(table.unpack(r[3])), mid = (lo + hi) / 2, size = hi - lo })
			end
		end
		for _, a in put do
			if a.want.Z < 0.5 then continue end
			local s = a.want.Z / a.size.Z
			local move, n, off, seen = a.at - a.mid * s, 0, 0, {}
			for _, b in put do
				local d, e = (b.mid * s + move - b.at).Magnitude, (b.size * s - b.want).Magnitude
				if d < 0.05 and e < 0.06 and (not seen[b.i] or d + e < seen[b.i].far) then
					if seen[b.i] then off -= seen[b.i].far else n += 1 end
					seen[b.i] = { far = d + e, b = b }
					off += d + e
				end
			end
			if n > bestN or n == bestN and off < bestOff then best, bestN, bestOff, fit = { turn = turn, s = s, move = move }, n, off, seen end
		end
	end
	if best then
		local up, down, sum = 0, 0, Vector3.zero
		for _, x in fit do
			up += x.b.want:Dot(x.b.size)
			down += x.b.size:Dot(x.b.size)
		end
		best.s = up / down
		for _, x in fit do sum += x.b.at - x.b.mid * best.s end
		best.move = sum / bestN
	end
	return best, bestN
end

-- a list of corners: 12 characters for the place, 6 for the way it moves, digits of base 90 (no quote, backslash or bracket)
local DIGIT = {}
do
	local n = 0
	for c = 35, 126 do
		if c ~= 92 and c ~= 93 then DIGIT[c] = n n += 1 end
	end
end
local function points(text)
	local out, i = {}, 1
	local function num(k)
		local v = 0
		for _ = 1, k do v = v * 90 + DIGIT[string.byte(text, i)] i += 1 end
		return v
	end
	while i <= #text do
		local p = V(num(4) / 1600000 - 20, num(4) / 1600000 - 20, num(4) / 1600000 - 20)
		table.insert(out, { at = p, by = V(num(2) / 50000 - 0.08, num(2) / 50000 - 0.08, num(2) / 50000 - 0.08) })
	end
	return out
end
local function cell(p) return string.format("%d %d %d", math.floor(p.X / 0.03), math.floor(p.Y / 0.03), math.floor(p.Z / 0.03)) end

-- the part an entry means: the one whose box fits best (a piece CarFix or CutMoves made has a name of its own). None fits: every piece inside the box and every part of the name
local function meant(model, e, f)
	local best, near, loose, slip = nil, 0.12, {}, Vector3.zero
	local at, size = V(table.unpack(e.b[1])), V(table.unpack(e.b[2]))
	for _, p in model:GetDescendants() do
		if not p:IsA("MeshPart") or p:GetAttribute("Seam27") or (p:GetAttribute("Cabin27") == true) ~= (e.c == 1) then continue end
		local home = if p.Parent == model then "" else p.Parent.Name
		local lo, hi = boxIn(f.turn, p)
		lo, hi = lo * f.s + f.move, hi * f.s + f.move
		local named, piece = p.Name == e.n, p:GetAttribute("PieceFix27") or p:GetAttribute("MovePiece")
		if named or piece then
			local off = math.max(((lo + hi) / 2 - at).Magnitude, (hi - lo - size).Magnitude) + (if named then 0 else 0.01)
			if e.d ~= "" and home ~= "" and home ~= e.d then off += 1 end
			if off < near then best, near, slip = p, off, if (hi - lo - size).Magnitude < 0.004 and off < 0.05 then at - (lo + hi) / 2 else Vector3.zero end
		end
		local a, b = lo - (at - size / 2), (at + size / 2) - hi
		if named or piece and math.min(a.X, a.Y, a.Z, b.X, b.Y, b.Z) > -0.03 then table.insert(loose, p) end
	end
	return if best then { best } else loose, slip -- (slip: how far this part stands from its place in the list, a hair)
end

local function shift(p, f, grid, counted, slip) -- -> the changed mesh, its new middle and size (in the part), corners moved
	local em = AS:CreateEditableMeshAsync(p.MeshContent)
	local lo, hi, vs, pos = V(1, 1, 1) * math.huge, V(1, 1, 1) * -math.huge, em:GetVertices(), {}
	for _, v in vs do
		pos[v] = em:GetPosition(v)
		lo, hi = lo:Min(pos[v]), hi:Max(pos[v])
	end
	local size, mid = (hi - lo):Max(V(1, 1, 1) * 1e-6), (lo + hi) / 2
	local k, n = p.Size / size, 0
	local nlo, nhi = V(1, 1, 1) * math.huge, V(1, 1, 1) * -math.huge
	for i, v in vs do
		local q = (pos[v] - mid) * k
		local c, best, near = f.turn * (p.CFrame * q) * f.s + f.move + slip, nil, NEAR
		for x = -1, 1 do
			for y = -1, 1 do
				for z = -1, 1 do
					for _, t in grid[cell(c + V(x, y, z) * NEAR)] or {} do
						local far = (t.at - c).Magnitude
						if far < near then best, near = t, far end
					end
				end
			end
		end
		if best then
			counted[best] = true
		end
		if best and best.by.Magnitude > 0.0001 then
			q += p.CFrame:VectorToObjectSpace(f.turn:Inverse():VectorToWorldSpace(best.by) / f.s)
			em:SetPosition(v, q / k + mid)
			n += 1
		end
		nlo, nhi = nlo:Min(q), nhi:Max(q)
		if i % 3000 == 0 then task.wait() end
	end
	return em, (nlo + nhi) / 2, nhi - nlo, n
end

return { frameOf = frameOf, points = points, cell = cell, meant = meant, shift = shift }
