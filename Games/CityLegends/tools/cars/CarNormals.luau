--!native
--!optimize 2
--[[
	CarNormals (24 Dec 2026, owner: "the gtr looks messed up (the mesh is something wrong)").

	A car's paint is a mirror: when a mesh's own normals are torn (thinned out or re-imported models) the gloss shows
	jagged, crumpled patches though the shape is right. This reads the REAL mesh in Studio, measures the tears, and
	writes the same mesh back with clean normals (area x angle weighted, edges sharper than CREASE stay sharp).
	Points, triangles, UVs and colours are not touched.

	    local CN = require(ServerStorage.ClaudeTools.CarNormals:Clone())
	    CN.measure(meshId)            -> { tris, tear, off }   tear = share of the area next to a torn edge, off = share
	                                     of the corners leaning > 20 degrees from the clean normal
	    CN.fix(meshId, name)          -> new mesh id (uploaded to the group), stats
	    CN.swap(part, newId)          -> puts it on a MeshPart (looks, size, attributes stay)
]]

local AssetService = game:GetService("AssetService")

local CN = {}
CN.CREASE = 40
CN.FLAT = 12 -- an edge flatter than this must not show a step in the light
CN.STEP = 7 -- degrees between the two sides' normals on such an edge = a tear
CN.GROUP = 33151111

local function open(id: string)
	return AssetService:CreateEditableMeshAsync(Content.fromUri(id))
end

-- the mesh as flat arrays + the clean normal of every corner
local function read(em: any, crease: number)
	local ids = em:GetFaces()
	local n = #ids
	local px, py, pz = {}, {}, {} -- by welded point
	local at: { [string]: number } = {}
	local vmap: { [number]: number } = {}
	local count = 0
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	local pos: { [number]: Vector3 } = {}
	for _, v in em:GetVertices() do
		local p = em:GetPosition(v)
		pos[v] = p
		lo, hi = lo:Min(p), hi:Max(p)
	end
	local q = 1 / math.max((hi - lo).Magnitude * 1e-5, 1e-9)
	for v, p in pos do
		local k = string.format("%d,%d,%d", math.round(p.X * q), math.round(p.Y * q), math.round(p.Z * q))
		local w = at[k]
		if not w then
			count += 1
			w = count
			at[k] = w
			px[w], py[w], pz[w] = p.X, p.Y, p.Z
		end
		vmap[v] = w :: number
	end
	local A, B, C = table.create(n, 0), table.create(n, 0), table.create(n, 0)
	local N = table.create(n, Vector3.zero) -- unit face normal
	local area = table.create(n, 0)
	local ang = table.create(n * 3, 0)
	for i, f in ids do
		local v = em:GetFaceVertices(f)
		local a, b, c = vmap[v[1]], vmap[v[2]], vmap[v[3]]
		A[i], B[i], C[i] = a, b, c
		local pa, pb, pc = pos[v[1]], pos[v[2]], pos[v[3]]
		local x = (pb - pa):Cross(pc - pa)
		local m = x.Magnitude
		area[i] = m
		N[i] = if m > 0 then x / m else Vector3.zero
		local function corner(o: Vector3, s: Vector3, t: Vector3)
			local u, w = s - o, t - o
			local d = u.Magnitude * w.Magnitude
			return if d > 0 then math.acos(math.clamp(u:Dot(w) / d, -1, 1)) else 0
		end
		ang[i * 3 - 2], ang[i * 3 - 1], ang[i * 3] = corner(pa, pb, pc), corner(pb, pc, pa), corner(pc, pa, pb)
	end
	-- faces by edge
	local edge: { [number]: { number } } = {}
	local big = count + 1
	local function key(a: number, b: number)
		return if a < b then a * big + b else b * big + a
	end
	for i = 1, n do
		if area[i] > 0 and A[i] ~= B[i] and B[i] ~= C[i] and A[i] ~= C[i] then
			for s = 1, 3 do
				local a = if s == 1 then A[i] elseif s == 2 then B[i] else C[i]
				local b = if s == 1 then B[i] elseif s == 2 then C[i] else A[i]
				local k = key(a, b)
				local l = edge[k]
				if l then
					table.insert(l, i)
				else
					edge[k] = { i }
				end
			end
		end
	end
	-- corners joined over smooth edges (union-find on corner numbers)
	local up = table.create(n * 3, 0)
	for i = 1, n * 3 do
		up[i] = i
	end
	local function root(i: number): number
		while up[i] ~= i do
			up[i] = up[up[i]]
			i = up[i]
		end
		return i
	end
	local function cornerOf(f: number, w: number): number
		return if A[f] == w then f * 3 - 2 elseif B[f] == w then f * 3 - 1 else f * 3
	end
	local soft = math.cos(math.rad(crease))
	for k, l in edge do
		if #l >= 2 then
			local a = k // big
			local b = k % big
			for i = 1, #l - 1 do
				for j = i + 1, #l do
					local f, g = l[i], l[j]
					if N[f]:Dot(N[g]) > soft then
						up[root(cornerOf(f, a))] = root(cornerOf(g, a))
						up[root(cornerOf(f, b))] = root(cornerOf(g, b))
					end
				end
			end
		end
	end
	local sum: { [number]: Vector3 } = {}
	for i = 1, n do
		for s = 0, 2 do
			local c = i * 3 - s
			local r = root(c)
			sum[r] = (sum[r] or Vector3.zero) + N[i] * (area[i] * ang[c])
		end
	end
	for r, v in sum do
		sum[r] = if v.Magnitude > 0 then v.Unit else Vector3.zero
	end
	return {
		ids = ids, n = n, A = A, B = B, C = C, N = N, area = area, edge = edge, big = big,
		root = root, clean = sum, cornerOf = cornerOf,
	}
