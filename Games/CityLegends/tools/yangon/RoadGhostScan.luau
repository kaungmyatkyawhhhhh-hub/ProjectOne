-- RoadGhostScan (29 Nov 2026): find the "invisible roads": road / pavement / deck collision boxes
-- (Roads.Collide + CollideFix_* RCol, RoadBox R, P, D, M) with no visible surface over them, and
-- give them a top. The reverse of RoadHoleScan (mesh without collision).
-- Edit mode, ServerStorage.ClaudeTools: `_G.Ghost = require(tools.RoadGhostScan:Clone())`.
--   T.run(cells, workers, origin) -- every cell, nearest to the spawn first; spawned: poll T.state.cell / .done
--   T.state.stop = true           -- ends the run after the cells in hand
--   T.collect()                   -- classes the bare boxes of the cells whose neighbours are done too
--   T.report(n)                   -- text: counts per kind and class, the n biggest groups (64-stud buckets)
--   T.fill()                      -- tops in Roads.VisibleFix_Auto for class "none" (attribute GhostFill = "29Nov")
--   T.undo()                      -- removes every GhostFill top
--   T.align(maxDy)                -- road / pavement boxes 0.6..maxDy (1.5) off the drawn surface moved to it
--   T.unalign()                   -- puts them back (attribute AlignOrigCF)
-- Method: per cell, the up-facing triangles of its surface meshes (R, RC, RA, RU, P, B, MG) go in
-- 32-stud bins; every box inside the cell's mesh bounds gets 5 points of its top tested (centre and
-- +-0.3 of its length and width): covered = a triangle over the point within 2.5 studs of the top.
-- A box can be covered by the next cell's mesh, so the masks live over the whole run. What is left is
-- classed by a ray: "part" (a visible part is there: a deck, a venue's paving, an older RoadFill),
-- "terrain" (terrain stands at the top or above: it reads as ground, not as a hole), "none".
-- Traps (29 Nov): (1) ContentProvider:PreloadAsync reports Failure for most road meshes on a weak line
-- although they are drawn: it is NOT a test for "this mesh is invisible" (colour the mesh Neon magenta
-- and look). (2) EditableMesh work on the whole map needs memory: with 0.5 GB free and 6 workers Studio
-- swapped itself to a stop and had to be restarted. 2 workers, nothing else running, poll rarely.
local AS = game:GetService("AssetService")
local T = { state = { done = true } }
local SURF = { RMeshR = true, RMeshRC = true, RMeshRA = true, RMeshRU = true, RMeshP = true, RMeshB = true, RMeshMG = true }
local WANT = { R = true, P = true, D = true, M = true }
local OFF = { { 0, 0 }, { 0.3, 0 }, { -0.3, 0 }, { 0, 0.3 }, { 0, -0.3 } }
local BIN = 32

local function roads()
	return workspace.Yangon1to1.Roads
end

local function boxFolders()
	local t = {}
	for _, c in roads():GetChildren() do
		if c.Name == "Collide" or string.sub(c.Name, 1, 10) == "CollideFix" then
			table.insert(t, c)
		end
	end
	return t
end

local function loadMesh(S, mp)
	local em
	for try = 1, 4 do -- (the asset server answers 502 / times out now and then: try again before calling it missing)
		local ok, res = pcall(function()
			return AS:CreateEditableMeshAsync(Content.fromUri(mp.MeshId))
		end)
		if ok then
			em = res
			break
		end
		if try == 4 then
			S.loadFail += 1
			S.failCells[mp.Parent.Name] = true
			table.insert(S.log, mp.Parent.Name .. "." .. mp.Name .. " load fail " .. string.sub(tostring(res), 1, 80))
			return nil
		end
		task.wait(try * 3)
	end
	local sc, cf, W = mp.Size / mp.MeshSize, mp.CFrame, {}
	for _, v in em:GetVertices() do
		W[v] = cf:PointToWorldSpace(em:GetPosition(v) * sc)
	end
	local tris, bins, t0 = {}, {}, os.clock()
	for _, f in em:GetFaces() do
		local vs = em:GetFaceVertices(f)
		local a, b, c = W[vs[1]], W[vs[2]], W[vs[3]]
		local nrm = (b - a):Cross(c - a)
		local d = (b.Z - c.Z) * (a.X - c.X) + (c.X - b.X) * (a.Z - c.Z)
		if math.abs(nrm.Y) > 0.3 * nrm.Magnitude and math.abs(d) > 1e-6 then
			local i = #tris + 1
			tris[i] = { a, b, c, d }
			local x0, x1 = math.floor(math.min(a.X, b.X, c.X) / BIN), math.floor(math.max(a.X, b.X, c.X) / BIN)
			local z0, z1 = math.floor(math.min(a.Z, b.Z, c.Z) / BIN), math.floor(math.max(a.Z, b.Z, c.Z) / BIN)
			for bx = x0, x1 do
				for bz = z0, z1 do
					local k = bx * 4096 + bz
					local l = bins[k]
					if not l then
						l = {}
						bins[k] = l
					end
					l[#l + 1] = i
				end
			end
		end
		if os.clock() - t0 > 0.03 then
			task.wait()
			t0 = os.clock()
		end
	end
	em:Destroy()
	S.meshes += 1
	return tris, bins
end

-- tests the bare points of the boxes against one mesh; boxes = array of parts
local function cover(S, boxes, tris, bins)
	local mask, dyOf, t0 = S.mask, S.dy, os.clock()
	for n, p in boxes do
		local m = mask[p] or 0
		if m ~= 31 then
			local pcf, sz = p.CFrame, p.Size
			for i, o in OFF do
				local bit = bit32.lshift(1, i - 1)
				if bit32.band(m, bit) == 0 then
					local w = pcf * Vector3.new(o[1] * sz.X, sz.Y / 2, o[2] * sz.Z)
					local l = bins[math.floor(w.X / BIN) * 4096 + math.floor(w.Z / BIN)]
					if l then
						for _, ti in l do
							local t = tris[ti]
							local a, b, c, d = t[1], t[2], t[3], t[4]
							local l1 = ((b.Z - c.Z) * (w.X - c.X) + (c.X - b.X) * (w.Z - c.Z)) / d
							local l2 = ((c.Z - a.Z) * (w.X - c.X) + (a.X - c.X) * (w.Z - c.Z)) / d
							local l3 = 1 - l1 - l2
							if l1 >= -0.01 and l2 >= -0.01 and l3 >= -0.01 then
								local dy = l1 * a.Y + l2 * b.Y + l3 * c.Y - w.Y
								if math.abs(dy) <= 2.5 then
									m = bit32.bor(m, bit)
									if i == 1 and (dyOf[p] == nil or math.abs(dy) < math.abs(dyOf[p])) then
										dyOf[p] = dy
									end
									break
								end
							end
						end
					end
				end
			end
			mask[p] = m
		end
		if n % 200 == 0 and os.clock() - t0 > 0.03 then
			task.wait()
			t0 = os.clock()
		end
	end
end

local function cellBoxes(cell, op)
	local lo, hi
	for _, mp in cell:GetChildren() do
		if mp:IsA("MeshPart") then
			local a, b = mp.Position - mp.Size / 2, mp.Position + mp.Size / 2
			lo = lo and lo:Min(a) or a
			hi = hi and hi:Max(b) or b
		end
	end
	if not lo then
		return {}
	end
	local out = {}
	for _, p in workspace:GetPartBoundsInBox(CFrame.new((lo + hi) / 2), hi - lo + Vector3.new(4, 12, 4), op) do
		if WANT[p:GetAttribute("RoadBox")] then
			out[#out + 1] = p
		end
	end
	return out
end

local function classify(S, p, rp)
	local top = p.CFrame * Vector3.new(0, p.Size.Y / 2, 0)
	local from, skip = top + Vector3.new(0, 3, 0), {}
	for _ = 1, 6 do
		local hit = workspace:Raycast(from, Vector3.new(0, -4.5, 0), rp)
		if not hit then
			return "none"
		end
		if hit.Instance:IsA("Terrain") then
			return hit.Position.Y > top.Y - 0.6 and "terrain" or "none"
		end
		if hit.Instance.Transparency < 0.95 then
			return "part"
		end
		table.insert(skip, hit.Instance)
		local list = boxFolders()
		table.move(skip, 1, #skip, #list + 1, list)
		rp.FilterDescendantsInstances = list
	end
	return "none"
end

-- runs fn over items with n workers (the mesh downloads are the slow part)
local function pool(S, n, items, fn)
	local nextI, live = 0, n
	for _ = 1, n do
		task.spawn(function()
			while true do
				nextI += 1
				local i = nextI
				if i > #items or S.stop then
					break
				end
				local ok, e = pcall(fn, items[i])
				if not ok then
					table.insert(S.log, "ERR " .. tostring(e))
				end
				S.cell += 1
			end
			live -= 1
		end)
	end
	while live > 0 do
		task.wait(0.5)
	end
end

local function cellOf(pos)
	return "Cell_" .. math.floor(pos.X / 1536) .. "x" .. math.floor(pos.Z / 1536)
end

-- cells = nil for all; workers 2 (6 made a 16 GB PC swap itself to a stop on 29 Nov); origin = { cx, cz }:
-- the cells nearest to it go first (default the Myanmar Plaza spawn), so a stopped run has the busy middle done.
-- T.state.stop = true ends it after the cells in hand. T.collect() can be called at any time.
function T.run(cells, workers, origin)
	local S = { done = false, cell = 0, cells = 0, meshes = 0, loadFail = 0, mask = {}, dy = {}, log = {}, ghosts = {}, failCells = {},
		doneCells = {}, boxesOf = {}, collected = {}, seenGhost = {}, stage = "surfaces", stop = false }
	T.state = S
	task.spawn(function()
		local ok, err = pcall(function()
			local op = OverlapParams.new()
			op.FilterType = Enum.RaycastFilterType.Include
			op.FilterDescendantsInstances = boxFolders()
			local ox, oz = origin and origin[1] or 22, origin and origin[2] or 18
			local list = {}
			for _, c in roads().Meshes:GetChildren() do
				if not cells or table.find(cells, c.Name) then
					table.insert(list, c)
				end
			end
			local function d2(c)
				local x, z = string.match(c.Name, "^Cell_(%-?%d+)x(%-?%d+)$")
				return ((tonumber(x) or 0) - ox) ^ 2 + ((tonumber(z) or 0) - oz) ^ 2
			end
			table.sort(list, function(p, q)
				return d2(p) < d2(q)
			end)
			S.cells = #list
			pool(S, workers or 2, list, function(cell)
				if S.stop then
					return
				end
				local boxes = cellBoxes(cell, op)
				for _, mp in cell:GetChildren() do
					if mp:IsA("MeshPart") and SURF[mp.Name] and not S.stop then
						local tris, bins = loadMesh(S, mp)
						if tris then
							cover(S, boxes, tris, bins)
						end
					end
				end
				if not S.stop then
					S.boxesOf[cell.Name] = boxes
					S.doneCells[cell.Name] = true
				end
			end)
		end)
		if not ok then
			table.insert(S.log, "ERR " .. tostring(err))
		end
		S.stage = ok and (S.stop and "stopped" or "done") or "error"
		S.done = true
	end)
	return S
end

-- classes the bare boxes of every finished cell whose 8 neighbours are finished too (a box at a cell's edge can
-- be covered by the next cell's mesh). Kerb meshes are not loaded (they are the heaviest): a pavement box only
-- counts when all 5 points are bare and it is at least 6 studs each way (a kerb band is about 1 stud). Returns
-- how many ghosts were added to T.state.ghosts.
function T.collect()
	local S = T.state
	local have = {}
	for _, c in roads().Meshes:GetChildren() do
		have[c.Name] = true
	end
	local added, t0 = 0, os.clock()
	for name, boxes in S.boxesOf do
		if not S.collected[name] then
			local x, z = string.match(name, "^Cell_(%-?%d+)x(%-?%d+)$")
			local ready = true
			for dx = -1, 1 do
				for dz = -1, 1 do
					local nb = "Cell_" .. (tonumber(x) + dx) .. "x" .. (tonumber(z) + dz)
					if have[nb] and not S.doneCells[nb] then
						ready = false
					end
				end
			end
			if ready then
				S.collected[name] = true
				for _, p in boxes do
					local m = S.mask[p] or 0
					local kind = p:GetAttribute("RoadBox")
					local bare = bit32.band(m, 1) == 0
					if bare and (kind == "P" or kind == "M") then
						bare = m == 0 and p.Size.X >= 6 and p.Size.Z >= 6
					end
					if bare and p.Parent and not S.seenGhost[p] and cellOf(p.Position) == name then
						S.seenGhost[p] = true
						local rp = RaycastParams.new()
						rp.FilterType = Enum.RaycastFilterType.Exclude
						rp.FilterDescendantsInstances = boxFolders()
						local class = classify(S, p, rp)
						if class == "none" and S.failCells[name] then
							class = "unknown" -- (a mesh of its cell did not load: not proven bare)
						end
						table.insert(S.ghosts, { part = p, kind = kind, class = class })
						added += 1
					end
					if os.clock() - t0 > 0.03 then
						task.wait()
						t0 = os.clock()
					end
				end
			end
		end
	end
	return added
end

function T.report(top)
	local S = T.state
	local counts, buckets = {}, {}
	for _, g in S.ghosts do
		local key = g.kind .. "/" .. g.class
		counts[key] = (counts[key] or 0) + 1
		if g.class == "none" then
			local pos = g.part.Position
			local bk = math.floor(pos.X / 64) .. "," .. math.floor(pos.Z / 64)
			local b = buckets[bk]
			if not b then
				b = { n = 0, x = 0, y = 0, z = 0, kinds = {} }
				buckets[bk] = b
			end
			b.n += 1
			b.x += pos.X
			b.y += pos.Y
			b.z += pos.Z
			b.kinds[g.kind] = (b.kinds[g.kind] or 0) + 1
		end
	end
	local ct = {}
	for k, v in counts do
		table.insert(ct, k .. "=" .. v)
	end
	table.sort(ct)
	local bl = {}
	for _, b in buckets do
		table.insert(bl, b)
	end
	table.sort(bl, function(a, b)
		return a.n > b.n
	end)
	local rows = {}
	for i = 1, math.min(top or 30, #bl) do
		local b = bl[i]
		local ks = {}
		for k, v in b.kinds do
			table.insert(ks, k .. v)
		end
		table.insert(rows, string.format("%d (%s) at %.0f, %.0f, %.0f", b.n, table.concat(ks, " "), b.x / b.n, b.y / b.n, b.z / b.n))
	end
	local steps = 0
	for _, dy in S.dy do
		if math.abs(dy) > 0.6 then
			steps += 1
		end
	end
	local nc = 0
	for _ in S.collected do
		nc += 1
	end
	return string.format("stage %s cell %d/%d collected %d meshes %d loadFail %d ghosts %d (%s) groups %d centreOff>0.6: %d\n%s\nLOG %s",
		tostring(S.stage), S.cell, S.cells, nc, S.meshes, S.loadFail, #S.ghosts, table.concat(ct, " "), #bl, steps,
		table.concat(rows, "\n"), table.concat(S.log, " | ", 1, math.min(#S.log, 8)))
end

function T.fill(filter)
	local folder = roads():FindFirstChild("VisibleFix_Auto")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "VisibleFix_Auto"
		folder.Parent = roads()
	end
	local n = 0
	for _, g in T.state.ghosts do
		local p = g.part
		if g.class == "none" and p.Parent and not p:GetAttribute("GhostFilled") and (not filter or filter(g)) then
			local pave = g.kind == "P" or g.kind == "M"
			local f = Instance.new("Part")
			f.Name = "RoadFill"
			f.Anchored = true
			f.CanCollide = false
			f.CanQuery = false
			f.CanTouch = false
			f.CastShadow = false
			f.TopSurface = Enum.SurfaceType.Smooth
			f.BottomSurface = Enum.SurfaceType.Smooth
			local h = pave and 1.3 or 0.2 -- (a pavement top shows its kerb side)
			f.Size = Vector3.new(p.Size.X, h, p.Size.Z)
			f.CFrame = p.CFrame * CFrame.new(0, p.Size.Y / 2 + 0.1 - h / 2, 0) -- (the builder's boxes sit 0.1 under the mesh)
			if pave then
				f.Material = Enum.Material.Sandstone
				f.MaterialVariant = "YgnPavementFine"
				f.Color = Color3.fromRGB(128, 124, 116)
			else
				f.Material = Enum.Material.Asphalt
				f.MaterialVariant = "YgnRoadAsphalt"
				f.Color = Color3.fromRGB(110, 110, 112)
			end
			f:SetAttribute("GhostFill", "29Nov")
			f:SetAttribute("Kind", g.kind)
			f.Parent = folder
			p:SetAttribute("GhostFilled", true)
			n += 1
			if n % 200 == 0 then
				task.wait()
			end
		end
	end
	return n
end

-- (30 Nov) road / pavement boxes whose top is 0.6 to maxDy studs off the drawn surface at their centre (wheels sink
-- into the road, or the car hits a step it cannot see): moved along their own up axis so the top sits 0.1 under the
-- mesh, as the builder's boxes do. Decks (D) and medians (M) are left: a deck box over the old ground road is meant
-- to be higher. The old CFrame is kept in attribute AlignOrigCF; T.unalign() puts them back.
function T.align(maxDy)
	maxDy = maxDy or 1.5
	local n, t0 = 0, os.clock()
	for p, dy in T.state.dy do
		local kind = p:GetAttribute("RoadBox")
		if p.Parent and (kind == "R" or kind == "P") and math.abs(dy) > 0.6 and math.abs(dy) <= maxDy and p:GetAttribute("AlignOrigCF") == nil then
			p:SetAttribute("AlignOrigCF", p.CFrame)
			local up = p.CFrame.UpVector
			p.CFrame = p.CFrame + up * ((dy - 0.1) / math.max(0.2, up.Y))
			n += 1
			if os.clock() - t0 > 0.03 then
				task.wait()
				t0 = os.clock()
			end
		end
	end
	return n
end

function T.unalign()
	local n = 0
	for _, folder in boxFolders() do
		for _, p in folder:GetChildren() do
			local cf = p:GetAttribute("AlignOrigCF")
			if cf then
				p.CFrame = cf
				p:SetAttribute("AlignOrigCF", nil)
				n += 1
			end
		end
	end
	return n
end

function T.undo()
	local n = 0
	for _, f in roads().VisibleFix_Auto:GetChildren() do
		if f:GetAttribute("GhostFill") then
			f:Destroy()
			n += 1
		end
	end
	for _, folder in boxFolders() do
		for _, p in folder:GetChildren() do
			if p:GetAttribute("GhostFilled") then
				p:SetAttribute("GhostFilled", nil)
			end
		end
	end
	return n
end

return T
