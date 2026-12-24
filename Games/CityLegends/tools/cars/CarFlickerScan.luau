--[[
	CarFlickerScan (Studio, Edit; 24 Dec 2026, owner: "most of the cars in game rn is bugged ... the gtr lights ... are
	glitching and lamborghini body is flickering/overlapping").

	Finds faces of a car model that lie in the same place, so the graphics card can't decide which one to draw:
	  own    a part's own mesh holds the same triangle twice (a sheet with an outside and an inside face): with
	         DoubleSided on, both are drawn from both sides
	  pairs  two parts whose triangles lie in one plane (closer than NEAR) and overlap
	Reads the real meshes (EditableMesh), changes nothing.

	local S = loadstring(...)()   S.car(model) -> { own = { {part, share} }, pairs = { {a, b, area, gap} }, tris, failed }
]]
local AssetService = game:GetService("AssetService")

local S = {}
S.NEAR = 0.012 -- studs between the two faces
S.CELL = 0.35

local cache: { [string]: any } = {}

-- a mesh -> { v = {Vector3}, f = { {i, j, k} } } in the mesh's own units
function S.mesh(id: string)
	local c = cache[id]
	if c ~= nil then
		return c or nil
	end
	local ok, em = pcall(function()
		return AssetService:CreateEditableMeshAsync(Content.fromUri(id))
	end)
	if not ok or not em then
		cache[id] = false
		return nil
	end
	local pos, idx, n = {}, {}, 0
	local faces = {}
	for _, f in em:GetFaces() do
		local t = {}
		for k, v in em:GetFaceVertices(f) do
			local i = idx[v]
			if not i then
				n += 1
				i = n
				idx[v] = i
				pos[i] = em:GetPosition(v)
			end
			t[k] = i
		end
		if #t == 3 then
			table.insert(faces, t)
		end
	end
	em:Destroy()
	c = { v = pos, f = faces }
	cache[id] = c
	return c
end

local function key(v: Vector3): string
	return math.round(v.X * 250) .. "," .. math.round(v.Y * 250) .. "," .. math.round(v.Z * 250)
end

type Tri = { a: Vector3, b: Vector3, c: Vector3, n: Vector3, m: Vector3, area: number, p: number }

function S.tris(p: MeshPart, k: number, base: CFrame): { Tri }?
	local m = S.mesh(p.MeshId)
	if not m then
		return nil
	end
	local ms = p.MeshSize
	local s = Vector3.new(p.Size.X / math.max(ms.X, 1e-6), p.Size.Y / math.max(ms.Y, 1e-6), p.Size.Z / math.max(ms.Z, 1e-6))
	local cf = base:ToObjectSpace(p.CFrame)
	local W = table.create(#m.v)
	for i, v in m.v do
		W[i] = cf * (v * s)
	end
	local out = table.create(#m.f)
	for _, f in m.f do
		local a, b, c = W[f[1]], W[f[2]], W[f[3]]
		local n = (b - a):Cross(c - a)
		local l = n.Magnitude
		if l > 1e-7 then
			table.insert(out, { a = a, b = b, c = c, n = n / l, m = (a + b + c) / 3, area = l / 2, p = k })
		end
	end
	return out
end

local function inside(t: Tri, q: Vector3): boolean
	local n = t.n
	return (t.b - t.a):Cross(q - t.a):Dot(n) >= 0 and (t.c - t.b):Cross(q - t.b):Dot(n) >= 0 and (t.a - t.c):Cross(q - t.c):Dot(n) >= 0
end

-- shown(p): is this part drawn in the game?
function S.car(model: Instance, shown: ((BasePart) -> boolean)?)
	local parts, all, failed, own, count = {}, {}, {}, {}, 0
	local pivot = if model:IsA("Model") then (model :: Model):GetPivot() else CFrame.new()
	for _, d in model:GetDescendants() do
		if d:IsA("MeshPart") and (if shown then shown(d) else d.Transparency < 0.98 or d.Name:sub(1, 7) == "LampFx_") then
			table.insert(parts, d)
		end
	end
	local t0 = os.clock()
	for k, p in parts do
		local ts = S.tris(p, k, pivot)
		if not ts then
			table.insert(failed, p.Name)
			continue
		end
		count += #ts
		local seen, twice, tot = {}, 0, 0
		for _, t in ts do
			local q = { key(t.a), key(t.b), key(t.c) }
			table.sort(q)
			local h = table.concat(q, ";")
			tot += t.area
			local o = seen[h]
			if o then
				twice += t.area * 2
				seen[h] = nil
			else
				seen[h] = t
				table.insert(all, t)
			end
		end
		if twice > 0.01 * tot then
			table.insert(own, { part = p, share = twice / tot, area = twice })
		end
		if os.clock() - t0 > 0.25 then
			task.wait()
			t0 = os.clock()
		end
	end
	-- planes of different parts: a grid over triangle middles, every triangle put in each cell its box touches
	local grid: { [Vector3]: { Tri } } = {}
	local C = S.CELL
	for i, t in all do
		local lo, hi = t.a:Min(t.b):Min(t.c) - Vector3.one * S.NEAR, t.a:Max(t.b):Max(t.c) + Vector3.one * S.NEAR
		local a, b = (lo / C):Floor(), (hi / C):Floor()
		if (b.X - a.X + 1) * (b.Y - a.Y + 1) * (b.Z - a.Z + 1) < 4000 then
			for x = a.X, b.X do
				for y = a.Y, b.Y do
					for z = a.Z, b.Z do
						local g = Vector3.new(x, y, z)
						local l = grid[g]
						if l then
							table.insert(l, t)
						else
							grid[g] = { t }
						end
					end
				end
			end
		end
		if i % 2000 == 0 and os.clock() - t0 > 0.25 then
			task.wait()
			t0 = os.clock()
		end
	end
	local pair: { [number]: { area: number, gap: number } } = {}
	local N = #parts + 1
	for i, t in all do
		local l = grid[(t.m / C):Floor()]
		if l then
			for _, o in l do
				if o.p ~= t.p and math.abs(o.n:Dot(t.n)) > 0.996 then
					local d = math.abs((t.m - o.a):Dot(o.n))
					if d < S.NEAR and inside(o, t.m) then
						local h = math.min(t.p, o.p) * N + math.max(t.p, o.p)
						local r = pair[h]
						if not r then
							r = { area = 0, gap = 0 }
							pair[h] = r
						end
						r.area += t.area
						r.gap += d * t.area
						break
					end
				end
			end
		end
		if i % 500 == 0 and os.clock() - t0 > 0.25 then
			task.wait()
			t0 = os.clock()
		end
	end
	local pairs_ = {}
	for h, r in pair do
		table.insert(pairs_, { a = parts[h // N], b = parts[h % N], area = r.area, gap = r.gap / r.area })
	end
	table.sort(pairs_, function(x, y)
		return x.area > y.area
	end)
	table.sort(own, function(x, y)
		return x.area > y.area
	end)
	return { own = own, pairs = pairs_, tris = count, failed = failed, parts = #parts }
end

return S