end

local function own(em: any, m: any)
	local o = table.create(m.n * 3, Vector3.zero)
	local get: { [number]: Vector3 } = {}
	for i, f in m.ids do
		local ns = em:GetFaceNormals(f)
		for s = 1, 3 do
			local id = ns[s]
			local v = get[id]
			if not v then
				v = em:GetNormal(id) or Vector3.zero
				get[id] = v
			end
			o[i * 3 - 3 + s] = v
		end
	end
	return o
end

-- how torn is a normal field (own, or the clean one as a check on the check)
local function tears(m: any, normalOf: (number) -> Vector3)
	local flat, step = math.cos(math.rad(CN.FLAT)), math.cos(math.rad(CN.STEP))
	local torn = table.create(m.n, false)
	for k, l in m.edge do
		if #l >= 2 then
			local a, b = k // m.big, k % m.big
			for i = 1, #l - 1 do
				for j = i + 1, #l do
					local f, g = l[i], l[j]
					if m.N[f]:Dot(m.N[g]) > flat then
						if normalOf(m.cornerOf(f, a)):Dot(normalOf(m.cornerOf(g, a))) < step or normalOf(m.cornerOf(f, b)):Dot(normalOf(m.cornerOf(g, b))) < step then
							torn[f], torn[g] = true, true
						end
					end
				end
			end
		end
	end
	local all, bad = 0, 0
	for i = 1, m.n do
		all += m.area[i]
		if torn[i] then
			bad += m.area[i]
		end
	end
	return bad / math.max(all, 1e-12)
end

local function offShare(m: any, o: { Vector3 }, deg: number)
	local lim = math.cos(math.rad(deg))
	local all, bad = 0, 0
	for i = 1, m.n do
		for s = 0, 2 do
			local c = i * 3 - s
			local v = m.clean[m.root(c)]
			all += m.area[i]
			if v:Dot(o[c]) < lim then
				bad += m.area[i]
			end
		end
	end
	return bad / math.max(all, 1e-12)
end

function CN.measure(id: string, crease: number?)
	local em = open(id)
	local m = read(em, crease or CN.CREASE)
	local o = own(em, m)
	local r = {
		tris = m.n,
		tear = tears(m, function(c)
			return o[c]
		end),
		off = offShare(m, o, 20),
		off10 = offShare(m, o, 10),
		after = tears(m, function(c)
			return m.clean[m.root(c)]
		end),
	}
	local many, twin = 0, 0
	local seen = {}
	for _, l in m.edge do
		if #l > 2 then
			many += 1
		end
	end
	for i = 1, m.n do
		local a, b, c = m.A[i], m.B[i], m.C[i]
		local x, z = math.min(a, b, c), math.max(a, b, c)
		local k = string.format("%d,%d,%d", x, a + b + c - x - z, z)
		if seen[k] then
			twin += 1
		end
		seen[k] = true
	end
	r.many, r.twin = many, twin
	em:Destroy()
	return r
