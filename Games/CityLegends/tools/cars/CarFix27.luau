--!nocheck
--[[
	CarFix27 (Studio, Edit; 27 Dec 2026): repairs of many cars in one go. The repairs are data, one file per car: tools/cars/carfix/<id>.json
	Format, preview and check without Studio: tools/cars/carfix/README.md

	    PC:      python tools/cars/carfix.py pack          -> build/CarFixData.luau, a script that returns the text of all good cars
	    Studio:  _G.CF = loadstring(source of this file)()  (or the tool pack's way), then
	    _G.CF.load(text)               the text of the pack
	    _G.CF.check({ "bentz_gls" })   counts only: changes and uploads nothing; then _G.CF.say()
	    _G.CF.run({ "bentz_gls" })     cuts, uploads (group), puts everything on <id>@doors and <id>; _G.CF.say()
	    _G.CF.undo({ "bentz_gls" })    everything as it was
	No list = every car in the pack. Each call starts threads and returns at once; say() gives true when all is done. CF.left = cars to go,
	CF.log = one line per car, CF.failed = what did not work.

	A row that doesn't fit is said and leaves its part as it was; the others go on. Run again: only rows that are not in yet are done.
	Old values stand in attributes: ColorFix27, TexFix27, TintFix27, LookFix27 (looks), MeshFix27 (old mesh), MineFix27 (our mesh),
	PieceFix27 (a part made here); RowsFix27 on the model = the rows that are in.
	CutMoves: its cuts may be there before. Cut something with it afterwards = undo that first, then this.
]]
local AS = game:GetService("AssetService")
local Http = game:GetService("HttpService")
local CF = { GROUP = 33151111, DATA = nil, IDS = {}, log = {}, failed = {}, left = 0, total = 0, what = "nothing yet" }
local V = Vector3.new

local function note(s) table.insert(CF.log, s) end
local function fail(s) table.insert(CF.failed, s) end
local function models() return game.ReplicatedStorage:FindFirstChild("CarModels") or game.ServerStorage:FindFirstChild("CarModels", true) end
local function rgb(t) return Color3.fromRGB(t[1], t[2], t[3]) end
local function uri(id) return "rbxassetid://" .. tostring(id) end

function CF.load(text)
	local d = Http:JSONDecode(text)
	CF.DATA, CF.IDS = d.cars, d.ids or {}
	local n = 0
	for _ in CF.DATA do n += 1 end
	return n .. " cars"
end

---------------------------------------------------------------- looks
local WHITE, SMOOTH, DULL, MID = 80706608384906, 80957038981509, 86359437843421, 85527799959709 -- plain pictures: 255, 12, 143, 199
local LOOK = {
	suede = { variant = "CL_CabinSuede", colour = { 32, 32, 33 } },
	leather = { variant = "CL_CabinLeather", colour = { 49, 50, 52 } },
	hard = { variant = "CL_CabinHard", colour = { 25, 25, 27 } },
	carpet = { variant = "CL_CabinCarpet", colour = { 32, 32, 33 } },
	metal = { variant = "CL_CabinMetal", colour = { 101, 102, 104 } },
	carbon = { variant = "CL_CabinCarbon", colour = { 38, 38, 40 } },
	piano = { variant = "CL_CabinPiano", colour = { 9, 9, 10 } },
	rubber = { variant = "CL_CabinHard", colour = { 20, 20, 22 } },
	gloss = { variant = "CL_GlassGloss", colour = { 12, 12, 13 } },
	gloss_black = { variant = "CL_GlassGloss", colour = { 12, 12, 13 } },
	satin_black = { variant = "", colour = { 26, 26, 28 } },
	chrome = { variant = "", colour = { 200, 202, 205 }, rough = SMOOTH },
	alu = { variant = "", colour = { 150, 152, 156 }, rough = DULL },
	paint = { variant = "CL_PaintGloss", name = "Body_Paint" },
	-- (the game itself gives these their glass by their name, client/CarFinish; the same numbers here)
	lens_clear = { variant = "CL_GlassGloss", colour = { 14, 16, 20 }, see = 0.72, name = "SeeThrough_Lens_Clear" },
	lens_red = { variant = "CL_GlassGloss", colour = { 150, 12, 14 }, see = 0.32, name = "SeeThrough_Lens_Red" },
	lens_orange = { variant = "CL_GlassGloss", colour = { 226, 110, 18 }, see = 0.4, name = "SeeThrough_Lens_Orange" },
	glass = { variant = "CL_GlassGloss", colour = { 6, 8, 9 }, see = 0.5, name = "SeeThrough_Window" },
}
local MAPS = { color = "ColorMap", normal = "NormalMap", rough = "RoughnessMap", metal = "MetalnessMap" }
local KIND = { colour = "ColorMap", normal = "NormalMap", roughness = "RoughnessMap", metalness = "MetalnessMap" }

local function isPaint(n) return n:sub(1, 10) == "Body_Paint" or n:sub(1, 16) == "Body_A_CAR_PAINT" or n:sub(1, 15) == "Body_MAIN_PAINT" end
-- a name that makes the game treat the part in its own way: paint, glass, lamps
local function special(n)
	local low = n:lower()
	for _, w in { "paint", "seethrough", "glass", "window", "lens", "lamp", "light" } do
		if low:find(w, 1, true) then return true end
	end
	return false
end

local function keep(p)
	if p:GetAttribute("LookFix27") or p:GetAttribute("PieceFix27") then return end -- (the first notes stay; a piece of ours goes away at undo)
	local old = { n = p.Name, m = p.Material.Name, v = p.MaterialVariant, t = p.Transparency, r = p.Reflectance }
	local s = p:FindFirstChildOfClass("SurfaceAppearance")
	if s then
		old.sa = { name = s.Name, alpha = s.AlphaMode.Name, at = s:GetAttributes() }
		for k, prop in MAPS do old.sa[k] = s[prop] end
		p:SetAttribute("TintFix27", s.Color)
	end
	p:SetAttribute("ColorFix27", p.Color)
	p:SetAttribute("TexFix27", p.TextureID)
	p:SetAttribute("LookFix27", Http:JSONEncode(old))
end

local function clear(p)
	for _, c in p:GetChildren() do
		if c:IsA("SurfaceAppearance") then c:Destroy() end
	end
end

local function lookBack(p)
	local text = p:GetAttribute("LookFix27")
	if not text then return false end
	local old = Http:JSONDecode(text)
	clear(p)
	p.Name = old.n
	p.Color, p.TextureID = p:GetAttribute("ColorFix27"), p:GetAttribute("TexFix27")
	p.Material, p.MaterialVariant = Enum.Material[old.m], old.v
	p.Transparency, p.Reflectance = old.t, old.r
	if old.sa then
		local s = Instance.new("SurfaceAppearance")
		s.Name, s.AlphaMode, s.Color = old.sa.name, Enum.AlphaMode[old.sa.alpha], p:GetAttribute("TintFix27")
		for k, prop in MAPS do s[prop] = old.sa[k] end
		for k, v in old.sa.at or {} do s:SetAttribute(k, v) end
		s.Parent = p
	end
	for _, a in { "LookFix27", "ColorFix27", "TexFix27", "TintFix27" } do p:SetAttribute(a, nil) end
	return true
end

-- the part's pictures as a SurfaceAppearance (made from its TextureID if there is none), its roughness never empty
local function pictures(p)
	local s = p:FindFirstChildOfClass("SurfaceAppearance")
	if not s then
		s = Instance.new("SurfaceAppearance")
		s.Name = "Fix27"
		s.ColorMap = p.TextureID
		s.RoughnessMap = uri(MID)
		s.Parent = p
	end
	return s
end

-- one row's look on one part. nr = what its new name ends in, if it needs one
local function place(p, row, nr, paint)
	keep(p)
	local l = LOOK[row.look or "keep"]
	if l then
		local c = row.colour or l.colour or paint
		clear(p)
		p.TextureID = ""
		p.Material, p.MaterialVariant, p.Reflectance = Enum.Material.SmoothPlastic, l.variant, 0
		p.Color = rgb(c)
		if l.rough then
			local s = Instance.new("SurfaceAppearance")
			s.Name = "Fix27"
			s.ColorMap, s.MetalnessMap, s.RoughnessMap = uri(WHITE), uri(WHITE), uri(l.rough)
			s.Color = rgb(c)
			s.Parent = p
		end
		if l.see then p.Transparency = l.see end
		if l.name then
			if p.Name:sub(1, #l.name) ~= l.name then p.Name = l.name .. "_Fix" .. nr end
		elseif special(p.Name) then
			p.Name = "Body_Trim_Fix" .. nr -- (as Body_Paint, glass or a lamp the game would put its own look on it)
		end
	else
		if row.colour then p.Color = rgb(row.colour) end
		if row.tint or row.roughId then
			local s = pictures(p)
			if row.tint then s.Color = Color3.new(s.Color.R * row.tint[1] / 255, s.Color.G * row.tint[2] / 255, s.Color.B * row.tint[3] / 255) end
			if row.roughId then s.RoughnessMap = uri(row.roughId) end
		end
	end
	if row.transparency then p.Transparency = row.transparency end
	if row.hide then p.Transparency = 1 end
end

---------------------------------------------------------------- where the car is (as in CutMoves)
local function boxIn(to, p)
	local cf = to * p.CFrame
	local r, u, l, h = cf.RightVector, cf.UpVector, cf.LookVector, p.Size / 2
	local e = V(math.abs(r.X) * h.X + math.abs(u.X) * h.Y + math.abs(l.X) * h.Z, math.abs(r.Y) * h.X + math.abs(u.Y) * h.Y + math.abs(l.Y) * h.Z, math.abs(r.Z) * h.X + math.abs(u.Z) * h.Y + math.abs(l.Z) * h.Z)
	return cf.Position - e, cf.Position + e
end

-- the turn, the middle and the scale that put the parts of the list where the list says they are. refs: { name, middle, size }
local function frameOf(model, refs)
	local by = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			by[d.Name] = by[d.Name] or {}
			table.insert(by[d.Name], d)
		end
	end
	local best, bestN, bestOff, pairs_ = nil, 0, math.huge, nil
	for yaw = 0, 3 do
		local turn = CFrame.Angles(0, yaw * math.pi / 2, 0)
		local put = {}
		for i, r in refs do
			for _, d in by[r[1]] or {} do
				local lo, hi = boxIn(turn, d)
				table.insert(put, { i = i, at = V(r[2][1], r[2][2], r[2][3]), want = V(r[3][1], r[3][2], r[3][3]), mid = (lo + hi) / 2, size = hi - lo })
			end
		end
		for _, a in put do
			if a.want.Z < 0.5 then continue end
			local s = a.want.Z / a.size.Z
			local move = a.at - a.mid * s
			local n, off, seen = 0, 0, {} -- (seen: the closest part for every line of the list)
			for _, b in put do
				local d, e = (b.mid * s + move - b.at).Magnitude, (b.size * s - b.want).Magnitude
				if d < 0.05 and e < 0.06 and (not seen[b.i] or d + e < seen[b.i].far) then
					if seen[b.i] then off -= seen[b.i].far else n += 1 end
					seen[b.i] = { far = d + e, b = b }
					off += d + e
				end
			end
			if n > bestN or n == bestN and off < bestOff then best, bestN, bestOff, pairs_ = { turn = turn, s = s, move = move }, n, off, seen end
		end
	end
	if best then -- one part alone can sit a few hundredths off: scale and place from all that fit (28 Dec: tight boxes missed their faces)
		local up, down, sum = 0, 0, V(0, 0, 0)
		for _, x in pairs_ do
			local w, z = x.b.want, x.b.size
			up += w.X * z.X + w.Y * z.Y + w.Z * z.Z
			down += z.X * z.X + z.Y * z.Y + z.Z * z.Z
		end
		best.s = up / down
		for _, x in pairs_ do sum += x.b.at - x.b.mid * best.s end
		best.move = sum / bestN
	end
	return best, bestN
end
local function toCar(f, world) return f.turn * world * f.s + f.move end -- a point

---------------------------------------------------------------- meshes and their loose pieces (as in CutMoves)
local function mesh(cache, f, p)
	local m = cache[p]
	if m then return m end
	local em = AS:CreateEditableMeshAsync(p.MeshContent)
	local lo, hi = V(1, 1, 1) * math.huge, V(1, 1, 1) * -math.huge
	local vs = em:GetVertices()
	for _, v in vs do
		local q = em:GetPosition(v)
		lo, hi = lo:Min(q), hi:Max(q)
	end
	local size, mid = hi - lo, (lo + hi) / 2
	local k = V(p.Size.X / math.max(size.X, 1e-6), p.Size.Y / math.max(size.Y, 1e-6), p.Size.Z / math.max(size.Z, 1e-6))
	m = { em = em, lo = lo, hi = hi, mid = mid, k = k, part = p, islands = {}, used = {} }
	local at, root, pos = {}, {}, {}
	local function find(a)
		while root[a] ~= a do
			root[a] = root[root[a]]
			a = root[a]
		end
		return a
	end
	for i, v in vs do
		local c = toCar(f, p.CFrame * ((em:GetPosition(v) - mid) * k))
		local key = string.format("%.0f %.0f %.0f", c.X * 1500, c.Y * 1500, c.Z * 1500) -- (points at the same place are one point)
		at[key] = at[key] or v
		pos[v], root[v] = c, at[key]
		if i % 6000 == 0 then task.wait() end
	end
	m.pos, m.faces = pos, em:GetFaces()
	for i, fc in m.faces do
		local t = em:GetFaceVertices(fc)
		local a, b, c = find(t[1]), find(t[2]), find(t[3])
		root[b] = a
		root[find(c)] = a
		if i % 6000 == 0 then task.wait() end
	end
	local of = {}
	for i, fc in m.faces do
		local t = em:GetFaceVertices(fc)
		local r = find(t[1])
		local is = of[r]
		if not is then
			is = { lo = V(1, 1, 1) * math.huge, hi = V(1, 1, 1) * -math.huge, faces = {} }
			of[r] = is
			table.insert(m.islands, is)
		end
		for _, v in t do is.lo, is.hi = is.lo:Min(pos[v]), is.hi:Max(pos[v]) end
		table.insert(is.faces, fc)
		if i % 6000 == 0 then task.wait() end
	end
	cache[p] = m
	return m
end

local EDGE = 0.012 -- (as in carfix.py)
local function inside(lo, hi, b)
	return lo.X > b[1] - EDGE and lo.Y > b[2] - EDGE and lo.Z > b[3] - EDGE and hi.X < b[4] + EDGE and hi.Y < b[5] + EDGE and hi.Z < b[6] + EDGE
end

-- a row's faces in its part: a face goes to the first box that has it. nil and why if a count is wrong (then nothing is taken)
local function facesOf(m, row)
	local list = {}
	for _, b in row.boxes do
		local slack = if row.about then 0.3 * b[7] + 2 else math.max(2, 0.05 * b[7])
		local n, mine
		-- (Studio's mesh can stand a hair wider than the offline copy: a wider edge is tried while the count does not fit)
		for _, more in { 0, 0.03, 0.06 } do
			n, mine = 0, {}
			local wide = { b[1] - more, b[2] - more, b[3] - more, b[4] + more, b[5] + more, b[6] + more }
			local function take(fc)
				if m.used[fc] then return end
				m.used[fc] = true
				n += 1
				table.insert(mine, fc)
			end
			if row.single then
				for _, fc in m.faces do
					local lo, hi = V(1, 1, 1) * math.huge, V(1, 1, 1) * -math.huge
					for _, v in m.em:GetFaceVertices(fc) do lo, hi = lo:Min(m.pos[v]), hi:Max(m.pos[v]) end
					if inside(lo, hi, wide) then take(fc) end
				end
			else
				for _, is in m.islands do
					if inside(is.lo, is.hi, wide) then
						for _, fc in is.faces do take(fc) end
					end
				end
			end
			if n > 0 and math.abs(n - b[7]) <= slack then break end
			for _, fc in mine do m.used[fc] = nil end
			if row.single then break end
		end
		if n == 0 or math.abs(n - b[7]) > slack then
			for _, fc in list do m.used[fc] = nil end
			return nil, string.format("%d faces, not %d, in box %.2f %.2f %.2f", n, b[7], b[1], b[2], b[3])
		end
		for _, fc in mine do table.insert(list, fc) end
	end
	if row.mode == "smooth" then
		for _, fc in list do m.used[fc] = nil end -- (new shading takes no faces away from later rows)
	end
	return list
end

-- new shading for these faces: each corner gets the mean direction of the faces that meet there and stand less than `angle` degrees off its own (as smoothed() in carfix.py)
local function smooth(m, faces, angle)
	local em, at, lim = m.em, {}, math.cos(math.rad(angle))
	local function key(v)
		local c = m.pos[v]
		return string.format("%.0f %.0f %.0f", c.X * 1500, c.Y * 1500, c.Z * 1500)
	end
	for _, fc in faces do
		for _, v in em:GetFaceVertices(fc) do at[key(v)] = {} end
	end
	local flat = {}
	for i, fc in m.faces do
		local t, p, near = em:GetFaceVertices(fc), {}, {}
		for j, v in t do
			p[j], near[j] = em:GetPosition(v), at[key(v)] or false
		end
		if near[1] or near[2] or near[3] then
			local n = (p[2] - p[1]):Cross(p[3] - p[1])
			n = if n.Magnitude > 1e-12 then n.Unit else V(0, 0, 0)
			flat[fc] = n
			for j = 1, 3 do
				if near[j] then
					local a, b = p[j % 3 + 1] - p[j], p[(j + 1) % 3 + 1] - p[j]
					local wide = if a.Magnitude * b.Magnitude > 1e-12 then math.acos(math.clamp(a:Dot(b) / (a.Magnitude * b.Magnitude), -1, 1)) else 0
					table.insert(near[j], { n, wide })
				end
			end
		end
		if i % 3000 == 0 then task.wait() end
	end
	for i, fc in faces do
		local own, ids = flat[fc], {}
		for j, v in em:GetFaceVertices(fc) do
			local sum = V(0, 0, 0)
			for _, e in at[key(v)] do
				if e[1]:Dot(own) > lim then sum += e[1] * e[2] end
			end
			ids[j] = em:AddNormal(if sum.Magnitude > 1e-9 then sum.Unit else own)
		end
		em:SetFaceNormals(fc, ids)
		if i % 1000 == 0 then task.wait() end
	end
end

-- the given faces as a mesh of their own round its own middle
local function pieceOf(m, faces)
	local new, em = AS:CreateEditableMesh(), m.em
	local vs, ns, us, cs = {}, {}, {}, {}
	local lo, hi = V(1, 1, 1) * math.huge, V(1, 1, 1) * -math.huge
	for i, fc in faces do
		local t, nn, uu, cc = em:GetFaceVertices(fc), em:GetFaceNormals(fc), em:GetFaceUVs(fc), em:GetFaceColors(fc)
		local ids, a, b, c = {}, {}, {}, {}
		for j, v in t do
			if not vs[v] then
				local q = (em:GetPosition(v) - m.mid) * m.k
				lo, hi = lo:Min(q), hi:Max(q)
				vs[v] = new:AddVertex(q)
			end
			ids[j] = vs[v]
			if nn[j] then
				ns[nn[j]] = ns[nn[j]] or new:AddNormal(em:GetNormal(nn[j]))
				a[j] = ns[nn[j]]
			end
			if uu[j] then
				us[uu[j]] = us[uu[j]] or new:AddUV(em:GetUV(uu[j]))
				b[j] = us[uu[j]]
			end
			if cc[j] then
				cs[cc[j]] = cs[cc[j]] or new:AddColor(em:GetColor(cc[j]), em:GetColorAlpha(cc[j]))
				c[j] = cs[cc[j]]
			end
		end
		local made = new:AddTriangle(ids[1], ids[2], ids[3])
		if #a == 3 then new:SetFaceNormals(made, a) end
		if #b == 3 then new:SetFaceUVs(made, b) end
		if #c == 3 then new:SetFaceColors(made, c) end
		if i % 3000 == 0 then task.wait() end
	end
	new:RemoveUnused()
	local mid = (lo + hi) / 2
	for _, v in new:GetVertices() do new:SetPosition(v, new:GetPosition(v) - mid) end
	return new, mid, (hi - lo):Max(V(0.001, 0.001, 0.001))
end

local function upload(em, name)
	local why
	for try = 1, 4 do
		local ok, res, id = pcall(function()
			return AS:CreateAssetAsync(em, Enum.AssetType.Mesh, { Name = name, Description = "car part", CreatorId = CF.GROUP, CreatorType = Enum.AssetCreatorType.Group })
		end)
		if ok and res == Enum.CreateAssetResult.Success then return id end
		why = tostring(res)
		task.wait(2 * try)
	end
	error("upload: " .. why)
end
-- everything that waits happens in these two; wear() itself never waits, so a car is never half dressed
local function loaded(content, collision, render)
	return AS:CreateMeshPartAsync(content, { CollisionFidelity = collision, RenderFidelity = render })
end
local function wear(p, part)
	local size, cf, tex = p.Size, p.CFrame, p.TextureID
	p:ApplyMesh(part)
	p.Size, p.CFrame, p.TextureID = size, cf, tex
end

---------------------------------------------------------------- one car
local function partsOf(model, f)
	local list = {}
	for _, p in model:GetDescendants() do
		if p:IsA("MeshPart") and not p:GetAttribute("PieceFix27") then
			local lo, hi = boxIn(f.turn, p)
			local s = p:FindFirstChildOfClass("SurfaceAppearance")
			local c = p.Color
			-- how it looks today: a piece CutMoves cut out of a part looks like that part and gets the same new look
			local sign = string.format("%s|%.3f %.3f %.3f|%s|%s|%s", p.Name, c.R, c.G, c.B, p.MaterialVariant, p.TextureID, if s then s.ColorMap else "")
			-- (a part we already renamed is still found by its old name)
			local text = p:GetAttribute("LookFix27")
			table.insert(list, { p = p, name = if text then Http:JSONDecode(text).n else p.Name, sign = sign, move = p:GetAttribute("MovePiece"), mid = ((lo + hi) / 2) * f.s + f.move })
		end
	end
	return list
end

-- the parts a row means, or nil and why. one = it has to be a single part
local function wanted(list, row, one)
	local out = {}
	for _, n in if type(row.part) == "table" then row.part else { row.part } do
		local got, all = {}, 0
		for _, e in list do
			if e.name ~= n then continue end
			all += 1
			if row.at then
				local d = e.mid - V(row.at[1], row.at[2], row.at[3])
				if math.max(math.abs(d.X), math.abs(d.Y), math.abs(d.Z)) < 0.06 then table.insert(got, e) end
			elseif not e.move then
				table.insert(got, e)
			end
		end
		if #got == 0 then return nil, "no part " .. n .. (if all > 0 then " at that place" else "") end
		if #got > 1 and (one or row.at or not row.all) then return nil, #got .. " parts " .. n end
		table.move(got, 1, #got, #out + 1, out)
	end
	return out
end

local function has(model, key) return ((model:GetAttribute("RowsFix27") or "") .. " "):find(key .. " ", 1, true) ~= nil end
local function done(model, key)
	if not has(model, key) then model:SetAttribute("RowsFix27", (model:GetAttribute("RowsFix27") or "") .. key .. " ") end
end

-- a cut-out piece as a part: the look the source had at first, its row's look, its place
local function partOf(p, g, piece, row, nr, paint)
	local q = p:Clone()
	lookBack(q)
	for _, a in { "MeshFix27", "MineFix27", "MeshBeforeMove", "MoveOldCFrame" } do q:SetAttribute(a, nil) end
	q:SetAttribute("PieceFix27", true)
	if row.roof then q:SetAttribute("RoofSkin", true) end -- (client/CustomsClient paints only this one as the roof)
	q:ApplyMesh(piece.part)
	q.Size, q.TextureID = piece.size, q.TextureID
	q.CFrame = p.CFrame * CFrame.new(piece.mid)
	if row.move then q.CFrame += g.turn:Inverse() * (V(row.move[1], row.move[2], row.move[3]) / g.s) end
	local piv = p:GetAttribute("MovePivot")
	if piv then -- (the source moves as a whole: the piece about the same hinge)
		local rel = q.CFrame:PointToObjectSpace(p.CFrame * (piv * p.Size))
		q:SetAttribute("MovePivot", V(rel.X / q.Size.X, rel.Y / q.Size.Y, rel.Z / q.Size.Z))
	end
	local name = q.Name
	place(q, row, nr, paint)
	if q.Name == name then q.Name = name .. "_Fix" .. nr end
	return q
end

-- the cuts of one part, meshes made and loaded, nothing in the car changed yet
local function cutPart(id, p, m, jobs)
	local rec = { was = p.MeshId, rows = {}, pieces = {}, rest = nil }
	local gone, lit = {}, false
	for _, j in jobs do
		local row, piece = j.row, nil
		if row.mode == "smooth" then
			local ok, why = pcall(smooth, m, j.faces, row.angle or 40)
			if ok then
				lit = true
				table.insert(rec.rows, row)
			else
				fail(string.format("%s cut %d in %s: %s, the shading stays", id, j.nr, p.Name, tostring(why)))
			end
			continue
		end
		local ok, why = pcall(function()
			if row.mode ~= "split" then return end
			local em, mid, size = pieceOf(m, j.faces)
			local new = upload(em, "CarFix_" .. id .. "_" .. j.nr)
			em:Destroy()
			piece = { mid = mid, size = size, row = row, nr = j.nr, part = loaded(Content.fromAssetId(new), Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise) }
		end)
		if ok then
			table.insert(rec.rows, row)
			if piece then table.insert(rec.pieces, piece) end
			table.move(j.faces, 1, #j.faces, #gone + 1, gone)
		else
			fail(string.format("%s cut %d in %s: %s, its faces stay", id, j.nr, p.Name, tostring(why)))
		end
	end
	if #gone == 0 and not lit then return nil end
	local ok, why = pcall(function()
		local em = m.em
		for i, fc in gone do
			em:RemoveFace(fc)
			if i % 3000 == 0 then task.wait() end
		end
		for _, e in { { m.lo, 1 }, { m.hi, -1 } } do -- (two hair-thin faces in the corners: the part keeps its box)
			local c, k = e[1], 0.0004 * e[2] * (m.hi - m.lo).Magnitude
			em:AddTriangle(em:AddVertex(c), em:AddVertex(c + V(k, 0, 0)), em:AddVertex(c + V(0, k, 0)))
		end
		em:RemoveUnused()
		rec.rest = loaded(Content.fromAssetId(upload(em, "CarFix_" .. id .. "_rest")), Enum.CollisionFidelity.Box, p.RenderFidelity)
	end)
	if ok then return rec end
	fail(string.format("%s rest of %s: %s, the whole part stays as it was", id, p.Name, tostring(why)))
	return nil
end

-- the cut part and its pieces into the car: nothing in here waits
local function wearCut(model, g, p, rec, paint)
	local new = {}
	for _, piece in rec.pieces do table.insert(new, partOf(p, g, piece, piece.row, piece.nr, paint)) end
	if not p:GetAttribute("MeshFix27") then p:SetAttribute("MeshFix27", table.concat({ p.MeshId, p.CollisionFidelity.Name, p.RenderFidelity.Name }, "|")) end
	wear(p, rec.rest)
	p:SetAttribute("MineFix27", p.MeshId)
	for _, q in new do q.Parent = p.Parent end
	for _, row in rec.rows do done(model, row.key) end
end

-- paint, looks and pictures of one model. strict = say what isn't there (the model without doors may have other parts)
local function dress(id, model, list, d, paint, only, strict)
	local n, aimed, todo = { rows = 0, parts = 0, miss = 0, before = 0 }, {}, {}
	for _, kind in { "looks", "pictures" } do
		for i, row in d[kind] or {} do
			if has(model, row.key) then
				n.before += 1
				continue
			end
			local got, why = wanted(list, row, false)
			if got and kind == "pictures" and not CF.IDS[row.png] then got, why = nil, row.png .. " has no id yet" end
			if not got then
				n.miss += 1
				if strict then fail(string.format("%s %s %d: %s, left alone", id, kind, i, why)) end
				continue
			end
			n.rows += 1
			for _, e in got do aimed[e] = true end
			table.insert(todo, { kind = kind, row = row, nr = 100 + i, got = got })
		end
	end
	for _, t in todo do
		for _, e in table.clone(t.got) do
			if e.move then continue end
			for _, o in list do
				if o.move and not aimed[o] and o.sign == e.sign then table.insert(t.got, o) end
			end
		end
		n.parts += #t.got
	end
	if only then return n end
	if d.paint and not has(model, "paint" .. table.concat(d.paint, ",")) then
		for _, e in list do
			if isPaint(e.name) and e.p.TextureID == "" and not e.p:FindFirstChildOfClass("SurfaceAppearance") then
				keep(e.p)
				e.p.Color = rgb(d.paint)
				n.parts += 1
			end
		end
		done(model, "paint" .. table.concat(d.paint, ","))
	end
	for _, t in todo do
		for _, e in t.got do
			if t.kind == "looks" then
				place(e.p, t.row, t.nr, paint)
			else
				keep(e.p)
				pictures(e.p)[KIND[t.row.kind]] = uri(CF.IDS[t.row.png])
				if t.row.kind == "colour" and e.p.TextureID ~= "" then e.p.TextureID = uri(CF.IDS[t.row.png]) end
			end
		end
		done(model, t.row.key)
	end
	return n
end

-- the colour of the car's paint, for pieces that become paint
local function paintOf(d, list)
	if d.paint then return d.paint end
	for _, e in list do
		if isPaint(e.name) then return { e.p.Color.R * 255, e.p.Color.G * 255, e.p.Color.B * 255 } end
	end
	return { 235, 235, 235 }
end

-- CutMoves cut a mesh of ours: its cuts have to go first
local function onTop(model)
	for _, p in model:GetDescendants() do
		local mine = p:GetAttribute("MineFix27")
		if mine and p:GetAttribute("MeshBeforeMove") == mine or p:GetAttribute("PieceFix27") and p:GetAttribute("MeshBeforeMove") then return true end
	end
	return false
end

local function car(id, only)
	local d = CF.DATA[id]
	local main = models():FindFirstChild(id .. "@doors") or models():FindFirstChild(id)
	if not d or not main then return fail(id .. ": not in the pack or no model") end
	local f, n = frameOf(main, d.refs)
	if not f or n < math.max(3, #d.refs * 0.5) then return fail(string.format("%s: the parts are not where the list has them (%d of %d)", id, n, #d.refs)) end
	local plain = models():FindFirstChild(id)
	if plain == main then plain = nil end
	local g = plain and frameOf(plain, d.refs)
	local list = partsOf(main, f)
	local paint = paintOf(d, list)

	-- which faces: one part after the other, in the order of the rows (as carfix.py counts)
	local cache, order, jobs, cuts, bad, before = {}, {}, {}, 0, 0, 0
	for i, row in d.cuts or {} do
		if has(main, row.key) then
			before += 1
			continue
		end
		local got, why = wanted(list, row, true)
		local faces
		if got then
			local ok, a, b = pcall(function()
				return facesOf(mesh(cache, f, got[1].p), row)
			end)
			if ok then faces, why = a, b else why = tostring(a) end
		end
		if not faces then
			bad += 1
			fail(string.format("%s cut %d (%s): %s, left alone", id, i, row.part, why))
			continue
		end
		cuts += 1
		local p = got[1].p
		if not jobs[p] then
			jobs[p] = {}
			table.insert(order, p)
		end
		table.insert(jobs[p], { row = row, nr = i, faces = faces })
	end
	local twins = if g then partsOf(plain, g) else {}
	if not only then
		for _, p in order do
			local was, at = p.MeshId, toCar(f, p.Position)
			local rec = cutPart(id, p, cache[p], jobs[p])
			if not rec then continue end
			wearCut(main, f, p, rec, paint)
			-- the same mesh in the model without doors (it can stand somewhere else)
			local twin, near = nil, 0.1
			for _, e in twins do
				local far = (e.mid - at).Magnitude
				if e.p.MeshId == was and far < near then twin, near = e.p, far end
			end
			if twin then wearCut(plain, g, twin, rec, paint) end
		end
	end
	local a = dress(id, main, list, d, paint, only, true)
	local text = string.format("%s: %d cuts, %d looks and pictures on %d parts%s%s", id, cuts, a.rows, a.parts, if a.miss + bad > 0 then ", NOT " .. (a.miss + bad) else "", if a.before + before > 0 then ", in already " .. (a.before + before) else "")
	if plain and not g then
		fail(id .. " without doors: its parts are not where the list has them, it stays as it was")
	elseif plain then
		local b = dress(id, plain, twins, d, paint, only, false)
		text ..= string.format("; without doors %d on %d parts%s", b.rows, b.parts, if b.miss > 0 then ", " .. b.miss .. " have no part there" else "")
	end
	note(text)
	for _, m in cache do pcall(function() m.em:Destroy() end) end
end

local function undo(id)
	for _, name in { id .. "@doors", id } do
		local model = models():FindFirstChild(name)
		if not model then continue end
		if onTop(model) then
			fail(name .. ": CutMoves cut after this, undo CutMoves first")
			continue
		end
		-- first all old meshes, then everything in one go
		local old, ok, why = {}, true, nil
		for _, p in model:GetDescendants() do
			local text = p:GetAttribute("MeshFix27")
			if text and p.MeshId == p:GetAttribute("MineFix27") and not p:GetAttribute("PieceFix27") then
				local t = string.split(text, "|")
				ok, why = pcall(function() old[p] = loaded(Content.fromUri(t[1]), Enum.CollisionFidelity[t[2]], Enum.RenderFidelity[t[3]]) end)
				if not ok then break end
			end
		end
		if not ok then
			fail(name .. ": an old mesh does not load (" .. tostring(why) .. "), nothing changed, try again")
			continue
		end
		local pieces, looks, meshes = 0, 0, 0
		for _, p in model:GetDescendants() do
			if not p:IsA("BasePart") then continue end
			if p:GetAttribute("PieceFix27") then
				p:Destroy()
				pieces += 1
				continue
			end
			if lookBack(p) then looks += 1 end
			if old[p] then
				wear(p, old[p])
				meshes += 1
			end
			p:SetAttribute("MeshFix27", nil)
			p:SetAttribute("MineFix27", nil)
		end
		model:SetAttribute("RowsFix27", nil)
		note(string.format("%s: %d looks and %d meshes back, %d pieces out", name, looks, meshes, pieces))
	end
end

---------------------------------------------------------------- one job at a time
-- (also after this script was loaded once more; _G.CarFixBusy = nil if Studio stopped a job for good)
local function go(what, ids, one)
	local busy = _G.CarFixBusy or _G.CutMovesBusy
	if busy then
		warn("[CarFix] still busy: " .. busy .. ". Nothing started, wait until say() gives true")
		return false
	end
	if not ids then
		ids = {}
		for id in CF.DATA do table.insert(ids, id) end
		table.sort(ids)
	end
	CF.what, CF.log, CF.failed, CF.total, CF.left = what, {}, {}, #ids, #ids
	if #ids == 0 then return true end
	_G.CarFixBusy = what .. " of " .. #ids .. " cars"
	local at = 0
	for _ = 1, 3 do
		task.spawn(function()
			while at < #ids do
				at += 1
				local id = ids[at]
				local ok, why = pcall(one, id)
				if not ok then fail(id .. ": " .. tostring(why)) end
				CF.left -= 1
				if CF.left == 0 then _G.CarFixBusy = nil end
				task.wait()
			end
		end)
	end
	return true
end
function CF.check(ids) return go("check", ids, function(id) car(id, true) end) end
function CF.run(ids) return go("run", ids, function(id) car(id, false) end) end
function CF.undo(ids) return go("undo", ids, undo) end
function CF.say()
	print(string.format("[CarFix] %s: %d of %d cars done", CF.what, CF.total - CF.left, CF.total))
	for _, l in CF.log do print("  " .. l) end
	for _, l in CF.failed do print("  ! " .. l) end
	return CF.left == 0
end

return CF
