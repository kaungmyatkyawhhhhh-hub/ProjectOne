--!nocheck
--[[ LotteLobby36: the lobby of the Lotte Hotel Yangon (reception, lounge, lifts) for the 84 x 84 glass box of Towers.buildTower, 2 Jan 2027.
Made by build/swarm36/homes/lobby/lobby.py + kit: change them there. What is seen and what is guessed: HANDOVER.md. NEVER RUN IN STUDIO YET.
The game builds its own lobby at start: Towers.buildTower must leave it out when Landmarks.LotteLobby36 is there (HANDOVER.md).
Markers: Landmarks.LotteLobby36.lotte.Markers (Arrive, Lift, Homes = the desk that sells the penthouse, Reception, Concierge, Seat1..n).
First fill IDS. In Studio (Edit), M = loadstring(<this file>)():
	print(M.look())        -- reads only: what misses, what stands in the way
	print(M.go("lotte"))   -- one place; M.go() = every place whose glb id is filled
	print(M.light(1))      -- the real lamps stronger or weaker
	print(M.check())       -- must say FINE
	print(M.undo())        -- everything back (or M.undo("lotte"))
	print(M.done())        -- throws the kept old pieces away: only after the owner's yes ]]
local M = {}
local GLB = { lotte = 76791722202391 } -- the models made from the .glb files
local IDS = { -- pictures: pics/<name>.png, _n = normal, _r = roughness
	wood = 114544979515496, art = 77607764067306,
	plaster = 119796360713712, plaster_n = 110553973114244, plaster_r = 82529936860116, stone = 95190899655183, stone_n = 94925351577820, stone_r = 115260439909704, cream = 77534626153159, cream_n = 120768522935598, cream_r = 103079606724977,
	fantasy = 108873550998363, fantasy_n = 126266966268846, fantasy_r = 89805916506472, black = 70380857798181, black_n = 131480334604232, black_r = 125259334390086, white = 96074562007011, white_n = 75778483072459, white_r = 94749856308611,
	cloth = 81738649223379, cloth_n = 132159264567306, cloth_r = 114315298584626, carpet = 96342812692954, carpet_n = 95650601191995, carpet_r = 125588980016487,
}
local SS, IS, MS = game:GetService("ServerStorage"), game:GetService("InsertService"), game:GetService("MaterialService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, TIMES = "LotteLobby36", 1 -- TIMES: how much bigger a stone or cloth tile is than in a home
local OLD = NAME .. "Old"
local PLACE = {
	lotte = {
		code = "LL", at = { 28842, 64, 21748 }, look = { -0.9877, -0.1562 }, range = 220, off = { "Tower_aurum.Lobby" },
		mesh = {
			LL_ARTA = { { -28.8, 8.325, 41.19 }, { 17.9, 10.65, 0 } },
			LL_ARTC = { { 41.706, 6.3, 10.2 }, { 0, 3, 5.4 } },
			LL_CARA = { { -29.77, 0.036, 0 }, { 25.72, 0, 84 } },
			LL_CARC = { { 31.8, 0.03, -21.9 }, { 13.8, 0.06, 33.6 } },
			LL_CRMA = { { -28.875, 12.435, 0 }, { 26.25, 24.93, 84 } },
			LL_CRMB = { { -1.2, 12.45, 0 }, { 34.8, 24.9, 84 } },
			LL_CRMC = { { 28.875, 12.45, 0 }, { 26.25, 24.9, 84 } },
			LL_CRYB = { { 0.061, 19.705, -10.765 }, { 10.242, 9.429, 10.175 } },
			LL_DRKA = { { -30.3, 10.97, 0.921 }, { 23.4, 20.144, 82.086 } },
			LL_DRKB = { { 0, 5.76, -1.465 }, { 25.8, 11.52, 76.713 } },
			LL_DRKC = { { 30.3, 10.521, 0 }, { 23.4, 21.042, 84 } },
			LL_FABA = { { -28, 12.616, 0 }, { 27.58, 24.448, 83.58 } },
			LL_FABB = { { -3.5, 21.045, -41.61 }, { 34.58, 7.59, 0.3 } },
			LL_FABC = { { 28, 12.69, -24.89 }, { 27.58, 24.3, 33.74 } },
			LL_GLOA = { { -28.659, 18.192, 0.379 }, { 25.309, 13.344, 72.081 } },
			LL_GLOB = { { -0.614, 12.432, 1.845 }, { 33.238, 24.864, 69.99 } },
			LL_GLOC = { { 28.648, 12.807, 0.287 }, { 25.797, 24.114, 82.706 } },
			LL_GLSA = { { -24.525, 12.45, 0 }, { 34.95, 24.9, 84 } },
			LL_GLSB = { { 0, 12.525, -41.355 }, { 84, 24.75, 1.11 } },
			LL_GLSC = { { 24.525, 4.65, -41.91 }, { 34.95, 9.3, 0 } },
			LL_LMPA = { { -17.85, 4.028, -11.7 }, { 1.125, 0.825, 7.725 } },
			LL_META = { { -24.615, 12.45, 0 }, { 35.13, 24.9, 84.36 } },
			LL_METB = { { 0, 12.45, -2.708 }, { 84, 24.9, 78.585 } },
			LL_METC = { { 24.615, 12.45, -0.03 }, { 35.13, 24.9, 83.94 } },
			LL_PLAA = { { -29.025, 18.21, 0 }, { 25.949, 13.38, 84 } },
			LL_PLAB = { { 0, 18.21, 0 }, { 35, 13.38, 84 } },
			LL_PLAC = { { 28, 18.21, 0 }, { 28, 13.38, 84 } },
			LL_WHTB = { { 0, 1.695, 27.585 }, { 22.08, 3.39, 2.61 } },
			LL_WHTC = { { 37.185, 1.695, 10.2 }, { 2.61, 3.39, 9.18 } },
			LL_WODA = { { -27.705, 6.975, 3.065 }, { 20.97, 13.95, 77.749 } },
			LL_WODB = { { 0, 5.76, 11.62 }, { 25.625, 11.52, 50.541 } },
			LL_WODC = { { 34.859, 5.1, -9.814 }, { 14.137, 10.164, 51.991 } },
		},
		solid = { -- name, middle, size, turn in degrees
			{ "Floor", { 0, -0.45, -0 }, { 84, 0.9, 84 }, 0 },
			{ "Glass", { -24.525, 12.45, -41.97 }, { 34.95, 24.9, 0.66 }, 0 },
			{ "Glass", { 24.525, 12.45, -41.97 }, { 34.95, 24.9, 0.66 }, 0 },
			{ "Glass", { -41.97, 12.45, 0 }, { 84, 24.9, 0.66 }, 90 },
			{ "Wall", { 42.3, 12.45, -0 }, { 1.2, 24.9, 84 }, 0 },
			{ "Wall", { 0, 12.45, 42.3 }, { 84, 24.9, 1.2 }, 0 },
			{ "Glass", { -5.16, 4.5, -40.875 }, { 3.6, 9, 0.45 }, 0 },
			{ "Glass", { 5.16, 4.5, -40.875 }, { 3.6, 9, 0.45 }, 0 },
			{ "Wall", { -19.35, 12.45, 28.35 }, { 1.5, 24.9, 27.3 }, 0 },
			{ "Wall", { 19.35, 12.45, 28.35 }, { 1.5, 24.9, 27.3 }, 0 },
			{ "Wall", { -0, 5.76, 37.2 }, { 37.2, 11.52, 1.2 }, 180 },
			{ "Desk", { -7.65, 1.62, 27.6 }, { 6.6, 3.24, 2.4 }, 180 },
			{ "Desk", { 0, 1.62, 27.6 }, { 6.6, 3.24, 2.4 }, 180 },
			{ "Desk", { 7.65, 1.62, 27.6 }, { 6.6, 3.24, 2.4 }, 180 },
			{ "Table", { 0, 1.29, -10.8 }, { 4.5, 2.58, 4.5 }, 0 },
			{ "Column", { -22.2, 12.45, -24.6 }, { 4.32, 24.9, 4.32 }, 0 },
			{ "Column", { -22.2, 12.45, 1.2 }, { 4.32, 24.9, 4.32 }, 0 },
			{ "Column", { -22.2, 12.45, 27 }, { 4.32, 24.9, 4.32 }, 0 },
			{ "Column", { 22.2, 12.45, -24.6 }, { 4.32, 24.9, 4.32 }, 0 },
			{ "Column", { 22.2, 12.45, 1.2 }, { 4.32, 24.9, 4.32 }, 0 },
			{ "Chair", { -29.835, 0.75, -34.665 }, { 2.4, 1.38, 2.28 }, -45 },
			{ "Chair", { -35.565, 0.75, -34.665 }, { 2.4, 1.38, 2.28 }, 45 },
			{ "Chair", { -35.565, 0.75, -28.935 }, { 2.4, 1.38, 2.28 }, 135 },
			{ "Chair", { -29.835, 0.75, -28.935 }, { 2.34, 1.38, 2.52 }, -135 },
			{ "Table", { -32.7, 0.69, -31.8 }, { 3.15, 1.26, 3.15 }, 0 },
			{ "Chair", { -29.835, 0.75, -14.865 }, { 2.4, 1.38, 2.28 }, -45 },
			{ "Chair", { -35.565, 0.75, -14.865 }, { 2.4, 1.38, 2.28 }, 45 },
			{ "Chair", { -35.565, 0.75, -9.135 }, { 2.4, 1.38, 2.28 }, 135 },
			{ "Chair", { -29.835, 0.75, -9.135 }, { 2.34, 1.38, 2.52 }, -135 },
			{ "Table", { -32.7, 0.69, -12 }, { 3.15, 1.26, 3.15 }, 0 },
			{ "Chair", { -29.835, 0.75, 10.935 }, { 2.4, 1.38, 2.28 }, -45 },
			{ "Chair", { -35.565, 0.75, 10.935 }, { 2.4, 1.38, 2.28 }, 45 },
			{ "Chair", { -35.565, 0.75, 16.665 }, { 2.4, 1.38, 2.28 }, 135 },
			{ "Chair", { -29.835, 0.75, 16.665 }, { 2.34, 1.38, 2.52 }, -135 },
			{ "Table", { -32.7, 0.69, 13.8 }, { 3.15, 1.26, 3.15 }, 0 },
			{ "Sofa", { -20.7, 0.696, -11.7 }, { 10.2, 1.32, 2.85 }, 90 },
			{ "SofaBack", { -21.825, 1.926, -11.7 }, { 10.2, 1.14, 0.6 }, 90 },
			{ "Table", { -17.85, 1.17, -11.7 }, { 9, 2.34, 1.26 }, 90 },
			{ "Shelf", { -28.8, 6.9, 41.19 }, { 18.6, 13.8, 1.5 }, 180 },
			{ "Plant", { -39.6, 1.8, -39 }, { 1.2, 3.6, 1.2 }, 0 },
			{ "Plant", { -39.6, 1.8, 39.6 }, { 1.2, 3.6, 1.2 }, 0 },
			{ "Plant", { 39.6, 1.8, -39 }, { 1.2, 3.6, 1.2 }, 0 },
			{ "Plant", { 10.2, 1.8, -38.7 }, { 1.2, 3.6, 1.2 }, 0 },
			{ "Plant", { -10.2, 1.8, -38.7 }, { 1.2, 3.6, 1.2 }, 0 },
			{ "Chair", { 34.665, 0.75, -14.865 }, { 2.4, 1.38, 2.28 }, -45 },
			{ "Chair", { 28.935, 0.75, -14.865 }, { 2.4, 1.38, 2.28 }, 45 },
			{ "Chair", { 28.935, 0.75, -9.135 }, { 2.4, 1.38, 2.28 }, 135 },
			{ "Chair", { 34.665, 0.75, -9.135 }, { 2.4, 1.38, 2.28 }, -135 },
			{ "Table", { 31.8, 0.69, -12 }, { 3.15, 1.26, 3.15 }, 0 },
			{ "Chair", { 34.665, 0.75, -34.665 }, { 2.4, 1.38, 2.28 }, -45 },
			{ "Chair", { 28.935, 0.75, -34.665 }, { 2.4, 1.38, 2.28 }, 45 },
			{ "Chair", { 28.935, 0.75, -28.935 }, { 2.4, 1.38, 2.28 }, 135 },
			{ "Chair", { 34.665, 0.75, -28.935 }, { 2.4, 1.38, 2.28 }, -135 },
			{ "Table", { 31.8, 0.69, -31.8 }, { 3.15, 1.26, 3.15 }, 0 },
			{ "Desk", { 37.2, 1.62, 10.2 }, { 9, 3.24, 2.4 }, -90 },
		},
		mark = { Reception = { { 0, 3, 24 }, 0 }, Seat1 = { { -20.46, 1.356, -8.58 }, 270 }, Seat2 = { { -20.46, 1.356, -11.7 }, 270 }, Seat3 = { { -20.46, 1.356, -14.82 }, 270 }, Homes = { { 33.3, 3, 10.2 }, 270 }, Lift = { { 30.9, 3.6, 39.24 }, 0 }, Arrive = { { 0, 0, -31.8 }, 180 }, Concierge = { { -13.2, 3, 12.6 }, 180 } },
		lamp = { { 0, 20.49, -10.8 }, { -36, 23.97, 33 }, { -36, 23.97, 6 }, { -36, 23.97, -19.5 }, { -9, 23.97, 6 }, { -9, 23.97, -33 }, { 27.9, 23.97, 33 }, { 27.9, 23.97, 6 }, { 27.9, 23.97, -19.5 }, { -17.321, 21.3, 22.121 } },
	},
}
-- v = own material (picture, base, metres a tile); tex = picture times the baked corner colours; the rest plain
local LOOK = {
	PLA = { v = "plaster", base = "Plaster", m = 1 }, STN = { v = "stone", base = "Slate", m = 1.2 }, CRM = { v = "cream", base = "Marble", m = 1.5 }, FAN = { v = "fantasy", base = "Marble", m = 1.3 },
	BLK = { v = "black", base = "Marble", m = 1.6 }, WHT = { v = "white", base = "Marble", m = 2 }, FAB = { v = "cloth", base = "Fabric", m = 0.5 }, CAR = { v = "carpet", base = "Carpet", m = 1 },
	WOD = { tex = "wood", shine = 0.04 }, ART = { tex = "art" }, MET = { shine = 0.22 }, DRK = { shine = 0.02 }, MIR = { shine = 0.6, color = C(150, 158, 164) },
	GLO = { neon = C(198, 190, 178) }, LMP = { neon = C(198, 190, 178) }, CRY = { clear = 0.35, shine = 0.1 }, SHR = { clear = 0.5 }, GLS = { glass = true },
}
local function map() return workspace:FindFirstChild("Yangon1to1") or workspace:FindFirstChild("Yangon") end
local function marks() return map() and map():FindFirstChild("Landmarks") end
local function root() return marks() and marks():FindFirstChild(NAME) end
local function home(k) return root() and root():FindFirstChild(k) end
local function frame(k)
	local p = PLACE[k]
	local at = V(p.at[1], p.at[2], p.at[3])
	return CFrame.lookAt(at, at + V(p.look[1], 0, p.look[2]))
end
local function store()
	local s = SS:FindFirstChild(OLD)
	if not s then
		s = Instance.new("Folder")
		s.Name, s.Parent = OLD, SS
	end
	return s
end
local function keys(k)
	if k then return { k } end
	local l = {}
	for n in PLACE do table.insert(l, n) end
	table.sort(l)
	return l
end
local function missing(k)
	local out = {}
	if GLB[k] == 0 then table.insert(out, "glb " .. k) end
	for n, v in IDS do if v == 0 then table.insert(out, "picture " .. n) end end
	if not marks() then table.insert(out, "the map") end
	table.sort(out)
	return out
end
-- what stands in the room now: solid things only
local function inTheWay(k)
	local p, lo, hi = PLACE[k], V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9)
	for _, e in p.mesh do
		local c, h = V(e[1][1], e[1][2], e[1][3]), V(e[2][1], e[2][2], e[2][3]) / 2
		lo, hi = lo:Min(c - h), hi:Max(c + h)
	end
	local op, out = OverlapParams.new(), {}
	op.MaxParts = 0
	for _, d in workspace:GetPartBoundsInBox(frame(k) * CFrame.new((lo + hi) / 2 + V(0, 0.4, 0)), hi - lo - V(1, 1, 1), op) do
		if d:IsA("Terrain") or (root() and d:IsDescendantOf(root())) then continue end
		if d.CanCollide or d.Transparency < 1 then table.insert(out, d) end
	end
	return out
end
local function names(t)
	local n, out = {}, {}
	for _, d in t do
		local k = d:GetFullName():gsub("^Workspace%.", "") .. (d.CanCollide and " (solid)" or "")
		n[k] = (n[k] or 0) + 1
	end
	for k, c in n do table.insert(out, k .. " x" .. c) end
	table.sort(out)
	return #out == 0 and "nothing" or table.concat(out, "\n    ")
end
function M.look(one)
	local o = {}
	for _, k in keys(one) do
		local miss = missing(k)
		table.insert(o, ("%s: missing %s\n  stands in the way: %s"):format(k, #miss == 0 and "nothing" or table.concat(miss, ", "), marks() and names(inTheWay(k)) or "no map"))
	end
	return table.concat(o, "\n")
end
-- our own materials, made once
local function material(l)
	local n = "H36_" .. l.v
	local m = MS:FindFirstChild(n)
	if not m then
		m = Instance.new("MaterialVariant")
		m.Name, m.BaseMaterial, m.MaterialPattern = n, Enum.Material[l.base], Enum.MaterialPattern.Regular
		m.ColorMap, m.NormalMap, m.RoughnessMap = "rbxassetid://" .. IDS[l.v], "rbxassetid://" .. IDS[l.v .. "_n"], "rbxassetid://" .. IDS[l.v .. "_r"]
		m.StudsPerTile = l.m * 3
		m.Parent = MS
	end
	return Enum.Material[l.base], n
end
local function dress(d, name, e, cf)
	local l = LOOK[name:match("_(%u%u%u)")]
	for _, x in d:GetChildren() do x:Destroy() end
	d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.CastShadow = name, true, false, false, false, false
	d.CollisionFidelity, d.RenderFidelity, d.DoubleSided = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise, false
	d.Size, d.CFrame = V(math.max(e[2][1], 0.05), math.max(e[2][2], 0.05), math.max(e[2][3], 0.05)), cf * CFrame.new(e[1][1], e[1][2], e[1][3])
	d.Material, d.Color, d.TextureID, d.Reflectance = Enum.Material.SmoothPlastic, l.color or C(255, 255, 255), "", l.shine or 0
	if l.v then
		local base, variant = material(l)
		d.Material, d.MaterialVariant = base, variant
	elseif l.tex then
		d.TextureID = "rbxassetid://" .. IDS[l.tex]
	elseif l.neon then
		d.Material, d.Color = Enum.Material.Neon, l.neon
	elseif l.glass then
		d.Transparency, d.Color = 0.92, C(190, 205, 208)
	end
	if l.clear then d.Transparency = l.clear end
end
local function part(parent, name, size, cf)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.Transparency, p.CastShadow, p.CanTouch = name, true, 1, false, false
	p.Size, p.CFrame, p.Parent = size, cf, parent
	return p
end
function M.go(one)
	local o = {}
	for _, k in keys(one) do
		local p, miss = PLACE[k], missing(k)
		if #miss > 0 then table.insert(o, k .. ": NOT done, missing " .. table.concat(miss, ", ")) continue end
		if home(k) then table.insert(o, k .. ": stands already") continue end
		local cf, before = frame(k), {}
		-- old pieces named in `off` give way; a solid block that sticks up through the floor gets its top under it
		local old = store():FindFirstChild(k) or Instance.new("Folder")
		old.Name, old.Parent = k, store()
		for _, d in inTheWay(k) do
			local said
			for _, n in p.off do said = said or d:GetFullName():find(n, 1, true) ~= nil end
			if said then
				local h = Instance.new("ObjectValue")
				h.Name, h.Value, h.Parent = "Home36", d.Parent, d
				d.Parent = old
			elseif d:IsA("Part") and d.Transparency >= 1 and d.CanCollide and d.CFrame.UpVector.Y > 0.99 then
				local top, bottom = d.Position.Y + d.Size.Y / 2, d.Position.Y - d.Size.Y / 2
				local want = cf.Position.Y - 1
				if bottom < want - 1 and top > want then
					local h = Instance.new("ObjectValue")
					h.Name, h.Value, h.Parent = d.Name, d, old
					h:SetAttribute("Size", d.Size)
					h:SetAttribute("At", d.CFrame)
					d.Size = V(d.Size.X, want - bottom, d.Size.Z)
					d.CFrame = d.CFrame - V(0, (top - want) / 2, 0)
				end
			end
		end
		local r = root() or Instance.new("Model")
		r.Name, r.Parent = NAME, marks()
		local g = Instance.new("Model")
		g.Name = k
		local look = Instance.new("Model")
		look.Name, look.Parent = "Look", g
		local src, got = IS:LoadAsset(GLB[k]), {}
		for _, d in src:GetDescendants() do
			if d:IsA("MeshPart") then
				local n = d.Name:match("^(%u%u_%u%u%u%u%d*)")
				if n and p.mesh[n] then got[n] = d end
			end
		end
		local n = 0
		for name, e in p.mesh do
			if got[name] then
				dress(got[name], name, e, cf)
				got[name].Parent = look
				n += 1
			else
				table.insert(before, name)
			end
		end
		src:Destroy()
		local solid = Instance.new("Folder")
		solid.Name, solid.Parent = "Solid", g
		for _, e in p.solid do
			local q = part(solid, e[1], V(e[3][1], e[3][2], e[3][3]), cf * CFrame.new(e[2][1], e[2][2], e[2][3]) * CFrame.Angles(0, math.rad(e[4]), 0))
			-- a wall is a real part hidden between its two faces: Roblox's camera stops at it (it looks through invisible ones)
			if e[1] == "Wall" then
				q.Size -= V(0.14, 0.3, 0.14)
				q.Transparency, q.Color, q.Material = 0, C(196, 184, 164), Enum.Material.SmoothPlastic
			end
		end
		local m = Instance.new("Folder")
		m.Name, m.Parent = "Markers", g
		for name, e in p.mark do
			local q = part(m, name, V(1, 1, 1), cf * CFrame.new(e[1][1], e[1][2], e[1][3]) * CFrame.Angles(0, math.rad(e[2]), 0))
			q.CanCollide, q.CanQuery = false, false
		end
		local l = Instance.new("Folder")
		l.Name, l.Parent = "Lamps", look
		for _, e in p.lamp do
			local q = part(l, "Lamp", V(0.2, 0.2, 0.2), cf * CFrame.new(e[1], e[2], e[3]))
			q.CanCollide, q.CanQuery = false, false
			local b = Instance.new("PointLight")
			b.Color, b.Range, b.Brightness, b.Shadows, b.Parent = C(255, 222, 176), 26, 1, false, q
		end
		-- far away nobody gets it: the same tag as the other insides
		look:SetAttribute("Center", cf.Position + V(0, 5, 0))
		look:SetAttribute("Range", p.range)
		look:AddTag("LOD")
		g.Parent = r
		table.insert(o, ("%s: %d meshes, %d solids%s"):format(k, n, #p.solid, #before > 0 and ", NOT in the model: " .. table.concat(before, ", ") or ""))
	end
	return table.concat(o, "\n")
end
function M.light(x)
	for _, b in root():GetDescendants() do if b:IsA("PointLight") then b.Brightness = x end end
	return "lamps at " .. x
end
function M.check()
	local bad, n = {}, 0
	for _, k in keys() do
		local g = home(k)
		if not g then continue end
		n += 1
		for name in PLACE[k].mesh do if not g.Look:FindFirstChild(name) then table.insert(bad, k .. " without " .. name) end end
		if #g.Solid:GetChildren() ~= #PLACE[k].solid then table.insert(bad, k .. " solids") end
		for _, d in inTheWay(k) do table.insert(bad, k .. ": still in the way " .. d:GetFullName()) end
		for _, d in g.Look:GetDescendants() do
			if d:IsA("MeshPart") and d.TextureID == "" and d.MaterialVariant ~= "" and not MS:FindFirstChild(d.MaterialVariant) then table.insert(bad, "material " .. d.MaterialVariant) end
		end
	end
	if n == 0 then return "nothing placed" end
	return #bad == 0 and ("FINE (" .. n .. " placed)") or table.concat(bad, "\n")
end
function M.undo(one)
	local o = {}
	for _, k in keys(one) do
		local g, old = home(k), SS:FindFirstChild(OLD) and SS[OLD]:FindFirstChild(k)
		if g then g:Destroy() end
		if old then
			for _, d in old:GetChildren() do
				if d:IsA("ObjectValue") and d:GetAttribute("Size") then
					if d.Value then d.Value.Size, d.Value.CFrame = d:GetAttribute("Size"), d:GetAttribute("At") end
				else
					local h = d:FindFirstChild("Home36")
					d.Parent = h and h.Value
					if h then h:Destroy() end
				end
			end
			old:Destroy()
		end
		if g then table.insert(o, k .. " out") end
	end
	if root() and #root():GetChildren() == 0 then root():Destroy() end
	if not root() then -- our materials go too, unless another of our rooms still wears them
		local used = {}
		for _, d in marks():GetDescendants() do if d:IsA("MeshPart") and d.MaterialVariant ~= "" then used[d.MaterialVariant] = true end end
		for _, m in MS:GetChildren() do if m.Name:match("^H36_") and not used[m.Name] then m:Destroy() end end
	end
	return #o == 0 and "nothing to take out" or table.concat(o, ", ")
end
function M.done()
	if SS:FindFirstChild(OLD) then SS[OLD]:Destroy() end
	return "old pieces gone: undo cannot bring them back"
end
return M
