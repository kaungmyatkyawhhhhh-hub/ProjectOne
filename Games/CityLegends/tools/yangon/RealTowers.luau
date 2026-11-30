--!strict
--[[
	RealTowers (Studio, Edit; 30 Nov 2026, owner: "Yes, do the towers"): the real Lotte Hotel Yangon and Kantharyar
	Centre on their OpenStreetMap outlines (build/landmarks/venues2_research.md: rings, heights, dated photo notes
	Jan 2025 - Nov 2026; Google Maps satellite 2026). The game's penthouse towers (Towers.lua, tower_aurum /
	tower_crown) go inside them: each tower here keeps an open, columned ground floor where the penthouse lobby
	(the code's glass lobby box) stands (Lotte) or a door in the podium for it (Kantharyar), and a see-through top
	floor round the code's penthouse. T.frames(name) prints the lobby / penthouse frames for Config.

	local T = require(ServerStorage.ClaudeTools.RealTowers:Clone())
	T.build("lotte" | "kty") -> report      T.undo(name)

	Lotte (photos 12-19, Jan 2025 - Oct 2025): two towers in light blue-grey reflective glass with dense thin silver
	mullions (tile tower_lotte), flat tops; the hotel tower is a long slab with a rounded lake end on a curved
	3-storey podium (light grey stone band, silver fins in front of the glass); a porte-cochère with a flat dark
	canopy on round silver columns and LOTTE HOTEL YANGON in white capitals on its fascia; red-and-cream checker
	pavers at the drop-off; a round planted island in the drive.
	Kantharyar (photos 01-10, Jul 2024 - Nov 2026): four slab towers on a podium; NE blue-grey glass with dark
	vertical stripes and a dark crown band (its brand left off), NW pale blue glass with stacked corner balconies,
	SW the residence with a dense balcony grid, SE the office; the mall entrance on Kan Yeiktha Rd under a big flat
	dark-grey canopy with "KANTHARYAR SHOPPING CENTRE" on its top edge and KANTHARYAR on the wall above.
]]
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local T = {}

local TEX = {
	lotte = "rbxassetid://98952184591987", -- 2 floors x 30
	ktyA = "rbxassetid://129205817500967",
	ktyB = "rbxassetid://78472826564730",
	tres = "rbxassetid://111290055023898", -- (Malls) white balcony edges over dark blue glass, 2 floors x 24
}
local NAMES = { lotte = "LotteHotelYangon", kty = "KantharyarCentre" }
-- the game's penthouse (Towers.lua): an 84-stud box, its lobby 26 high, the penthouse 30 high, 4 under the roof
local F, LH, PH = 84, 26, 30

local function rect(cx: number, cz: number, w: number, d: number): { { number } }
	return { { cx - w / 2, cz - d / 2 }, { cx + w / 2, cz - d / 2 }, { cx + w / 2, cz + d / 2 }, { cx - w / 2, cz + d / 2 } }
end

