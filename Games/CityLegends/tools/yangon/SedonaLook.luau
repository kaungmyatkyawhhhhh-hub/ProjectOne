--!strict
--[[
	SedonaLook (Studio; 2026-11-29). Owner, after the Novotel look pass: "now do the same for sedona and the central".
	The Sedona model (tools/yangon/city/sedona3d.py -> Landmarks.Sedona) is one-colour meshes: white grid walls with blue
	squares, smooth dark roofs, a bare grey pool deck. This tool dresses it from the dated photos
	(build/landmarks/sedona/refs/: sedonamyanmar.com 2023-12 pool view and the 2023-2026 exterior set):

	  - Garden Wing: a window-tile panel over every wall (cream render, a wide green-tinted window group per bay, sills),
	    a glazed-base tile on the ground storey. The panels are fitted by probing the model's own collision walls
	    (the walls stand on OSM way 374512164), so floors and heights follow the model.
	  - roofs: clay tiles on the hip roofs, and the stepped end towers with their own tiled roofs
	  - Inya Wing: glass-wall and portal-frame tiles on the two outer slabs
	  - pool deck: the thatched pool bar, dark-shingled pavilions, red parasols, teak loungers, toddy palms, stone paving
	  - forecourt: parked cars in the painted bays, toddy palms along the wing

	Everything new is in Landmarks.SedonaLook (no collisions except the cars and pavilions). The old meshes are only
	re-coloured; their first colours are kept in attributes and undo() puts them back.
	Needs: ServerStorage.ClaudeTools.LandmarkLook, ServerStorage.SedonaKit (PoolBar, Pavilion, ParasolRed, LoungerTeak),
	the Novo materials (NovoGranite, NovoPoolTile), the map's kits.

	local S = require(ServerStorage.ClaudeTools.SedonaLook:Clone())
	S.build()   -- yields; returns a summary
	S.undo()
]]
local ServerStorage = game:GetService("ServerStorage")

local M = {}
local NAME = "SedonaLook"

local TEX = {
	garden = "rbxassetid://86954390712518", -- 2 bays x 2 floors, 22 x 19.8
	podium = "rbxassetid://81163795933714", -- 2 bays x 1 storey, 22 x 13.5
	inya = "rbxassetid://101325482031661", -- 2 bays x 2 floors, 24 x 19.8
	curtain = "rbxassetid://102172112345399", -- (the Novotel glass-wall tile) 2 bays x 2 floors
}
local GROUND, FLOOR = 13.5, 9.9
local CREAM = Color3.fromRGB(242, 238, 226)
local TILE = Color3.fromRGB(182, 72, 52) -- (Mar 2025 drone photo: the tiles are a clear terracotta red)

-- OSM way 374512164 (Garden Wing) and 452876267 (Inya Wing) in world x, z; both turn the same way (outside = left)
local GARDEN = { { 34833.6, 26484.5 }, { 34822.3, 26605.3 }, { 34832.6, 26607.2 }, { 34816.0, 26761.7 }, { 34879.9, 26810.7 }, { 34865.3, 26965.5 }, { 35009.5, 27081.4 }, { 35051.6, 27026.2 }, { 34932.8, 26934.8 }, { 34941.3, 26858.1 }, { 35070.5, 26791.8 }, { 35043.8, 26728.0 }, { 34940.5, 26777.4 }, { 34884.1, 26732.5 }, { 34894.6, 26625.3 }, { 34954.6, 26631.3 }, { 34957.3, 26596.8 }, { 34911.9, 26591.4 }, { 34919.7, 26519.7 }, { 34945.5, 26522.4 }, { 34948.4, 26497.2 } }
local TOWER = { { 35089.2, 27172.1 }, { 35221.1, 27011.4 }, { 35164.2, 26965.4 }, { 35032.4, 27126.2 } }
-- OSM way 244944721: the lagoon pool
local POOL = { { 35007, 26938 }, { 35020, 26948 }, { 35027, 26958 }, { 35030, 26973 }, { 35038, 26986 }, { 35047, 26994 }, { 35059, 26999 }, { 35072, 26998 }, { 35082, 26992 }, { 35092, 26983 }, { 35095, 26971 }, { 35096, 26950 }, { 35098, 26931 }, { 35102, 26911 }, { 35094, 26907 }, { 35096, 26899 }, { 35094, 26891 }, { 35088, 26888 }, { 35082, 26888 }, { 35077, 26892 }, { 35075, 26900 }, { 35064, 26897 }, { 35055, 26904 }, { 35046, 26907 }, { 35028, 26903 }, { 35017, 26900 }, { 35004, 26905 }, { 34997, 26917 }, { 34998, 26930 } }

