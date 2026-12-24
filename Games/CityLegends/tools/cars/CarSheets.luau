--!native
--!optimize 2
--[[
	CarSheets (24 Dec 2026, owner: "lamborghini body is flickering/overlapping", "most of the cars in game rn is bugged").

	A car model is an outer paint sheet with cabin / engine / trim sheets a few millimetres behind it. Where such a sheet
	crosses the paint it shows as black patches that swim as the camera moves. This finds those places on the REAL meshes
	and pushes the hidden sheet back under the paint (at most MAX metres); a trim that really sits on the paint goes a hair
	out instead. The outer paint, the triangles, UVs, colours and normals are not touched.

	    local CS = require(ServerStorage.ClaudeTools.CarSheets:Clone())
	    CS.run(model, false)   -> report   (measure only)
	    CS.run(model, true)    -> report   (moves, uploads the changed meshes, swaps them in the model)
	report = { poke = m2 of hidden sheet showing, fight = m2 of trim in the paint's plane, by = { [part] = m2 }, moved, swaps }
	Model units are metres (the game scales a car about x3).
]]

local AssetService = game:GetService("AssetService")

local CS = {}
CS.REACH = 0.03 -- a sheet closer than this to the paint belongs to it
CS.UNDER = 0.006 -- a hidden sheet stays at least this far behind
CS.OVER = 0.003 -- a trim on the paint stays at least this far in front
CS.MAX = 0.026
CS.CELL = 0.1
CS.BLOCK = 0.25
CS.GROUP = 33151111

function CS.isPaint(d: MeshPart): boolean
	local n = d.Name
	return n:sub(1, 10) == "Body_Paint" or n:sub(1, 5) == "PAINT"
end

function CS.isSheet(d: MeshPart): boolean
	local n = d.Name
	if n:sub(1, 5) ~= "Body_" or n:find("JambCover") or n:find("Glow") or n:find("Glass") then
		return false
	end
	return d.Transparency < 0.05 and not CS.isPaint(d)
end

local function load(d: MeshPart, base: CFrame)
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
	return { part = d, em = em, ids = ids, own = own, W = W, F = F, s = s, cf = cf }
end

local function cellKey(x: number, y: number, z: number): number
	return (x + 2048) * 16777216 + (y + 2048) * 4096 + (z + 2048)
end

function CS.run(model: Instance, write: boolean, opts: any?)
	local o = opts or {}
	local base = if model:IsA("Model") then (model :: Model):GetPivot() else CFrame.new()
	local paints, sheets = {}, {}
	for _, d in model:GetDescendants() do
		if d:IsA("MeshPart") and d.MeshId ~= "" then
			if CS.isPaint(d) then
				table.insert(paints, d)
			elseif CS.isSheet(d) then
				table.insert(sheets, d)
			end
		end
	end
	local report = { poke = 0, fight = 0, by = {}, moved = 0, swaps = {}, failed = {}, paints = #paints, sheets = #sheets }
	if #paints == 0 or #sheets == 0 then
		return report
	end
	local function loadAll(list)
		local got, left = {}, #list
		for i, d in list do
			task.spawn(function()
				local ok, r = pcall(load, d, base)
				if ok then
					got[i] = r
				else
					table.insert(report.failed, d.Name .. ": " .. tostring(r))
				end
				left -= 1
			end)
		end
		while left > 0 do
			task.wait()
		end
		local out = {}
		for i = 1, #list do
			if got[i] then
				table.insert(out, got[i])
			end
		end
		return out
	end
	local P, S = loadAll(paints), loadAll(sheets)

	-- the paint's triangles, their outward normal and a grid
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, m in P do
		for _, w in m.W do
			lo, hi = lo:Min(w), hi:Max(w)
		end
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
	local REACH, UNDER, OVER, MAX, CELL, BLOCK = CS.REACH * k, CS.UNDER * k, CS.OVER * k, CS.MAX * k, CS.CELL * k, CS.BLOCK * k
	local TA, TB, TC, TN = {}, {}, {}, {}
	local nT = 0
	local grid: { [number]: { number } } = {}
	for _, m in P do
		local W, F = m.W, m.F
		local agree, against = 0, 0
		local first = nT + 1
		for i = 1, #F, 3 do
			local a, b, c = W[F[i]], W[F[i + 1]], W[F[i + 2]]
			local n = (b - a):Cross(c - a)
			local l = n.Magnitude
			if l > 1e-10 then
				nT += 1
				n = n / l
				TA[nT], TB[nT], TC[nT], TN[nT] = a, b, c, n
				local g = (a + b + c) / 3
				if n:Dot(g - spine(g)) >= 0 then
					agree += l
				else
					against += l
				end
			end
		end
		local share = agree / math.max(agree + against, 1e-12)
		for t = first, nT do
			local g = (TA[t] + TB[t] + TC[t]) / 3
			local flip = if share > 0.85 then false elseif share < 0.15 then true else TN[t]:Dot(g - spine(g)) < 0
			if flip then
				TN[t] = -TN[t]
			end
		end
	end
	local pad = Vector3.one * REACH
	for t = 1, nT do
		local a = (TA[t]:Min(TB[t]):Min(TC[t]) - pad) / CELL
		local b = (TA[t]:Max(TB[t]):Max(TC[t]) + pad) / CELL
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
	task.wait()

	-- how far a point is in front of (+) or behind (-) the paint over it
	local function side(p: Vector3): (number?, Vector3)
		local l = grid[cellKey(math.floor(p.X / CELL), math.floor(p.Y / CELL), math.floor(p.Z / CELL))]
		if not l then
			return nil, Vector3.zero
		end
		local best, bn = REACH, nil
		for _, t in l do
			local a, n = TA[t], TN[t]
			local s = n:Dot(p - a)
			if math.abs(s) < math.abs(best) then
				local q = p - n * s
				local b, c = TB[t], TC[t]
				local e1, e2, d = b - a, c - a, q - a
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
		if bn then
			return best, bn
		end
		return nil, Vector3.zero
	end

	-- the sheets as one welded mesh (the pieces of one sheet move together)
	local weld: { [number]: number } = {}
	local V: { Vector3 } = {}
	local nV = 0
	local tris = {} -- { i, j, k, part }
	local up = {}
	local function root(i: number): number
		while up[i] ~= i do
			up[i] = up[up[i]]
			i = up[i]
		end
		return i
	end
	local Q = 1 / (2e-4 * k)
	for mi, m in S do
		local map = table.create(#m.W, 0)
		for i, w in m.W do
			local q = (math.round((w.X - lo.X) * Q) + 20000) * 4294967296 + (math.round((w.Y - lo.Y) * Q) + 20000) * 65536 + (math.round((w.Z - lo.Z) * Q) + 20000)
			local j = weld[q]
			if not j then
				nV += 1
				j = nV
				weld[q] = j
				V[j] = w
				up[j] = j
			end
			map[i] = j :: number
		end
		m.map = map
		for i = 1, #m.F, 3 do
			local a, b, c = map[m.F[i]], map[m.F[i + 1]], map[m.F[i + 2]]
			if a ~= b and b ~= c and a ~= c then
				table.insert(tris, { a, b, c, mi })
				local r = root(a)
				up[root(b)] = r
				up[root(c)] = r
			end
		end
	end
	task.wait()
	local V0 = table.clone(V)

	-- sample points of a triangle (more on a bigger one)
	local function samples(a: Vector3, b: Vector3, c: Vector3): number
		local e = math.max((b - a).Magnitude, (c - a).Magnitude, (c - b).Magnitude)
		return math.clamp(math.ceil(e / (0.05 * k)), 1, 6)
	end
	-- is the sheet, round here, a hidden one or a trim on the paint? (by component and block)
	local votes: { [string]: { number } } = {}
	local function blockOf(c: number, p: Vector3): (number, number, number)
		return math.floor(p.X / BLOCK), math.floor(p.Y / BLOCK), math.floor(p.Z / BLOCK)
	end
	local clock = os.clock()
	local function breathe()
		if os.clock() - clock > 0.4 then
			task.wait()
			clock = os.clock()
		end
	end
	for _, t in tris do
		local a, b, c = V[t[1]], V[t[2]], V[t[3]]
		local g = (a + b + c) / 3
		local s, n = side(g)
		if s then
			local x = (b - a):Cross(c - a)
			local m = x.Magnitude
			if m > 0 and math.abs(x:Dot(n)) > 0.8 * m then
				local bx, by, bz = blockOf(0, g)
				local key = root(t[1]) .. ":" .. cellKey(bx, by, bz)
				local v = votes[key]
				if not v then
					v = { 0, 0, 0 }
					votes[key] = v
				end
				if s < -0.0008 * k then
					v[1] += m
				elseif s > 0.0008 * k then
					v[2] += m
				else
					v[3] += m
				end
			end
		end
		breathe()
	end
	local nameOver = { "Trim", "Carbon", "Base", "Lamp", "Grille", "Chrome", "Plate", "Stripe", "Mirror" }
	local verdicts: { [string]: number } = {}
	local function verdict(t: { number }, g: Vector3): number
		local r = root(t[1])
		local bx, by, bz = blockOf(0, g)
		local key = r .. ":" .. cellKey(bx, by, bz)
		local have = verdicts[key]
		if have then
			return have
		end
		local u, ov, flat = 0, 0, 0
		for x = bx - 1, bx + 1 do
			for y = by - 1, by + 1 do
				for z = bz - 1, bz + 1 do
					local v = votes[r .. ":" .. cellKey(x, y, z)]
					if v then
						u += v[1]
						ov += v[2]
						flat += v[3]
					end
				end
			end
		end
		local res = if ov > u then 1 else -1
		if flat > 2 * (u + ov) then
			-- (all of it in the paint's plane: a trim lies on it, a cabin or engine sheet behind it)
			res = -1
			local n = S[t[4]].part.Name
			for _, w in nameOver do
				if n:find(w, 1, true) and not n:find("Cabin", 1, true) then
					res = 1
				end
			end
		end
		verdicts[key] = res
		return res
	end

	local function pass(move: boolean): (number, number, { [string]: number })
		local poke, fight = 0, 0
		local by: { [string]: number } = {}
		local need, dir = {}, {}
		for _, t in tris do
			local a, b, c = V[t[1]], V[t[2]], V[t[3]]
			local x = (b - a):Cross(c - a)
			local m = x.Magnitude
			if m > 0 then
				local N = samples(a, b, c)
				local each = m / 2 / (N * N)
				local bad = 0
				local push, pn, want = 0, Vector3.zero, 0
				for i = 0, N - 1 do
					for j = 0, N - 1 - i do
						for flip = 0, (if i + j < N - 1 then 1 else 0) do
							local u = (i + (if flip == 0 then 1 / 3 else 2 / 3)) / N
							local v = (j + (if flip == 0 then 1 / 3 else 2 / 3)) / N
							local p = a + (b - a) * u + (c - a) * v
							local s, n = side(p)
							if s then
								local par = math.abs(x:Dot(n)) / m
								if par > 0.75 then
									local w = verdict(t, p)
									if w < 0 then
										if s > -0.0008 * k and s < 0.02 * k then
											bad += 1
											poke += each
										end
										if s > -UNDER and s < 0.02 * k then
											local r = UNDER + s
											if r > push then
												push, pn, want = r, -n, -1
											end
										end
									else
										if math.abs(s) < 0.0008 * k then
											bad += 1
											fight += each
										end
										if par > 0.92 and s > -0.002 * k and s < OVER then
											local r = OVER - s
											if want >= 0 and r > push then
												push, pn, want = r, n, 1
											end
										end
									end
								end
							end
						end
					end
				end
				if bad > 0 then
					local nm = S[t[4]].part.Name
					by[nm] = (by[nm] or 0) + bad * each
				end
				if move and push > 0 then
					for q = 1, 3 do
						local w = t[q]
						dir[w] = (dir[w] or Vector3.zero) + pn * m
						need[w] = math.max(need[w] or 0, push)
					end
				end
			end
			breathe()
		end
		if move then
			for w, r in need do
				local d = dir[w]
				if d.Magnitude > 1e-12 then
					local p = V[w] + d.Unit * r
					local off = p - V0[w]
					if off.Magnitude > MAX then
						p = V0[w] + off.Unit * MAX
					end
					V[w] = p
				end
			end
		end
		return poke, fight, by
	end

	report.poke, report.fight, report.by = pass(write)
	if write and report.poke + report.fight > (o.min or 0.0002) * k * k then
		pass(true)
		pass(true)
		local p2, f2, by2 = pass(false)
		report.poke2, report.fight2, report.by2 = p2, f2, by2
		-- write the moved points back
		local left = 0
		for _, m in S do
			local moved = 0
			local inv = m.cf:Inverse()
			-- (the outermost points stay: a part's Size is its mesh's box)
			local keep: { [number]: boolean } = {}
			for _, ax in { "X", "Y", "Z" } do
				local li, hi2 = 1, 1
				for i, p in m.own do
					if (p :: any)[ax] < (m.own[li] :: any)[ax] then
						li = i
					end
					if (p :: any)[ax] > (m.own[hi2] :: any)[ax] then
						hi2 = i
					end
				end
				keep[li], keep[hi2] = true, true
			end
			local bl, bh = Vector3.one * math.huge, Vector3.one * -math.huge
			for _, p in m.own do
				bl, bh = bl:Min(p), bh:Max(p)
			end
			for i, j in m.map do
				if V[j] ~= V0[j] and not keep[i] then
					local p = (inv * (m.W[i] + (V[j] - V0[j]))) / m.s
					p = p:Max(bl):Min(bh)
					m.em:SetPosition(m.ids[i], p)
					moved += 1
				end
			end
			if moved > 0 then
				report.moved += moved
				left += 1
				task.spawn(function()
					local ok, res, new
					for _ = 1, 5 do
						ok, res, new = pcall(function()
							return AssetService:CreateAssetAsync(m.em, Enum.AssetType.Mesh, {
								Name = "cl_sheet_" .. model.Name:gsub("[^%w]", "_") .. "_" .. m.part.Name:gsub("[^%w]", "_"),
								Description = "car mesh, hidden sheet back under the paint",
								CreatorId = CS.GROUP, CreatorType = Enum.AssetCreatorType.Group,
							})
						end)
						if ok and res == Enum.CreateAssetResult.Success then
							break
						end
						task.wait(3)
					end
					if ok and res == Enum.CreateAssetResult.Success then
						local id = "rbxassetid://" .. tostring(new)
						local old = m.part.MeshId
						local ok2, e2 = pcall(function()
							(o.swap)(m.part, id)
						end)
						if ok2 then
							table.insert(report.swaps, old:match("%d+$") .. "=" .. id:match("%d+$"))
						else
							table.insert(report.failed, m.part.Name .. " swap: " .. tostring(e2))
						end
					else
						table.insert(report.failed, m.part.Name .. " upload: " .. tostring(res))
					end
					left -= 1
				end)
			end
		end
		while left > 0 do
			task.wait(0.1)
		end
	end
	for _, m in P do
		m.em:Destroy()
	end
	for _, m in S do
		m.em:Destroy()
	end
	return report
end

return CS
