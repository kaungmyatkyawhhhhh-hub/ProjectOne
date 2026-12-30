--[[ The three petrol stations rebuilt (29 Dec 2026, owner: "all the gas stations are so unrealistic"). Kit: build/places29/gas/kit/HANDOVER.md
	Studio, Edit:	local G = <this text>()
	G.check()	reads only: which records go, does the new kit stand on a road
	G.run(modelId, { color = , normal = , rough = , metal = , glow = })	ids as numbers: gas_kit.glb and the five gas_*.png. Safe to run again
	G.undo()	old stations back, new ones out
	run: loads the kit, reads which way the upload turned each mesh and turns it back, builds workspace.Yangon1to1.Landmarks.GasStations29,
	takes the old boxes out of YgnKit.Data_P1P / P2P (old text kept in ServerStorage.GasUndo29). The old floors' unseen collision stays in
	the data: the new slab lies exactly on it. New Day keeps its old pavement strip on the far side of the road too.
	Night without client code: FacadeNight + Glow (WorldFx) for lamps, strip, FUEL panel and shop; LODLight + DayOff for the two lights a roof.
	(Lamps do not get the tag LampGlow: YangonRoadside would leave the street poles beside the station without a lamp.) ]]
local RS, SS, CS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("CollectionService")
local rgb = Color3.fromRGB
local G = {}
local NAME, UNDO = "GasStations29", "GasUndo29"

-- written by build_kit.py (option game), studs: middle of the mesh from the piece's origin, size, and where its surface's
-- weight lies off the middle (x, z, share of the size): that tells which way round a mesh is
local PIECE = {
	Canopy_A = { 0, 16.77, 0, 63.48, 3.84, 39.27, 0, 0 }, Strip_A = { 0, 17.085, 0, 63.42, 0.99, 39.21, 0, 0 },
	Lamps_A = { 0, 15.21, 0, 37.56, 0, 30.3, 0, 0 }, Slab_A = { -8, -1.605, -5.45, 102.0001, 3.21, 77.9001, 0.0446, -0.0046 },
	Canopy_B = { 0, 16.77, 0, 72.27, 3.84, 56.07, 0, 0 }, Strip_B = { 0, 17.085, 0, 72.21, 0.99, 56.01, 0, 0 },
	Lamps_B = { 0, 15.21, 0, 46.44, 0, 29.34, 0, 0 }, Slab_B = { 0, -2.745, -14.1, 102, 5.49, 102, 0, 0 },
	Slab_C = { 0.85, -2.235, -8.15, 100.3, 4.47, 67.9, 0.0389, 0.0322 }, Column = { 0, 7.815, 0, 2.52, 14.49, 2.52, -0.0045, 0 },
	Island = { 0, 1.4309, 0.937, 17.6223, 3.0418, 5.324, 0.0288, -0.1627 }, Pump = { 0, 2.9211, -0.0263, 3.6, 7.0577, 5.402, 0.001, 0.0046 },
	Board = { 0, 8.055, 0, 1.92, 16.29, 6, 0, 0 }, Digits = { 0, 8.7, 0, 1.146, 7.548, 3.7636, 0, 0 },
	Shop = { 0, 5.58, 0.525, 25.2, 11.16, 18.75, 0.0096, -0.0113 }, Clutter = { 0.255, 1.32, -1.6863, 2.25, 2.64, 5.0274, -0.0537, 0.0057 },
	Barrier = { 0, 1.71, 0, 6.27, 3.42, 1.62, -0.0003, 0 }, BarrierA = { 0.93, 1.68, 0, 8.28, 3.4005, 2.1782, 0.0403, 0.0464 },
}
local TILES = { P1P = { "135_113", "127_109", "128_109" }, P2P = { "136_95", "136_96" } }
-- records in the tile, records that stay (29 Dec; anything else = somebody changed the tile: stop)
local COUNT = { ["135_113"] = { 129, 15 }, ["127_109"] = { 64, 1 }, ["128_109"] = { 70, 0 }, ["136_95"] = { 1, 0 }, ["136_96"] = { 174, 46 } }
local ST = {
	{ name = "KabarAyeFuel", at = Vector3.new(34610.1, 62.31, 29135.6), yaw = -66.3, roof = "A", slab = "Slab_A", ix = 13.41, iz = 8.19, lx = 14,
		shop = { 29.9, -35.15 }, board = { -34, 28.2 },
		fold = { { -25.8, 31, 4 }, { -18.9, 31, -7 }, { 11.4, 31, 3 } }, aframe = { { -11.9, 31.5, 5 }, { -4.8, 31.5, -4 } } },
	{ name = "UniversityAveFuel", at = Vector3.new(32768.1, 61.29, 28081.8), yaw = 9.6, roof = "B", slab = "Slab_B", ix = 16.2, iz = 11.72, lx = 17,
		shop = { 37.94, -55.81 }, board = { 42, 16 },
		fold = { { -33, -6.8, 87 }, { -33.4, 0, 94 }, { -32.8, 6.7, 89 } }, aframe = { { -44, -22, 82 }, { 30, -33, 5 } } },
	{ name = "NewDayFuel", at = Vector3.new(34889.8, 42.67, 24612.9), yaw = 81.6, roof = "A", slab = "Slab_C", ix = 13.41, iz = 8.19, lx = 14,
		shop = { 7, -32.5 }, board = { 38, 4 },
		fold = { { -28, -3.4, 88 }, { -28.3, 3.5, 94 }, { -14, 21, 4 } }, aframe = { { -5.5, 21.2, -4 }, { 20, 21, 5 } } },
}
local function frame(s) return CFrame.new(s.at) * CFrame.Angles(0, math.rad(s.yaw), 0) end