-- a rounded end: replace edge i -> i+1 by a half circle bulging outwards
local function roundEdge(poly: { { number } }, i: number, steps: number): { { number } }
	local out = {}
	local a, b = poly[i], poly[i % #poly + 1]
	local mx, mz = (a[1] + b[1]) / 2, (a[2] + b[2]) / 2
	local r = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2) / 2
	local ux, uz = (b[1] - a[1]) / (2 * r), (b[2] - a[2]) / (2 * r)
	for k = 1, #poly do
		table.insert(out, poly[k])
		if k == i then
			for s = 1, steps - 1 do
				local t = math.pi * s / steps
				-- from a round the outside to b: outward normal = (uz, -ux) or its opposite, picked by the centroid
				table.insert(out, { mx - ux * r * math.cos(t), mz - uz * r * math.cos(t), t = t })
			end
		end
	end
	-- push the arc points outward (away from the polygon's centroid)
	local cx, cz = 0, 0
	for _, p in poly do
		cx += p[1]
		cz += p[2]
	end
	cx /= #poly
	cz /= #poly
	local nx, nz = uz, -ux
	if (mx + nx - cx) ^ 2 + (mz + nz - cz) ^ 2 < (mx - cx) ^ 2 + (mz - cz) ^ 2 then
		nx, nz = -nx, -nz
	end
	for _, p in out do
		local pp: any = p
		local t = pp.t
		if t then
			pp[1] += nx * r * math.sin(t)
			pp[2] += nz * r * math.sin(t)
			pp.t = nil
		end
	end
	return out
end

-- a bowed (convex) edge: replace edge i -> i+1 by a curve bulging outwards by `sag` at its middle
local function bowEdge(poly: { { number } }, i: number, sag: number, steps: number): { { number } }
	local a, b = poly[i], poly[i % #poly + 1]
	local cx, cz = 0, 0
	for _, p in poly do
		cx += p[1] / #poly
		cz += p[2] / #poly
	end
	local ux, uz = b[1] - a[1], b[2] - a[2]
	local len = math.sqrt(ux * ux + uz * uz)
	local nx, nz = uz / len, -ux / len
	local mx, mz = (a[1] + b[1]) / 2, (a[2] + b[2]) / 2
	if (mx + nx - cx) ^ 2 + (mz + nz - cz) ^ 2 < (mx - cx) ^ 2 + (mz - cz) ^ 2 then
		nx, nz = -nx, -nz
	end
	local out = {}
	for k = 1, #poly do
		table.insert(out, poly[k])
		if k == i then
			for s = 1, steps - 1 do
				local t = s / steps
				local bulge = sag * 4 * t * (1 - t)
				table.insert(out, { a[1] + ux * t + nx * bulge, a[2] + uz * t + nz * bulge, curved = true })
			end
		end
	end
	return out
end

local D = {
	lotte = {
		-- (the OSM ring is simplified and traced at the base: grown 5% about its middle, the largest square inside it is
		-- then the game's 84-stud penthouse: centre 28842, 21748, turned 9 degrees, facing east to the drive)
		west = (function()
			local r = { { 28784, 21827 }, { 28796, 21743 }, { 28809, 21697 }, { 28931, 21720 }, { 28961, 21706 }, { 28954, 21768 } }
			local cx, cz = 0, 0
			for _, p in r do
				cx += p[1] / #r
				cz += p[2] / #r
			end
			local g = {}
			for _, p in r do
				table.insert(g, { cx + (p[1] - cx) * 1.05, cz + (p[2] - cz) * 1.05 })
			end
			-- (Street View, Jun 2018, from Pyay Rd: the face to Pyay Rd is flat, the long south-east side a smooth curve)
			return bowEdge(g, 6, 24, 14)
		end)(),
		westBox = { x = 28842, z = 21748, deg = 9 },
		-- (the owner photo of Jun 2022 from the lake: the hotel's long south face bows outwards; a rounded lake end)
		hotel = roundEdge(bowEdge(bowEdge({ { 29099, 21935 }, { 29118, 21864 }, { 29375, 21771 }, { 29369, 21839 }, { 29215, 21894 } }, 5, 6, 6), 4, 10, 8), 3, 10),
		westH = 312, -- 29 floors / 104 m (Wikipedia list of tallest buildings in Yangon)
		hotelH = 222, -- 16 floors, ~74 m (estimated from the roof lean)
	},
	kty = {
		block = { { 39370, 39133 }, { 39645, 39132 }, { 39673, 39132 }, { 39692, 39139 }, { 39705, 39163 }, { 39716, 39532 }, { 39380, 39529 } },
		nw = rect(39464, 39254, 141, 88),
		ne = rect(39608, 39254, 145, 117),
		sw = rect(39492, 39443, 130, 120),
		se = rect(39639, 39439, 126, 105),
		podiumH = 66,
	},
}

local L: any = nil

local function outwardLeft(poly: { { number } }, p: Vector2, q: Vector2): boolean
	local u = (q - p).Unit
	local right = Vector2.new(u.Y, -u.X)
	local m = (p + q) / 2 + right * 1.5
	return L.inside(poly, m.X, m.Y)
end

local SOLID = { CanCollide = true, CanQuery = true, CanTouch = false, CastShadow = true }

-- walls on every edge of poly between y0 and y1 (tile id or plain), returns the folder
local function prism(parent: Instance, name: string, poly: { { number } }, y0: number, y1: number, id: string?, su: number, sv: number, color: Color3, tint: Color3?, opts: { [string]: any }?): Model
	local f = L.folder(parent, name)
	local o = opts or {}
	for i = 1, #poly do
		local p = Vector2.new(poly[i][1], poly[i][2])
		local q = Vector2.new(poly[i % #poly + 1][1], poly[i % #poly + 1][2])
		if (q - p).Magnitude > 0.4 then
			local w = L.skin(f, o.partName or "Wall", p, q, y0, y1, 0, id, su, sv, { left = outwardLeft(poly, p, q), thick = 1.2, extend = 0.35, color = color, tint = tint, props = SOLID, material = o.material })
			if o.transparency then
				w.Transparency = o.transparency
			end
		end
	end
	return f
end

local function slab(parent: Instance, name: string, poly: { { number } }, top: number, thick: number, color: Color3, mat: Enum.Material?)
	L.fill(parent, name, poly, function()
		return top
	end, thick, color, mat or Enum.Material.Concrete, SOLID)
end

local function centroid(poly: { { number } }): Vector2
	local x, z = 0, 0
	for _, p in poly do
		x += p[1]
		z += p[2]
	end
	return Vector2.new(x / #poly, z / #poly)
end

-- the penthouse box (84 x 84) inside a ring: turned square to edge `e` (its LookVector = that edge's inward normal
-- reversed, i.e. out of the building), slid in from that edge until all four corners are inside
local function fitBox(poly: { { number } }, e: number, y: number): CFrame?
	local p = Vector2.new(poly[e][1], poly[e][2])
	local q = Vector2.new(poly[e % #poly + 1][1], poly[e % #poly + 1][2])
	local u = (q - p).Unit
	local n = if outwardLeft(poly, p, q) then Vector2.new(-u.Y, u.X) else Vector2.new(u.Y, -u.X) -- out
	local mid = (p + q) / 2
	for d = F / 2 + 6, 200, 2 do
		local c = mid - n * d
		local ok = true
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local v = c + u * (sx * (F / 2 + 4)) + n * (sz * (F / 2 + 4))
				if not L.inside(poly, v.X, v.Y) then
					ok = false
				end
			end
		end
		if ok then
			local pos = Vector3.new(c.X, y, c.Y)
			return CFrame.lookAt(pos, pos + Vector3.new(n.X, 0, n.Y))
		end
	end
	return nil
end

local function groundOf(poly: { { number } }, ignore: { Instance }): number
	local ys = {}
	for _, p in poly do
		local y = L.groundY(p[1], p[2], 400, ignore)
		if y then
			table.insert(ys, y)
		end
	end
	table.sort(ys)
	return ys[math.max(1, math.floor(#ys / 2))] or 60
end

-- a tower: open ground floor (columns on the edge, the first-floor soffit over it) when `open`, the curtain wall
-- to the penthouse floor, a see-through glass band round it, the roof and parapet. Returns the penthouse frame.
local function tower(root: Instance, name: string, poly: { { number } }, G: number, H: number, id: string, su: number, sv: number, color: Color3, tint: Color3?, open: boolean, penthouse: boolean, faceEdge: any): (Model, CFrame?)
	local m = L.folder(root, name)
	local yP = H - PH - 4 -- the penthouse floor (Towers.lua: height - PH - 4)
	local yR = yP + PH + 1.5
	local wall0 = if open then G + LH + 1.3 else G
	local wallTop = if penthouse then G + yP - 0.4 else G + H - 3
	prism(m, "Curtain", poly, wall0, wallTop, id, su, sv, color, tint)
	if open then
		slab(m, "Soffit", poly, G + LH + 2.5, 1.2, Color3.fromRGB(70, 72, 76))
		-- dark grey round columns along the edges (the colonnade, photo 08: ~0.9 m, every 6-8 m)
		for i = 1, #poly do
			local p = Vector2.new(poly[i][1], poly[i][2])
			local q = Vector2.new(poly[i % #poly + 1][1], poly[i % #poly + 1][2])
			local len = (q - p).Magnitude
			local u = (q - p) / len
			local n = if outwardLeft(poly, p, q) then Vector2.new(-u.Y, u.X) else Vector2.new(u.Y, -u.X)
			for k = 0, math.floor(len / 21) do
				local v = p + u * math.min(k * 21, len) - n * 1.5
				local c = L.part(m, "Column", Vector3.new(LH + 1.3, 2.8, 2.8), CFrame.new(v.X, G + (LH + 1.3) / 2, v.Y) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(62, 64, 68), Enum.Material.SmoothPlastic, SOLID)
				c.Shape = Enum.PartType.Cylinder
			end
		end
	end
	local pf: CFrame? = nil
	if penthouse then
		if typeof(faceEdge) == "table" then
			local a = math.rad(faceEdge.deg)
			local pos = Vector3.new(faceEdge.x, G, faceEdge.z)
			pf = CFrame.lookAt(pos, pos + Vector3.new(math.cos(a), 0, math.sin(a)))
		else
			pf = fitBox(poly, faceEdge, G)
		end
		slab(m, "TopFloor", poly, G + yP - 0.4, 1, Color3.fromRGB(90, 92, 96))
		-- (tinted like the rest of the glass, clear enough to see the city from the penthouse)
		prism(m, "TopGlass", poly, G + yP - 0.4, G + yR - 0.4, nil, 1, 1, Color3.fromRGB(110, 140, 165), nil, { partName = "Glass", material = Enum.Material.Glass, transparency = 0.3 })
		slab(m, "Roof", poly, G + yR - 0.4, 1, Color3.fromRGB(120, 122, 124))
		prism(m, "Parapet", poly, G + yR - 0.4, G + yR + 3, nil, 1, 1, Color3.fromRGB(200, 204, 208))
	else
		slab(m, "Roof", poly, G + H - 3, 1, Color3.fromRGB(120, 122, 124))
		prism(m, "Parapet", poly, G + H - 3, G + H, nil, 1, 1, Color3.fromRGB(200, 204, 208))
	end
	return m, pf
end

local function clearIn(name: string, polys: { { { number } } }, Y: Instance)
	local store = ServerStorage:FindFirstChild("RealTowers_old") or Instance.new("Folder")
	store.Name = "RealTowers_old"
	store.Parent = ServerStorage
	local sub = store:FindFirstChild(name) or Instance.new("Folder")
	sub.Name = name
	sub.Parent = store
	local n = 0
	for _, d in (Y :: any).Buildings.Shell:GetDescendants() do
		if d:IsA("BasePart") then
			for _, poly in polys do
				if L.inside(poly, d.Position.X, d.Position.Z) then
					d:SetAttribute("OrigParent", d.Parent.Name)
					d.Parent = sub
					n += 1
					break
				end
			end
		end
	end
	local ko = ReplicatedStorage.YgnKit:FindFirstChild("KeepOut")
	for i, poly in polys do
		local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
		for _, p in poly do
			x0, x1, z0, z1 = math.min(x0, p[1]), math.max(x1, p[1]), math.min(z0, p[2]), math.max(z1, p[2])
		end
		local b = Instance.new("Part")
		b.Name = "realtower_" .. name .. "_" .. i
		b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch = true, false, false, false
		b.Transparency = 1
		b.Size = Vector3.new(x1 - x0 + 8, 600, z1 - z0 + 8)
		b.Position = Vector3.new((x0 + x1) / 2, 300, (z0 + z1) / 2)
		b.Parent = ko
	end
	return n
end

function T.undo(name: string): string
	local Y = workspace.Yangon1to1
	local m = Y.Landmarks:FindFirstChild(NAMES[name])
	if m then
		m:Destroy()
	end
	local store = ServerStorage:FindFirstChild("RealTowers_old")
	local sub = store and store:FindFirstChild(name)
	local n = 0
	if sub then
		for _, d in sub:GetChildren() do
			local parent = Y.Buildings.Shell:FindFirstChild(d:GetAttribute("OrigParent") or "", true) or Y.Buildings.Shell
			d.Parent = parent
			n += 1
		end
		sub:Destroy()
	end
	for _, b in ReplicatedStorage.YgnKit.KeepOut:GetChildren() do
		if string.sub(b.Name, 1, #("realtower_" .. name .. "_")) == "realtower_" .. name .. "_" then
			b:Destroy()
		end
	end
	return name .. " undone, " .. n .. " shells back"
end

T.frames = {} :: { [string]: { [string]: any } }

function T.build(name: string): string
	L = require(ServerStorage.ClaudeTools.LandmarkLook:Clone())
	T.undo(name)
	local Y = workspace.Yangon1to1
	local root = Instance.new("Model")
	root.Name = NAMES[name]
	root:SetAttribute("Built", "2026-11-30")
	root:SetAttribute("Source", "tools/yangon/RealTowers.luau")
	local d = (D :: any)[name]
	local notes = {}
	local ignore = { Y.Buildings, Y.Landmarks, root }
	if name == "lotte" then
		table.insert(notes, clearIn(name, { d.west, d.hotel }, Y) .. " shells stored")
		local GW = groundOf(d.west, ignore)
		local GH = groundOf(d.hotel, ignore)
		local GLASS = Color3.fromRGB(176, 196, 210) -- (the tile is tinted 150, 166, 184: Street View 2018 reads darker blue-grey)
		-- the residences / serviced apartments (west): open colonnade ground floor with the penthouse lobby, the penthouse on top
		local res, pf = tower(root, "Residences", d.west, GW, d.westH, TEX.lotte, 30, 26, GLASS, Color3.fromRGB(150, 166, 184), true, true, d.westBox)
		-- paving under the colonnade, a walkway from the lobby door (facing Pyay Rd) down to the road's kerb
		slab(res, "GroundPaving", d.west, GW + 0.15, 1, Color3.fromRGB(176, 172, 164), Enum.Material.Slate)
		do
			local a = math.rad(d.westBox.deg)
			local fr = CFrame.lookAt(Vector3.new(d.westBox.x, GW, d.westBox.z), Vector3.new(d.westBox.x - math.cos(a), GW, d.westBox.z - math.sin(a)))
			local w0 = (fr * CFrame.new(0, 0, -46)).Position + Vector3.new(0, 0.15, 0)
			local w1 = (fr * CFrame.new(0, 0, -128)).Position
			w1 = Vector3.new(w1.X, (L.groundY(w1.X, w1.Z, 400, ignore) or GW) + 0.2, w1.Z)
			L.part(res, "Walkway", Vector3.new(16, 1, (w1 - w0).Magnitude), CFrame.lookAt((w0 + w1) / 2, w1) * CFrame.new(0, -0.5, 0), Color3.fromRGB(176, 172, 164), Enum.Material.Slate, SOLID)
		end
		-- (Street View, Jun 2018) the curved part rises about two floors over the flat part, a dark vertical recess where
		-- they meet: a crescent between the curve and its chord moved 26 studs in, 8 studs over the parapet
		do
			local g6, g1 = d.west[6], d.west[1]
			local arc = { g6 }
			for _, p in d.west do
				if (p :: any).curved then
					table.insert(arc, p)
				end
			end
			table.insert(arc, g1)
			local ch = Vector2.new(g1[1] - g6[1], g1[2] - g6[2]).Unit
			local c0 = centroid(d.west)
			local n = Vector2.new(ch.Y, -ch.X)
			local mid = Vector2.new((g1[1] + g6[1]) / 2, (g1[2] + g6[2]) / 2)
			if (mid + n - c0).Magnitude > (mid - c0).Magnitude then
				n = -n -- (n points inward now)
			end
			local crescent = table.clone(arc)
			table.insert(crescent, { g1[1] + n.X * 26, g1[2] + n.Y * 26 })
			table.insert(crescent, { g6[1] + n.X * 26, g6[2] + n.Y * 26 })
			local yTop = GW + (d.westH - 34) + 30 + 1.5 + 3 -- (the parapet top: yR + 3)
			-- (the curved walls stand on the parapet, the inner ones on the roof: no face on top of the parapet's)
			local cs = L.folder(res, "CrownStep")
			for i = 1, #crescent do
				local p = Vector2.new(crescent[i][1], crescent[i][2])
				local q = Vector2.new(crescent[i % #crescent + 1][1], crescent[i % #crescent + 1][2])
				if (q - p).Magnitude > 0.4 then
					local y0 = if i < #arc then yTop else yTop - 3.4
					L.skin(cs, "Wall", p, q, y0, yTop + 8, 0, TEX.lotte, 30, 26, { left = outwardLeft(crescent, p, q), thick = 1.2, extend = 0.35, color = GLASS, tint = Color3.fromRGB(150, 166, 184), props = SOLID })
				end
			end
			slab(res, "CrownStepRoof", crescent, yTop + 8, 1, Color3.fromRGB(120, 122, 124))
			for _, v in { g1, g6 } do
				L.part(res, "Recess", Vector3.new(2.6, yTop + 8 - (GW + LH + 1.3), 2.6), CFrame.new(v[1], (yTop + 8 + GW + LH + 1.3) / 2, v[2]), Color3.fromRGB(38, 44, 54), Enum.Material.SmoothPlastic, L.deco())
			end
		end
		-- the hotel tower (east): on its curved podium
		local podium = {}
		local c = centroid(d.hotel)
		for _, p in d.hotel do
			local v = Vector2.new(p[1], p[2]) - c
			table.insert(podium, { c.X + v.X * 1.14 + v.Unit.X * 6, c.Y + v.Y * 1.14 + v.Unit.Y * 6 })
		end
		local pod = L.folder(root, "Podium")
		prism(pod, "Glass", podium, GH, GH + 24, TEX.lotte, 30, 26, Color3.fromRGB(120, 140, 156), Color3.fromRGB(150, 170, 186))
		for i = 1, #podium do
			local p = Vector2.new(podium[i][1], podium[i][2])
			local q = Vector2.new(podium[i % #podium + 1][1], podium[i % #podium + 1][2])
			local len = (q - p).Magnitude
			if len > 0.4 then
				local u = (q - p) / len
				local left = outwardLeft(podium, p, q)
				local n = if left then Vector2.new(-u.Y, u.X) else Vector2.new(u.Y, -u.X)
				if n.Y < -0.3 then
					L.skin(pod, "StoneBand", p, q, GH + 24, GH + 36, 0, nil, 1, 1, { left = left, thick = 1.2, extend = 0.35, color = Color3.fromRGB(196, 196, 192), props = SOLID })
				else
					L.skin(pod, "Glass", p, q, GH + 24, GH + 35, 0, TEX.lotte, 30, 26, { left = left, thick = 1.2, extend = 0.35, color = Color3.fromRGB(150, 168, 180), tint = Color3.fromRGB(200, 210, 216), props = SOLID })
					local m = (p + q) / 2 + n * 2.5
					L.part(pod, "Eave", Vector3.new(len + 1, 1.2, 7.5), CFrame.lookAt(Vector3.new(m.X, GH + 35.6, m.Y), Vector3.new(m.X + n.X, GH + 35.6, m.Y + n.Y)), Color3.fromRGB(240, 240, 236), Enum.Material.SmoothPlastic, L.deco({ CastShadow = true }))
				end
			end
		end
		slab(pod, "PodiumRoof", podium, GH + 36, 1, Color3.fromRGB(96, 124, 84), Enum.Material.Grass) -- (roof gardens)
		tower(root, "Hotel", d.hotel, GH + 36, d.hotelH - 36, TEX.lotte, 30, 26, GLASS, Color3.fromRGB(150, 166, 184), false, false, 1)
		-- silver fins in front of the podium glass on its north (drive) side
		for i = 1, #podium do
			local p = Vector2.new(podium[i][1], podium[i][2])
			local q = Vector2.new(podium[i % #podium + 1][1], podium[i % #podium + 1][2])
			local len = (q - p).Magnitude
			local u = (q - p) / len
			local n = if outwardLeft(podium, p, q) then Vector2.new(-u.Y, u.X) else Vector2.new(u.Y, -u.X)
			if n.Y < -0.3 and len > 20 then -- (faces north: the drive)
				for k = 2, len - 2, 4.5 do
					local v = p + u * k + n * 1.6
					L.part(pod, "Fin", Vector3.new(0.5, 23, 1.8), CFrame.lookAt(Vector3.new(v.X, GH + 12, v.Y), Vector3.new(v.X + n.X, GH + 12, v.Y + n.Y)), Color3.fromRGB(214, 218, 222), Enum.Material.Metal, L.deco())
				end
			end
		end
		-- the porte-cochère at the podium's west end, facing the drive: flat dark canopy, round silver columns, the name
		local wp = Vector2.new(podium[1][1], podium[1][2])
		local wq = Vector2.new(podium[2][1], podium[2][2])
		local wu = (wq - wp).Unit
		local wn = if outwardLeft(podium, wp, wq) then Vector2.new(-wu.Y, wu.X) else Vector2.new(wu.Y, -wu.X)
		local cm = (wp + wq) / 2 + wn * 14
		local ccf = CFrame.lookAt(Vector3.new(cm.X, GH + 17, cm.Y), Vector3.new(cm.X + wn.X, GH + 17, cm.Y + wn.Y))
		local can = L.part(root, "Canopy", Vector3.new(46, 1.6, 26), ccf, Color3.fromRGB(70, 72, 76), Enum.Material.SmoothPlastic, SOLID)
		local fas = L.part(root, "CanopyFascia", Vector3.new(46.4, 2.4, 0.6), ccf * CFrame.new(0, 0.2, -13.2), Color3.fromRGB(150, 152, 156), Enum.Material.Metal, L.deco())
		L.text(fas, Enum.NormalId.Front, "LOTTE HOTEL YANGON", Color3.new(1, 1, 1), 24, Enum.Font.GothamMedium, 0.2)
		for _, sx in { -16, 16 } do
			for _, sz in { -9 } do
				local col = L.part(root, "CanopyColumn", Vector3.new(16.2, 2.4, 2.4), ccf * CFrame.new(sx, -8.9, sz) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(206, 210, 214), Enum.Material.Metal, SOLID)
				col.Shape = Enum.PartType.Cylinder
			end
		end
		-- red-and-cream checker pavers under the canopy, a round planted island in front
		for ix = -5, 5 do
			for iz = -3, 3 do
				local pc = ccf * CFrame.new(ix * 4, -17 + 0.06, iz * 4)
				L.part(root, "Paver", Vector3.new(4, 0.12, 4), pc, if (ix + iz) % 2 == 0 then Color3.fromRGB(150, 60, 48) else Color3.fromRGB(226, 214, 190), Enum.Material.SmoothPlastic, L.deco())
			end
		end
		local isl = ccf * CFrame.new(0, -17, -32)
		local kerb = L.part(root, "IslandKerb", Vector3.new(1, 18, 18), isl * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(150, 152, 156), Enum.Material.Concrete, SOLID)
		kerb.Shape = Enum.PartType.Cylinder
		local lawn = L.part(root, "IslandLawn", Vector3.new(1.1, 16.6, 16.6), isl * CFrame.new(0, 0.55, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(80, 120, 60), Enum.Material.Grass, L.deco())
		lawn.Shape = Enum.PartType.Cylinder
		-- the lakeside (owner photo Jun 2022, taken from the timber deck looking west; research photos 11, 15, 16): on the
		-- south-east lobe at the water's edge (OSM site outline), a stone terrace with a 2-storey glass pavilion under a thin
		-- white roof that overhangs, a long infinity pool with a black rim along the lake edge, white loungers and umbrellas
		-- between them, a timber deck with red bean bags at the east end, royal palms. (The lake is at y 40, the lobe's
		-- ground falls from 57 to 45: the terrace stands at 52 on a stone retaining base.)
		do
			local f = L.folder(root, "Lakeside")
			local A = Vector3.new(257, 0, -93).Unit -- the hotel's long axis, west -> east
			local S = Vector3.yAxis:Cross(A).Unit
			if S.Z < 0 then
				S = -S -- (S points south, to the lake)
			end
			local TY = 52
			local T0 = Vector3.new(29440, TY, 21985)
			local tf = CFrame.lookAt(T0, T0 + S) -- (-Z = to the lake, X = along the hotel... X = -A or A: use explicit vectors below)
			local function at(a: number, s: number, y: number): Vector3
				return T0 + A * a + S * s + Vector3.new(0, y, 0)
			end
			local function cfAt(a: number, s: number, y: number): CFrame
				local p = at(a, s, y)
				return CFrame.lookAt(p, p + S)
			end
			-- clear the ground over the terrace, then the terrace on its retaining base
			workspace.Terrain:FillBlock(cfAt(0, 0, 30), Vector3.new(196, 60, 96), Enum.Material.Air)
			L.part(f, "TerraceBase", Vector3.new(190, 12, 90), cfAt(0, 0, -6), Color3.fromRGB(168, 160, 146), Enum.Material.Slate, SOLID)
			L.part(f, "Terrace", Vector3.new(190, 0.6, 90), cfAt(0, 0, 0.3), Color3.fromRGB(176, 172, 164), Enum.Material.Slate, SOLID)
			-- the pavilion: 2 storeys of glass between slim white mullions, a mid floor seen through it, the thin white roof
			local pc = cfAt(0, -22, 0)
			local PW, PD, PHt = 110, 40, 26
			for _, side in { { 0, -PD / 2, PW }, { 0, PD / 2, PW }, { -PW / 2, 0, PD }, { PW / 2, 0, PD } } do
				local len = side[3]
				local along = side[1] == 0
				local c = pc * CFrame.new(side[1], PHt / 2 + 0.6, side[2])
				local g = L.part(f, "PavilionGlass", if along then Vector3.new(len, PHt, 0.4) else Vector3.new(0.4, PHt, len), c, Color3.fromRGB(150, 176, 190), Enum.Material.Glass, SOLID)
				g.Transparency = 0.35
				for k = -len / 2, len / 2 + 0.1, 8 do
					local mc = pc * CFrame.new(if along then k else side[1], PHt / 2 + 0.6, if along then side[2] else k)
					L.part(f, "Mullion", Vector3.new(0.5, PHt, 0.5), mc, Color3.fromRGB(236, 236, 232), Enum.Material.SmoothPlastic, L.deco())
				end
			end
			L.part(f, "PavilionFloor", Vector3.new(PW - 1, 0.6, PD - 1), pc * CFrame.new(0, 0.9, 0), Color3.fromRGB(200, 192, 178), Enum.Material.SmoothPlastic, SOLID)
			L.part(f, "PavilionMidFloor", Vector3.new(PW - 1, 1, PD - 1), pc * CFrame.new(0, 13.6, 0), Color3.fromRGB(236, 232, 222), Enum.Material.SmoothPlastic, SOLID)
			L.part(f, "PavilionRoof", Vector3.new(PW + 14, 1.2, PD + 14), pc * CFrame.new(0, PHt + 1.2, 0), Color3.fromRGB(242, 242, 238), Enum.Material.SmoothPlastic, L.deco({ CanCollide = true, CanQuery = true, CastShadow = true }))
			-- warm light inside (the photo's lit glass)
			for _, k in { -36, 0, 36 } do
				local lp = L.part(f, "PavilionLight", Vector3.new(1, 0.3, 1), pc * CFrame.new(k, PHt - 0.4, 0), Color3.fromRGB(255, 236, 200), Enum.Material.SmoothPlastic, L.deco())
				local l = Instance.new("PointLight")
				l.Color = Color3.fromRGB(255, 226, 180)
				l.Range = 30
				l.Brightness = 0.8
				l.Parent = lp
			end
			-- the infinity pool on the lake edge
			L.part(f, "PoolRim", Vector3.new(124, 1.2, 20), cfAt(-6, 30, 0.6), Color3.fromRGB(30, 30, 32), Enum.Material.SmoothPlastic, SOLID)
			L.part(f, "PoolWater", Vector3.new(121, 0.3, 17), cfAt(-6, 30.4, 0.95), Color3.fromRGB(40, 190, 200), Enum.Material.Glass, L.deco({ Transparency = 0.15, Reflectance = 0.25 }))
			-- loungers and white umbrellas between the pavilion and the pool
			for a = -60, 48, 12 do
				local lp = cfAt(a, 12, 0.6) * CFrame.Angles(0, math.pi, 0)
				L.part(f, "Lounger", Vector3.new(2.6, 0.6, 6.4), lp * CFrame.new(0, 1, 0), Color3.fromRGB(240, 240, 236), Enum.Material.SmoothPlastic, L.deco())
				L.part(f, "LoungerBack", Vector3.new(2.6, 2.4, 0.4), lp * CFrame.new(0, 2, 3) * CFrame.Angles(math.rad(-30), 0, 0), Color3.fromRGB(240, 240, 236), Enum.Material.SmoothPlastic, L.deco())
				if a % 24 == 0 then
					L.part(f, "UmbrellaPole", Vector3.new(0.3, 9, 0.3), lp * CFrame.new(5, 4.5, 0), Color3.fromRGB(220, 220, 220), Enum.Material.Metal, L.deco())
					local um = L.part(f, "Umbrella", Vector3.new(1.2, 11, 11), lp * CFrame.new(5, 9.2, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(246, 246, 242), Enum.Material.Fabric, L.deco())
					um.Shape = Enum.PartType.Cylinder
				end
			end
			-- the timber deck with red bean bags at the east end
			L.part(f, "TimberDeck", Vector3.new(40, 0.3, 84), cfAt(74, 0, 0.75), Color3.fromRGB(128, 86, 56), Enum.Material.WoodPlanks, L.deco())
			for k = 0, 9 do
				local bp = cfAt(64 + (k % 2) * 14, -30 + math.floor(k / 2) * 14, 0.9) * CFrame.Angles(0, math.rad(k * 31), 0)
				L.part(f, "BeanBag", Vector3.new(5, 2.4, 4), bp * CFrame.new(0, 1.2, 0), Color3.fromRGB(200, 30, 36), Enum.Material.Fabric, L.deco())
			end
			-- royal palms along the lake edge and the deck
			local palm = ServerStorage:FindFirstChild("MonacoKit") and ServerStorage.MonacoKit:FindFirstChild("Palm", true)
			if palm then
				for _, pp in { { 62, 42 }, { 86, 42 }, { 86, 10 }, { 86, -22 }, { -80, 42 }, { -88, 10 }, { 62, -42 } } do
					local pm = (palm :: Model):Clone()
					pm:PivotTo(CFrame.new(at(pp[1], pp[2], 0.6)) * tf.Rotation)
					pm.Parent = f
				end
			end
		end
		-- Pyay Rd (Street View Jun 2018): a tan stone boundary wall inside the pavement with the hotel's small name plate,
		-- a row of shade trees on the pavement in front; a gap for the walkway to the residences
		do
			local f = L.folder(root, "PyayRdFront")
			local a0, a1 = Vector2.new(28730, 21686), Vector2.new(28686, 21913)
			local u = (a1 - a0).Unit
			local n = Vector2.new(-u.Y, u.X)
			if n.X > 0 then
				n = -n -- (n points out, west, to the road)
			end
			local len = (a1 - a0).Magnitude
			local gapAt = (21728 - a0.Y) / (a1.Y - a0.Y) * len
			local kit = ServerStorage:FindFirstChild("GreenEdgeKit")
			for k = 0, len - 4, 4 do
				local v = a0 + u * (k + 2)
				local gy = L.groundY(v.X, v.Y, 400, ignore)
				if gy and math.abs(k + 2 - gapAt) > 11 then
					L.part(f, "Wall", Vector3.new(4.05, 7, 1.6), CFrame.lookAt(Vector3.new(v.X, gy + 3.2, v.Y), Vector3.new(v.X + n.X, gy + 3.2, v.Y + n.Y)), Color3.fromRGB(196, 176, 140), Enum.Material.SmoothPlastic, SOLID)
				end
				if kit and k % 24 == 0 then
					local t = v + n * 7
					local ty = L.groundY(t.X, t.Y, 400, ignore)
					if ty then
						L.green(f, kit, "BANKTREE", Vector3.new(t.X, ty, t.Y), k * 37, 0.8)
					end
				end
			end
			local pv = a0 + u * (gapAt + 15) + n * 0.9
			local py = L.groundY(pv.X, pv.Y, 400, ignore) or GW
			local plate = L.part(f, "NamePlate", Vector3.new(8, 2.4, 0.3), CFrame.lookAt(Vector3.new(pv.X, py + 4.4, pv.Y), Vector3.new(pv.X + n.X, py + 4.4, pv.Y + n.Y)), Color3.fromRGB(60, 40, 30), Enum.Material.SmoothPlastic, L.deco())
			L.text(plate, Enum.NormalId.Front, "LOTTE HOTEL YANGON", Color3.fromRGB(230, 220, 200), 24, Enum.Font.GothamMedium, 0.3)
		end
		T.frames.lotte = { penthouse = pf, ground = GW, hotelGround = GH, porte = ccf }
		table.insert(notes, string.format("ground W %.2f H %.2f", GW, GH))
	elseif name == "kty" then
		table.insert(notes, clearIn(name, { d.block }, Y) .. " shells stored")
		local G = groundOf(d.block, ignore)
		local P = d.podiumH
		local pod = L.folder(root, "Podium")
		-- the podium walls, with the mall door in the north face (Kan Yeiktha Rd) where the penthouse lobby stands
		local north = 1 -- edge 1 runs along Kan Yeiktha Rd
		local np = Vector2.new(d.block[1][1], d.block[1][2])
		local nq = Vector2.new(d.block[2][1], d.block[2][2])
		local nu = (nq - np).Unit
		local nn = if outwardLeft(d.block, np, nq) then Vector2.new(-nu.Y, nu.X) else Vector2.new(nu.Y, -nu.X)
		local doorAt = 0.5 -- along the edge
		local DOOR = 18
		for i = 1, #d.block do
			local p = Vector2.new(d.block[i][1], d.block[i][2])
			local q = Vector2.new(d.block[i % #d.block + 1][1], d.block[i % #d.block + 1][2])
			local left = outwardLeft(d.block, p, q)
			local function seg(a: Vector2, b: Vector2, y0: number, y1: number)
				L.skin(pod, "Wall", a, b, y0, y1, 0, TEX.ktyA, 30, 26, { left = left, thick = 1.2, extend = 0.35, color = Color3.fromRGB(70, 86, 104), tint = Color3.fromRGB(110, 126, 146), props = SOLID })
			end
			if i == north then
				local m = p + (q - p) * doorAt
				seg(p, m - nu * DOOR / 2, G, G + P)
				seg(m + nu * DOOR / 2, q, G, G + P)
				seg(m - nu * DOOR / 2, m + nu * DOOR / 2, G + 14, G + P)
			else
				seg(p, q, G, G + P)
			end
		end
		slab(pod, "PodiumRoof", d.block, G + P, 1.2, Color3.fromRGB(120, 122, 124))
		-- the towers on the podium (NE: dark crown band, brand left off; NW: corner balconies; SW: the residence with the
		-- penthouse and the rooftop pool; SE: the office)
		-- (photo 01 is taken from the lake looking south: tower A, left = EAST, has the dark stripes and the crown band;
		-- tower B, right = WEST, the stacked corner balconies)
		local ne = tower(root, "TowerNE", d.ne, G + P, 250 - P, TEX.ktyA, 30, 26, Color3.fromRGB(110, 134, 160), nil, false, false, 1)
		L.part(ne, "CrownBand", Vector3.new(145 + 2.6, 14, 117 + 2.6), CFrame.new(39608, G + 250 - 12, 39254), Color3.fromRGB(40, 44, 52), Enum.Material.SmoothPlastic, L.deco())
		local nw = tower(root, "TowerNW", d.nw, G + P, 240 - P, TEX.ktyB, 30, 26, Color3.fromRGB(170, 196, 216), nil, false, false, 1)
		for f = 0, math.floor((240 - P - 6) / 13) do
			local y = G + P + 6 + f * 13
			for _, c in { { 39464 - 141 / 2, 39254 - 88 / 2, -1, -1 }, { 39464 + 141 / 2, 39254 - 88 / 2, 1, -1 } } do
				-- a balcony slab and a dark rail wrapping the corner
				L.part(nw, "Balcony", Vector3.new(16, 0.8, 16), CFrame.new(c[1] + c[3] * 3, y, c[2] + c[4] * 3), Color3.fromRGB(240, 240, 238), Enum.Material.SmoothPlastic, L.deco())
				L.part(nw, "Rail", Vector3.new(16, 3, 0.3), CFrame.new(c[1] + c[3] * 3, y + 1.9, c[2] + c[4] * 3 + c[4] * 7.85), Color3.fromRGB(40, 42, 46), Enum.Material.Metal, L.deco())
				L.part(nw, "Rail", Vector3.new(0.3, 3, 16), CFrame.new(c[1] + c[3] * 3 + c[3] * 7.85, y + 1.9, c[2] + c[4] * 3), Color3.fromRGB(40, 42, 46), Enum.Material.Metal, L.deco())
			end
		end
		local _, pf = tower(root, "Residence", d.sw, G, 253, TEX.tres, 24, 24, Color3.fromRGB(70, 90, 130), nil, false, true, 1)
		tower(root, "Office", d.se, G + P, 270 - P, TEX.ktyA, 30, 26, Color3.fromRGB(110, 134, 160), nil, false, false, 1)
		-- the mall entrance: a big flat dark-grey canopy with a thick fascia on slim dark columns, the name on its top
		-- edge; KANTHARYAR in big grey letters on the wall above; black planters either side
		local m = np + (nq - np) * doorAt
		local ecf = CFrame.lookAt(Vector3.new(m.X, G, m.Y), Vector3.new(m.X + nn.X, G, m.Y + nn.Y))
		L.part(root, "Canopy", Vector3.new(60, 1.4, 24), ecf * CFrame.new(0, 18, -12.6), Color3.fromRGB(60, 62, 66), Enum.Material.SmoothPlastic, SOLID)
		L.part(root, "CanopyFascia", Vector3.new(60.4, 3.6, 0.8), ecf * CFrame.new(0, 18.4, -24.8), Color3.fromRGB(52, 54, 58), Enum.Material.SmoothPlastic, L.deco())
		local nameP = L.part(root, "CanopyName", Vector3.new(56, 3, 0.3), ecf * CFrame.new(0, 21.8, -24.6), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, L.deco({ Transparency = 1 }))
		L.text(nameP, Enum.NormalId.Front, "KANTHARYAR SHOPPING CENTRE", Color3.new(1, 1, 1), 24, Enum.Font.GothamBold, 0.2)
		for _, sx in { -26, 26 } do
			L.part(root, "CanopyColumn", Vector3.new(0.9, 17.3, 0.9), ecf * CFrame.new(sx, 8.65, -23), Color3.fromRGB(40, 42, 46), Enum.Material.Metal, SOLID)
			L.part(root, "Planter", Vector3.new(10, 3, 3.2), ecf * CFrame.new(sx * 0.55, 1.5, -4), Color3.fromRGB(26, 26, 28), Enum.Material.SmoothPlastic, SOLID)
			for k = -1, 1 do
				local s = L.part(root, "Shrub", Vector3.new(3.4, 3, 3), ecf * CFrame.new(sx * 0.55 + k * 3, 3.9, -4), Color3.fromRGB(50, 92, 46), Enum.Material.Grass, L.deco())
				s.Shape = Enum.PartType.Ball
			end
		end
		local wl = L.part(root, "WallName", Vector3.new(70, 9, 0.3), ecf * CFrame.new(0, 32, -1.2), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, L.deco({ Transparency = 1 }))
		L.text(wl, Enum.NormalId.Front, "KANTHARYAR", Color3.fromRGB(196, 198, 202), 10, Enum.Font.GothamBold, 0.4)
		-- the lobby frame: the code's glass lobby box (84 x 84) just inside the door, its front on the wall line
		local lob = ecf * CFrame.new(0, 0, F / 2 + 1)
		T.frames.kty = { penthouse = pf, ground = G, lobby = lob }
		table.insert(notes, string.format("ground %.2f", G))
	end
	root.Parent = Y.Landmarks
	local n = 0
	for _, x in root:GetDescendants() do
		if x:IsA("BasePart") then
			n += 1
		end
	end
	return root.Name .. ": " .. n .. " parts; " .. table.concat(notes, "; ")
end

return T