local function v2(p: { number }): Vector2
	return Vector2.new(p[1], p[2])
end

function M.undo(): string
	local lm = workspace.Yangon1to1.Landmarks
	local n = 0
	local old = lm:FindFirstChild(NAME)
	if old then
		old:Destroy()
		n += 1
	end
	local sed = lm:FindFirstChild("Sedona")
	local meshes = sed and sed:FindFirstChild("Meshes")
	for _, m in if meshes then meshes:GetChildren() else {} do
		if m:IsA("BasePart") and m:GetAttribute("LookOrigColor") then
			m.Color = m:GetAttribute("LookOrigColor") :: Color3
			m.Material = (Enum.Material :: any)[m:GetAttribute("LookOrigMaterial") :: string]
			m.MaterialVariant = ""
			local sa = m:FindFirstChild("LookSA")
			if sa then
				sa:Destroy()
			end
			m:SetAttribute("LookOrigColor", nil)
			m:SetAttribute("LookOrigMaterial", nil)
			n += 1
		end
	end
	return "undone " .. n
end

function M.build(): string
	M.undo()
	local L = require(ServerStorage.ClaudeTools.LandmarkLook:Clone()) :: any
	local lm = workspace.Yangon1to1.Landmarks
	local sed = lm.Sedona
	local rp = RaycastParams.new()
	rp.FilterDescendantsInstances = { sed.Collide }
	rp.FilterType = Enum.RaycastFilterType.Include
	local root = Instance.new("Model")
	root.Name = NAME
	root:SetAttribute("Built", "2026-11-29")
	root:SetAttribute("Source", "tools/yangon/SedonaLook.luau")
	local notes = {}

	---------------------------------------------------------------- 1. re-colour the old meshes
	local function recolor(code: string, color: Color3, mat: Enum.Material, variant: string?)
		for _, m in sed.Meshes:GetChildren() do
			if m:IsA("BasePart") and m.Name == code then
				m:SetAttribute("LookOrigColor", m.Color)
				m:SetAttribute("LookOrigMaterial", m.Material.Name)
				m.Color, m.Material = color, mat
				m.MaterialVariant = variant or ""
			end
		end
	end
	recolor("TER", TILE, Enum.Material.ClayRoofTiles) -- the hip roofs: clay tiles
	-- The big hip roofs are the EAV meshes, and their dark colour is baked into the mesh (vertex colours): Color only
	-- multiplies it, so they stayed navy. A SurfaceAppearance replaces the baked colour: tile red, as on the 2025 photo.
	local function reskin(code: string, mat: Enum.Material, tint: Color3)
		recolor(code, Color3.new(1, 1, 1), mat)
		for _, m in sed.Meshes:GetChildren() do
			if m:IsA("MeshPart") and m.Name == code then
				local sa = Instance.new("SurfaceAppearance")
				sa.Name = "LookSA"
				sa.ColorMap = "rbxassetid://78002373311346" -- (the stone-panel tile: its joints read as courses)
				sa.Color = tint
				sa.Parent = m
			end
		end
	end
	reskin("EAV", Enum.Material.ClayRoofTiles, Color3.fromRGB(255, 118, 88))
	-- the pool deck: terracotta-salmon pavers (Jun 2026 photo); the old box loungers melt into it
	reskin("PAV", Enum.Material.Pavement, Color3.fromRGB(255, 196, 160))
	reskin("WOD", Enum.Material.Pavement, Color3.fromRGB(255, 196, 160))
	recolor("POL", Color3.fromRGB(226, 246, 248), Enum.Material.CeramicTiles, L.variant("NovoPoolTile"))
	recolor("ROF", Color3.fromRGB(168, 166, 160), Enum.Material.Concrete) -- flat roofs: grey, not white

	---------------------------------------------------------------- 2. the ground plane (from the collision ground)
	local function down(x: number, z: number, from: number): number?
		local r = workspace:Raycast(Vector3.new(x, from, z), Vector3.new(0, -from, 0), rp)
		return r and r.Position.Y
	end
	local sxx, sxz, szz, sx, sz, sy, sxy, szy, sn = 0, 0, 0, 0, 0, 0, 0, 0, 0
	local function addGround(x: number, z: number, y: number)
		local dx, dz = x - 34950, z - 26800
		sxx += dx * dx; sxz += dx * dz; szz += dz * dz; sx += dx; sz += dz; sy += y; sxy += dx * y; szy += dz * y; sn += 1
	end
	local function sides(poly: { { number } }, f: (a: Vector2, b: Vector2, u: Vector2, n: Vector2, len: number, i: number) -> ())
		for i = 1, #poly do
			local a, b = v2(poly[i]), v2(poly[i % #poly + 1])
			local d = b - a
			local u = d.Unit
			f(a, b, u, Vector2.new(-u.Y, u.X), d.Magnitude, i)
		end
	end
	sides(GARDEN, function(a, b, u, n, len)
		for t = 6, len - 6, 24 do
			local p = a + u * t + n * 8
			local y = down(p.X, p.Y, 120)
			if y and y < 58 then
				addGround(p.X, p.Y, y)
			end
		end
	end)
	-- least squares plane y = c0 + cx * dx + cz * dz
	local c0, cx, cz = 48, 0, 0
	if sn >= 6 then
		local a11, a12, a13, a22, a23, a33 = sxx, sxz, sx, szz, sz, sn
		local b1, b2, b3 = sxy, szy, sy
		local det = a11 * (a22 * a33 - a23 * a23) - a12 * (a12 * a33 - a23 * a13) + a13 * (a12 * a23 - a22 * a13)
		if math.abs(det) > 1e-6 then
			cx = (b1 * (a22 * a33 - a23 * a23) - a12 * (b2 * a33 - a23 * b3) + a13 * (b2 * a23 - a22 * b3)) / det
			cz = (a11 * (b2 * a33 - a23 * b3) - b1 * (a12 * a33 - a23 * a13) + a13 * (a12 * b3 - b2 * a13)) / det
			c0 = (a11 * (a22 * b3 - b2 * a23) - a12 * (a12 * b3 - b2 * a13) + b1 * (a12 * a23 - a22 * a13)) / det
		end
	end
	local function ground(x: number, z: number): number
		return c0 + cx * (x - 34950) + cz * (z - 26800)
	end
	table.insert(notes, string.format("ground %.1f (+%.4f x, +%.4f z; %d samples)", c0, cx, cz, sn))

	---------------------------------------------------------------- 3. Garden Wing: window panels fitted to the walls
	local skins = L.folder(root, "GardenWing")
	-- floors of wall standing at a point of an edge (0 = no wall above the ground storey)
	local function floorsAt(p: Vector2, n: Vector2): number
		local g = ground(p.X, p.Y)
		local o = p + n * 14
		for k = 14, 1, -1 do
			local y = g + GROUND + k * FLOOR - 4
			if workspace:Raycast(Vector3.new(o.X, y, o.Y), Vector3.new(-n.X * 20, 0, -n.Y * 20), rp) then
				return k
			end
		end
		return 0
	end
	local panels = 0
	sides(GARDEN, function(a, b, u, n, len, i)
		-- samples along the edge, runs of equal height, the joins found by bisection
		local step = 11
		local count = math.max(1, math.floor(len / step))
		local runs = {} :: { { t0: number, t1: number, k: number } }
		local prevT, prevK = nil :: number?, nil :: number?
		for s = 0, count - 1 do
			local t = (s + 0.5) / count * len
			local k = floorsAt(a + u * t, n)
			if prevK == nil then
				table.insert(runs, { t0 = 0, t1 = len, k = k })
			elseif k ~= prevK then
				local lo, hi = prevT :: number, t
				for _ = 1, 5 do
					local mid = (lo + hi) / 2
					if floorsAt(a + u * mid, n) == prevK then
						lo = mid
					else
						hi = mid
					end
				end
				runs[#runs].t1 = (lo + hi) / 2
				table.insert(runs, { t0 = (lo + hi) / 2, t1 = len, k = k })
			end
			prevT, prevK = t, k
		end
		for _, r in runs do
			local p, q = a + u * r.t0, a + u * r.t1
			local mid = (p + q) / 2
			local g = ground(mid.X, mid.Y)
			local seg = (q - p).Magnitude
			if seg > 3 then
				-- a deck or terrace against the wall (the pool side) hides the lower floors
				local out = mid + n * 7
				local hit = down(out.X, out.Y, g + GROUND + 80)
				local deck = if hit and hit > g + 5 then hit else nil
				if not deck then
					L.skin(skins, "Base", p, q, g - 1.5, g + GROUND, 0.25, TEX.podium, 22, 14.2, { left = true, extend = 0.3, color = CREAM, exact = false })
				end
				if r.k > 0 then
					local y0 = math.max(g + GROUND, (deck or 0) - 0.5)
					local y1 = g + GROUND + r.k * FLOOR
					local skin = L.skin(skins, "Wall", p, q, y0, y1, 1.5, nil, 22, 19.8, { left = true, extend = 1.6, color = CREAM })
					local t = Instance.new("Texture")
					t.Texture = TEX.garden
					t.Face = Enum.NormalId.Front
					t.StudsPerTileU = skin.Size.X / math.max(1, math.round(skin.Size.X / 22))
					t.StudsPerTileV = FLOOR * 2 -- (the V origin is the top edge, so the floors line up from the eave down)
					t.Parent = skin
					-- the eave band over it
					L.skin(skins, "EaveBand", p, q, y1, y1 + 1.7, 1.7, nil, 22, 2, { left = true, extend = 1.8, color = Color3.fromRGB(250, 248, 240) })
					panels += 1
				end
			end
		end
		task.wait()
	end)
	table.insert(notes, panels .. " wall panels")

	---------------------------------------------------------------- 4. stepped end towers with their own tiled roofs
	local roofs = L.folder(root, "RoofTowers")
	local function endTower(cxw: number, czw: number, yaw: number, w: number, d: number, floors: number)
		local g = ground(cxw, czw)
		local y0 = g + GROUND + floors * FLOOR - 2
		local h = FLOOR * 2 + 2
		local cf = CFrame.new(cxw, y0 + h / 2, czw) * CFrame.Angles(0, math.rad(yaw), 0)
		local body = L.part(roofs, "Tower", Vector3.new(w, h, d), cf, CREAM, Enum.Material.SmoothPlastic, L.deco({ CastShadow = true }))
		L.tex(body, TEX.garden, 22, FLOOR * 2, nil, nil, false)
		local top = y0 + h
		L.part(roofs, "Eave", Vector3.new(w + 9, 0.8, d + 9), CFrame.new(cxw, top + 0.4, czw) * CFrame.Angles(0, math.rad(yaw), 0), Color3.fromRGB(92, 62, 46), Enum.Material.Wood, L.deco())
		L.pyramid(roofs, "Roof", cxw, top + 0.8, czw, yaw, w + 9, d + 9, 11, TILE, Enum.Material.ClayRoofTiles)
		-- the little upper tier, as on the photos
		local w2, d2 = w * 0.42, d * 0.42
		L.part(roofs, "Lantern", Vector3.new(w2, 7, d2), CFrame.new(cxw, top + 9, czw) * CFrame.Angles(0, math.rad(yaw), 0), CREAM, Enum.Material.SmoothPlastic, L.deco())
		L.part(roofs, "Eave", Vector3.new(w2 + 6, 0.6, d2 + 6), CFrame.new(cxw, top + 12.6, czw) * CFrame.Angles(0, math.rad(yaw), 0), Color3.fromRGB(92, 62, 46), Enum.Material.Wood, L.deco())
		L.pyramid(roofs, "Roof", cxw, top + 12.9, czw, yaw, w2 + 6, d2 + 6, 7, TILE, Enum.Material.ClayRoofTiles)
	end
	endTower(34858, 26512, -5.3, 52, 38, 9) -- north arm's end
	endTower(35013.4, 27040.0, 51.2, 54, 38, 10) -- south arm's end
	endTower(35037.6, 26770.0, 117.2, 50, 38, 10) -- east arm's end
	endTower(34854, 26690, -6.1, 52, 34, 10) -- north arm, by the middle pavilion
	endTower(34920, 26985, 51.2, 54, 34, 10) -- south arm, by the middle pavilion

	---------------------------------------------------------------- 5. Inya Wing: tiles on the two outer slabs
	local tower = L.folder(root, "InyaWing")
	local P0, P1, P2, P3 = v2(TOWER[1]), v2(TOWER[2]), v2(TOWER[3]), v2(TOWER[4])
	local function slab(a: number, b: number): { Vector2 }
		return { P0:Lerp(P1, a), P0:Lerp(P1, b), P3:Lerp(P2, b), P3:Lerp(P2, a) }
	end
	local tg = ground((P0.X + P2.X) / 2, (P0.Y + P2.Y) / 2)
	for _, def in { { 0.0, 0.4, 24, TEX.curtain, 16, -1.5, 1 }, { 0.6, 1.0, 27, TEX.inya, 24, 0, 2 } } do
		local s = slab(def[1], def[2])
		local top = tg + GROUND + def[3] * FLOOR
		for i = 1, 4 do
			local a, b = s[i], s[i % 4 + 1]
			-- (the inner end, against the middle slab, is skipped)
			local inner = (def[7] == 1 and i == 2) or (def[7] == 2 and i == 4)
			if not inner then
				local skin = L.skin(tower, "Wall", a, b, tg + GROUND, top, 2.1 + def[6], nil, 22, 19.8, { left = true, extend = 2.1 + def[6], color = CREAM })
				local t = Instance.new("Texture")
				t.Texture = def[4]
				t.Face = Enum.NormalId.Front
				t.StudsPerTileU = skin.Size.X / math.max(1, math.round(skin.Size.X / def[5]))
				t.StudsPerTileV = FLOOR * 2
				t.Parent = skin
			end
		end
	end

	---------------------------------------------------------------- 6. the pool deck
	local pool = L.folder(root, "PoolDeck")
	local KIT = "SedonaKit"
	local cxp, czp = 0, 0
	for _, p in POOL do
		cxp += p[1] / #POOL
		czp += p[2] / #POOL
	end
	-- The deck (the podium roof, 3 storeys up) has only its outer walls as collision, so its outline is read from
	-- inside: rays from the pool's middle, under the deck, out to the podium's walls and the wings. A floor is added.
	local deckY = 79.5
	do
		local probe = workspace:Raycast(Vector3.new(34960, 300, 26860), Vector3.new(0, -300, 0), rp)
		if probe and probe.Position.Y > 70 and probe.Position.Y < 95 then
			deckY = probe.Position.Y
		end
	end
	local area = 0
	for i = 1, #POOL do
		local a, b = POOL[i], POOL[i % #POOL + 1]
		area += a[1] * b[2] - b[1] * a[2]
	end
	local poolOut = if area > 0 then -1 else 1 -- (times the left normal = away from the water)
	local RAYS = 96
	local radius = table.create(RAYS, 0)
	local origin = Vector3.new(cxp, deckY - 10, czp)
	for k = 0, RAYS - 1 do
		local ang = k / RAYS * math.pi * 2
		local r = workspace:Raycast(origin, Vector3.new(math.cos(ang), 0, math.sin(ang)) * 400, rp)
		radius[k + 1] = if r then (r.Position - origin).Magnitude else 0
	end
	local function inDeck(x: number, z: number, margin: number): boolean
		local dx, dz = x - cxp, z - czp
		local k = (math.atan2(dz, dx) % (math.pi * 2)) / (math.pi * 2) * RAYS
		local k0 = math.floor(k) % RAYS
		local k1 = (k0 + 1) % RAYS
		local f = k - math.floor(k)
		local rad = math.min(radius[k0 + 1], radius[k1 + 1], radius[k0 + 1] + (radius[k1 + 1] - radius[k0 + 1]) * f)
		return math.sqrt(dx * dx + dz * dz) < rad - margin
	end
	local function inPool(x: number, z: number, margin: number): boolean
		if (Vector2.new(x, z) - Vector2.new(35034, 26874.5)).Magnitude < 13 + margin then
			return true -- the round side pool
		end
		local inside = false
		local near = false
		local pt = Vector2.new(x, z)
		for i = 1, #POOL do
			local a, b = v2(POOL[i]), v2(POOL[i % #POOL + 1])
			if (a.Y > z) ~= (b.Y > z) and x < (b.X - a.X) * (z - a.Y) / (b.Y - a.Y) + a.X then
				inside = not inside
			end
			local ab = b - a
			local t = math.clamp((pt - a):Dot(ab) / ab:Dot(ab), 0, 1)
			if (a + ab * t - pt).Magnitude < margin then
				near = true
			end
		end
		return inside or near
	end
	local function onDeck(x: number, z: number): boolean
		return inDeck(x, z, 3) and not inPool(x, z, 2.5)
	end
	local function clear(x: number, z: number, r: number): boolean
		return onDeck(x, z) and onDeck(x + r, z) and onDeck(x - r, z) and onDeck(x, z + r) and onDeck(x, z - r)
	end
	-- the floor: invisible boxes in runs along x on an 8-stud grid; the pools get a floor 3 lower
	local rmax = 0
	for _, r in radius do
		rmax = math.max(rmax, r)
	end
	local floorParts = 0
	local CELL = 8
	local floor = L.folder(pool, "Floor")
	for gz = czp - rmax, czp + rmax, CELL do
		local runStart: number? = nil
		local runPool = false
		local function flush(x1: number)
			if runStart then
				local top = if runPool then deckY - 3 else deckY
				L.box(floor, "DeckFloor", runStart, x1, top - 2, top, gz - CELL / 2, gz + CELL / 2, Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = true, CanQuery = true, CanTouch = false, CastShadow = false })
				floorParts += 1
				runStart = nil
			end
		end
		for gx = cxp - rmax, cxp + rmax + CELL, CELL do
			local inside = inDeck(gx, gz, 1)
			local wet = inside and inPool(gx, gz, 0)
			if inside and (runStart == nil or wet ~= runPool) then
				flush(gx - CELL / 2)
				runStart, runPool = gx - CELL / 2, wet
			elseif not inside then
				flush(gx - CELL / 2)
			end
		end
	end
	table.insert(notes, floorParts .. " deck floor boxes")
	L.prop(pool, KIT, "PoolBar", Vector3.new(cxp + 4, deckY - 1.2, czp - 6), 0, 1, 1.0, { shadow = true })
	local spots, parasols, palms = 0, 0, 0
	local pavs = {} :: { Vector2 }
	local walk = 0
	sides(POOL, function(a, b, u, n, len)
		local out = n * poolOut -- outward from the water
		local probeIn = (a + b) / 2 + out * 4
		if inPool(probeIn.X, probeIn.Y, 0) then
			out = -out
		end
		local t = 0
		while t < len do
			walk += 1
			local e = a + u * t
			if walk % 3 == 0 then
				local p = e + out * 11
				if clear(p.X, p.Y, 4) then
					-- a pair of loungers, feet to the water, a parasol between them every other pair
					for _, s in { -1, 1 } do
						local q = p + u * (s * 2.6)
						L.prop(pool, KIT, "LoungerTeak", Vector3.new(q.X, deckY, q.Y), out.X, out.Y, 1.7)
					end
					spots += 1
					if spots % 2 == 0 then
						local q = p + out * 3
						L.prop(pool, KIT, "ParasolRed", Vector3.new(q.X, deckY, q.Y), 0, 1, 1.15, { shadow = true, collide = false })
						parasols += 1
					end
				end
			end
			if walk % 9 == 4 then
				local p = e + out * 24
				if clear(p.X, p.Y, 3) then
					L.box(pool, "PalmPit", p.X - 2.4, p.X + 2.4, deckY, deckY + 0.5, p.Y - 2.4, p.Y + 2.4, Color3.fromRGB(96, 88, 80), Enum.Material.Slate, L.deco())
					L.palm(pool, Vector3.new(p.X, deckY + 0.3, p.Y), walk * 53, 0.62)
					for k = 0, 2 do
						L.shrub(pool, Vector3.new(p.X + math.cos(k * 2.1) * 3.2, deckY + 0.3, p.Y + math.sin(k * 2.1) * 3.2), walk + k, 0.9)
					end
					palms += 1
				end
			end
			if walk % 14 == 7 then
				local p = e + out * 38
				local far = true
				for _, o in pavs do
					if (o - p).Magnitude < 70 then
						far = false
					end
				end
				if far and clear(p.X, p.Y, 13) then
					L.prop(pool, KIT, "Pavilion", Vector3.new(p.X, deckY, p.Y), -out.X, -out.Y, 1.15, { shadow = true })
					table.insert(pavs, p)
				end
			end
			t += 4
		end
	end)
	table.insert(notes, string.format("pool deck y %.1f: %d lounger pairs, %d parasols, %d palms, %d pavilions", deckY, spots, parasols, palms, #pavs))
	task.wait()

	---------------------------------------------------------------- 7. the forecourt: cars in the bays, palms by the wing
	local front = L.folder(root, "Forecourt")
	local cars = 0
	local z = 26502.0
	local slot = 0
	while z < 26742 do
		slot += 1
		if slot % 6 ~= 0 and (slot * 7) % 5 < 2 then
			local y = down(34787.5, z, 120)
			if y and y < 56 then
				L.car(front, L.EVERYDAY[(slot * 3) % #L.EVERYDAY + 1], Vector3.new(34787.5, y, z), 90)
				cars += 1
			end
		end
		z += 7.5
	end
	for zp = 26520, 26740, 31 do
		local y = down(34812.5, zp, 120)
		if y and y < 56 then
			L.palm(front, Vector3.new(34812.5, y, zp), zp * 7, 0.7)
		end
	end
	table.insert(notes, cars .. " parked cars")

	root.Parent = lm
	return string.format("SedonaLook built: %d parts; %s", L.count(), table.concat(notes, "; "))
end

return M