---------------------------------------------------------------- the packed tiles: plain "B" records of 25 characters (YangonKitData)
local function cut(text, tile, i, j, codes, num)
	local keep, gone = {}, {}
	assert(#text % 25 == 0, "odd length")
	for p = 1, #text, 25 do
		local r = text:sub(p, p + 24)
		assert(r:sub(1, 1) == "B", "a record that is no box")
		local at = Vector3.new(num(r, 2, 4) / 500 - 16384 + i * tile, num(r, 6, 3) / 200 - 200, num(r, 9, 4) / 500 - 16384 + j * tile)
		local tall, code = num(r, 19, 3) / 200, codes[num(r, 25, 1) + 1]
		local mine, stay = false, false
		for _, s in ST do
			local q = frame(s):PointToObjectSpace(at)
			if math.abs(q.X) < 60 and math.abs(q.Z) < 68 and math.abs(q.Y) < 25 then
				mine = true
				local floor = tall > 3 and math.abs(q.Y + tall / 2) < 0.06
				stay = floor and (code == "WCOL" or (s.slab == "Slab_C" and q.Z > 40))
			end
		end
		table.insert((stay or not mine) and keep or gone, r)
	end
	return table.concat(keep), #keep, #gone
end
local function tiles(f)
	local KD = require(RS.Shared.YangonKitData)
	for d, list in TILES do
		local folder = RS.YgnKit["Data_" .. d]
		local meta = KD.meta(folder)
		for _, t in list do
			local v = folder[t]
			local kept = SS:FindFirstChild(UNDO) and SS[UNDO]:FindFirstChild(d .. " " .. t)
			local old = kept and kept.Value or v.Value -- (always from the first text: safe to run twice)
			local i, j = t:match("(%d+)_(%d+)")
			local new, k, g = cut(old, meta.tile, tonumber(i), tonumber(j), meta.codes, KD.num)
			local want = COUNT[t]
			assert(k + g == want[1] and k == want[2], string.format("tile %s: %d records, %d stay; expected %d, %d", t, k + g, k, want[1], want[2]))
			assert(v.Value == old or v.Value == new, "tile " .. t .. " is not as it was: stop")
			f(d .. " " .. t, v, old, new, k, g)
			task.wait()
		end
	end
end

-- what stands where: piece, x, y, z, turn
local function layout(s)
	local L = { { "Canopy_" .. s.roof, 0, 0, 0, 0 }, { "Strip_" .. s.roof, 0, 0, 0, 0 }, { "Lamps_" .. s.roof, 0, 0, 0, 0 }, { s.slab, 0, 0, 0, 0 } }
	local B = {} -- unseen boxes: x, y, z (middle), size
	for _, x in { -s.ix, s.ix } do
		for _, z in { -s.iz, s.iz } do
			table.insert(L, { "Column", x, 0, z, 0 })
			table.insert(L, { "Island", x, 0, z, z > 0 and 0 or 180 })
			table.insert(L, { "Pump", x - 3.9, 0.66, z, 0 })
			table.insert(L, { "Pump", x + 3.9, 0.66, z, 180 })
			table.insert(B, { x, 7.5, z, 1.9, 15, 1.9 })
			table.insert(B, { x, 0.23, z, 16.3, 0.86, 3.45 })
			for _, e in { -1, 1 } do
				table.insert(B, { x + 3.9 * e, 3.88, z, 3.6, 6.45, 1.65 })
				table.insert(B, { x + 8.7 * e, 1.4, z, 0.3, 2.9, 3.1 })
			end
		end
	end
	local a, b = s.shop, s.board
	table.insert(L, { "Shop", a[1], 0, a[2], 0 })
	table.insert(L, { "Clutter", a[1] - 14.25, 0, a[2] - 1.8, 0 })
	table.insert(L, { "Board", b[1], 0, b[2], 0 })
	table.insert(L, { "Digits", b[1], 0, b[2], 0 })
	table.insert(B, { a[1], 5.1, a[2], 22.5, 10.2, 15 })
	table.insert(B, { b[1], 8.1, b[2], 1.02, 16.2, 4.8 })
	table.insert(B, { b[1], 0.2, b[2], 1.92, 0.56, 6 })
	for _, q in s.fold do table.insert(L, { "Barrier", q[1], 0, q[2], q[3] }) end
	for _, q in s.aframe do table.insert(L, { "BarrierA", q[1], 0, q[2], q[3] }) end
	return L, B
end
local function onRoad(s) -- unseen boxes and barriers that stand on a road's collision
	local op, out, L, B = OverlapParams.new(), {}, layout(s)
	op.FilterType, op.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Yangon1to1.Roads, workspace.Yangon1to1.Buildings }
	local function test(what, cf, size)
		for _, h in workspace:GetPartBoundsInBox(cf, size, op) do table.insert(out, what .. " on " .. tostring(h:GetAttribute("RoadBox") or h.Name)) end
	end
	for _, b in B do test("box", frame(s) * CFrame.new(b[1], b[2] + 0.3, b[3]), Vector3.new(b[4], b[5], b[6])) end
	for _, l in L do
		local p = PIECE[l[1]]
		if l[1]:match("^Barrier") or l[1] == "Clutter" then test(l[1], frame(s) * CFrame.new(l[2], 0, l[4]) * CFrame.Angles(0, math.rad(l[5]), 0) * CFrame.new(p[1], p[2] + 0.3, p[3]), Vector3.new(p[4], p[5], p[6])) end
	end
	return out
