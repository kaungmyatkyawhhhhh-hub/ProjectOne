--!nocheck
--[[
	CutMoves (Studio, Edit; 27 Dec 2026). The parts of a car that move (wing, pop-up lamp, wiper, paddle, stalk, pedal, lever ...) are
	islands inside meshes merged by material. This cuts them out, only them: the rest of the car stays the mesh it was.
	What to cut stands in tools/cars/cut_moves.json (made from the source files, boxes in car studs: nose -Z, y up, wheelbase as in the game).

	    PC, in Games/CityLegends/tools/cars:   python -m http.server 8762 --bind 127.0.0.1
	    Studio (Edit), HTTP requests on:
	    local U = "http://127.0.0.1:8762/"
	    _G.CM = loadstring(game:GetService("HttpService"):GetAsync(U .. "CutMoves.luau", true))()
	    _G.CM.load(U .. "cut_moves.json")
	    _G.CM.check({ "mclaran_12c" })   -> only counts, changes and uploads nothing; then _G.CM.say()
	    _G.CM.run({ "mclaran_12c" })     -> cuts, uploads (group), puts the pieces into <id>@doors and <id>; _G.CM.say()
	    _G.CM.undo({ "mclaran_12c" })    -> the old meshes again, the pieces gone
	    _G.CM.near()                     -> changes nothing: for every row that isn't found, what the game's meshes have there (CM.lines)
	No list = every car in the file. A row whose faces aren't found is left alone and said.

	A piece is a copy of the part it came from, with its name (paint, gloss, Customs and damage go by names), and the attributes
	Move (what it is), MovePivot (hinge, in halves of its own size from its middle) and MoveAxes (the car's axes seen from the piece).
	client/CarMoves reads those three. The part keeps its box (two hair-thin faces in the corners) and its old mesh in MeshBeforeMove.
]]
local AS = game:GetService("AssetService")
local CM = { GROUP = 33151111, DATA = nil, log = {}, failed = {}, lines = {}, left = 0, total = 0, what = "nothing yet" }
local V = Vector3.new

local function note(s) table.insert(CM.log, s) end
local function fail(s) table.insert(CM.failed, s) end
local function models() return game.ReplicatedStorage:FindFirstChild("CarModels") or game.ServerStorage:FindFirstChild("CarModels", true) end

function CM.load(url)
	local Http = game:GetService("HttpService")
	CM.DATA = Http:JSONDecode(if url:sub(1, 1) == "{" then url else Http:GetAsync(url, true)) -- (or the text of the list itself)
end

---------------------------------------------------------------- where the car is
-- the part's box seen along the axes of `to` (world -> car)
local function boxIn(to, p)
	local cf = to * p.CFrame
	local r, u, l, h = cf.RightVector, cf.UpVector, cf.LookVector, p.Size / 2
	local e = V(math.abs(r.X) * h.X + math.abs(u.X) * h.Y + math.abs(l.X) * h.Z, math.abs(r.Y) * h.X + math.abs(u.Y) * h.Y + math.abs(l.Y) * h.Z, math.abs(r.Z) * h.X + math.abs(u.Z) * h.Y + math.abs(l.Z) * h.Z)
	return cf.Position - e, cf.Position + e
end

-- the turn, the middle and the scale that put the parts of the list where the list says they are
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
		for _, r in refs do
			for _, d in by[r[1]] or {} do
				local lo, hi = boxIn(turn, d)
				table.insert(put, { r = r, mid = (lo + hi) / 2, size = hi - lo })
			end
		end
		for _, a in put do
			local s = a.r[7] / a.size.Z
			local move = V(a.r[2], a.r[3], a.r[4]) - a.mid * s
			local n, off, seen = 0, 0, {}
			for _, b in put do
				local d, e = (b.mid * s + move - V(b.r[2], b.r[3], b.r[4])).Magnitude, (b.size * s - V(b.r[5], b.r[6], b.r[7])).Magnitude
				if d < 0.03 and e < 0.06 then
					n += 1
					off += d + e
					table.insert(seen, b)
				end
			end
			if n > bestN or n == bestN and off < bestOff then best, bestN, bestOff, pairs_ = { turn = turn, s = s, move = move }, n, off, seen end
		end
	end
	if best then -- one part alone can sit a few hundredths off: scale and place from all that fit (28 Dec, as in CarFix27)
		local up, down, sum = 0, 0, V(0, 0, 0)
		for _, b in pairs_ do
			local z = b.size
			up += b.r[5] * z.X + b.r[6] * z.Y + b.r[7] * z.Z
			down += z.X * z.X + z.Y * z.Y + z.Z * z.Z
		end
		best.s = up / down
		for _, b in pairs_ do sum += V(b.r[2], b.r[3], b.r[4]) - b.mid * best.s end
		best.move = sum / bestN
	end
	return best, bestN
end
local function toCar(f, world) return f.turn * world * f.s + f.move end -- a point

---------------------------------------------------------------- meshes and their islands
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
	-- (points at the same place are one point)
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
		local key = string.format("%.0f %.0f %.0f", c.X * 1500, c.Y * 1500, c.Z * 1500)
		at[key] = at[key] or v
		pos[v], root[v] = c, at[key]
		if i % 6000 == 0 then task.wait() end
	end
	m.pos = pos
	local faces = em:GetFaces()
	for i, fc in faces do
		local t = em:GetFaceVertices(fc)
		local a, b, c = find(t[1]), find(t[2]), find(t[3])
		root[b] = a
		root[find(c)] = a
		if i % 6000 == 0 then task.wait() end
	end
	local of = {}
	for i, fc in faces do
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
	m.all = #faces
	cache[p] = m
	return m
end
local function inside(lo, hi, b) return lo.X >= b[1] and lo.Y >= b[2] and lo.Z >= b[3] and hi.X <= b[4] and hi.Y <= b[5] and hi.Z <= b[6] end

-- the faces of one mesh inside a box: whole islands, or single faces (a lid welded to its body)
local function facesIn(m, b, single)
	local list = {}
	if single then
		for _, fc in m.em:GetFaces() do
			local lo, hi = V(1, 1, 1) * math.huge, V(1, 1, 1) * -math.huge
			for _, v in m.em:GetFaceVertices(fc) do lo, hi = lo:Min(m.pos[v]), hi:Max(m.pos[v]) end
			if not m.used[fc] and inside(lo, hi, b) then table.insert(list, fc) end
		end
	else
		for _, is in m.islands do
			if not m.used[is.faces[1]] and inside(is.lo, is.hi, b) then table.move(is.faces, 1, #is.faces, #list + 1, list) end
		end
	end
	return list
end

-- (big meshes stand in Studio as Name_p1, Name_p2 ..., twins as Name.001)
local function plainName(n) return (n:gsub("%.%d+$", ""):gsub("_p%d+$", "")) end
local function named(n, hint) return plainName(n) == plainName(hint) end
local function glassy(n) return n:find("SeeThrough", 1, true) ~= nil or n:find("LampFx", 1, true) ~= nil end

-- which part holds a box's faces: { [mesh] = faces }, how many, or why not
local function look(cache, f, parts, b, row)
	local want, hint = b[7], b[8] or ""
	if want < 0 then
		-- (a lamp shell that is there already: all its faces inside the box)
		local all, n = {}, 0
		for _, e in parts do
			if named(e.p.Name, hint) then
				local m = mesh(cache, f, e.p)
				local got = facesIn(m, b, true)
				if #got > 0 then
					all[m] = got
					n += #got
				end
			end
		end
		return (if n > 0 then all else nil), n
	end
	local list = {}
	for _, e in parts do
		if e.lo.X <= b[1] + 0.03 and e.lo.Y <= b[2] + 0.03 and e.lo.Z <= b[3] + 0.03 and e.hi.X >= b[4] - 0.03 and e.hi.Y >= b[5] - 0.03 and e.hi.Z >= b[6] - 0.03 then
			local same = hint ~= "" and named(e.p.Name, hint)
			if same or not glassy(e.p.Name) and not glassy(hint) then table.insert(list, { e = e, first = same }) end
		end
	end
	table.sort(list, function(x, y) return (if x.first then 0 else 1) < (if y.first then 0 else 1) end)
	local all, n, best = {}, 0, nil
	local function off(k) return math.abs(k - want) end
	local fits = math.max(2, want * 0.05)
	for _, first in { true, false } do -- (the parts of the row's own name, then the others too)
		local one = nil
		for _, x in list do
			if x.first ~= first then continue end
			local m = mesh(cache, f, x.e.p)
			local got = facesIn(m, b, row.kind == "faces")
			if #got == 0 then continue end
			all[m] = got
			n += #got
			local e = { m = m, got = got }
			if off(#got) <= fits and (not one or off(#got) < off(#one.got)) then one = e end
			if not best or off(#got) < off(#best.got) then best = e end
		end
		-- (Name_p1, Name_p2 ... are one mesh in pieces: together they can be nearer than one of them)
		if one and (not first or off(#one.got) <= off(n)) then return { [one.m] = one.got }, #one.got end
		if n > 0 and off(n) <= fits then return all, n end
	end
	if best and math.abs(#best.got - want) <= want * 0.25 then return { [best.m] = best.got }, #best.got end
	return nil, n
end

---------------------------------------------------------------- new meshes
-- the given faces as a mesh of their own round its own middle; proud: pushed out along the normals (car studs)
local function pieceOf(f, m, faces, proud, clip)
	local new, em = AS:CreateEditableMesh(), m.em
	local vs, ns, us, cs = {}, {}, {}, {}
	local push = (proud or 0) / f.s
	local lo, hi = V(1, 1, 1) * math.huge, V(1, 1, 1) * -math.huge
	local function local_(v) return (em:GetPosition(v) - m.mid) * m.k end -- in the part's own space
	if clip then
		-- (a slice of a lamp, between two planes across the car: faces are cut at the planes, a lit lamp needs no picture or shine)
		local inv = m.part.CFrame:Inverse()
		local function add(poly)
			for i = 3, #poly do
				local t = { poly[1], poly[i - 1], poly[i] }
				if (t[2] - t[1]):Cross(t[3] - t[1]).Magnitude > 1e-9 then
					local ids = {}
					for j, q in t do
						lo, hi = lo:Min(q), hi:Max(q)
						ids[j] = new:AddVertex(q)
					end
					new:AddTriangle(ids[1], ids[2], ids[3])
				end
			end
		end
		local function x(q) return math.abs(toCar(f, m.part.CFrame * q).X) end
		local function cut(poly, at, keepAbove)
			local out = {}
			for i, a in poly do
				local b = poly[i % #poly + 1]
				local xa, xb = x(a) - at, x(b) - at
				if not keepAbove then xa, xb = -xa, -xb end
				if xa >= 0 then table.insert(out, a) end
				if (xa >= 0) ~= (xb >= 0) then table.insert(out, a:Lerp(b, xa / (xa - xb))) end
			end
			return out
		end
		for _, fc in faces do
			local t = em:GetFaceVertices(fc)
			local poly = cut(cut({ local_(t[1]), local_(t[2]), local_(t[3]) }, clip[1], true), clip[2], false)
			if #poly >= 3 then add(poly) end
		end
	else
		for i, fc in faces do
			local t, nn, uu, cc = em:GetFaceVertices(fc), em:GetFaceNormals(fc), em:GetFaceUVs(fc), em:GetFaceColors(fc)
			local ids, a, b, c = {}, {}, {}, {}
			for j, v in t do
				if not vs[v] then
					local q = local_(v)
					if push ~= 0 and nn[j] then q += em:GetNormal(nn[j]).Unit * push end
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
	end
	new:RemoveUnused()
	if lo.X > hi.X then
		new:Destroy()
		return nil
	end
	local mid = (lo + hi) / 2
	for _, v in new:GetVertices() do new:SetPosition(v, new:GetPosition(v) - mid) end
	return new, mid, (hi - lo):Max(V(0.001, 0.001, 0.001))
end

local function upload(em, name)
	local why
	for try = 1, 4 do
		local ok, res, id = pcall(function()
			return AS:CreateAssetAsync(em, Enum.AssetType.Mesh, { Name = name, Description = "car part that moves", CreatorId = CM.GROUP, CreatorType = Enum.AssetCreatorType.Group })
		end)
		if ok and res == Enum.CreateAssetResult.Success then return id end
		why = tostring(res)
		task.wait(2 * try)
	end
	error("upload " .. name .. ": " .. why)
end
local function wear(p, id, size, cf)
	local tex = p.TextureID -- (2 Jan: ApplyMesh empties it; nine cars had lost a picture)
	p:ApplyMesh(AS:CreateMeshPartAsync(Content.fromAssetId(id), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = p.RenderFidelity }))
	p.Size, p.CFrame, p.TextureID = size, cf, tex
end

---------------------------------------------------------------- one car
-- where the hinge is and how far the piece is from its closed place (the pack keeps every car closed, parked cars look right)
local function hinge(f, piece, row, closed)
	local world = CFrame.new((f.turn:Inverse() * CFrame.new((V(row.piv[1], row.piv[2], row.piv[3]) - f.move) / f.s)).Position) * f.turn:Inverse()
	local rest = row.rest
	if rest and not closed then
		local pose = CFrame.new(0, rest[2] / f.s, rest[3] / f.s) * CFrame.Angles(math.rad(rest[1]), 0, 0)
		piece.CFrame = world * pose * world:Inverse() * piece.CFrame
		world *= CFrame.new(0, rest[2] / f.s, rest[3] / f.s)
	end
	local rel = piece.CFrame:Inverse() * world
	piece:SetAttribute("Move", row.what)
	piece:SetAttribute("MovePivot", V(rel.X / piece.Size.X, rel.Y / piece.Size.Y, rel.Z / piece.Size.Z))
	piece:SetAttribute("MoveAxes", rel.Rotation)
end

local function newName(row, src)
	if row.name then return row.name end
	if row.fix and src:match("^SteeringWheel") then return "Body_CabinStalk" end -- (it no longer turns with the wheel)
	return src
end

local function open(id)
	local d = CM.DATA[id]
	local main = models():FindFirstChild(id .. "@doors") or models():FindFirstChild(id)
	if not d or not main then return fail(id .. ": not in the list or no model") end
	local f, n = frameOf(main, d.refs)
	if not f or n < math.min(3, #d.refs) then return fail(id .. ": the parts are not where the list has them (" .. n .. " of " .. #d.refs .. ")") end
	local parts = {}
	for _, p in main:GetDescendants() do
		if p:IsA("MeshPart") and not p:GetAttribute("MovePiece") then
			local lo, hi = boxIn(f.turn, p)
			table.insert(parts, { p = p, lo = lo * f.s + f.move, hi = hi * f.s + f.move })
		end
	end
	return d, main, f, parts
end
local function stays(row) return row.kind == "copy" or row.kind == "slices" end -- (these leave the source as it is)

-- { [mesh] = faces } of a row, how many, how many it should be, empty boxes; nil in place of the faces if it doesn't fit
local function find(id, cache, f, parts, row)
	local by, got, want, miss = {}, 0, 0, 0
	for _, b in row.boxes do
		want += b[7]
		local ok, found, count = pcall(look, cache, f, parts, b, row)
		if not ok then
			fail(id .. " " .. row.what .. ": " .. tostring(found))
		elseif found then
			got += count
			for m, faces in found do
				by[m] = by[m] or {}
				table.move(faces, 1, #faces, #by[m] + 1, by[m])
				if not stays(row) then
					for _, fc in faces do m.used[fc] = true end
				end
			end
		else
			miss += 1
		end
	end
	local good = if want < 0 then got > 0 else got > 0 and got >= want * 0.75 and got <= want * 1.25
	if not good and not stays(row) then
		for m, faces in by do
			for _, fc in faces do m.used[fc] = nil end
		end
	end
	return if good then by else nil, got, want, miss
end

local function halfCut(m)
	if m:GetAttribute("MovesCut") then return true end
	for _, p in m:GetDescendants() do
		if p:GetAttribute("MovePiece") or p:GetAttribute("MeshBeforeMove") then return true end
	end
	return false
end

local function car(id, only)
	local d, main, f, parts = open(id)
	if not d then return end
	local plain = models():FindFirstChild(id)
	if plain == main then plain = nil end
	if not only and (halfCut(main) or plain and halfCut(plain)) then return fail(id .. ": cut already, undo first") end
	local cache, whole, line = {}, {}, {}
	local order, jobs = {}, {} -- [mesh] = { { row, faces } }
	for _, row in d.rows do
		if row.kind == "whole" then
			local got = 0
			for _, e in parts do
				if table.find(row.parts, e.p.Name) then
					got += 1
					table.insert(whole, { row = row, p = e.p })
				end
			end
			table.insert(line, row.what .. " " .. got .. "/" .. #row.parts .. " parts")
			continue
		end
		local by, got, want, miss = find(id, cache, f, parts, row)
		local name = if row.what ~= "" then row.what else row.name
		table.insert(line, string.format("%s %d/%d%s", name, got, want, if by then "" else " NO"))
		if not by then
			fail(string.format("%s %s: %d of %d faces, %d boxes empty: left alone", id, name, got, want, miss))
		else
			if miss > 0 then fail(string.format("%s %s: cut, but %d of its %d boxes hold nothing that fits: look for pieces left behind", id, name, miss, #row.boxes)) end
			for m, faces in by do
				if not jobs[m] then
					jobs[m] = {}
					table.insert(order, m)
				end
				table.insert(jobs[m], { row = row, faces = faces })
			end
		end
	end
	note(id .. ": " .. table.concat(line, ", "))
	if only then
		for _, m in cache do pcall(function() m.em:Destroy() end) end
		return
	end

	-- one mesh after the other, each on its own: first everything is made and uploaded, then it goes into the car in one go.
	-- What fails leaves its faces where they were, so nothing is ever there twice.
	local done = {}
	for _, m in order do
		local p = m.part
		local rec = { id = p.MeshId, at = toCar(f, p.Position), pieces = {}, rest = nil }
		local gone = {}
		for _, j in jobs[m] do
			local row, made = j.row, {}
			local ok, why = pcall(function()
				local slices = if row.kind == "slices" then row.n else 1
				local lo, hi = math.huge, 0
				if slices > 1 then
					for _, fc in j.faces do
						for _, v in m.em:GetFaceVertices(fc) do
							local x = math.abs(m.pos[v].X)
							lo, hi = math.min(lo, x), math.max(hi, x)
						end
					end
				end
				for i = 1, slices do
					local step = (hi - lo) / slices
					local em, mid, size = pieceOf(f, m, j.faces, row.proud, if slices > 1 then { lo + step * (i - 1), lo + step * i } else nil)
					if not em then continue end
					local nr = if slices > 1 then tostring(i) else ""
					local new = upload(em, "CarMove_" .. row.what .. nr)
					em:Destroy()
					local q = p:Clone()
					local e = { q = q, parent = if p.Parent.Name:lower():find("steering") and row.fix then main else p.Parent }
					table.insert(made, e)
					q.Name = newName(row, p.Name) .. nr
					wear(q, new, size, p.CFrame * CFrame.new(mid))
					q:SetAttribute("MovePiece", true)
					q:SetAttribute("MeshBeforeMove", nil)
					if q.Name:sub(1, 7) == "LampFx_" then -- (a lamp: CarSkin keeps it dark, LampLife lights it)
						q.Material, q.MaterialVariant, q.Transparency, q.Reflectance = Enum.Material.Neon, "", 0.9, 0 -- (0.9: a part at 1 is left out)
						for _, c in q:GetChildren() do c:Destroy() end
						q.CastShadow = false
					end
					if row.double then pcall(function() q.DoubleSided = true end) end
					if row.what ~= "" then hinge(f, q, row) end
					e.rel = p.CFrame:Inverse() * q.CFrame
					if row.well and p.Name:find("Paint") or row.well and row.wellAny then
						-- (a raised wing or lid shows a dark hollow, not the road: the same shape, black, a finger lower)
						local w = q:Clone()
						w.Name = "Body_MoveWell"
						w.Color = Color3.fromRGB(9, 9, 10)
						w.Material = Enum.Material.SmoothPlastic
						for _, c in w:GetChildren() do c:Destroy() end
						for _, a in { "Move", "MovePivot", "MoveAxes" } do w:SetAttribute(a, nil) end
						w.CFrame = q.CFrame + (f.turn:Inverse() * V(0, -row.well / f.s, 0))
						table.insert(made, { q = w, parent = e.parent, rel = p.CFrame:Inverse() * w.CFrame })
					end
				end
			end)
			if ok and #made > 0 then
				table.move(made, 1, #made, #rec.pieces + 1, rec.pieces)
				if not stays(row) then table.move(j.faces, 1, #j.faces, #gone + 1, gone) end
			else
				for _, e in made do e.q:Destroy() end
				fail(string.format("%s %s in %s: %s, its faces stay", id, row.what, p.Name, if ok then "nothing to cut" else tostring(why)))
			end
		end
		if #rec.pieces == 0 then continue end
		local size, cf = p.Size, p.CFrame
		local ok, why = pcall(function()
			if #gone == 0 then return end
			local em = m.em
			for i, fc in gone do
				em:RemoveFace(fc)
				if i % 3000 == 0 then task.wait() end
			end
			for _, e in { { m.lo, 1 }, { m.hi, -1 } } do
				local c, k = e[1], 0.0004 * e[2] * (m.hi - m.lo).Magnitude
				em:AddTriangle(em:AddVertex(c), em:AddVertex(c + V(k, 0, 0)), em:AddVertex(c + V(0, k, 0)))
			end
			em:RemoveUnused()
			rec.rest = upload(em, "CarRest_" .. p.Name)
			p:SetAttribute("MeshBeforeMove", rec.id)
			wear(p, rec.rest, size, cf)
		end)
		if ok then
			main:SetAttribute("MovesCut", true)
			for _, e in rec.pieces do e.q.Parent = e.parent end
			table.insert(done, rec)
		else
			fail(id .. " rest of " .. p.Name .. ": " .. tostring(why) .. ", the whole part stays")
			for _, e in rec.pieces do e.q:Destroy() end
			if p.MeshId == rec.id then p:SetAttribute("MeshBeforeMove", nil) end
		end
	end
	for _, w in whole do
		w.p:SetAttribute("MoveOldCFrame", w.p.CFrame)
		hinge(f, w.p, w.row)
		main:SetAttribute("MovesCut", true)
	end

	-- the same meshes in the model without doors (it can stand somewhere else)
	local g = plain and frameOf(plain, d.refs)
	if plain and not g then
		fail(id .. " without doors: its parts are not where the list has them, it stays whole")
	elseif plain then
		local same = {}
		for _, p in plain:GetDescendants() do
			if not p:IsA("MeshPart") or p:GetAttribute("MovePiece") then continue end
			local rec, near = nil, 0.1 -- (one mesh can stand twice in a car: the one at the same place)
			for _, e in done do
				local far = (toCar(g, p.Position) - e.at).Magnitude
				if e.id == p.MeshId and not same[e] and far < near then rec, near = e, far end
			end
			if not rec then continue end
			local size, cf = p.Size, p.CFrame
			local ok, why = pcall(function()
				if rec.rest then
					p:SetAttribute("MeshBeforeMove", rec.id)
					wear(p, rec.rest, size, cf)
				end
			end)
			if ok then
				same[rec] = true
				plain:SetAttribute("MovesCut", true)
				for _, e in rec.pieces do
					local q = e.q:Clone()
					q.CFrame = cf * e.rel
					q.Parent = if e.parent == main then plain else p.Parent
				end
			else
				fail(id .. " without doors, " .. p.Name .. ": " .. tostring(why) .. ", the whole part stays")
			end
		end
		for _, w in whole do
			local p = plain:FindFirstChild(w.p.Name, true)
			if p then
				p:SetAttribute("MoveOldCFrame", p.CFrame)
				p.CFrame *= w.p:GetAttribute("MoveOldCFrame"):Inverse() * w.p.CFrame
				for _, a in { "Move", "MovePivot", "MoveAxes" } do p:SetAttribute(a, w.p:GetAttribute(a)) end
				plain:SetAttribute("MovesCut", true)
			end
		end
		local n = 0
		for _ in same do n += 1 end
		if n < #done then fail(string.format("%s without doors: %d of %d meshes are the same, the others stay whole there", id, n, #done)) end
	end
	for _, m in cache do pcall(function() m.em:Destroy() end) end
end

---------------------------------------------------------------- what is there instead of a row that isn't found
local MARGIN = 0.15
local MOST = 60 -- lines a row
-- car|row|box|part|faces|lo|hi : a whole island inside the box (box 0: only within MARGIN of it)
-- car|row|box|part|faces/all of its island|lo|hi : a piece of a bigger island, the faces that lie in the box
-- (|taken at the end: another row has it)
local function near(id)
	local d, main, f, parts = open(id)
	if not d then return end
	local cut = {}
	for _, p in main:GetDescendants() do
		if p:GetAttribute("MovePiece") then cut[if p:GetAttribute("Move") then p:GetAttribute("Move") else p.Name] = true end
	end
	local cache, rows = {}, 0
	local function xyz(v) return string.format("%.3f %.3f %.3f", v.X, v.Y, v.Z) end
	for _, row in d.rows do
		if row.kind == "whole" or cut[if row.what ~= "" then row.what else row.name] then continue end
		local by, got, want = find(id, cache, f, parts, row)
		if by then continue end
		local name = if row.what ~= "" then row.what else row.name
		rows += 1
		local list, seen = {}, {}
		for at, b in row.boxes do
			local wide = { b[1] - MARGIN, b[2] - MARGIN, b[3] - MARGIN, b[4] + MARGIN, b[5] + MARGIN, b[6] + MARGIN }
			local tight = { b[1] - 0.02, b[2] - 0.02, b[3] - 0.02, b[4] + 0.02, b[5] + 0.02, b[6] + 0.02 }
			local function touch(lo, hi, q) return lo.X <= q[4] and lo.Y <= q[5] and lo.Z <= q[6] and hi.X >= q[1] and hi.Y >= q[2] and hi.Z >= q[3] end
			for _, e in parts do
				if not touch(e.lo, e.hi, wide) then continue end
				local m = mesh(cache, f, e.p)
				for _, is in m.islands do
					if seen[is] or not touch(is.lo, is.hi, wide) then continue end
					if inside(is.lo, is.hi, wide) then
						seen[is] = true
						local here = inside(is.lo, is.hi, tight)
						table.insert(list, { n = #is.faces, rank = if here then 0 else 2, text = string.format("%s|%s|%d|%s|%d|%s|%s%s", id, name, if here then at else 0, e.p.Name, #is.faces, xyz(is.lo), xyz(is.hi), if m.used[is.faces[1]] then "|taken" else "") })
					elseif touch(is.lo, is.hi, tight) then
						local lo, hi, n = V(1, 1, 1) * math.huge, V(1, 1, 1) * -math.huge, 0
						for _, fc in is.faces do
							local a, z = V(1, 1, 1) * math.huge, V(1, 1, 1) * -math.huge
							for _, v in m.em:GetFaceVertices(fc) do a, z = a:Min(m.pos[v]), z:Max(m.pos[v]) end
							if inside(a, z, tight) then lo, hi, n = lo:Min(a), hi:Max(z), n + 1 end
						end
						if n > 0 then
							table.insert(list, { n = n, rank = 1, text = string.format("%s|%s|%d|%s|%d/%d|%s|%s", id, name, at, e.p.Name, n, #is.faces, xyz(lo), xyz(hi)) })
						end
					end
				end
				task.wait()
			end
		end
		table.sort(list, function(x, y) return if x.rank ~= y.rank then x.rank < y.rank else x.n > y.n end)
		table.insert(CM.lines, string.format("#%s|%s|%d of %d faces|%d boxes|%d islands", id, name, got, want, #row.boxes, #list))
		for k = 1, math.min(MOST, #list) do table.insert(CM.lines, list[k].text) end
	end
	note(id .. ": " .. rows .. " rows not found")
	for _, m in cache do pcall(function() m.em:Destroy() end) end
end

-- one job at a time, also after this script was loaded once more (_G.CutMovesBusy; _G.CutMovesBusy = nil if Studio stopped a job for good)
local function go(what, ids, one)
	if _G.CutMovesBusy then
		warn("[CutMoves] still busy: " .. _G.CutMovesBusy .. ". Nothing started, wait until say() gives true")
		return false
	end
	if not ids then
		ids = {}
		for id in CM.DATA do table.insert(ids, id) end
		table.sort(ids)
	end
	CM.what, CM.log, CM.failed, CM.total, CM.left = what, {}, {}, #ids, #ids
	if #ids == 0 then return true end
	_G.CutMovesBusy = what .. " of " .. #ids .. " cars"
	local at = 0
	for _ = 1, 3 do
		task.spawn(function()
			while at < #ids do
				at += 1
				local id = ids[at]
				local ok, why = pcall(one, id)
				if not ok then fail(id .. ": " .. tostring(why)) end
				CM.left -= 1
				if CM.left == 0 then _G.CutMovesBusy = nil end
				task.wait()
			end
		end)
	end
	return true
end
function CM.check(ids) return go("check", ids, function(id) car(id, true) end) end
function CM.run(ids) return go("run", ids, function(id) car(id, false) end) end
-- the answer stands in CM.lines when say() gives true
function CM.near(ids)
	if not _G.CutMovesBusy then CM.lines = {} end
	return go("near", ids, near)
end
function CM.undo(ids)
	return go("undo", ids, function(id)
		for _, name in { id, id .. "@doors" } do
			local m = models():FindFirstChild(name)
			if not m then continue end
			local n = 0
			for _, p in m:GetDescendants() do
				if not p:IsA("BasePart") then continue end
				if p:GetAttribute("MovePiece") then
					p:Destroy()
					n += 1
					continue
				end
				local old, cf = p:GetAttribute("MeshBeforeMove"), p:GetAttribute("MoveOldCFrame")
				if old then
					local size, at, tex = p.Size, p.CFrame, p.TextureID
					p:ApplyMesh(AS:CreateMeshPartAsync(Content.fromUri(old), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = p.RenderFidelity }))
					p.Size, p.CFrame, p.TextureID = size, at, tex
					p:SetAttribute("MeshBeforeMove", nil)
				end
				if cf then
					p.CFrame = cf
					for _, a in { "Move", "MovePivot", "MoveAxes", "MoveOldCFrame" } do p:SetAttribute(a, nil) end
				end
			end
			m:SetAttribute("MovesCut", nil)
			note(name .. ": " .. n .. " pieces out")
		end
	end)
end
function CM.say()
	print(string.format("[CutMoves] %s: %d of %d cars done", CM.what, CM.total - CM.left, CM.total))
	for _, l in CM.log do print("  " .. l) end
	for _, l in CM.failed do print("  ! " .. l) end
	return CM.left == 0
end

return CM