end

-- the same triangle twice on one spot (the copy faces the other way, or not): one flickers through the other, and a
-- DoubleSided part draws both sides of the one that stays. Keeps the one facing away from the part's middle.
function CN.dropTwins(em: any): number
	local at: { [string]: number } = {}
	local vmap: { [number]: number } = {}
	local pos: { [number]: Vector3 } = {}
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, v in em:GetVertices() do
		local p = em:GetPosition(v)
		pos[v] = p
		lo, hi = lo:Min(p), hi:Max(p)
	end
	local q = 1 / math.max((hi - lo).Magnitude * 1e-5, 1e-9)
	local mid = (lo + hi) / 2
	local count = 0
	for v, p in pos do
		local k = string.format("%d,%d,%d", math.round(p.X * q), math.round(p.Y * q), math.round(p.Z * q))
		if not at[k] then
			count += 1
			at[k] = count
		end
		vmap[v] = at[k]
	end
	local seen: { [string]: any } = {}
	local gone = 0
	for _, f in em:GetFaces() do
		local v = em:GetFaceVertices(f)
		local a, b, c = vmap[v[1]], vmap[v[2]], vmap[v[3]]
		local x, z = math.min(a, b, c), math.max(a, b, c)
		local k = string.format("%d,%d,%d", x, a + b + c - x - z, z)
		local pa, pb, pc = pos[v[1]], pos[v[2]], pos[v[3]]
		local out = (pb - pa):Cross(pc - pa):Dot((pa + pb + pc) / 3 - mid)
		local o = seen[k]
		if o then
			gone += 1
			if out > o[2] then
				em:RemoveFace(o[1])
				seen[k] = { f, out }
			else
				em:RemoveFace(f)
			end
		else
			seen[k] = { f, out }
		end
	end
	return gone
end

-- edit(em): an extra change of the shape before the normals are made (R34Debadge)
function CN.fix(id: string, name: string, crease: number?, edit: ((any) -> ())?): (string?, any)
	local em = open(id)
	CN.dropTwins(em)
	if edit then
		edit(em)
	end
	local m = read(em, crease or CN.CREASE)
	local made: { [number]: number } = {}
	for i, f in m.ids do
		if m.area[i] > 0 then
			local t = { 0, 0, 0 }
			local ok = true
			for s = 1, 3 do
				local r = m.root(i * 3 - 3 + s)
				local v = m.clean[r]
				if v == Vector3.zero then
					ok = false
					break
				end
				local nid = made[r]
				if not nid then
					nid = em:AddNormal(v)
					made[r] = nid
				end
				t[s] = nid
			end
			if ok then
				em:SetFaceNormals(f, t)
			end
		end
	end
	em:RemoveUnused()
	local tris = #em:GetFaces()
	assert(tris == m.n, "triangles changed")
	local ok, res, new
	for try = 1, 5 do
		ok, res, new = pcall(function()
			return AssetService:CreateAssetAsync(em, Enum.AssetType.Mesh, {
				Name = name, Description = "car mesh, clean normals", CreatorId = CN.GROUP, CreatorType = Enum.AssetCreatorType.Group,
			})
		end)
		if ok and res == Enum.CreateAssetResult.Success then
			break
		end
		task.wait(4 * try)
	end
	em:Destroy()
	if not ok or res ~= Enum.CreateAssetResult.Success then
		return nil, tostring(res) .. " " .. tostring(new)
	end
	return "rbxassetid://" .. tostring(new), m.n
end

function CN.swap(part: MeshPart, newId: string)
	local size, ds, rf, cf = part.Size, part.DoubleSided, part.RenderFidelity, part.CollisionFidelity
	local src = AssetService:CreateMeshPartAsync(Content.fromUri(newId), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = rf })
	part:ApplyMesh(src)
	src:Destroy()
	part.Size = size
	part.DoubleSided = ds
	if part.CollisionFidelity ~= cf then
		part.CollisionFidelity = cf
	end
end

return CN