end
function G.check()
	local o = {}
	tiles(function(n, _, old, new, k, g) table.insert(o, string.format("%s: %d go, %d stay, %d -> %d characters", n, g, k, #old, #new)) end)
	for _, s in ST do
		local r = onRoad(s)
		table.insert(o, s.name .. ": stands on roads or buildings: " .. #r .. " " .. table.concat(r, ", "))
	end
	return table.concat(o, "\n")
end
-- the uploaded kit
local function load(id)
	local m, err
	for try = 1, 6 do -- (fresh uploads often answer 502 for a while)
		local ok, r = pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
		if ok then m = r break end
		err = r
		task.wait(5 * try)
	end
	assert(m, "the model did not load: " .. tostring(err))
	local parts = {}
	for _, d in m:GetDescendants() do if d:IsA("MeshPart") then parts[d.Name] = d end end
	return m, parts
end
-- where the weight of the mesh's own surface lies (share of its size from its middle): the same sum as in build_kit.py
local function lean(part)
	local em = game:GetService("AssetService"):CreateEditableMeshAsync(part.MeshContent)
	local lo, hi, sum, area = Vector3.one * 1e9, Vector3.one * -1e9, Vector3.zero, 0
	for n, f in em:GetFaces() do
		local v = em:GetFaceVertices(f)
		local a, b, c = em:GetPosition(v[1]), em:GetPosition(v[2]), em:GetPosition(v[3])
		lo, hi = lo:Min(a):Min(b):Min(c), hi:Max(a):Max(b):Max(c)
		local w = (b - a):Cross(c - a).Magnitude
		sum, area = sum + (a + b + c) / 3 * w, area + w
		if n % 1500 == 0 then task.wait() end
	end
	em:Destroy()
	local o, size = sum / area - (lo + hi) / 2, hi - lo
	return o.X / size.X, o.Z / size.Z, size
end
local function turns(parts) -- 0 or 180 for the whole kit, proved on every mesh that is not the same both ways
	local votes, why = { [0] = 0, [180] = 0 }, {}
	for n, p in PIECE do
		assert(parts[n], "missing in the upload: " .. n)
		if math.max(math.abs(p[7]), math.abs(p[8])) > 0.02 then
			local x, z, size = lean(parts[n])
			local k = size.X / p[4]
			assert(math.abs(size.Y / p[5] / k - 1) < 0.03 and math.abs(size.Z / p[6] / k - 1) < 0.03, n .. " has other proportions than the file")
			local same, back = math.abs(x - p[7]) + math.abs(z - p[8]), math.abs(x + p[7]) + math.abs(z + p[8])
			assert(math.min(same, back) < 0.01, string.format("%s fits neither way (%.3f %.3f)", n, x, z))
			local t = same < back and 0 or 180
			votes[t] += 1
			table.insert(why, n .. " " .. t)
		end
	end
	assert(votes[0] + votes[180] >= 5 and (votes[0] == 0 or votes[180] == 0), "the meshes do not agree: " .. table.concat(why, ", "))
	return votes[180] > 0 and 180 or 0, table.concat(why, ", ")
end

local GLOW = { Lamps = 30, Strip = 1.6, Board = 2, Shop = 2 } -- WorldFx: EmissiveStrength at night = 0.7 of it, by day 0
local function dress(p, n, ids)
	local kind = n:match("^%a+")
	p.Name, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.TextureID = n, true, false, false, false, ""
	p.Material, p.Color, p.CastShadow = Enum.Material.SmoothPlastic, Color3.new(1, 1, 1), not (kind == "Lamps" or kind == "Digits" or kind == "Strip" or kind == "Slab")
	for _, c in p:GetChildren() do c:Destroy() end
	if kind == "Slab" then -- (corner colours = joints, repairs, oil: they only show without a SurfaceAppearance)
		p.Material, p.MaterialVariant, p.Color = Enum.Material.Concrete, "YgnLaneConcrete", rgb(214, 210, 200)
	elseif kind == "Digits" then
		p.Material, p.Color = Enum.Material.Neon, rgb(255, 58, 44)
		p.RenderFidelity = Enum.RenderFidelity.Precise -- (30 Dec) Automatic simplifies the thin strokes away: an empty board
	else
		local a = Instance.new("SurfaceAppearance")
		local function map(prop, id) a[prop] = Content.fromUri("rbxassetid://" .. id) end
		map("ColorMapContent", ids.color) map("NormalMapContent", ids.normal) map("RoughnessMapContent", ids.rough) map("MetalnessMapContent", ids.metal)
		if kind == "Strip" then a.Color = rgb(186, 38, 46) end
		if GLOW[kind] then
			map("EmissiveMaskContent", ids.glow)
			a.EmissiveTint = kind == "Strip" and rgb(255, 60, 62) or Color3.new(1, 1, 1)
			a.EmissiveStrength = 0
			p:SetAttribute("Glow", GLOW[kind])
			CS:AddTag(p, "FacadeNight")
		end
		a.Parent = p
	end
	if kind:match("^Barrier") or kind == "Clutter" then p.CanCollide, p.CanQuery = true, true end
end
local function build(s, kit, turn)
	local m, f, L, B = Instance.new("Model"), frame(s), layout(s)
	m.Name = s.name
	for _, l in L do
		local p, e = kit[l[1]]:Clone(), PIECE[l[1]]
		p.Size = Vector3.new(e[4], math.max(e[5], 0.05), e[6])
		p.CFrame = f * CFrame.new(l[2], l[3], l[4]) * CFrame.Angles(0, math.rad(l[5]), 0) * CFrame.new(e[1], e[2], e[3]) * CFrame.Angles(0, math.rad(turn), 0)
		p.Parent = m
		if l[1]:match("^Lamps") then
			for _, x in { -s.lx, s.lx } do
				local a, q = Instance.new("Attachment"), Instance.new("SpotLight")
				a.Name, a.Parent = "RoofLight", p
				a.WorldCFrame = f * CFrame.new(x, 14.8, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
				q.Face, q.Color, q.Brightness, q.Range, q.Angle, q.Shadows, q.Enabled = Enum.NormalId.Front, rgb(250, 248, 242), 7, 60, 160, false, false
				for _, t in { "LODLight", "DayOff", "LowKeep" } do CS:AddTag(q, t) end
				q.Parent = a
			end
			-- what the floor throws back: ceiling, columns and pumps (LowKeep: WorldFx leaves these three on in Low mode too)
			local a, q = Instance.new("Attachment"), Instance.new("PointLight")
			a.Name, a.Parent = "RoofBounce", p
			a.WorldCFrame = f * CFrame.new(0, 7, 6)
			q.Color, q.Brightness, q.Range, q.Shadows, q.Enabled = rgb(250, 248, 242), 1.6, 55, false, false
			for _, t in { "LODLight", "DayOff", "LowKeep" } do CS:AddTag(q, t) end
			q.Parent = a
		end
	end
	local solid = Instance.new("Folder")
	solid.Name, solid.Parent = "Solids", m
	for _, b in B do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.Transparency, p.CanTouch, p.CastShadow = "GasSolid", true, 1, false, false
		p.Size, p.CFrame = Vector3.new(b[4], b[5], b[6]), f * CFrame.new(b[1], b[2], b[3])
		p.Parent = solid
	end
	m.WorldPivot = f
	return m, #L, #B
end

function G.run(modelId, ids)
	for _, k in { "color", "normal", "rough", "metal", "glow" } do assert(tonumber(ids[k]), "no picture id: " .. k) end
	assert(game:GetService("MaterialService"):FindFirstChild("YgnLaneConcrete", true), "MaterialVariant YgnLaneConcrete is missing")
	tiles(function() end) -- (everything as expected? else it stops here, before any change)
	local src, kit = load(modelId)
	local turn, why = turns(kit)
	local lands, home, out, models = workspace.Yangon1to1.Landmarks, Instance.new("Folder"), {}, {}
	home.Name = NAME
	for n in PIECE do dress(kit[n], n, ids) end
	for _, s in ST do
		local m, a, b = build(s, kit, turn)
		table.insert(models, m)
		table.insert(out, string.format("%s %d meshes %d boxes", m.Name, a, b))
		task.wait()
	end
	src:Destroy()
	if lands:FindFirstChild(NAME) then lands[NAME]:Destroy() end
	home.Parent = lands
	for _, m in models do
		m.Parent = home
		for _, p in m:GetChildren() do -- after parenting (it does not stick before)
			if p:IsA("MeshPart") then p.CollisionFidelity, p.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic end
		end
		task.wait()
	end
	local store, gone = SS:FindFirstChild(UNDO) or Instance.new("Folder"), 0
	store.Name, store.Parent = UNDO, SS
	tiles(function(n, v, old, new, _, g)
		if not store:FindFirstChild(n) then
			local k = Instance.new("StringValue")
			k.Name, k.Value, k.Parent = n, old, store
		end
		v.Value = new
		gone += g
	end)
	return "OK turned back " .. turn .. " (" .. why .. "); " .. table.concat(out, "; ") .. "; old records out: " .. gone
end

function G.undo()
	local store, n = SS:FindFirstChild(UNDO), 0
	if store then
		tiles(function(name, v, old) if store:FindFirstChild(name) then v.Value = old n += 1 end end)
		store:Destroy()
	end
	local home = workspace.Yangon1to1.Landmarks:FindFirstChild(NAME)
	if home then home:Destroy() end
	return "undone: " .. n .. " tiles as before, new stations " .. (home and "removed" or "were not there")
end
return G
