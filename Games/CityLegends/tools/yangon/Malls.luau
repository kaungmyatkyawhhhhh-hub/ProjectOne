--!strict
--[[
	Malls (Studio, Edit; 30 Nov 2026): Junction Square, Hledan Centre (+ M-Tower) and Times City built 1:1 on their
	OpenStreetMap outlines, looked from dated photos (Dec 2025 - Sep 2026). Research, photos and outlines:
	build/landmarks/malls_research.md, malls_outlines.json, <junction_square|hledan_centre|times_city>/refs/.
	Owner (30 Nov): "use google maps and make every venues 1:1 replica in the game, Not only the location also the
	buildings too. Add ... city malls too like hledan, times city, junction square".

	local M = require(ServerStorage.ClaudeTools.Malls:Clone())
	M.build("junction" | "hledan" | "times")   -> Workspace.Yangon1to1.Landmarks.<JunctionSquare|HledanCentre|TimesCity>
	M.undo(name)                                 the map's old shells back from ServerStorage.Malls_old.<name>

	Each build: the map's kit shells inside the outlines go to ServerStorage.Malls_old.<name> (attribute OrigParent),
	KeepOut boxes `mall_<name>_*` stop the client kit building there, then walls (thin textured panels on every
	outline edge, solid to cars and the camera), roofs, the signs and the forecourt. Names are plain text (owner,
	22 Nov: venues carry their real names); CB Bank is one of the three real brand signs the owner allows. The
	Times office tower's real "uab" logo and the shop brands are left off (no other real brands).
]]
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local M = {}

local TEX = {
	junction = "rbxassetid://114039390074839", -- 2 floors x 30: white cladding over a teal strip window
	carpark = "rbxassetid://124446256193807", -- 2 decks x 30
	hpanel = "rbxassetid://130772321357924", -- 2 floors x 30: silver panels with small slots
	hteal = "rbxassetid://139727308894223", -- 2 floors x 30: teal glass
	mtower = "rbxassetid://72686759214316", -- 2 floors x 24: blue glass, white diamond lattice
	tband = "rbxassetid://117824964815339", -- 2 floors x 30: glass with a white band per floor
	tres = "rbxassetid://111290055023898", -- 2 floors x 24: white balcony edges over dark blue glass
	led = "rbxassetid://105009174446169", -- LED strips
}

local NAMES = { junction = "JunctionSquare", hledan = "HledanCentre", times = "TimesCity" }

-- outlines (game x, z) from OSM, see malls_outlines.json
local D = {
	junction = {
		main = { { 27316.2, 30899.8 }, { 27236.6, 30679.5 }, { 26928.0, 30789.5 }, { 26982.5, 30941.7 }, { 26977.5, 30958.6 }, { 26977.1, 30973.9 }, { 26983.6, 30988.5 }, { 26997.4, 31002.4 }, { 27021.4, 31009.5 }, { 27046.3, 31004.3 }, { 27060.1, 30990.6 }, { 27065.6, 30979.7 }, { 27163.1, 30945.9 }, { 27176.4, 30975.1 }, { 27213.1, 30962.3 }, { 27205.4, 30939.3 } },
		carpark = { { 27304.3, 30683.5 }, { 27391.7, 30911.7 }, { 27492.3, 30878.0 }, { 27408.9, 30642.6 } },
		plaza = { { 26786.0, 31106.7 }, { 26739.5, 30967.3 }, { 26878.3, 30918.7 }, { 26893.3, 30961.8 }, { 26943.0, 30983.7 }, { 26965.1, 31040.9 } },
		drum = { 27021.2, 30965.0, 44.7 },
	},
	hledan = {
		main = { { 26978.4, 27927.2 }, { 26985.4, 27970.9 }, { 26935.9, 27975.3 }, { 26877.7, 28023.1 }, { 26754.7, 28034.8 }, { 26743.2, 27925.7 }, { 26731.0, 27925.9 }, { 26730.9, 27890.4 }, { 26822.9, 27885.6 }, { 26856.0, 27886.8 }, { 26885.2, 27884.5 }, { 26918.5, 27890.5 }, { 26954.3, 27894.9 } }, -- (two north corners pulled 10-12 studs back: OSM put them over a Hledan Road lane box)
		mtower = { { 27051.4, 27970.5 }, { 27061.3, 27996.9 }, { 27001.8, 28063.0 }, { 26891.0, 28071.4 }, { 26885.9, 28034.3 }, { 26939.6, 27984.5 } },
	},
	times = {
		site = { { 26061.6, 31255.2 }, { 26096.7, 31224.6 }, { 26400.5, 30956.8 }, { 26459.3, 30935.5 }, { 26494.7, 31039.1 }, { 26667.6, 30981.6 }, { 26692.0, 31054.3 }, { 26715.8, 31127.4 }, { 26764.5, 31278.0 }, { 26775.6, 31312.1 }, { 26529.5, 31385.8 }, { 26578.0, 31600.0 }, { 26422.9, 31508.0 }, { 26134.2, 31306.2 }, { 26105.5, 31285.9 } },
		res = { { 26518.8, 31110.5 }, { 26488.1, 31120.5 }, { 26460.7, 31129.4 }, { 26132.6, 31236.0 }, { 26125.5, 31237.7 }, { 26119.5, 31238.9 }, { 26113.6, 31239.6 }, { 26108.4, 31238.8 }, { 26102.6, 31235.9 }, { 26099.7, 31232.6 }, { 26097.5, 31228.6 }, { 26096.7, 31224.6 }, { 26400.5, 30956.8 }, { 26459.3, 30935.5 }, { 26494.7, 31039.1 } },
		office = { { 26764.5, 31278.0 }, { 26715.8, 31127.4 }, { 26511.4, 31196.3 }, { 26485.5, 31205.0 }, { 26455.8, 31215.0 }, { 26507.0, 31364.7 }, { 26520.1, 31360.4 }, { 26541.2, 31353.2 } },
		tower3 = { { 26494.7, 31039.1 }, { 26667.6, 30981.6 }, { 26692.0, 31054.3 }, { 26518.8, 31110.5 } },
		lowA = { { 26392.9, 31349.2 }, { 26283.4, 31267.9 }, { 26216.4, 31289.3 }, { 26211.2, 31291.6 }, { 26208.1, 31294.9 }, { 26206.2, 31299.5 }, { 26205.9, 31301.6 }, { 26206.1, 31303.8 }, { 26206.7, 31306.5 }, { 26207.9, 31309.0 }, { 26212.1, 31312.8 }, { 26339.7, 31407.5 }, { 26398.6, 31450.7 }, { 26400.7, 31451.4 }, { 26402.9, 31451.9 }, { 26406.9, 31451.9 }, { 26410.9, 31450.9 }, { 26414.4, 31449.1 }, { 26417.3, 31446.6 }, { 26419.7, 31443.3 }, { 26421.0, 31440.2 }, { 26421.4, 31438.5 }, { 26421.7, 31436.8 } },
		lowB = { { 26453.2, 31383.7 }, { 26398.9, 31233.0 }, { 26455.8, 31215.0 }, { 26507.0, 31364.7 }, { 26520.1, 31360.4 }, { 26546.7, 31469.4 }, { 26565.6, 31551.1 }, { 26558.8, 31553.5 }, { 26545.3, 31555.0 }, { 26531.3, 31553.1 }, { 26519.2, 31548.4 }, { 26503.9, 31536.3 }, { 26494.4, 31521.5 }, { 26488.1, 31496.2 }, { 26485.0, 31483.7 }, { 26470.5, 31432.8 } },
		bridge = { { 26488.1, 31120.5 }, { 26511.4, 31196.3 }, { 26485.5, 31205.0 }, { 26460.7, 31129.4 } },
	},
}

