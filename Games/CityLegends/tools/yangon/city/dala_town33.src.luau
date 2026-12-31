--[[ DalaTown33 (Studio, Edit; 1 Jan 2027). The real Dala township south of the Dala bridge: every house where the satellite shows a roof, trees, the
	main road and the south road going on past the crossing. Made by tools/yangon/city/dala_town33_out.py (never edit this file by hand).
	Order: DalaTown31 is in, DalaTown33Ground G.go(), then this. Undo the other way round.
	T = loadstring(this text)()
	T.check()    reads only: what is there, what is missing
	T.count()    numbers: houses, trees, parts, triangles
	T.go(id)     id = Open Cloud model id of build/swarm31/dalatown/out/dala_town33.glb. Works by itself in small steps: read T.say() until it says DONE
	T.undo()     everything out again, moved trees back
	First-row houses are kit tiles (ReplicatedStorage.YgnKit.Data_Dala, LOAD 300) with a shell for the distance; the rest are wall box + roof, or one mesh. ]]
local T = { st = "not started" }
local CS, SS, RS, MS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage"), game:GetService("MaterialService")
local rgb, V, Mat = Color3.fromRGB, Vector3.new, Enum.Material
local NAME, STORE, DATA = "DalaTown33", "DalaTownOld33", "Data_Dala"
local X0, Z0, GY, SAFE = @X0@, @Z0@, @GY@, @SAFE@
local HL, TL = @HL@, @TL@ -- characters a house, a tree
-- name, look, triangles, middle x100, size x100
local PIECES = [[
@PIECES@
]]
local ROOFS = "@ROOFS@"
local WALLS = "@WALLS@"
local META = [[
@META@]]
local KIT = [[
@KIT@
]]
local HOUSES = [[
@HOUSES@
]]
local TREES = [[
@TREES@
]]
local ATLAS = "rbxassetid://77387285317844" -- the city's own leaf picture (BroadleafTrees)
local SHEET = { KRF = "YgnCorrugatedRust", KRB = "YgnCorrugatedBlue", KRG = "YgnCorrugatedZinc", KRT = "YgnClayRoofTile", STL = "YgnSteelPainted" }
local EAVE = 1.3
local B64 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
local VAL = {}
for i = 1, 64 do VAL[string.byte(B64, i)] = i - 1 end
local function map() return workspace.Yangon1to1 end
local function bridge() return map().Landmarks:FindFirstChild("DalaBridge29") end
local function nums(s) local t = {} for v in string.gmatch(s, "%-?%d+%.?%d*") do table.insert(t, tonumber(v)) end return t end
-- bit fields out of a run of characters
local function fields(s, at, widths)
	local out, k, have, acc = {}, at, 0, 0
	for i, w in widths do
		while have < w do
			acc = acc * 64 + VAL[string.byte(s, k)]
			have = have + 6
			k = k + 1
		end
		local f = 2 ^ (have - w)
		out[i] = math.floor(acc / f)
		acc = acc % f
		have = have - w
	end
	return out
end
local HW, TW = { 14, 15, 9, 8, 9, 7, 6, 9, 7, 3 }, { 14, 15, 7, 6, 5, 2 }
local FORM = { [0] = "dt_gable", "dt_hip", "", "dt_house", "dt_houseb", "dt_gable", "", "dt_hip" }
local function houses()
	local s, out = string.gsub(HOUSES, "%s", ""), {}
	for i = 1, #s, HL do
		local f = fields(s, i, HW)
		table.insert(out, { x = X0 + f[1] / 4, z = Z0 + f[2] / 4, l = f[3] * 0.4, w = f[4] * 0.4, t = f[5] / 512 * math.pi, e = f[6] / 4, rise = f[7] * 0.2, roof = f[8] + 1, wall = f[9] + 1, form = f[10] })
	end
	return out
