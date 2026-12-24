--!native
--!optimize 2
--[[
	CarSheets (24 Dec 2026, owner: "lamborghini body is flickering/overlapping", "most of the cars in game rn is bugged").

	A car model is an outer paint skin with more sheets a few millimetres behind it: the inner side of the bonnet and doors
	(paint too), the black backings (Body_JambCover) and cabin / engine / trim sheets. Where one crosses the outer skin it
	shows as dark patches that swim as the camera moves. This finds those places on the REAL meshes and pushes the hidden
	sheet back under the skin (at most MAX metres); a trim that really sits on the paint goes a hair out instead.
	The outer skin, the triangles, UVs, colours and normals are not touched.

	    local CS = require(ServerStorage.ClaudeTools.CarSheets:Clone())
	    CS.run(model, false)                     -> report (measure only)
	    CS.run(model, true, { swap = CN.swap })  -> report (moves, uploads the changed meshes, swaps them in the model)
	report = { poke = m2 of hidden sheet showing, fight = m2 of trim in the paint's plane, by = { [part] = m2 }, moved, swaps }
	Model units are metres (the game scales a car about x3).
]]

local AssetService = game:GetService("AssetService")

local CS = {}
CS.REACH = 0.03 -- a sheet closer than this to the skin belongs to it
CS.UNDER = 0.006 -- a hidden sheet stays at least this far behind
CS.INNER = 0.004 -- the paint's own inner side
CS.OVER = 0.003 -- a trim on the paint stays at least this far in front
CS.SHOW = 0.0008 -- closer than this behind the skin (or in front of it) shows
CS.MAX = 0.03
CS.CELL = 0.1
CS.BLOCK = 0.25
CS.FOLD = 0.3 -- a sharper turn than this (dot of the two faces) is where a panel folds back on itself
CS.GROUP = 33151111

local PAINT, COVER, SHEET = 1, 2, 3
function CS.class(d: MeshPart): number?
	local n = d.Name
	if d.Transparency > 0.05 then
		return nil
	elseif n:sub(1, 10) == "Body_Paint" or n:sub(1, 5) == "PAINT" then
		return PAINT
	elseif n:sub(1, 5) ~= "Body_" or n:find("Glow") or n:find("Glass") then
		return nil
	elseif n:find("JambCover") then
		return COVER
	end
	return SHEET
end

local function load(d: MeshPart, base: CFrame, cls: number)
	local em = AssetService:CreateEditableMeshAsync(Content.fromUri(d.MeshId))
	local ms = d.MeshSize
	local s = Vector3.new(d.Size.X / math.max(ms.X, 1e-9), d.Size.Y / math.max(ms.Y, 1e-9), d.Size.Z / math.max(ms.Z, 1e-9))
	local cf = base:ToObjectSpace(d.CFrame)
	local ids = em:GetVertices()
	local at: { [number]: number } = {}
	local W = table.create(#ids, Vector3.zero)
	local own = table.create(#ids, Vector3.zero)
	for i, v in ids do
		local p = em:GetPosition(v)
		at[v] = i
		own[i] = p
		W[i] = cf * (p * s)
	end
	local fs = em:GetFaces()
	local F = table.create(#fs * 3, 0)
	for i, f in fs do
		local v = em:GetFaceVertices(f)
		F[i * 3 - 2], F[i * 3 - 1], F[i * 3] = at[v[1]], at[v[2]], at[v[3]]
	end
	return { part = d, em = em, ids = ids, own = own, W = W, F = F, s = s, cf = cf, cls = cls, map = {} :: { number } }
end

local function cellKey(x: number, y: number, z: number): number
	return (x + 2048) * 16777216 + (y + 2048) * 4096 + (z + 2048)
end

local OVER_NAMES = { "Trim", "Carbon", "Base", "Lamp", "Grille", "Chrome", "Plate", "Stripe", "Mirror" }

function CS.run(model: Instance, write: boolean, opts: any?)
	local o = opts or {}
	local base = if model:IsA("Model") then (model :: Model):GetPivot() else CFrame.new()
	local list, M = {}, {}
	local report = { poke = 0, fight = 0, by = {}, moved = 0, swaps = {}, failed = {}, meshes = 0 }
	for _, d in model:GetDescendants() do
		if d:IsA("MeshPart") and d.MeshId ~= "" then
			local cls = CS.class(d)
			if cls then
				table.insert(list, { d, cls })
			end
		end
	end
	do
		local got, left = {}, #list
		for i, e in list do
			task.spawn(function()
				local ok, r = pcall(load, e[1], base, e[2])
				if ok then
					got[i] = r
				else
					table.insert(report.failed, e[1].Name .. ": " .. tostring(r))
				end
				left -= 1
			end)
		end
		while left > 0 do
			task.wait()
		end
		for i = 1, #list do
			if got[i] then
				table.insert(M, got[i])
			end
		end
	end
	report.meshes = #M
	local clock = os.clock()
	local function breathe()
		if os.clock() - clock > 0.4 then
			task.wait()
			clock = os.clock()
		end
	end

	-- size, middle line
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	local anyPaint = false
	for _, m in M do
		if m.cls == PAINT then
			anyPaint = true
		end
		for _, w in m.W do
			lo, hi = lo:Min(w), hi:Max(w)
		end
	end
	if not anyPaint then
		return report
	end
	local mid, size = (lo + hi) / 2, hi - lo
	local k = math.max(size.X, size.Z) / 4.6 -- (a model not in metres)
	local alongZ = size.Z >= size.X
	local half = math.max(size.X, size.Z) * 0.3
	local function spine(p: Vector3): Vector3
		return if alongZ
			then Vector3.new(mid.X, mid.Y - size.Y * 0.05, math.clamp(p.Z, mid.Z - half, mid.Z + half))
			else Vector3.new(math.clamp(p.X, mid.X - half, mid.X + half), mid.Y - size.Y * 0.05, mid.Z)
	end
	local REACH, UNDER, INNER, OVER, SHOW, MAX, CELL, BLOCK =
		CS.REACH * k, CS.UNDER * k, CS.INNER * k, CS.OVER * k, CS.SHOW * k, CS.MAX * k, CS.CELL * k, CS.BLOCK * k

	-- everything welded by class (the pieces of one sheet move together, the skin never moves with a trim)
	local V: { Vector3 } = {}
	local nV = 0
	local A, B, C, MI, CO = {}, {}, {}, {}, {} -- triangles: 3 points, mesh, component
	local nT = 0
	local up: { number } = {}
	local function root(i: number): number
		while up[i] ~= i do
			up[i] = up[up[i]]
			i = up[i]
		end
		return i
	end
	local Q = 1 / (2e-4 * k)
	local weld: { { [number]: number } } = { {}, {}, {} }
	for mi, m in M do
		local W, F, map, wt = m.W, m.F, table.create(#m.W, 0), weld[m.cls]
		for i, w in W do
			local q = (math.round((w.X - lo.X) * Q) + 100) * 4294967296 + (math.round((w.Y - lo.Y) * Q) + 100) * 65536 + (math.round((w.Z - lo.Z) * Q) + 100)
			local j = wt[q]
			if not j then
				nV += 1
				j = nV
				wt[q] = j
				V[j] = w
			end
			map[i] = j :: number
		end
		m.map = map
		for i = 1, #F, 3 do
			local a, b, c = map[F[i]], map[F[i + 1]], map[F[i + 2]]
			if a ~= b and b ~= c and a ~= c and (V[b] - V[a]):Cross(V[c] - V[a]).Magnitude > 1e-10 then
				nT += 1
				A[nT], B[nT], C[nT], MI[nT] = a, b, c, mi
				up[nT] = nT
			end
		end
	end
	local V0 = table.clone(V)
	breathe()
	-- components: over edges (paint: not over a fold)
	do
		local first: { [number]: number } = {}
		local big = nV + 1
		for t = 1, nT do
			local paint = M[MI[t]].cls == PAINT
			local n = (V[B[t]] - V[A[t]]):Cross(V[C[t]] - V[A[t]]).Unit
			for s = 1, 3 do
				local a = if s == 1 then A[t] elseif s == 2 then B[t] else C[t]
				local b = if s == 1 then B[t] elseif s == 2 then C[t] else A[t]
				local q = if a < b then a * big + b else b * big + a
				local f = first[q]
				if not f then
					first[q] = t
				else
					local join = true
					if paint then
						local g = (V[B[f]] - V[A[f]]):Cross(V[C[f]] - V[A[f]]).Unit
						-- (the same edge runs the other way in a neighbour wound alike)
						local alike = not (A[f] == a and B[f] == b or B[f] == a and C[f] == b or C[f] == a and A[f] == b)
						join = (if alike then n:Dot(g) else -n:Dot(g)) > CS.FOLD
					end
					if join then
						up[root(t)] = root(f)
					end
				end
			end
		end
		for t = 1, nT do
			CO[t] = root(t)
		end
	end
	breathe()

	-- the outward normal of the paint
	local flip: { [number]: number } = {} -- by component: 1, -1, or 0 = each on its own
	do
		local agree: { [number]: number }, all: { [number]: number } = {}, {}
		for t = 1, nT do
			if M[MI[t]].cls == PAINT then
				local a, b, c = V[A[t]], V[B[t]], V[C[t]]
				local n = (b - a):Cross(c - a)
				local g = (a + b + c) / 3
				local l = n.Magnitude
				all[CO[t]] = (all[CO[t]] or 0) + l
				if n:Dot(g - spine(g)) >= 0 then
					agree[CO[t]] = (agree[CO[t]] or 0) + l
				end
			end
		end
		for c, l in all do
			local s = (agree[c] or 0) / l
			flip[c] = if s > 0.8 then 1 elseif s < 0.2 then -1 else 0
		end
	end
	local function outward(t: number): Vector3
		local a, b, c = V[A[t]], V[B[t]], V[C[t]]
		local n = (b - a):Cross(c - a).Unit
		local f = flip[CO[t]]
		if f == 0 then
			local g = (a + b + c) / 3
			return if n:Dot(g - spine(g)) >= 0 then n else -n
		end
		return if f == 1 then n else -n
	end

	-- the paint in a grid
	local grid: { [number]: { number } } = {}
	local isRef = table.create(nT, false)
	local TN = table.create(nT, Vector3.zero)
	local function normals()
		for t = 1, nT do
			if isRef[t] then
				TN[t] = outward(t)
			end
		end
	end
	local pad = Vector3.one * (REACH + MAX * 0.5)
	for t = 1, nT do
		if M[MI[t]].cls == PAINT then
			isRef[t] = true
			local pa, pb, pc = V[A[t]], V[B[t]], V[C[t]]
			local a = (pa:Min(pb):Min(pc) - pad) / CELL
			local b = (pa:Max(pb):Max(pc) + pad) / CELL
			for x = math.floor(a.X), math.floor(b.X) do
				for y = math.floor(a.Y), math.floor(b.Y) do
					for z = math.floor(a.Z), math.floor(b.Z) do
						local q = cellKey(x, y, z)
						local l = grid[q]
						if l then
							table.insert(l, t)
						else
							grid[q] = { t }
						end
					end
				end
			end
		end
	end
	normals()
	breathe()

	-- how far a point is in front of (+) or behind (-) the skin over it (not its own component; face: its own normal)
	local function side(p: Vector3, comp: number, face: Vector3, par: number): (number?, Vector3)
		local l = grid[cellKey(math.floor(p.X / CELL), math.floor(p.Y / CELL), math.floor(p.Z / CELL))]
		if not l then
			return nil, Vector3.zero
		end
		local best, bn = REACH, nil
		for _, t in l do
			if isRef[t] and CO[t] ~= comp then
				local a, n = V[A[t]], TN[t]
				local s = n:Dot(p - a)
				if math.abs(s) < math.abs(best) and math.abs(n:Dot(face)) > par then
					local q = p - n * s
					local e1, e2, d = V[B[t]] - a, V[C[t]] - a, q - a
					local d11, d12, d22, d1, d2 = e1:Dot(e1), e1:Dot(e2), e2:Dot(e2), d:Dot(e1), d:Dot(e2)
					local den = d11 * d22 - d12 * d12
					if den > 1e-18 then
						local v, w = (d22 * d1 - d12 * d2) / den, (d11 * d2 - d12 * d1) / den
						if v >= -0.01 and w >= -0.01 and v + w <= 1.01 then
							best, bn = s, n
						end
					end
				end
			end
		end
		if bn then
			return best, bn
		end
		return nil, Vector3.zero
	end

	-- hidden sheet or trim on the paint? by component and block
	local votes: { [number]: { [number]: { number } } } = {}
	local function vote(t: number)
		local a, b, c = V[A[t]], V[B[t]], V[C[t]]
		local x = (b - a):Cross(c - a)
		local m = x.Magnitude
		local g = (a + b + c) / 3
		local s = side(g, CO[t], x / m, 0.8)
		if s then
			local byC = votes[CO[t]]
			if not byC then
				byC = {}
				votes[CO[t]] = byC
			end
			local q = cellKey(math.floor(g.X / BLOCK), math.floor(g.Y / BLOCK), math.floor(g.Z / BLOCK))
			local v = byC[q]
			if not v then
				v = { 0, 0, 0 }
				byC[q] = v
			end
			local w = if s < -SHOW then 1 elseif s > SHOW then 2 else 3
			v[w] += m
		end
	end
	local verdicts: { [number]: { [number]: number } } = {}
	local whole: { [number]: number } = {}
	local function verdict(t: number, g: Vector3): number
		local comp = CO[t]
		local cls = M[MI[t]].cls
		if cls == COVER then
			return -1
		end
		local bx, by, bz = math.floor(g.X / BLOCK), math.floor(g.Y / BLOCK), math.floor(g.Z / BLOCK)
		local mine = verdicts[comp]
		if not mine then
			mine = {}
			verdicts[comp] = mine
		end
		local key = cellKey(bx, by, bz)
		if mine[key] then
			return mine[key]
		end
		local u, ov, flat = 0, 0, 0
		local byC = votes[comp]
		if cls == PAINT and byC then
			-- (a whole panel first: the bonnet's inner side is one, also where it comes up through the bonnet)
			local w = whole[comp]
			if not w then
				local a, b = 0, 0
				for _, v in byC do
					a += v[1]
					b += v[2]
				end
				w = if a > b * 1.2 then -1 elseif b > a * 1.2 then 1 else 0
				whole[comp] = w
			end
			if w ~= 0 then
				mine[key] = w :: number
				return w :: number
			end
		end
		if byC then
			for x = bx - 1, bx + 1 do
				for y = by - 1, by + 1 do
					for z = bz - 1, bz + 1 do
						local v = byC[cellKey(x, y, z)]
						if v then
							u += v[1]
							ov += v[2]
							flat += v[3]
						end
					end
				end
			end
		end
		local res
		if cls == PAINT then
			res = if u > ov * 1.5 then -1 else 1
		elseif flat > 2 * (u + ov) then
			-- (all of it in the paint's plane: a trim lies on it, a cabin or engine sheet behind it)
			res = -1
			local n = M[MI[t]].part.Name
			for _, w in OVER_NAMES do
				if n:find(w, 1, true) and not n:find("Cabin", 1, true) then
					res = 1
				end
			end
		else
			res = if ov > u then 1 else -1
		end
		mine[key] = res
		return res
	end

	-- 1: which paint is an inner side (another paint skin lies over it)
	for t = 1, nT do
		if M[MI[t]].cls == PAINT then
			vote(t)
			breathe()
		end
	end
	local innerT = table.create(nT, false)
	local pinned: { [number]: boolean } = {}
	local innerArea = 0
	for t = 1, nT do
		if M[MI[t]].cls == PAINT then
			local a, b, c = V[A[t]], V[B[t]], V[C[t]]
			if verdict(t, (a + b + c) / 3) < 0 then
				innerT[t] = true
				innerArea += (b - a):Cross(c - a).Magnitude / 2
			else
				pinned[A[t]], pinned[B[t]], pinned[C[t]] = true, true, true
			end
		end
	end
	for t = 1, nT do
		if innerT[t] then
			isRef[t] = false
		end
	end
	report.inner = innerArea
	breathe()
	-- 2: the other sheets against the outer skin
	for t = 1, nT do
		if M[MI[t]].cls ~= PAINT then
			vote(t)
			breathe()
		end
	end

	local skip = table.create(nT, false)
	local function pass(move: boolean): (number, number, { [string]: number })
		local poke, fight = 0, 0
		local by: { [string]: number } = {}
		local need: { [number]: number }, dir: { [number]: Vector3 } = {}, {}
		for t = 1, nT do
			local cls = M[MI[t]].cls
			if skip[t] or cls == PAINT and not innerT[t] then
				continue
			end
			local near = false
			local a, b, c = V[A[t]], V[B[t]], V[C[t]]
			local x = (b - a):Cross(c - a)
			local m = x.Magnitude
			if m > 0 then
				local face = x / m
				local e = math.max((b - a).Magnitude, (c - a).Magnitude, (c - b).Magnitude)
				local N = math.clamp(math.ceil(e / (0.05 * k)), 1, 6)
				local each = m / 2 / (N * N)
				local bad, push, pn = 0, 0, Vector3.zero
				local under = if cls == PAINT then INNER else UNDER
				for i = 0, N - 1 do
					for j = 0, N - 1 - i do
						for f = 0, (if i + j < N - 1 then 1 else 0) do
							local u = (i + (if f == 0 then 1 / 3 else 2 / 3)) / N
							local v = (j + (if f == 0 then 1 / 3 else 2 / 3)) / N
							local p = a + (b - a) * u + (c - a) * v
							local s, n = side(p, CO[t], face, 0.75)
							if s then
								near = true
								if cls == COVER and face:Dot(n) < 0 then
									continue -- (one-sided and facing in: it can't show)
								end
								if innerT[t] or verdict(t, p) < 0 then
									if s > -SHOW and s < 0.022 * k then
										bad += 1
										poke += each
									end
									if s > -under and s < 0.022 * k and under + s > push then
										push, pn = under + s, -n
									end
								else
									if math.abs(s) < SHOW then
										bad += 1
										fight += each
									end
									if s > -0.002 * k and s < OVER and OVER - s > push then
										push, pn = OVER - s, n
									end
								end
							end
						end
					end
				end
				if not near then
					skip[t] = true
				end
				if bad > 0 then
					local nm = M[MI[t]].part.Name
					by[nm] = (by[nm] or 0) + bad * each
				end
				if move and push > 0 then
					for q = 1, 3 do
						local w = if q == 1 then A[t] elseif q == 2 then B[t] else C[t]
						if not pinned[w] then
							dir[w] = (dir[w] or Vector3.zero) + pn * m
							need[w] = math.max(need[w] or 0, push)
						end
					end
				end
			end
			breathe()
		end
		if move then
			for w, r in need do
				local d = dir[w]
				if d.Magnitude > 1e-12 then
					local off = V[w] + d.Unit * r - V0[w]
					V[w] = V0[w] + (if off.Magnitude > MAX then off.Unit * MAX else off)
				end
			end
		end
		return poke, fight, by
	end

	report.poke, report.fight, report.by = pass(write)
	report.poke /= k * k
	report.fight /= k * k
	if write and report.poke + report.fight > (o.min or 0.0002) then
		for _ = 2, (o.passes or 6) do
			pass(true)
		end
		local p2, f2, by2 = pass(false)
		report.poke2, report.fight2, report.by2 = p2 / (k * k), f2 / (k * k), by2
		local left = 0
		for _, m in M do
			-- (the outermost points stay: a part's Size is its mesh's box)
			local keep: { [number]: boolean } = {}
			local bl, bh = Vector3.one * math.huge, Vector3.one * -math.huge
			for _, p in m.own do
				bl, bh = bl:Min(p), bh:Max(p)
			end
			local got = {}
			for i, p in m.own do
				for ax, hit in { p.X == bl.X, p.Y == bl.Y, p.Z == bl.Z, p.X == bh.X, p.Y == bh.Y, p.Z == bh.Z } do
					if hit and not got[ax] then
						got[ax] = true
						keep[i] = true
					end
				end
			end
			local moved = 0
			local inv = m.cf:Inverse()
			for i, j in m.map do
				if V[j] ~= V0[j] and not keep[i] then
					local p = (inv * (m.W[i] + (V[j] - V0[j]))) / m.s
					m.em:SetPosition(m.ids[i], p:Max(bl):Min(bh))
					moved += 1
				end
			end
			if moved > 0 then
				report.moved += moved
				left += 1
				task.spawn(function()
					local ok, res, new
					for try = 1, 5 do
						ok, res, new = pcall(function()
							return AssetService:CreateAssetAsync(m.em, Enum.AssetType.Mesh, {
								Name = "cl_sheet_" .. (model.Name .. "_" .. m.part.Name):gsub("[^%w]", "_"):sub(1, 40),
								Description = "car mesh, hidden sheet back under the paint",
								CreatorId = CS.GROUP, CreatorType = Enum.AssetCreatorType.Group,
							})
						end)
						if ok and res == Enum.CreateAssetResult.Success then
							break
						end
						task.wait(3 * try)
					end
					if ok and res == Enum.CreateAssetResult.Success then
						local id = "rbxassetid://" .. tostring(new)
						local old = m.part.MeshId
						local ok2, e2 = pcall(o.swap, m.part, id)
						if ok2 then
							table.insert(report.swaps, old:match("%d+$") .. "=" .. id:match("%d+$"))
						else
							table.insert(report.failed, m.part.Name .. " swap: " .. tostring(e2))
						end
					else
						table.insert(report.failed, m.part.Name .. " upload: " .. tostring(res) .. " " .. tostring(new))
					end
					left -= 1
				end)
			end
		end
		while left > 0 do
			task.wait(0.1)
		end
	end
	for _, m in M do
		m.em:Destroy()
	end
	return report
end

return CS