local SOLID = { CanCollide = true, CanQuery = true, CanTouch = false, CastShadow = true }

local function pathOf(inst: Instance): string
	local t = {}
	local x: Instance? = inst
	while x and x ~= game do
		table.insert(t, 1, x.Name)
		x = x.Parent
	end
	return table.concat(t, ".")
end

local function restore(inst: Instance)
	local path = inst:GetAttribute("OrigParent")
	if typeof(path) ~= "string" then
		return
	end
	local cur: Instance = game
	for _, seg in string.split(path, ".") do
		local nxt = cur:FindFirstChild(seg)
		if not nxt then
			return
		end
		cur = nxt
	end
	inst.Parent = cur
end

function M.undo(name: string): string
	local nm = NAMES[name]
	local lm = workspace.Yangon1to1.Landmarks
	local old = lm:FindFirstChild(nm)
	if old then
		old:Destroy()
	end
	local store = ServerStorage:FindFirstChild("Malls_old")
	local sub = store and store:FindFirstChild(nm)
	local n = 0
	if sub then
		local tb = sub:FindFirstChild("TerrainBefore")
		if tb and tb:IsA("TerrainRegion") then
			local c = tb:GetAttribute("Corner")
			if typeof(c) == "Vector3" then
				workspace.Terrain:PasteRegion(tb, Vector3int16.new(c.X, c.Y, c.Z), true)
			end
		end
		for _, d in sub:GetDescendants() do
			if d:GetAttribute("OrigParent") then
				restore(d)
				n += 1
			end
		end
		sub:Destroy()
	end
	local ko = ReplicatedStorage:FindFirstChild("YgnKit") and ReplicatedStorage.YgnKit:FindFirstChild("KeepOut")
	if ko then
		for _, b in ko:GetChildren() do
			if string.sub(b.Name, 1, #("mall_" .. name .. "_")) == "mall_" .. name .. "_" then
				b:Destroy()
			end
		end
	end
	return string.format("%s undone, %d shells back", nm, n)
end

-- night: every wall face with a day tile gets its night picture (same grid, tools/yangon/city/
-- landmark_textures_malls_night.py) on a SurfaceGui tagged LampHalo, which WorldFx shows at night only
local NIGHT = {
	[TEX.junction] = "rbxassetid://132975769623105",
	[TEX.tband] = "rbxassetid://92671029542411",
	[TEX.hteal] = "rbxassetid://87767001765128",
	[TEX.hpanel] = "rbxassetid://125067296605810",
	[TEX.mtower] = "rbxassetid://95164764742107",
	[TEX.tres] = "rbxassetid://71193463115439",
}
function M.night(name: string): string
	local root = workspace.Yangon1to1.Landmarks:FindFirstChild(NAMES[name])
	if not root then
		return "no " .. tostring(NAMES[name])
	end
	local n = 0
	for _, t in root:GetDescendants() do
		if t:IsA("Texture") and NIGHT[t.Texture] then
			local p = t.Parent :: BasePart
			local nm = "Night_" .. t.Face.Name
			if not p:FindFirstChild(nm) then
				local w = if t.Face == Enum.NormalId.Left or t.Face == Enum.NormalId.Right then p.Size.Z else p.Size.X
				local h = if t.Face == Enum.NormalId.Top or t.Face == Enum.NormalId.Bottom then p.Size.Z else p.Size.Y
				local pps = math.clamp(700 / math.max(w, h), 1, 10)
				local g = Instance.new("SurfaceGui")
				g.Name = nm
				g.Face = t.Face
				g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
				g.PixelsPerStud = pps
				g.LightInfluence = 0.2
				g.MaxDistance = 2500
				g.Enabled = false
				local img = Instance.new("ImageLabel")
				img.Size = UDim2.fromScale(1, 1)
				img.BackgroundTransparency = 1
				img.Image = NIGHT[t.Texture]
				img.ScaleType = Enum.ScaleType.Tile
				img.TileSize = UDim2.fromOffset(t.StudsPerTileU * pps, t.StudsPerTileV * pps)
				img.Parent = g
				g.Parent = p
				CollectionService:AddTag(g, "LampHalo")
				n += 1
			end
		end
	end
	return n .. " night faces"
end

function M.build(name: string): string
	M.undo(name)
	local L = require(ServerStorage.ClaudeTools.LandmarkLook:Clone()) :: any
	local Y = workspace.Yangon1to1
	local root = Instance.new("Model")
	root.Name = NAMES[name]
	root:SetAttribute("Built", "2026-11-30")
	root:SetAttribute("Source", "tools/yangon/Malls.luau")
	local store = ServerStorage:FindFirstChild("Malls_old") or Instance.new("Folder")
	store.Name = "Malls_old"
	store.Parent = ServerStorage
	local sub = Instance.new("Folder")
	sub.Name = NAMES[name]
	sub.Parent = store
	local data = (D :: any)[name]
	local notes = {}

	-- the map's kit shells on the outlines go to storage; the client kit is kept out with KeepOut boxes
	local function clear(polys: { any })
		local moved = 0
		for _, d in Y.Buildings.Shell:GetDescendants() do
			if d:IsA("BasePart") then
				for _, poly in polys do
					if L.inside(poly, d.Position.X, d.Position.Z) then
						d:SetAttribute("OrigParent", pathOf(d.Parent :: Instance))
						d.Parent = sub
						moved += 1
						break
					end
				end
			end
		end
		local ko = ReplicatedStorage:FindFirstChild("YgnKit") and ReplicatedStorage.YgnKit:FindFirstChild("KeepOut")
		if ko then
			for i, poly in polys do
				local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
				for _, p in poly do
					x0, x1, z0, z1 = math.min(x0, p[1]), math.max(x1, p[1]), math.min(z0, p[2]), math.max(z1, p[2])
				end
				local b = Instance.new("Part")
				b.Name = "mall_" .. name .. "_" .. i
				b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch = true, false, false, false
				b.Transparency = 1
				b.Size = Vector3.new(x1 - x0 + 8, 400, z1 - z0 + 8)
				b.Position = Vector3.new((x0 + x1) / 2, 200, (z0 + z1) / 2)
				b.Parent = ko
			end
		end
		table.insert(notes, moved .. " shells stored")
	end

	-- the ground: the median height just outside the outline's corners (roads, pavements, terrain)
	local function ground(poly: { any }): number
		local ys = {}
		local ignore = { Y.Buildings, Y.Landmarks, sub }
		for i, p in poly do
			local q = poly[i % #poly + 1]
			local mx, mz = (p[1] + q[1]) / 2, (p[2] + q[2]) / 2
			for _, k in { 8, 14 } do
				local dx, dz = q[2] - p[2], -(q[1] - p[1])
				local len = math.sqrt(dx * dx + dz * dz)
				if len > 1 then
					for _, s in { 1, -1 } do
						local x, z = mx + dx / len * k * s, mz + dz / len * k * s
						if not L.inside(poly, x, z) then
							local y = L.groundY(x, z, 300, ignore)
							if y then
								table.insert(ys, y)
							end
						end
					end
				end
			end
		end
		table.sort(ys)
		return ys[math.max(1, math.floor(#ys / 2))] or 50
	end

	-- outward side of edge p->q: is the point just right of its middle outside the polygon?
	local function outward(poly: { any }, p: Vector2, q: Vector2): boolean
		local u = (q - p).Unit
		local right = Vector2.new(u.Y, -u.X)
		local m = (p + q) / 2 + right * 1.5
		return L.inside(poly, m.X, m.Y) -- true = the right side is inside, so the wall must face left
	end

	-- a block: walls on every edge (tile in bands), a roof, a parapet
	local function block(parent: Instance, nm: string, poly: { any }, y0: number, y1: number, bands: { any }, roofCol: Color3, opts: { [string]: any }?)
		local o = opts or {}
		local f = L.folder(parent, nm)
		for i = 1, #poly do
			local p = Vector2.new(poly[i][1], poly[i][2])
			local q = Vector2.new(poly[i % #poly + 1][1], poly[i % #poly + 1][2])
			local len = (q - p).Magnitude
			if len > 0.4 then
				local left = outward(poly, p, q)
				for _, b in bands do
					local ya, yb = y0 + b[1], math.min(y0 + b[2], y1)
					if yb > ya then
						local w = L.skin(f, "Wall", p, q, ya, yb, 0, b[3], b[4], b[5], { left = left, thick = 1.2, extend = 0.35, color = b[6] or Color3.fromRGB(232, 232, 228), props = SOLID, tint = b[7] })
						if b[8] then
							w:SetAttribute("Face", b[8])
						end
					end
				end
				-- parapet
				L.skin(f, "Parapet", p, q, y1, y1 + (o.parapet or 3), 0, nil, 1, 1, { left = left, thick = 1.6, extend = 0.6, color = o.parapetCol or Color3.fromRGB(236, 236, 232), props = L.deco({ CastShadow = true }) })
			end
		end
		L.fill(f, "Roof", poly, function()
			return y1 + 0.4
		end, 1, roofCol, Enum.Material.Concrete, { CanCollide = true, CanQuery = true, CanTouch = false })
		return f
	end

	-- a circle as an outline
	local function circle(cx: number, cz: number, r: number, n: number): { any }
		local t = {}
		for i = 0, n - 1 do
			local a = i / n * math.pi * 2
			table.insert(t, { cx + math.cos(a) * r, cz + math.sin(a) * r })
		end
		return t
	end

	local function sign(parent: Instance, nm: string, pos: Vector3, facing: Vector3, w: number, h: number, str: string, col: Color3, bg: Color3?, font: Enum.Font?)
		local cf = CFrame.lookAt(pos, pos + facing)
		local p = L.part(parent, nm, Vector3.new(w, h, 0.4), cf, bg or Color3.fromRGB(30, 30, 32), Enum.Material.SmoothPlastic, L.deco())
		if not bg then
			p.Transparency = 1
		end
		-- (scaled text stops at 100 px: a tall sign needs fewer pixels per stud or its letters stay small)
		L.text(p, Enum.NormalId.Front, str, col, math.min(24, 96 / h), font or Enum.Font.GothamBold, 0.2)
		return p
	end

	-- is (x, z) over a carriageway box? (no column, cart or prop may stand in a lane)
	local roadRp = RaycastParams.new()
	roadRp.FilterType = Enum.RaycastFilterType.Include
	local rf = {}
	for _, c in Y.Roads:GetChildren() do
		if c.Name == "Collide" or string.sub(c.Name, 1, 10) == "CollideFix" then
			table.insert(rf, c)
		end
	end
	roadRp.FilterDescendantsInstances = rf
	local function onRoad(x: number, z: number): boolean
		local r = workspace:Raycast(Vector3.new(x, 400, z), Vector3.new(0, -500, 0), roadRp)
		return r ~= nil and r.Instance:GetAttribute("RoadBox") == "R"
	end
	local skipped = 0

	-- the lot's terrain over the paving is cut away (above y0 inside the polygon); the old terrain is kept as a
	-- TerrainRegion in storage (M.undo pastes it back)
	local function clearTerrain(poly: { any }, y0: number)
		local T = workspace.Terrain
		local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
		for _, p in poly do
			x0, x1, z0, z1 = math.min(x0, p[1]), math.max(x1, p[1]), math.min(z0, p[2]), math.max(z1, p[2])
		end
		-- (CopyRegion works in 4-stud voxels)
		local vmin = Vector3int16.new(math.floor(x0 / 4), math.floor((y0 - 8) / 4), math.floor(z0 / 4))
		local vmax = Vector3int16.new(math.ceil(x1 / 4), math.ceil((y0 + 24) / 4), math.ceil(z1 / 4))
		local copy = T:CopyRegion(Region3int16.new(vmin, vmax))
		copy.Name = "TerrainBefore"
		copy:SetAttribute("Corner", Vector3.new(vmin.X, vmin.Y, vmin.Z)) -- (in voxels)
		copy.Parent = sub
		local n = 0
		for x = x0 + 2, x1, 4 do
			for z = z0 + 2, z1, 4 do
				if L.inside(poly, x, z) then
					T:FillBlock(CFrame.new(x, y0 + 12.1, z), Vector3.new(4, 24, 4), Enum.Material.Air)
					n += 1
				end
			end
			task.wait()
		end
		table.insert(notes, n .. " terrain columns cleared")
	end

	local G: number
	if name == "junction" then
		------------------------------------------------------------------ Junction Square (Dec 2025 photos)
		clear({ data.main, data.carpark })
		G = ground(data.main)
		local H = 62 -- 4 storeys of 15 + a little
		local WHITE = Color3.fromRGB(234, 234, 230)
		block(root, "Mall", data.main, G, G + H, { { 0, H, TEX.junction, 30, 30, WHITE } }, Color3.fromRGB(96, 98, 100))
		-- the drum: the same bands right round, a white roof ring, "JUNCTION" in blue letters on it
		local dc = data.drum
		local drumPoly = circle(dc[1], dc[2], dc[3], 36)
		block(root, "Drum", drumPoly, G, G + H + 2, { { 0, H + 2, TEX.junction, 30, 30, WHITE } }, Color3.fromRGB(150, 152, 150), { parapet = 1 })
		local ring = L.folder(root, "RoofRing")
		L.cyl(ring, "Ring", dc[1], dc[2], G + H + 3, G + H + 7, dc[3] * 2 + 12, Color3.fromRGB(244, 244, 242), Enum.Material.SmoothPlastic, L.deco({ CastShadow = true }))
		L.cyl(ring, "RingSoffit", dc[1], dc[2], G + H + 2.6, G + H + 3, dc[3] * 2 + 11, Color3.fromRGB(200, 200, 198), Enum.Material.SmoothPlastic, L.deco())
		-- the plaza is to the west: letters face it, read left to right (decreasing angle seen from outside)
		local face = math.atan2(31012 - dc[2], 26845 - dc[1])
		local word = "JUNCTION"
		local R = dc[3] + 5.6 -- (on the ring's outer edge, big: about one storey tall as on the photo)
		local step = math.rad(11.5)
		for i = 1, #word do
			local a = face + (#word / 2 + 0.5 - i) * step
			local n = Vector3.new(math.cos(a), 0, math.sin(a))
			local pos = Vector3.new(dc[1] + n.X * R, G + H + 13.5, dc[2] + n.Z * R)
			local lp = sign(ring, "Letter", pos, n, 10, 14, string.sub(word, i, i), Color3.fromRGB(20, 96, 200), Color3.fromRGB(20, 96, 200), Enum.Font.GothamBlack)
			-- a solid blue letter: the part is the letter's body, the label only its face
			lp.Transparency = 1
			lp.Size = Vector3.new(10, 14, 1.2)
		end
		-- the pinwheel logo on a short mast, left of the word
		do
			local a = face + (#word / 2 + 1.8) * step
			local n = Vector3.new(math.cos(a), 0, math.sin(a))
			local base = Vector3.new(dc[1] + n.X * (R - 1), G + H + 7, dc[2] + n.Z * (R - 1))
			L.part(ring, "Mast", Vector3.new(0.6, 10, 0.6), CFrame.new(base + Vector3.new(0, 5, 0)), Color3.fromRGB(200, 200, 204), Enum.Material.Metal, L.deco())
			local cols = { Color3.fromRGB(230, 60, 60), Color3.fromRGB(250, 190, 40), Color3.fromRGB(60, 170, 80), Color3.fromRGB(40, 120, 220) }
			for k = 0, 3 do
				local cf = CFrame.lookAt(base + Vector3.new(0, 11, 0), base + Vector3.new(0, 11, 0) + n) * CFrame.Angles(0, 0, k * math.pi / 2) * CFrame.new(1.4, 1.4, 0)
				L.part(ring, "Pinwheel", Vector3.new(2.6, 2.6, 0.3), cf * CFrame.Angles(0, 0, math.rad(20)), cols[k + 1], Enum.Material.SmoothPlastic, L.deco())
			end
		end
		-- billboards round the drum's first band (made-up adverts)
		local ads = { { "MEGA SALE", Color3.fromRGB(220, 40, 60) }, { "NEW SEASON", Color3.fromRGB(30, 110, 200) }, { "FOOD COURT 4F", Color3.fromRGB(240, 150, 30) }, { "CINEMA", Color3.fromRGB(40, 40, 50) }, { "PHONE FAIR", Color3.fromRGB(20, 150, 120) } }
		for k, ad in ads do
			local a = face + (k - 3) * math.rad(19)
			local n = Vector3.new(math.cos(a), 0, math.sin(a))
			local pos = Vector3.new(dc[1] + n.X * (dc[3] + 1.4), G + 22, dc[2] + n.Z * (dc[3] + 1.4))
			local b = L.part(ring, "Billboard", Vector3.new(15, 8, 0.6), CFrame.lookAt(pos, pos + n), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, L.deco())
			local bg = L.part(ring, "Advert", Vector3.new(13.6, 6.6, 0.1), CFrame.lookAt(pos + n * 0.35, pos + n * 2), ad[2], Enum.Material.SmoothPlastic, L.deco())
			L.text(bg, Enum.NormalId.Front, ad[1], Color3.new(1, 1, 1), 24, Enum.Font.GothamBlack, 0.3)
			b:SetAttribute("Ad", ad[1])
		end
		-- the main entrance left of the drum (west face): a two-storey portal, white flat canopy on square columns
		local ent = L.folder(root, "Entrance")
		do
			local p, q = Vector2.new(26928.0, 30789.5), Vector2.new(26982.5, 30941.7)
			local u = (q - p).Unit
			local nrm = Vector2.new(-u.Y, u.X)
			if not outward(data.main, p, q) then
				nrm = -nrm
			end
			local c = p + (q - p) * 0.72
			local function at(du: number, dn: number): Vector3
				local v = c + u * du + nrm * dn
				return Vector3.new(v.X, 0, v.Y)
			end
			local yaw = CFrame.lookAt(Vector3.zero, Vector3.new(nrm.X, 0, nrm.Y))
			local cpos = at(0, 9) + Vector3.new(0, G + 30.5, 0)
			L.part(ent, "Canopy", Vector3.new(44, 1.6, 18), CFrame.new(cpos) * yaw, Color3.fromRGB(246, 246, 244), Enum.Material.SmoothPlastic, L.deco({ CastShadow = true }))
			for _, du in { -20, -7, 7, 20 } do
				local cp = at(du, 16) + Vector3.new(0, G + 15, 0)
				if onRoad(cp.X, cp.Z) then
					skipped += 1
				else
					L.part(ent, "Column", Vector3.new(2.4, 30, 2.4), CFrame.new(cp) * yaw, Color3.fromRGB(240, 240, 236), Enum.Material.SmoothPlastic, { CanCollide = true, CanQuery = true, CanTouch = false })
				end
			end
			-- the glass doors and a dark glass wall two storeys high behind the canopy
			local gp = at(0, 1.1) + Vector3.new(0, G + 15, 0)
			local g = L.part(ent, "Glass", Vector3.new(40, 30, 0.4), CFrame.new(gp) * yaw, Color3.fromRGB(60, 80, 86), Enum.Material.Glass, L.deco({ Transparency = 0.25 }))
			g:SetAttribute("Note", "main doors")
			for du = -18, 18, 6 do
				L.part(ent, "Mullion", Vector3.new(0.5, 30, 0.6), CFrame.new(at(du, 1.3) + Vector3.new(0, G + 15, 0)) * yaw, Color3.fromRGB(190, 194, 196), Enum.Material.Metal, L.deco())
			end
			L.part(ent, "Transom", Vector3.new(40, 0.6, 0.6), CFrame.new(at(0, 1.3) + Vector3.new(0, G + 11, 0)) * yaw, Color3.fromRGB(190, 194, 196), Enum.Material.Metal, L.deco())
			sign(ent, "Name", at(0, 18.2) + Vector3.new(0, G + 32.4, 0), Vector3.new(nrm.X, 0, nrm.Y), 26, 3, "JUNCTION SQUARE", Color3.fromRGB(20, 96, 200), nil, Enum.Font.GothamBold)
		end
		-- the multi-storey car park on the east (7 decks)
		block(root, "CarPark", data.carpark, G, G + 72, { { 0, 72, TEX.carpark, 30, 20, Color3.fromRGB(176, 174, 168) } }, Color3.fromRGB(110, 110, 112))
		-- the plaza: grey paving, shade trees, a kiosk van, orange water barriers
		local plaza = L.folder(root, "Plaza")
		L.fill(plaza, "Paving", data.plaza, function()
			return G + 0.25
		end, 0.6, Color3.fromRGB(168, 168, 164), Enum.Material.Pavement, L.deco({ CanCollide = true, CanQuery = true, MaterialVariant = L.variant("CentralPaving") }))
		local kit = ServerStorage:FindFirstChild("GreenEdgeKit")
		local trees = { { 26800, 31060 }, { 26860, 30960 }, { 26920, 31020 }, { 26780, 30990 } }
		for i, t in trees do
			-- (Dec 2025: a few big shade trees on the plaza; BANKTREE is the map's shade tree, 33 studs)
			if not onRoad(t[1], t[2]) then
				L.green(plaza, kit, "BANKTREE", Vector3.new(t[1], G + 0.5, t[2]), i * 73, 1.0)
			end
		end
		for i = 0, 5 do
			local x, z = 26960 - i * 9, 31055 - i * 3
			if onRoad(x, z) then
				skipped += 1
			else
				L.part(plaza, "Barrier", Vector3.new(5, 3.4, 1.8), CFrame.new(x, G + 2, z) * CFrame.Angles(0, math.rad(18), 0), Color3.fromRGB(236, 110, 30), Enum.Material.Plastic, { CanCollide = true, CanQuery = true, CanTouch = false })
			end
		end
		for _, c in { { "Traffic_C_hiace", 26880, 31050, 100 } } do
			if onRoad(c[2], c[3]) then
				skipped += 1
			else
				L.car(plaza, c[1], Vector3.new(c[2], G + 0.3, c[3]), c[4])
			end
		end
	elseif name == "hledan" then
		------------------------------------------------------------------ Hledan Centre + M-Tower
		clear({ data.main, data.mtower })
		G = ground(data.main)
		local H = 104 -- 8 floors of 13
		local SIL = Color3.fromRGB(216, 218, 220)
		block(root, "Centre", data.main, G, G + H, { { 0, 30, TEX.hteal, 30, 26, Color3.fromRGB(70, 140, 140) }, { 30, H, TEX.hpanel, 30, 26, SIL } }, Color3.fromRGB(110, 112, 114))
		-- the slatted grey steel canopy on round grey columns along the Pyay Road side and the curved corner
		local can = L.folder(root, "Canopy")
		local edges = { 11, 12, 13, 1 } -- (the corner edges facing the junction and Pyay Road)
		for _, ei in edges do
			local p = Vector2.new(data.main[ei][1], data.main[ei][2])
			local q = Vector2.new(data.main[ei % #data.main + 1][1], data.main[ei % #data.main + 1][2])
			local len = (q - p).Magnitude
			local u = (q - p).Unit
			local left = outward(data.main, p, q)
			local nrm = if left then Vector2.new(-u.Y, u.X) else Vector2.new(u.Y, -u.X)
			local mid = (p + q) / 2 + nrm * 7
			local cf = CFrame.lookAt(Vector3.new(mid.X, G + 17, mid.Y), Vector3.new(mid.X + nrm.X, G + 17, mid.Y + nrm.Y))
			L.part(can, "Deck", Vector3.new(len + 1, 1.2, 14), cf, Color3.fromRGB(120, 124, 128), Enum.Material.Metal, L.deco({ CastShadow = true }))
			for k = -len / 2 + 1, len / 2 - 1, 2.2 do
				L.part(can, "Slat", Vector3.new(0.5, 0.6, 14), cf * CFrame.new(k, -0.9, 0), Color3.fromRGB(150, 154, 158), Enum.Material.Metal, L.deco())
			end
			local nc = math.max(1, math.floor(len / 18))
			for k = 0, nc do
				local v = p + u * (len * k / nc) + nrm * 13
				if onRoad(v.X, v.Y) then
					skipped += 1
				else
					L.cyl(can, "Column", v.X, v.Y, G, G + 17, 1.6, Color3.fromRGB(150, 152, 156), Enum.Material.Metal, { CanCollide = true, CanQuery = true, CanTouch = false })
				end
			end
		end
		-- the CB BANK sign (blue) on the corner's level-2 band (Feb 2021 photo), real brand allowed by the owner
		do
			local p = Vector2.new(data.main[12][1], data.main[12][2])
			local q = Vector2.new(data.main[13][1], data.main[13][2])
			local u = (q - p).Unit
			local nrm = if outward(data.main, p, q) then Vector2.new(-u.Y, u.X) else Vector2.new(u.Y, -u.X)
			local m = (p + q) / 2 + nrm * 1.6
			sign(can, "CBBank", Vector3.new(m.X, G + 24, m.Y), Vector3.new(nrm.X, 0, nrm.Y), 22, 4.5, "CB BANK", Color3.new(1, 1, 1), Color3.fromRGB(20, 70, 160), Enum.Font.GothamBlack)
		end
		-- the raised forecourt on Pyay Road: grey pavers, a steel tube rail, food carts under umbrellas
		local fc = L.folder(root, "Forecourt")
		do
			local p = Vector2.new(data.main[1][1], data.main[1][2])
			local q = Vector2.new(data.main[2][1], data.main[2][2])
			local u = (q - p).Unit
			local nrm = if outward(data.main, p, q) then Vector2.new(-u.Y, u.X) else Vector2.new(u.Y, -u.X)
			local a, b = p + nrm * 1, q + nrm * 1
			-- as deep as the lot allows: stop 2 studs short of the first carriageway box
			local depth = 22
			for dd = 4, 22, 2 do
				local c1, c2 = a + nrm * dd, b + nrm * dd
				if onRoad(c1.X, c1.Y) or onRoad(c2.X, c2.Y) or onRoad((c1.X + c2.X) / 2, (c1.Y + c2.Y) / 2) then
					depth = dd - 2
					break
				end
			end
			local poly = { { a.X, a.Y }, { b.X, b.Y }, { b.X + nrm.X * depth, b.Y + nrm.Y * depth }, { a.X + nrm.X * depth, a.Y + nrm.Y * depth } }
			L.fill(fc, "Pavers", poly, function()
				return G + 1.6
			end, 1.6, Color3.fromRGB(150, 150, 148), Enum.Material.Pavement, { CanCollide = true, CanQuery = true, CanTouch = false })
			table.insert(notes, "forecourt " .. depth)
			local r0, r1 = a + nrm * depth, b + nrm * depth
			local L2 = (r1 - r0).Magnitude
			local rc = CFrame.lookAt(Vector3.new((r0.X + r1.X) / 2, G + 4.6, (r0.Y + r1.Y) / 2), Vector3.new(r1.X, G + 4.6, r1.Y))
			L.part(fc, "Rail", Vector3.new(0.4, 0.4, L2), rc, Color3.fromRGB(196, 198, 200), Enum.Material.Metal, L.deco())
			for k = 0, math.floor(L2 / 6) do
				local v = r0 + (r1 - r0).Unit * (k * 6)
				L.cyl(fc, "Post", v.X, v.Y, G + 1.6, G + 4.6, 0.35, Color3.fromRGB(196, 198, 200), Enum.Material.Metal, L.deco())
			end
			local cols = { Color3.fromRGB(220, 60, 50), Color3.fromRGB(240, 200, 50), Color3.fromRGB(40, 120, 200) }
			for k = 1, if depth >= 10 then 3 else 0 do
				local v = a + (b - a) * (k / 4) + nrm * (depth * 0.55)
				L.part(fc, "Cart", Vector3.new(4, 3, 2.4), CFrame.new(v.X, G + 3.1, v.Y), Color3.fromRGB(200, 196, 188), Enum.Material.Metal, L.deco())
				L.cyl(fc, "UmbrellaPole", v.X, v.Y, G + 1.6, G + 9, 0.25, Color3.fromRGB(200, 200, 200), Enum.Material.Metal, L.deco())
				L.cyl(fc, "Umbrella", v.X, v.Y, G + 9, G + 9.5, 8, cols[k], Enum.Material.Fabric, L.deco())
			end
		end
		-- M-Tower: 27 floors, 111 m (334 studs), blue diamond glass, the BLOOM mall in its base
		local mt = block(root, "MTower", data.mtower, G, G + 334, { { 0, 26, TEX.hteal, 30, 26, Color3.fromRGB(70, 140, 140) }, { 26, 334, TEX.mtower, 24, 24.8, Color3.fromRGB(60, 110, 170) } }, Color3.fromRGB(150, 154, 158))
		do
			local p = Vector2.new(data.mtower[1][1], data.mtower[1][2])
			local q = Vector2.new(data.mtower[2][1], data.mtower[2][2])
			local u = (q - p).Unit
			local nrm = if outward(data.mtower, p, q) then Vector2.new(-u.Y, u.X) else Vector2.new(u.Y, -u.X)
			local m = (p + q) / 2 + nrm * 1.6
			sign(mt, "Bloom", Vector3.new(m.X, G + 22, m.Y), Vector3.new(nrm.X, 0, nrm.Y), 18, 4, "BLOOM", Color3.fromRGB(240, 240, 240), nil, Enum.Font.GothamBold)
			local m2 = (p + q) / 2 + nrm * 1.6
			sign(mt, "MTowerName", Vector3.new(m2.X, G + 326, m2.Y), Vector3.new(nrm.X, 0, nrm.Y), 20, 5, "M-TOWER", Color3.new(1, 1, 1), nil, Enum.Font.GothamBold)
		end
	elseif name == "times" then
		------------------------------------------------------------------ Times City (2023 official, Dec 2025 frames)
		clear({ data.res, data.office, data.tower3, data.lowA, data.lowB })
		G = ground(data.site)
		local WHITE = Color3.fromRGB(240, 240, 236)
		-- the residences: 27 floors, white balcony edges over dark blue glass, a pink-beige west end
		block(root, "Residences", data.res, G, G + 276, { { 0, 30, TEX.tband, 30, 30, WHITE }, { 30, 276, TEX.tres, 24, 20.4, Color3.fromRGB(40, 62, 104) } }, Color3.fromRGB(150, 150, 152))
		-- the roof wing over the residences, lit blue at night
		do
			local cx, cz = 26300, 31095
			local w = L.part(root, "RoofWing", Vector3.new(160, 3, 46), CFrame.new(cx, G + 290, cz) * CFrame.Angles(0, math.rad(-18), 0), Color3.fromRGB(244, 244, 242), Enum.Material.SmoothPlastic, L.deco({ CastShadow = true }))
			local edge = L.part(root, "WingLight", Vector3.new(160, 0.6, 1), w.CFrame * CFrame.new(0, -1.8, 23), Color3.fromRGB(80, 150, 255), Enum.Material.SmoothPlastic, L.deco())
			CollectionService:AddTag(edge, "LampGlow")
		end
		-- the office block: 25 floors (315 studs); its south-west face is the LED screen
		local off = block(root, "Office", data.office, G, G + 315, { { 0, 30, TEX.tband, 30, 30, WHITE }, { 30, 315, TEX.tband, 30, 25, WHITE } }, Color3.fromRGB(150, 150, 152))
		do
			-- the SW face is the edge whose outward normal points most to the south-west (-x, +z)
			local best, bi = -math.huge, 1
			for i = 1, #data.office do
				local p = Vector2.new(data.office[i][1], data.office[i][2])
				local q = Vector2.new(data.office[i % #data.office + 1][1], data.office[i % #data.office + 1][2])
				local u = (q - p).Unit
				local nrm = if outward(data.office, p, q) then Vector2.new(-u.Y, u.X) else Vector2.new(u.Y, -u.X)
				local s = (-nrm.X + nrm.Y) * (q - p).Magnitude
				if s > best then
					best, bi = s, i
				end
			end
			local p = Vector2.new(data.office[bi][1], data.office[bi][2])
			local q = Vector2.new(data.office[bi % #data.office + 1][1], data.office[bi % #data.office + 1][2])
			local left = outward(data.office, p, q)
			-- (3.3 out: at 1.3 the wall's night picture showed through it from a distance)
			local scr = L.skin(off, "LEDScreen", p, q, G + 40, G + 300, 3.3, TEX.led, (q - p).Magnitude / 1, 260, { left = left, thick = 0.4, color = Color3.fromRGB(14, 16, 20), exact = true })
			scr.Material = Enum.Material.SmoothPlastic
			CollectionService:AddTag(scr, "LampGlow") -- (glows at night)
		end
		block(root, "Tower3", data.tower3, G, G + 260, { { 0, 30, TEX.tband, 30, 30, WHITE }, { 30, 260, TEX.tband, 30, 25, WHITE } }, Color3.fromRGB(150, 150, 152))
		-- the low mall blocks: 7 storeys, glass with a white band at every floor, rounded ends, a colonnade
		local lowA = block(root, "MallA", data.lowA, G, G + 92, { { 0, 92, TEX.tband, 30, 26, WHITE } }, Color3.fromRGB(150, 150, 152))
		local lowB = block(root, "MallB", data.lowB, G, G + 92, { { 0, 92, TEX.tband, 30, 26, WHITE } }, Color3.fromRGB(150, 150, 152))
		-- the open white beam grid on the low roofs
		for _, pair in { { lowA, data.lowA }, { lowB, data.lowB } } do
			local poly = pair[2]
			local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
			for _, p in poly do
				x0, x1, z0, z1 = math.min(x0, p[1]), math.max(x1, p[1]), math.min(z0, p[2]), math.max(z1, p[2])
			end
			for x = x0 + 10, x1 - 10, 14 do
				for z = z0 + 10, z1 - 10, 14 do
					if L.inside(poly, x, z) then
						L.part(pair[1], "Beam", Vector3.new(14, 1.2, 1.2), CFrame.new(x, G + 100, z), WHITE, Enum.Material.SmoothPlastic, L.deco())
						L.part(pair[1], "Beam", Vector3.new(1.2, 1.2, 14), CFrame.new(x, G + 100, z), WHITE, Enum.Material.SmoothPlastic, L.deco())
					end
				end
			end
		end
		-- names: TIMES MALL (gold) and JEWELLERY MALL (white on black) on the two low blocks' road faces
		local function roadFace(poly: { any }): (Vector2, Vector2, Vector2)
			-- the longest edge whose outward side points to +z (the road side of the site)
			local best, bp, bq, bn = -math.huge, Vector2.zero, Vector2.zero, Vector2.zero
			for i = 1, #poly do
				local p = Vector2.new(poly[i][1], poly[i][2])
				local q = Vector2.new(poly[i % #poly + 1][1], poly[i % #poly + 1][2])
				local u = (q - p).Unit
				local nrm = if outward(poly, p, q) then Vector2.new(-u.Y, u.X) else Vector2.new(u.Y, -u.X)
				local s = nrm.Y * (q - p).Magnitude
				if s > best then
					best, bp, bq, bn = s, p, q, nrm
				end
			end
			return bp, bq, bn
		end
		do
			local p, q, n = roadFace(data.lowA)
			local m = (p + q) / 2 + n * 1.5
			sign(lowA, "TimesMall", Vector3.new(m.X, G + 34, m.Y), Vector3.new(n.X, 0, n.Y), 40, 6, "TIMES MALL", Color3.fromRGB(214, 176, 90), nil, Enum.Font.Garamond)
			local portal = m + n * 0.4
			L.part(lowA, "GoldPortal", Vector3.new(16, 22, 0.6), CFrame.lookAt(Vector3.new(portal.X, G + 11, portal.Y), Vector3.new(portal.X + n.X, G + 11, portal.Y + n.Y)), Color3.fromRGB(200, 160, 80), Enum.Material.Metal, L.deco())
			local p2, q2, n2 = roadFace(data.lowB)
			local m2 = (p2 + q2) / 2 + n2 * 1.5
			sign(lowB, "JewelleryMall", Vector3.new(m2.X, G + 30, m2.Y), Vector3.new(n2.X, 0, n2.Y), 46, 5, "JEWELLERY MALL", Color3.new(1, 1, 1), Color3.fromRGB(14, 14, 16), Enum.Font.GothamBold)
			local scr = L.part(lowB, "MallScreen", Vector3.new(46, 22, 0.4), CFrame.lookAt(Vector3.new(m2.X, G + 46, m2.Y), Vector3.new(m2.X + n2.X, G + 46, m2.Y + n2.Y)), Color3.fromRGB(14, 16, 20), Enum.Material.SmoothPlastic, L.deco())
			L.tex(scr, TEX.led, 46, 22, { Enum.NormalId.Front }, nil, true)
		end
		-- the sky bridge (one storey, raised) between the residences and the office
		block(root, "SkyBridge", data.bridge, G + 60, G + 75, { { 0, 15, TEX.tband, 30, 30, WHITE } }, Color3.fromRGB(200, 200, 200), { parapet = 1 })
		-- the plaza: grey striped paving between the blocks, palms in square planters
		local plaza = L.folder(root, "Plaza")
		clearTerrain(data.site, G + 0.1)
		local clock = ServerStorage:FindFirstChild("MallsKit") and ServerStorage.MallsKit:FindFirstChild("MeltingClock")
		if clock then
			-- the giant white spiral "melting clock" on the plaza (Dec 2025 frames; a generated mesh)
			local c = clock:Clone()
			local cf, size = c:GetBoundingBox()
			c:PivotTo(CFrame.new(26380, G + 0.2 + size.Y / 2, 31230) * cf:ToObjectSpace(c:GetPivot()))
			c.Parent = plaza
		end
		L.fill(plaza, "Paving", data.site, function()
			return G + 0.2
		end, 0.5, Color3.fromRGB(176, 176, 172), Enum.Material.Pavement, L.deco({ CanCollide = true, CanQuery = true, MaterialVariant = L.variant("CentralPaving") }))
		for i, pt in { { 26560, 31170 }, { 26600, 31160 }, { 26640, 31150 }, { 26420, 31260 }, { 26450, 31300 }, { 26600, 31330 } } do
			if L.inside(data.site, pt[1], pt[2]) and not onRoad(pt[1], pt[2]) and not L.inside(data.office, pt[1], pt[2]) and not L.inside(data.lowB, pt[1], pt[2]) and not L.inside(data.lowA, pt[1], pt[2]) then
				L.box(plaza, "Planter", pt[1] - 3, pt[1] + 3, G, G + 2.4, pt[2] - 3, pt[2] + 3, Color3.fromRGB(90, 90, 92), Enum.Material.Granite, { CanCollide = true, CanQuery = true, CanTouch = false })
				L.palm(plaza, Vector3.new(pt[1], G + 2.4, pt[2]), i * 61, 0.8)
			end
		end
	end
	root.Parent = Y.Landmarks
	table.insert(notes, M.night(name))
	table.insert(notes, string.format("ground %.1f, %d props skipped (on a lane)", G, skipped))
	return string.format("%s built: %d parts; %s", NAMES[name], L.count(), table.concat(notes, "; "))
end

return M