end
local function trees()
	local s, out = string.gsub(TREES, "%s", ""), {}
	for i = 1, #s, TL do
		local f = fields(s, i, TW)
		table.insert(out, { x = X0 + f[1] / 4, z = Z0 + f[2] / 4, r = f[3] / 2, h = f[4], t = f[5] / 31 * 2 * math.pi, m = ({ "dt_crown", "dt_grove", "dt_palm" })[f[6] + 1] })
	end
	return out
end
local function pieces()
	local out = {}
	for row in string.gmatch(PIECES, "[^\n]+") do
		local name, lk = string.match(row, "^(%S+) (%S+)")
		local n = nums(string.match(row, "^%S+ %S+ (.+)$"))
		out[name] = { look = lk, tris = n[1], mid = V(n[2], n[3], n[4]) / 100, size = V(n[5], n[6], n[7]) / 100 }
	end
	return out
end
function T.count()
	local J, tri, parts, k, by = pieces(), 0, 0, 0, {}
	for _, h in houses() do
		k = k + 1
		local n = FORM[h.form]
		by[h.form] = (by[h.form] or 0) + 1
		if n ~= "" then tri = tri + J[n].tris parts = parts + 1 end
		if h.form ~= 3 and h.form ~= 4 then tri = tri + 12 parts = parts + 1 end
	end
	local ht, tt, m = tri, 0, 0
	for _, t in trees() do tt = tt + J[t.m].tris m = m + 1 end
	local rt, rp = 0, 0
	for n, j in J do if string.sub(n, 1, 6) == "dt_roa" or string.sub(n, 1, 6) == "dt_ker" or string.sub(n, 1, 6) == "dt_pai" or string.sub(n, 1, 3) == "NWH" then rt = rt + j.tris rp = rp + 1 end end
	return string.format("%d houses (%d first-row kit houses, %d one-piece), %d parts, %d triangles; %d trees, %d triangles; roads, night windows %d parts, %d triangles; kit detail @KTRIS@ triangles, only within 300 studs", k, (by[5] or 0) + (by[6] or 0) + (by[7] or 0), (by[3] or 0) + (by[4] or 0), parts, ht, m, tt, rp, rt)
