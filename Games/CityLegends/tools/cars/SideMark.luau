--!nocheck
--[[
	SideMark (Studio, Edit; 27 Dec 2026). The ZV mark behind the Lamborghini's doors: the old script and the letters of
	November go out of the trim mesh, new ones are drawn as plain strokes and laid 2.5 mm over the paint, with the paint's own
	normals, so they shine like a sticker on the body.
	    loadstring(source)()("lambrini_lp750")   -- does the whole model and its "@doors" twin
	The mesh it starts from stays in attribute MeshOldMark.
]]
local AS = game:GetService("AssetService")

-- strokes of the letters, height 1, no two on top of each other
local Z = {
	{ { 0, 0.76 }, { 1.5, 0.76 }, { 1.5, 1 }, { 0.06, 1 } },
	{ { 0, 0.24 }, { 0.5, 0.24 }, { 1.5, 0.76 }, { 1.0, 0.76 } },
	{ { 0, 0 }, { 1.44, 0 }, { 1.5, 0.24 }, { 0, 0.24 } },
}
local V = {
	{ { 0, 1 }, { 0.56, 0 }, { 0.75, 0.36 }, { 0.4, 1 } },
	{ { 0.75, 0.36 }, { 0.94, 0 }, { 1.5, 1 }, { 1.1, 1 } },
	{ { 0.56, 0 }, { 0.94, 0 }, { 0.75, 0.36 }, { 0.75, 0.36 } },
}
local SLANT, HEIGHT, GAP = 0.3, 0.082, 1.72
local MID = Vector3.new(0, -0.0625, 0.596) -- the middle of the mark in the car's own frame (metres, from the four wheel centres)
local LIFT, STEP = 0.0025, 0.012