end
function T.check()
	if not bridge() then return "no DalaBridge29" end
	local lost = {}
	for _, v in SHEET do if not MS:FindFirstChild(v, true) then table.insert(lost, v) end end
	for v in string.gmatch(WALLS, "(Ygn%w+)") do if not MS:FindFirstChild(v, true) then table.insert(lost, v) end end
	local tp = RS.YgnKit:FindFirstChild("Templates")
	local pid = string.match(META, "PIDS=(%S+)")
	local hit = false
	for _, p in tp and tp:GetChildren() or {} do if string.find(p.Name, pid, 1, true) then hit = true break end end
	return string.format("in now: %s; kit data %s; kit template %s %s; materials missing: %s; ground under the crossing's south: %s", tostring(map().Landmarks:FindFirstChild(NAME) ~= nil), tostring(RS.YgnKit:FindFirstChild(DATA) ~= nil), pid, hit and "yes" or "NO", #lost > 0 and table.concat(lost, " ") or "none", map().Landmarks:FindFirstChild("DalaTown31") and "DalaTown31 in" or "NO DalaTown31")
end
function T.say() return T.st end
-- which way round the upload left the meshes
local function turnOf(p)
	local em = game:GetService("AssetService"):CreateEditableMeshAsync(p.MeshContent)
	local sum, area, lo, hi = 0, 0, 1e9, -1e9
	for _, f in em:GetFaces() do
		local v = em:GetFaceVertices(f)
		local a, b, c = em:GetPosition(v[1]), em:GetPosition(v[2]), em:GetPosition(v[3])
		local w = (b - a):Cross(c - a).Magnitude
		sum = sum + (a.X + b.X + c.X) / 3 * w
		area = area + w
		lo, hi = math.min(lo, a.X, b.X, c.X), math.max(hi, a.X, b.X, c.X)
	end
	em:Destroy()
	local lean = (sum / area - (lo + hi) / 2) / (hi - lo)
	if math.abs(math.abs(lean) - @LEAN@) > 0.02 then return nil end
	return (lean > 0) == @LEANPOS@ and 0 or 180
end
function T.undo()
	local n, st = 0, SS:FindFirstChild(STORE)
	for _, f in { map().Landmarks:FindFirstChild(NAME), map().Buildings.Shell:FindFirstChild(NAME), RS.YgnKit:FindFirstChild(DATA) } do f:Destroy() n = n + 1 end
	for _, p in st and st:GetChildren() or {} do
		local h = p:FindFirstChild("Home33")
		if h and h.Value then p.Parent = h.Value h:Destroy() end
	end
	if st and #st:GetChildren() == 0 then st:Destroy() end
	T.st = "not started"
	return n .. " folders out"
end
local function run(id)
	local J = pieces()
	local pack
	for try = 1, 6 do
		local ok, r = pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
		if ok then pack = r break end
		task.wait(4 * try)
	end
	if not pack then T.st = "nothing changed: the model does not load" return end
	local mesh = {}
	for _, p in pack:GetDescendants() do if p:IsA("MeshPart") then mesh[p.Name] = p end end
	for n in J do if not mesh[n] then T.st = "nothing changed: no mesh " .. n return end end
	local turn = turnOf(mesh["@LEANN@"])
	if not turn then T.st = "nothing changed: @LEANN@ has another shape than the file" return end
	local flip = CFrame.Angles(0, math.rad(turn), 0)
	T.undo()
	local f, sh, cells = Instance.new("Folder"), Instance.new("Folder"), {}
	f.Name, sh.Name = NAME, NAME
	f.Parent, sh.Parent = map().Landmarks, map().Buildings.Shell
	local function cell(x, z)
		local k = "Cell_" .. math.floor(x / 1024) .. "_" .. math.floor(z / 1024)
		if not cells[k] then cells[k] = Instance.new("Folder") cells[k].Name = k cells[k].Parent = f end
		return cells[k]
	end
	-- one clean master of every mesh
	for n, p in mesh do
		for _, x in p:GetChildren() do x:Destroy() end
		p.Anchored, p.CanTouch, p.TextureID, p.CastShadow, p.CanCollide, p.CanQuery, p.Transparency = true, false, "", false, false, false, 0
		p.CollisionFidelity, p.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
		local lk = J[n] and J[n].look
		if lk == "leaf" then p.Material, p.TextureID, p.Color, p.DoubleSided = Mat.Fabric, ATLAS, rgb(255, 255, 255), n == "dt_palm"
		elseif lk == "ccroad" then
			p.Material, p.Color = Mat.Concrete, rgb(196, 190, 180)
			local a = Instance.new("SurfaceAppearance")
			a.ColorMapContent = Content.fromUri("rbxassetid://106544653208747")
			a.Color, a.Parent = rgb(196, 190, 180), p
		elseif lk == "conc" then p.Material, p.Color = Mat.Concrete, rgb(255, 255, 255)
		elseif lk == "white" then p.Material, p.MaterialVariant, p.Color = Mat.SmoothPlastic, "CL_RoadPaintWorn", rgb(255, 255, 255)
		elseif lk == "night" then p.Material, p.Color, p.Transparency = Mat.Neon, rgb(82, 87, 97), 1 end
	end
	local base = {}
	for _, v in MS:GetDescendants() do if v:IsA("MaterialVariant") then base[v.Name] = v.BaseMaterial end end
	local roofs, walls = {}, {}
	for a, r, g, b in string.gmatch(ROOFS, "(%w+),(%d+),(%d+),(%d+)") do table.insert(roofs, { SHEET[a], rgb(tonumber(r), tonumber(g), tonumber(b)) }) end
	for a, r, g, b in string.gmatch(WALLS, "([%w:]+),(%d+),(%d+),(%d+)") do table.insert(walls, { a, rgb(tonumber(r), tonumber(g), tonumber(b)) }) end
	local ground = RaycastParams.new()
	ground.FilterType, ground.IgnoreWater = Enum.RaycastFilterType.Include, true
	ground.FilterDescendantsInstances = { workspace.Terrain }
	local function floorAt(x, z)
		if z > SAFE then return GY end
		local r = workspace:Raycast(V(x, 60, z), V(0, -90, 0), ground)
		return r and r.Position.Y or GY
	end
	local conc = MS:FindFirstChild("YgnConcreteBare", true)
	local n, list = 0, houses()
	for i, h in list do
		local y = floorAt(h.x, h.z)
		if y > 6 then -- (lower = open water: no house there)
			local at = CFrame.new(h.x, y, h.z) * CFrame.Angles(0, -h.t, 0)
			local kitHouse, one, name = h.form >= 5, h.form == 3 or h.form == 4, FORM[h.form]
			local rf = roofs[h.roof]
			if name ~= "" then
				local p = mesh[name]:Clone()
				local tall = h.form == 3 and h.e * (1 + 9 / @E1@) or h.form == 4 and h.e * (1 + 9 / @E2@) or h.rise
				p.Name = one and "House" or "Roof"
				p.Size = V(h.l, tall, h.w)
				p.CFrame = at * CFrame.new(0, (one and 0 or h.e) + tall / 2, 0) * flip
				p.Material, p.MaterialVariant, p.Color = base[rf[1]] or Mat.Metal, rf[1], rf[2]
				p.CanCollide, p.CastShadow = one, not one
				p.Parent = cell(h.x, h.z)
				n = n + 1
			end
			if not one then
				local w, flat = walls[h.wall], name == ""
				local v = string.match(w[1], "^KIT:(%w+)")
				local p = Instance.new("Part")
				p.Name = v or "Wall"
				p.Anchored, p.CanTouch, p.TopSurface, p.BottomSurface = true, false, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
				local mv = v and "YgnRenderWeathered" or w[1]
				p.Material, p.MaterialVariant, p.Color = base[mv] or Mat.Plaster, mv, w[2]
				p.Size = V(h.l - 2 * EAVE - (v and 0.4 or 0), h.e + 0.9, h.w - 2 * EAVE - (v and 0.4 or 0))
				p.CFrame = at * CFrame.new(0, (h.e - 0.1 - 1) / 2, 0)
				if flat and conc then
					local t = Instance.new("Texture")
					t.Face, t.Texture, t.StudsPerTileU, t.StudsPerTileV, t.Color3 = Enum.NormalId.Top, conc.ColorMap, conc.StudsPerTile, conc.StudsPerTile, rgb(196, 192, 184)
					t.Parent = p
				end
				if v then p:SetAttribute("T", "S" .. math.floor(h.x / 256) .. "_" .. math.floor(h.z / 256)) end
				p.Parent = v and sh or cell(h.x, h.z)
				n = n + 1
			end
		end
		if i % 150 == 0 then T.st = "houses " .. i .. " of " .. #list task.wait() end
	end
	-- a tree of the bridge tool that stands where a house is now waits in ServerStorage
	local st = Instance.new("Folder")
	st.Name, st.Parent = STORE, SS
	local side, moved = bridge():FindFirstChild("DalaSide"), 0
	for _, p in side and side:GetDescendants() or {} do
		if p:IsA("BasePart") and p.Name == "Tree" then
			for _, h in list do
				local dx, dz = p.Position.X - h.x, p.Position.Z - h.z
				local c, s = math.cos(h.t), math.sin(h.t)
				if math.abs(dx * c + dz * s) < h.l / 2 + 4 and math.abs(dz * c - dx * s) < h.w / 2 + 4 then
					local o = Instance.new("ObjectValue")
					o.Name, o.Value, o.Parent = "Home33", p.Parent, p
					p.Parent = st
					moved = moved + 1
					break
				end
			end
		end
	end
	if moved == 0 then st:Destroy() end
	local green = trees()
	for i, t in green do
		local y = floorAt(t.x, t.z)
		if y > 6 then
			local j, k = J[t.m], V(t.r, t.h, t.r)
			local p = mesh[t.m]:Clone()
			p.Name, p.Size = "Tree", j.size * k
			p.CFrame = CFrame.new(t.x, y - 0.3, t.z) * CFrame.Angles(0, t.t, 0) * CFrame.new(j.mid * k) * flip
			p.Parent = cell(t.x, t.z)
			n = n + 1
		end
		if i % 200 == 0 then T.st = "trees " .. i .. " of " .. #green task.wait() end
	end
	for name, j in J do
		if j.look == "ccroad" or j.look == "conc" or j.look == "white" or j.look == "night" then
			local p = mesh[name]:Clone()
			p.Size, p.CFrame = V(math.max(j.size.X, 0.05), math.max(j.size.Y, 0.05), math.max(j.size.Z, 0.05)), CFrame.new(j.mid) * flip
			if j.look == "night" then p.Name = "NWH" CS:AddTag(p, "FacadeNight") end
			p.Parent = f
			n = n + 1
		end
	end
	-- the first row: kit tiles, built near the camera by YangonKitStream
	local d = Instance.new("Folder")
	d.Name = DATA
	local function str(name, value) local s = Instance.new("StringValue") s.Name, s.Value, s.Parent = name, value, d end
	str("Meta", META)
	for name, value in string.gmatch(KIT, "(%d+_%d+) (%S+)") do str(name, value) end
	d.Parent = RS.YgnKit
	T.st = "DONE: " .. n .. " parts, " .. moved .. " old trees moved. " .. T.count()
end
function T.go(id)
	if not bridge() then return "nothing changed: DalaBridge29 is not in" end
	T.st = "started"
	task.spawn(function()
		local ok, e = pcall(run, id)
		if not ok then T.st = "FAILED: " .. tostring(e) .. " (T.undo() takes out what is there)" end
	end)
	return "started, read T.say()"
end
return T
--==GROUND==--
--[[ DalaTown33Ground (Studio, Edit; 1 Jan 2027): the ground under DalaTown33, from the satellite: dirt lanes, yards, grass, ponds, the ditch beside the
	south road, land south of z 51,200 where the map ended. Made by tools/yangon/city/dala_town33_out.py (never edit this file by hand).
	G = loadstring(this text)()
	G.go()     works by itself in small steps; read G.say() until it says DONE
	G.go(true) counts only
	G.undo()   every piece of ground as it was (this session only; otherwise the version before the save)
	North of z @SAFE@ only the colour of the ground changes, never its height (houses and trees of the riverside stand on it); ponds are the exception.
	Left alone: the river, everything DalaTown31 has on the ground, the low end of the bridge, the riverside's own houses. ]]
local G = { st = "not started" }
local T, M, V = workspace.Terrain, Enum.Material, Vector3.new
local X0, Z0, NX, NZ, GY, SAFE = @X0@, @Z0@, @NX@, @NZ@, @GY@, @SAFE@
-- north ponds: box and water level (all others 12.4)
local PONDS = "@PONDS@"
local LOOK = { L = M.Grass, D = M.LeafyGrass, P = M.Ground, E = M.Salt, C = M.Concrete, M = M.Mud, R = M.Ground }
local B64 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
local VAL = {}
for i = 1, 64 do VAL[string.byte(B64, i)] = i - 1 end
-- a row of 4-stud columns: letter + how many
local ROWS = [[
$GROUNDTEXT$
]]
local back = {}
local Y0, NY, N = -16, 18, 64
function G.say() return G.st end
function G.undo()
	for i = #back, 1, -1 do T:PasteRegion(back[i][1], back[i][2], true) end
	local n = #back
	table.clear(back)
	G.st = "not started"
	return n .. " pieces back"
end
local function run(count)
	local rows, ponds = {}, {}
	for r in string.gmatch(ROWS, "[^\n]+") do
		local line, k = {}, 1
		while k <= #r do
			local c, n = string.sub(r, k, k), VAL[string.byte(r, k + 1)]
			k = k + 2
			if n >= 48 then n = (n - 48) * 64 + VAL[string.byte(r, k)] k = k + 1 end
			for _ = 1, n do table.insert(line, c) end
		end
		assert(#line == NX, "row " .. #rows + 1 .. " has " .. #line)
		table.insert(rows, line)
	end
	assert(#rows == NZ, "rows " .. #rows)
	for a, b, c, d, l in string.gmatch(PONDS, "([%d%.]+),([%d%.]+),([%d%.]+),([%d%.]+),([%d%.%-]+)") do table.insert(ponds, { tonumber(a), tonumber(b), tonumber(c), tonumber(d), tonumber(l) }) end
	local cols, tiles = 0, 0
	for tz = 0, NZ - 1, N do
		for tx = 0, NX - 1, N do
			local nx, nz = math.min(N, NX - tx), math.min(N, NZ - tz)
			local x0, z0 = X0 + tx * 4, Z0 + tz * 4
			local reg = Region3.new(V(x0, Y0, z0), V(x0 + nx * 4, Y0 + NY * 4, z0 + nz * 4))
			local mat, occ = T:ReadVoxels(reg, 4)
			local any = false
			for z = 1, nz do
				local wz = z0 + z * 4 - 2
				for x = 1, nx do
					local c = rows[tz + z][tx + x]
					if c ~= "." and c ~= "F" then
						local h, top, wet = nil, nil, false
						for y = NY, 1, -1 do
							local k = mat[x][y][z]
							if k == M.Water then wet = true
							elseif k ~= M.Air and occ[x][y][z] > 0 then h, top = Y0 + (y - 1) * 4 + occ[x][y][z] * 4, y break end
						end
						local look = LOOK[c]
						if c == "w" then
							local lev, wx = 12.4, x0 + x * 4 - 2
							for _, p in ponds do if wx > p[1] and wx < p[3] and wz > p[2] and wz < p[4] then lev = p[5] end end
							for y = 1, NY do
								local lo = Y0 + (y - 1) * 4
								local bed, fill = math.clamp((lev - 6 - lo) / 4, 0, 1), math.clamp((lev - lo) / 4, 0, 1)
								if bed >= 0.5 then mat[x][y][z], occ[x][y][z] = M.Mud, 1
								elseif fill > 0.02 then mat[x][y][z], occ[x][y][z] = M.Water, fill
								else mat[x][y][z], occ[x][y][z] = M.Air, 0 end
							end
							any = true
							cols = cols + 1
						elseif wz < SAFE then
							if h and not wet then
								for y = math.max(top - 1, 1), top do if mat[x][y][z] ~= M.Air then mat[x][y][z] = look end end
								any = true
								cols = cols + 1
							end
						else
							local g = c == "R" and GY - 0.4 or GY
							if h and wz < SAFE + 120 then g = h + (g - h) * (wz - SAFE) / 120 end
							for y = 1, NY do
								local fl = math.clamp((g - (Y0 + (y - 1) * 4)) / 4, 0, 1)
								if fl < 0.02 then mat[x][y][z], occ[x][y][z] = M.Air, 0 else mat[x][y][z], occ[x][y][z] = look, fl end
							end
							any = true
							cols = cols + 1
						end
					end
				end
			end
			if any and not count then
				local lo = Vector3int16.new(x0 / 4, Y0 / 4, z0 / 4)
				table.insert(back, { T:CopyRegion(Region3int16.new(lo, Vector3int16.new(x0 / 4 + nx - 1, Y0 / 4 + NY - 1, z0 / 4 + nz - 1))), lo })
				T:WriteVoxels(reg, 4, mat, occ)
			end
			tiles = tiles + 1
			G.st = "ground " .. tiles
			task.wait()
		end
	end
	G.st = "DONE: " .. cols .. " columns" .. (count and " would change" or "")
end
function G.go(count)
	if #back > 0 then return "already in: G.undo() first" end
	G.st = "started"
	task.spawn(function()
		local ok, e = pcall(run, count)
		if not ok then G.st = "FAILED: " .. tostring(e) end
	end)
	return "started, read G.say()"
end
return G