local function one(name, id, clean)
	local m = game.ReplicatedStorage.CarModels[name]
	local wheels = m:FindFirstChild("Wheels", true)
	local c = {}
	for _, n in { "FL", "FR", "RL", "RR" } do
		c[n] = wheels[n]:FindFirstChild(n .. "_Tyre", true).Position
	end
	local mid = (c.FL + c.FR + c.RL + c.RR) / 4
	local fwd = ((c.FL + c.FR) / 2 - (c.RL + c.RR) / 2).Unit
	local right = ((c.FR + c.RR) / 2 - (c.FL + c.RL) / 2).Unit
	local frame = CFrame.fromMatrix(mid, right, right:Cross(fwd), -fwd)
	local paints, trim = {}, nil
	for _, d in m:GetDescendants() do
		if d:IsA("MeshPart") and not d:FindFirstAncestor("Wheels") and not d:FindFirstAncestor("Doors") then
			if d.Name == "Body_Paint" or d.Name == "Body_Paint_Cover" then
				table.insert(paints, d) -- (the cover is a second sheet lying over the paint here: the outermost one counts)
			elseif d.Name == "Body_Trim" then
				trim = d
			end
		end
	end
	local sheets = {}
	for _, d in paints do
		table.insert(sheets, { d = d, em = AS:CreateEditableMeshAsync(d.MeshContent, { FixedSize = true }), s = d.Size / d.MeshSize })
	end
	local start = trim:GetAttribute("MeshOldMark") or trim.MeshId
	local tm = AS:CreateEditableMeshAsync(Content.fromUri(start))
	-- the old letters stood out furthest: without them the part's box shrinks and Roblox stretches the mesh back over the old
	-- size (27 Dec). Two hair-thin triangles in the old corners keep the box.
	local blo, bhi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, v in tm:GetVertices() do
		local p = tm:GetPosition(v)
		blo, bhi = blo:Min(p), bhi:Max(p)
	end
	local ts = trim.Size / (bhi - blo) -- (not trim.MeshSize: the part may wear a newer mesh than the one we start from)
	local hits = {}
	local function look(p) -- the paint under a point of the car's side: place and normal in the car's frame
		local side = math.sign(p.X)
		local best, bn, from
		for _, h in sheets do
			local a = h.d.CFrame:PointToObjectSpace(frame * Vector3.new(side * 1.12, p.Y, p.Z)) / h.s
			local z = h.d.CFrame:PointToObjectSpace(frame * Vector3.new(side * 0.85, p.Y, p.Z)) / h.s
			local f, hit, bary = h.em:RaycastLocal(a, z - a)
			if f then
				local q = frame:PointToObjectSpace(h.d.CFrame * (hit * h.s))
				if not best or q.X * side > best.X * side then
					local ns = h.em:GetFaceNormals(f)
					local n = h.em:GetNormal(ns[1]) * bary.X + h.em:GetNormal(ns[2]) * bary.Y + h.em:GetNormal(ns[3]) * bary.Z
					n = frame:VectorToObjectSpace(h.d.CFrame:VectorToWorldSpace(n / h.s)).Unit
					best, bn, from = q, if n.X * side < 0 then -n else n, h.d.Name
				end
			end
		end
		if from then
			hits[from] = (hits[from] or 0) + 1
		end
		return best, bn
	end
	-- 1. pieces of the trim that belong to a mark: joined by place, standing 2 to 24 mm over the paint, all of it in the box
	local pos, id0, parent, at = {}, {}, {}, {}
	local function find(a)
		while parent[a] ~= a do
			a = parent[a]
		end
		return a
	end
	for i, v in tm:GetVertices() do
		local p = frame:PointToObjectSpace(trim.CFrame * (tm:GetPosition(v) * ts))
		pos[v] = p
		local k = string.format("%.4f,%.4f,%.4f", p.X, p.Y, p.Z)
		if not at[k] then
			at[k] = v
			parent[v] = v
		end
		id0[v] = at[k]
		if i % 6000 == 0 then
			task.wait()
		end
	end
	local faces = tm:GetFaces()
	for _, f in faces do
		local vs = tm:GetFaceVertices(f)
		local a = find(id0[vs[1]])
		parent[find(id0[vs[2]])] = a
		parent[find(id0[vs[3]])] = find(a)
	end
	local piece = {}
	for _, f in faces do
		local r = find(id0[tm:GetFaceVertices(f)[1]])
		local e = piece[r] or { f = {}, lo = Vector3.one * 9, hi = Vector3.one * -9 }
		piece[r] = e
		table.insert(e.f, f)
		for _, v in tm:GetFaceVertices(f) do
			e.lo, e.hi = e.lo:Min(pos[v]), e.hi:Max(pos[v])
		end
	end
	local gone, uv, col, said = 0, nil, nil, {}
	-- the letters of November all take their colour from one spot of the picture; some are joined to the air inlet's trim
	local SPOT = Vector2.new(0.3, 0.18)
	local spots = {}
	for _, f in faces do
		local vs = tm:GetFaceVertices(f)
		local p = pos[vs[1]]
		if math.abs(p.X) > 0.9 and p.Z > 0.25 and p.Z < 0.9 and p.Y < 0.06 then
			local us, same = tm:GetFaceUVs(f), true
			for _, u in us do
				if (tm:GetUV(u) - SPOT).Magnitude > 0.0005 then
					same = false
				end
			end
			if same then
				spots[f] = true
			end
		end
	end
	for _, e in piece do
		local mx = math.abs(e.lo.X + e.hi.X) / 2
		if mx > 0.95 and e.lo.Y > -0.14 and e.hi.Y < 0.05 and e.lo.Z > 0.3 and e.hi.Z < 0.85 then
			table.insert(said, string.format("%d(%.2f..%.2f)", #e.f, e.lo.Z, e.hi.Z))
			if #e.f > 100 and not uv then
				uv = tm:GetUV(tm:GetFaceUVs(e.f[1])[1])
				local cs = tm:GetFaceColors(e.f[1])
				col = cs and cs[1] and tm:GetColor(cs[1])
			end
			for _, f in e.f do
				spots[f] = true
			end
		end
	end
	for f in spots do
		tm:RemoveFace(f)
		gone += 1
	end
	-- 2. the new letters
	local uvId = tm:AddUV(uv or Vector2.new(0.3, 0.18))
	local colId = tm:AddColor(col or Color3.new(1, 1, 1), 1)
	local made, missed = 0, 0
	local wide = GAP + 1.5 + SLANT
	for _, side in { -1, 1 } do
		for li, letter in if clean then {} else { Z, V } do
			for _, q in letter do
				local function pt(s, t)
					local x = (q[1][1] * (1 - s) + q[2][1] * s) * (1 - t) + (q[4][1] * (1 - s) + q[3][1] * s) * t
					local y = (q[1][2] * (1 - s) + q[2][2] * s) * (1 - t) + (q[4][2] * (1 - s) + q[3][2] * s) * t
					x += SLANT * y + (li - 1) * GAP
					local along = (x - wide / 2) * HEIGHT
					-- read from its own side: on the right the car's nose is on the reader's right
					return Vector3.new(side, MID.Y + (y - 0.5) * HEIGHT, MID.Z - side * along)
				end
				local w = math.max((pt(1, 0) - pt(0, 0)).Magnitude, (pt(1, 1) - pt(0, 1)).Magnitude)
				local h = math.max((pt(0, 1) - pt(0, 0)).Magnitude, (pt(1, 1) - pt(1, 0)).Magnitude)
				local nu, nv = math.max(1, math.ceil(w / STEP)), math.max(1, math.ceil(h / STEP))
				local grid = {}
				for i = 0, nu do
					grid[i] = {}
					for j = 0, nv do
						local p, n = look(pt(i / nu, j / nv))
						if p then
							local wp = trim.CFrame:PointToObjectSpace(frame * (p + n * LIFT)) / ts
							local wn = (trim.CFrame:VectorToObjectSpace(frame:VectorToWorldSpace(n)) * ts).Unit
							grid[i][j] = { tm:AddVertex(wp), tm:AddNormal(wn), wp, wn }
						else
							missed += 1
						end
					end
				end
				local function tri(a, b, d)
					if not (a and b and d) then
						return
					end
					local face = (b[3] - a[3]):Cross(d[3] - a[3])
					if face.Magnitude < 1e-9 then
						return
					end
					if face:Dot(a[4]) < 0 then
						b, d = d, b
					end
					local f = tm:AddTriangle(a[1], b[1], d[1])
					tm:SetFaceNormals(f, { a[2], b[2], d[2] })
					tm:SetFaceUVs(f, { uvId, uvId, uvId })
					tm:SetFaceColors(f, { colId, colId, colId })
					made += 1
				end
				for i = 0, nu - 1 do
					for j = 0, nv - 1 do
						local a, b, d, e = grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1]
						tri(a, b, d)
						tri(a, d, e)
					end
				end
			end
		end
	end
	local span = (bhi - blo) * 1e-5
	for _, e in { { blo, 1 }, { bhi, -1 } } do
		local n = tm:AddNormal(Vector3.yAxis)
		local a = tm:AddVertex(e[1])
		local b = tm:AddVertex(e[1] + Vector3.new(span.X * e[2], 0, 0))
		local d = tm:AddVertex(e[1] + Vector3.new(0, 0, span.Z * e[2]))
		local f = tm:AddTriangle(a, b, d)
		tm:SetFaceNormals(f, { n, n, n })
		tm:SetFaceUVs(f, { uvId, uvId, uvId })
		tm:SetFaceColors(f, { colId, colId, colId })
	end
	tm:RemoveUnused()
	local res, new
	for try = 1, 5 do
		res, new = AS:CreateAssetAsync(tm, Enum.AssetType.Mesh, { Name = "CarTrim", Description = "car trim", CreatorId = 33151111, CreatorType = Enum.AssetCreatorType.Group })
		if res == Enum.CreateAssetResult.Success then
			break
		end
		task.wait(3 * try)
	end
	if res == Enum.CreateAssetResult.Success then
		local size, cf = trim.Size, trim.CFrame
		trim:SetAttribute("MeshOldMark", start)
		local fresh = AS:CreateMeshPartAsync(Content.fromAssetId(new), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = trim.RenderFidelity })
		table.insert(said, string.format("box %.4f %.4f %.4f was %.4f %.4f %.4f", fresh.MeshSize.X, fresh.MeshSize.Y, fresh.MeshSize.Z, (bhi - blo).X, (bhi - blo).Y, (bhi - blo).Z))
		trim:ApplyMesh(fresh)
		trim.Size, trim.CFrame = size, cf
	end
	-- 3. the black panel under the paint pokes through at two spots beside the mark: those faces go
	for _, d in m:GetDescendants() do
		if d:IsA("MeshPart") and d.Name:sub(1, 14) == "Body_JambCover" and not d:FindFirstAncestor("Doors") and not d:GetAttribute("MeshPoke") then
			local em = AS:CreateEditableMeshAsync(d.MeshContent)
			local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
			for _, v in em:GetVertices() do
				local p = em:GetPosition(v)
				lo, hi = lo:Min(p), hi:Max(p)
			end
			local js, out = d.Size / (hi - lo), {}
			for _, f in em:GetFaces() do
				for _, v in em:GetFaceVertices(f) do
					local p = frame:PointToObjectSpace(d.CFrame * (em:GetPosition(v) * js))
					if math.abs(p.X) > 0.9 and p.Z > 0.36 and p.Z < 0.84 and p.Y > -0.16 and p.Y < 0.02 then
						local q = look(p)
						if q and math.abs(p.X) > math.abs(q.X) + 0.0005 then
							table.insert(out, f)
							break
						end
					end
				end
			end
			if #out > 0 then
				for _, f in out do
					em:RemoveFace(f)
				end
				local n, c, u = em:AddNormal(Vector3.yAxis), em:AddColor(Color3.new(1, 1, 1), 1), em:AddUV(Vector2.zero)
				local e = (hi - lo) * 1e-5
				for _, k in { { lo, 1 }, { hi, -1 } } do
					local f = em:AddTriangle(em:AddVertex(k[1]), em:AddVertex(k[1] + Vector3.new(e.X * k[2], 0, 0)), em:AddVertex(k[1] + Vector3.new(0, 0, e.Z * k[2])))
					em:SetFaceNormals(f, { n, n, n })
					em:SetFaceColors(f, { c, c, c })
					em:SetFaceUVs(f, { u, u, u })
				end
				em:RemoveUnused()
				local r, nid
				for try = 1, 5 do
					r, nid = AS:CreateAssetAsync(em, Enum.AssetType.Mesh, { Name = "CarJamb", Description = "car panel", CreatorId = 33151111, CreatorType = Enum.AssetCreatorType.Group })
					if r == Enum.CreateAssetResult.Success then
						break
					end
					task.wait(3 * try)
				end
				if r == Enum.CreateAssetResult.Success then
					local size, cf = d.Size, d.CFrame
					d:SetAttribute("MeshPoke", d.MeshId)
					d:ApplyMesh(AS:CreateMeshPartAsync(Content.fromAssetId(nid), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = d.RenderFidelity }))
					d.Size, d.CFrame = size, cf
				end
				table.insert(said, d.Name .. " poke " .. #out .. " " .. tostring(r) .. " " .. tostring(nid))
			end
			em:Destroy()
		end
	end
	for _, h in sheets do
		h.em:Destroy()
	end
	for k, n in hits do
		table.insert(said, k .. " " .. n)
	end
	tm:Destroy()
	return string.format("%s: out %d faces, pieces %s | in %d, missed %d | uv %s col %s | %s %s", name, gone, table.concat(said, " "), made, missed, tostring(uv), tostring(col), tostring(res), tostring(new))
end

-- "clean" = take the mark out and draw none (before tools/cars/PaintShade.luau, or the letters throw a brown shade into the paint)
return function(id, clean)
	local out = {}
	for _, n in { id, id .. "@doors" } do
		if game.ReplicatedStorage.CarModels:FindFirstChild(n) then
			local ok, s = pcall(one, n, id, clean)
			table.insert(out, tostring(s))
		end
	end
	return table.concat(out, "\n")
end
