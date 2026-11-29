--!strict
--[[
	TheCentral (Studio; 2026-11-29). Owner, 28 Nov: "The Central is wrong in its entirety"; 29 Nov, after the Novotel
	look pass: "now do the same for sedona and the central".

	What was there: a guessed round pavilion, forecourt and car park (21 Nov, built with no photos) and the ordinary
	building kit on the OSM outlines. This tool rebuilds the place on its real layout from dated sources
	(build/landmarks/central/refs/: The Irrawaddy, Oct 2026; Esri satellite; OpenStreetMap outlines in
	TheCentralData):

	  - the five towers: the map's own tower shells are kept as the massing and collision (moved into the landmark so
	    the kit stream no longer hides them) and every wall gets a balcony / window tile in whole bays
	  - The Central Boulevard: 24 two-storey shop units on their OSM outlines (stone, dark-framed glass shopfronts,
	    steel canopies, a sign panel each), paved, with parked cars and palms along the front
	  - the round glass corner building with its LED band
	  - the corner lawn with the copper THE CENTRAL letters and the giant ring C
	  - the east car park (tarmac, bays, parked cars) and the gallery showroom (glass box, green roof)

	The guessed pieces and the kit shells of the low buildings are moved to ServerStorage.TheCentral_old (undo() puts
	everything back). Kit detail is kept out by boxes "central_look_*" in ReplicatedStorage.YgnKit.KeepOut.
	Needs: ServerStorage.ClaudeTools.LandmarkLook and TheCentralData, the Novo materials, the map's kits.

	local C = require(ServerStorage.ClaudeTools.TheCentral:Clone())
	C.build()   -- yields; returns a summary
	C.undo()
]]
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local M = {}
local NAME = "TheCentral"
local OLD = "TheCentral_old"

local TEX = {
	grey = "rbxassetid://119279946372388", -- tower, 2 bays x 2 floors, 24 x 19.8 (the first upload 136459581960009 never loaded)
	shop = "rbxassetid://75906236450941", -- one shop unit, 26 x 26: dark metal panels over shop glass (photos 2025-2026)
	led = "rbxassetid://93604062203356",
	stone = "rbxassetid://78002373311346", -- (Novotel tiles) stone panels 16 x 12
	curtain = "rbxassetid://96608371119569", -- glass wall, 2 bays x 2 floors, 16 x 20
	podium = "rbxassetid://73240503192793", -- stone with a shopfront window per bay, 24 x 20
}
local G = 45.3 -- the paved level (the ground is 44 to 45.5 across the site)
local BASE = 43.5 -- the tower shells' foot
local GROUND, FLOOR = 13.5, 9.9
local STONE = Color3.fromRGB(172, 170, 164)
local CHAR = Color3.fromRGB(50, 52, 56)
local COPPER = Color3.fromRGB(156, 94, 70)
-- Heights: OSM gives one outline 39 levels, but every 2025-2026 photo shows one joined cluster of slabs of nearly the
-- same height (Wikipedia: 27 floors, 97 m), so the tall shells are cut down to two floors over the others.
local TOP, TOP_TALL = 309, 329
local SHOPS = { "origin cafe", "MODA", "CRUMB", "ATELIER", "TEA HOUSE", "SALON", "PAGES", "OPTICA", "BLOOM", "NOODLE BAR", "TEMPO", "GELATO", "KIDS CLUB", "SOUND LAB" } -- made-up names, the real ones' style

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
	inst:SetAttribute("OrigParent", nil)
	inst.Parent = cur
end
local function pathOf(inst: Instance): string
	local t = {}
	local cur: Instance? = inst
	while cur and cur ~= game do
		table.insert(t, 1, cur.Name)
		cur = cur.Parent
	end
	return table.concat(t, ".")
end

function M.undo(): string
	local n = 0
	local lm = workspace.Yangon1to1.Landmarks
	local root = lm:FindFirstChild(NAME)
	if root then
		local massing = root:FindFirstChild("Massing")
		for _, p in if massing then massing:GetChildren() else {} do
			if p:GetAttribute("OrigColor") then
				(p :: BasePart).Color = p:GetAttribute("OrigColor") :: Color3
				p:SetAttribute("OrigColor", nil)
			end
			if p:GetAttribute("OrigSize") then
				(p :: BasePart).Size = p:GetAttribute("OrigSize") :: Vector3
				(p :: BasePart).CFrame = p:GetAttribute("OrigCFrame") :: CFrame
				p:SetAttribute("OrigSize", nil)
				p:SetAttribute("OrigCFrame", nil)
			end
			restore(p)
			n += 1
		end
		root:Destroy()
	end
	local store = ServerStorage:FindFirstChild(OLD)
	if store then
		local before = store:FindFirstChild("TerrainBefore")
		if before and before:IsA("TerrainRegion") then
			local c = before:GetAttribute("Corner") :: Vector3
			workspace.Terrain:PasteRegion(before, Vector3int16.new(c.X, c.Y, c.Z), true)
		end
		for _, c in store:GetDescendants() do
			if c:GetAttribute("OrigParent") then
				restore(c)
				n += 1
			end
		end
		store:Destroy()
	end
	local ko = ReplicatedStorage.YgnKit:FindFirstChild("KeepOut")
	for _, b in if ko then ko:GetChildren() else {} do
		if string.sub(b.Name, 1, 13) == "central_look_" then
			b:Destroy()
		end
	end
	return "undone " .. n
end

function M.build(): string
	M.undo()
	local L = require(ServerStorage.ClaudeTools.LandmarkLook:Clone()) :: any
	local D = require(ServerStorage.ClaudeTools.TheCentralData:Clone()) :: any
	local Y = workspace.Yangon1to1
	local lm = Y.Landmarks
	local root = Instance.new("Model")
	root.Name = NAME
	root:SetAttribute("Built", "2026-11-29")
	root:SetAttribute("Source", "tools/yangon/TheCentral.luau")
	local notes = {}
	local store = Instance.new("Folder")
	store.Name = OLD
	store.Parent = ServerStorage
	local function stash(inst: Instance?, sub: string?)
		if inst then
			inst:SetAttribute("OrigParent", pathOf(inst.Parent :: Instance))
			local to: Instance = store
			if sub then
				to = store:FindFirstChild(sub) or Instance.new("Folder")
				to.Name = sub
				to.Parent = store
			end
			inst.Parent = to
		end
	end

	---------------------------------------------------------------- 1. the guessed pieces go to storage
	stash(Y.Parks:FindFirstChild("TheCentral"))
	stash(Y.Parks:FindFirstChild("TheCentralCarPark"))
	local irl = lm:FindFirstChild("IrlBuild21Nov")
	stash(irl and irl:FindFirstChild("TheCentralPavilion"))
	local signs = lm:FindFirstChild("IrlSigns21Nov")
	stash(signs and signs:FindFirstChild("TheCentral_Letters"), "Signs")
	stash(signs and signs:FindFirstChild("TheCentral_Plinth"), "Signs")

	---------------------------------------------------------------- 2. the kit shells: towers stay as massing
	local massing = L.folder(root, "Massing")
	local shells = Y.Buildings:FindFirstChild("Shell")
	local kept, moved = 0, 0
	for _, d in if shells then shells:GetDescendants() else {} do
		if d:IsA("BasePart") and L.inside(D.site, d.Position.X, d.Position.Z) then
			if d.Size.Y > 120 then
				d:SetAttribute("OrigParent", pathOf(d.Parent :: Instance))
				d:SetAttribute("OrigColor", d.Color)
				d.Color = Color3.fromRGB(176, 180, 182)
				if d.Size.Y > 350 then
					d:SetAttribute("OrigSize", d.Size)
					d:SetAttribute("OrigCFrame", d.CFrame)
					local foot = d.Position.Y - d.Size.Y / 2
					d.Size = Vector3.new(d.Size.X, TOP_TALL, d.Size.Z)
					d.CFrame = d.CFrame.Rotation + Vector3.new(d.Position.X, foot + TOP_TALL / 2, d.Position.Z)
				end
				d.Parent = massing
				kept += 1
			elseif d.Position.X < 35120 or d.Position.Z < 24920 then
				-- the shop rows and the showroom
				stash(d, "Shells")
				moved += 1
			end
		end
	end
	table.insert(notes, string.format("%d tower shells kept, %d low shells stored", kept, moved))
	local ko = ReplicatedStorage.YgnKit:FindFirstChild("KeepOut")
	local function keepOut(key: string, x0: number, x1: number, z0: number, z1: number)
		if ko then
			local b = Instance.new("Part")
			b.Name = "central_look_" .. key
			b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch = true, false, false, false
			b.Transparency = 1
			b.Size = Vector3.new(x1 - x0, 400, z1 - z0)
			b.Position = Vector3.new((x0 + x1) / 2, 200, (z0 + z1) / 2)
			b.Parent = ko
		end
	end
	keepOut("towers", 35085, 35375, 25075, 25340)
	keepOut("north", 34972, 35072, 25045, 25245)
	keepOut("south", 34938, 35026, 25318, 25500)
	keepOut("corner", 34928, 35052, 25490, 25566)
	keepOut("showroom", 35000, 35095, 24790, 24905)
	task.wait()

	---------------------------------------------------------------- 3. tower walls
	local towers = L.folder(root, "Towers")
	local panels = 0
	for _, t in D.towers do
		local pts = t.pts
		local area = 0
		for i = 1, #pts do
			local a, b = pts[i], pts[i % #pts + 1]
			area += a[1] * b[2] - b[1] * a[2]
		end
		local left = area < 0 -- (the same turn as Sedona's outlines: outside = left)
		local top = BASE + (if t.levels > 35 then TOP_TALL else TOP)
		local tex = TEX.grey
		local wall = Color3.fromRGB(190, 194, 196)
		for i = 1, #pts do
			local p, q = Vector2.new(pts[i][1], pts[i][2]), Vector2.new(pts[i % #pts + 1][1], pts[i % #pts + 1][2])
			local len = (q - p).Magnitude
			if len > 0.5 then
				local skin = L.skin(towers, "Wall", p, q, BASE + GROUND, top, 0.7, nil, 24, 19.8, { left = left, extend = 0.7, color = wall })
				if len > 7 then
					local tx = Instance.new("Texture")
					tx.Texture = tex
					tx.Face = Enum.NormalId.Front
					tx.StudsPerTileU = skin.Size.X / math.max(1, math.round(skin.Size.X / 24))
					tx.StudsPerTileV = FLOOR * 2
					tx.Parent = skin
				end
				local base = L.skin(towers, "Base", p, q, BASE - 3, BASE + GROUND, 0.9, nil, 24, 16.5, { left = left, extend = 0.9, color = STONE })
				L.tex(base, if len > 14 then TEX.podium else TEX.stone, if len > 14 then 24 else 16, 16.5, { Enum.NormalId.Front }, nil, false)
				-- the crown (photos): the top two floors in dark glass, a white frame over them
				local crown = L.skin(towers, "CrownGlass", p, q, top - FLOOR * 2, top, 1.05, nil, 16, FLOOR * 2, { left = left, extend = 1.05, color = Color3.fromRGB(60, 72, 82) })
				if len > 7 then
					L.tex(crown, TEX.curtain, 16, FLOOR * 2, { Enum.NormalId.Front }, Color3.fromRGB(150, 160, 170), false)
				end
				L.skin(towers, "CrownFrame", p, q, top, top + 2.2, 2.4, nil, 24, 2, { left = left, extend = 2.4, thick = 0.8, color = Color3.fromRGB(244, 244, 240) })
				panels += 1
			end
		end
		L.fill(towers, "RoofPlate", pts, function()
			return top + 3
		end, 0.8, Color3.fromRGB(150, 154, 158), Enum.Material.Metal, L.deco())
		task.wait()
	end
	table.insert(notes, panels .. " tower wall panels")

	---------------------------------------------------------------- 4. paving
	local ground = L.folder(root, "Ground")
	local function flat(): (number, number) -> number
		return function()
			return G
		end
	end
	-- the ground: the boulevard is level, so terrain above the paving goes (kept as a TerrainRegion for undo), and the
	-- bank trees that stood on the corner mound go to storage
	do
		local x0, x1, z0, z1 = 34884, 35116, 25040, 25600
		local r0 = Vector3int16.new(math.floor(x0 / 4), math.floor((G - 6) / 4), math.floor(z0 / 4))
		local r1 = Vector3int16.new(math.ceil(x1 / 4), math.ceil((G + 40) / 4), math.ceil(z1 / 4))
		local saved = workspace.Terrain:CopyRegion(Region3int16.new(r0, r1))
		saved.Name = "TerrainBefore"
		saved:SetAttribute("Corner", Vector3.new(r0.X, r0.Y, r0.Z))
		saved.Parent = store
		for z = z0, z1, 4 do
			local lo, hi = math.huge, -math.huge
			for x = x0, x1, 2 do
				if L.inside(D.boulevard, x, z + 2) then
					lo, hi = math.min(lo, x), math.max(hi, x)
				end
			end
			if hi > lo then
				workspace.Terrain:FillBlock(CFrame.new((lo + hi) / 2, G + 19.6, z + 2), Vector3.new(hi - lo + 2, 40, 4), Enum.Material.Air)
			end
		end
		-- the old bank mound outside the outline at the corner (it hid the sign from the junction): down to a flat verge
		for z = 25480, 25596, 4 do
			local half = math.sqrt(math.max(0, 58 * 58 - (z - 25538) * (z - 25538)))
			if half > 2 then
				local xa, xb = math.max(x0, 34946 - half), 34946 + half
				workspace.Terrain:FillBlock(CFrame.new((xa + xb) / 2, G + 20.4, z + 2), Vector3.new(xb - xa, 40, 4), Enum.Material.Air)
			end
		end
		for _, d in Y.Green:GetDescendants() do
			if d:IsA("BasePart") and (L.inside(D.boulevard, d.Position.X, d.Position.Z) or (Vector2.new(d.Position.X - 34946, d.Position.Z - 25538).Magnitude < 58 and d.Position.X > 34900)) then
				local top: Instance = d
				while top.Parent and top.Parent ~= Y.Green and not (top.Parent :: Instance).Name:match("^Cell_") do
					top = top.Parent :: Instance
				end
				if top.Parent and not top:GetAttribute("OrigParent") then
					stash(top, "Green")
				end
			end
		end
	end
	local PAVE = { MaterialVariant = if L.variant("CentralPaving") ~= "" then "CentralPaving" else L.variant("NovoGranite"), CanTouch = false }
	L.fill(ground, "Paving", D.boulevard, flat(), 1.2, Color3.fromRGB(236, 232, 224), Enum.Material.Pavement, PAVE)
	-- The entrance (Eleven, Oct 2026): each block ends in a curved glass front toward the gap; over the gap stands a tall
	-- canopy of flat glazed steel roofs at two levels on four slim square columns with white perforated light strips.
	local can = L.folder(root, "Canopy")
	local endN, endS = Vector3.new(35009, G, 25233.6), Vector3.new(35000, G, 25329) -- the two blocks' ends
	local cc = (endN + endS) / 2
	local cax = (endN - endS).Unit -- toward the north block
	local CF = CFrame.lookAt(cc, cc + cax) -- (local -Z = north along the row, X = across: east is +X)
	local CH = 44
	local STEEL = Color3.fromRGB(128, 132, 138)
	for _, sx in { -20, 20 } do
		for _, sz in { -17, 17 } do
			L.part(can, "Column", Vector3.new(2.2, CH + 5, 2.2), CF * CFrame.new(sx, (CH + 5) / 2, sz), STEEL, Enum.Material.Metal, { CanTouch = false, CastShadow = true })
			for _, f in { -1, 1 } do
				local strip = L.part(can, "LightStrip", Vector3.new(0.9, CH - 6, 0.12), CF * CFrame.new(sx, CH / 2 + 1, sz + f * 1.17), Color3.fromRGB(250, 248, 240), Enum.Material.SmoothPlastic, L.deco())
				CollectionService:AddTag(strip, "LampGlow")
			end
		end
	end
	local function roof(name: string, sz0: number, sz1: number, sx0: number, sx1: number, y: number)
		local w, d = sx1 - sx0, sz1 - sz0
		local mx, mz = (sx0 + sx1) / 2, (sz0 + sz1) / 2
		L.part(can, name, Vector3.new(w, 0.4, d), CF * CFrame.new(mx, y + 1.9, mz), Color3.fromRGB(176, 204, 212), Enum.Material.Glass, L.deco({ Transparency = 0.5 }))
		for _, e in { { sx0, sz0, sx1, sz0 }, { sx0, sz1, sx1, sz1 } } do
			L.part(can, "Fascia", Vector3.new(w + 1.6, 2.2, 0.8), CF * CFrame.new(mx, y + 1, e[2]), STEEL, Enum.Material.Metal, L.deco())
		end
		for _, x in { sx0, sx1 } do
			L.part(can, "Fascia", Vector3.new(0.8, 2.2, d + 1.6), CF * CFrame.new(x, y + 1, mz), STEEL, Enum.Material.Metal, L.deco())
		end
		for x = sx0 + 9, sx1 - 4, 9 do
			L.part(can, "Beam", Vector3.new(0.7, 1.4, d), CF * CFrame.new(x, y + 0.9, mz), STEEL, Enum.Material.Metal, L.deco())
		end
	end
	roof("RoofSide", -56, -14, -34, 30, CH) -- over the north block's curved end
	roof("RoofSide", 14, 56, -34, 30, CH) -- over the south block's
	roof("RoofMid", -20, 20, -40, 36, CH + 5) -- the higher middle roof over the way in
	for _, sz in { -17, 17 } do
		L.part(can, "Girder", Vector3.new(44, 2.4, 1.6), CF * CFrame.new(0, CH - 0.2, sz), STEEL, Enum.Material.Metal, L.deco())
	end
	local cl = L.part(can, "CanopyLight", Vector3.new(0.4, 0.4, 0.4), CF * CFrame.new(0, CH - 6, 0), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, L.deco({ Transparency = 1 }))
	L.lamp(cl, 50, 0.6, Color3.fromRGB(255, 244, 224))
	CollectionService:AddTag(cl:FindFirstChildOfClass("PointLight") :: Instance, "DayOff")
	-- the curved glass ends: shop glass and a black sign band below, two rows of curved glazing with bronze bars, a
	-- frosted white band on top
	local BRONZE = Color3.fromRGB(132, 100, 66)
	for k, ctr in { endN, endS } do
		local out = if k == 1 then -cax else cax -- toward the gap
		local R, NSEG = 24, 12
		local a0 = math.atan2(out.Z, out.X)
		L.cyl(can, "DrumCore", ctr.X, ctr.Z, G - 2, G + 32, (R - 0.8) * 2, Color3.fromRGB(58, 64, 70), Enum.Material.SmoothPlastic, { CastShadow = true })
		for i = 0, NSEG - 1 do
			local t0 = a0 - math.pi / 2 + i / NSEG * math.pi
			local t1 = a0 - math.pi / 2 + (i + 1) / NSEG * math.pi
			local p0 = Vector2.new(ctr.X + math.cos(t0) * R, ctr.Z + math.sin(t0) * R)
			local p1 = Vector2.new(ctr.X + math.cos(t1) * R, ctr.Z + math.sin(t1) * R)
			local o = { left = false, extend = 0.05, color = Color3.fromRGB(96, 124, 140), props = L.deco({ Reflectance = 0.08 }) }
			local shopG = L.skin(can, "DrumShopGlass", p0, p1, G, G + 10.6, 0, nil, 6, 10.6, o)
			L.tex(shopG, TEX.curtain, shopG.Size.X * 2, 21.2, { Enum.NormalId.Front }, nil, true)
			L.skin(can, "DrumFascia", p0, p1, G + 10.6, G + 13.6, 0.25, nil, 6, 3, { left = false, extend = 0.1, color = Color3.fromRGB(16, 16, 18) })
			local up = L.skin(can, "DrumGlass", p0, p1, G + 13.6, G + 26, 0, nil, 6, 12.4, o)
			L.tex(up, TEX.curtain, up.Size.X * 2, 12.4, { Enum.NormalId.Front }, Color3.fromRGB(235, 225, 205), true)
			L.skin(can, "DrumFrost", p0, p1, G + 26, G + 32, 0.1, nil, 6, 6, { left = false, extend = 0.08, color = Color3.fromRGB(232, 234, 232) })
			-- bronze bars at the joints
			local bar = L.part(can, "DrumBar", Vector3.new(0.5, 18.4, 0.5), CFrame.new(p0.X, G + 22.8, p0.Y), BRONZE, Enum.Material.Metal, L.deco())
			bar.CFrame = CFrame.new(p0.X + math.cos(t0) * 0.3, G + 22.8, p0.Y + math.sin(t0) * 0.3)
		end
		L.cyl(can, "DrumCap", ctr.X, ctr.Z, G + 32, G + 32.6, (R + 0.6) * 2, BRONZE, Enum.Material.Metal, L.deco())
		-- the shop name on the black band, white letters (the real ones: a clothes shop and a sound shop)
		local tip = ctr + out * (R + 0.45)
		local nm = L.part(can, "DrumName", Vector3.new(15, 2.2, 0.15), CFrame.lookAt(tip + Vector3.new(0, 12.1, 0), tip + Vector3.new(0, 12.1, 0) + out), Color3.fromRGB(16, 16, 18), Enum.Material.SmoothPlastic, L.deco())
		L.text(nm, Enum.NormalId.Front, if k == 1 then "kids club" else "SOUND LAB", Color3.fromRGB(250, 250, 250), 30, Enum.Font.GothamBold, 0.5)
	end

	-- The base under the towers (the plan's back row; walk video Mar 2025): three storeys of dark metal and glass with
	-- flat roofs, behind the pedestrian street; at its south end a big LED screen in a gold frame and THE CENTRAL in
	-- metal letters on grey stone.
	local pod = L.folder(root, "Podium")
	local PH = 33
	local west = { { 35080, 25060 }, { 35059, 25237 }, { 35045, 25300 }, { 35038, 25338 } }
	local poly = { west[1], west[2], west[3], west[4], { 35093, 25338 }, { 35093, 25195 }, { 35106, 25195 }, { 35106, 25060 } }
	L.fill(pod, "PodiumRoof", poly, function()
		return G + PH
	end, 1.2, CHAR, Enum.Material.Concrete, { CanTouch = false })
	L.fill(pod, "PodiumBody", poly, function()
		return G + PH - 1.2
	end, PH + 2, Color3.fromRGB(58, 60, 66), Enum.Material.SmoothPlastic, { CanTouch = false, CastShadow = true })
	for i = 1, #west - 1 do
		local a, b = Vector2.new(west[i][1], west[i][2]), Vector2.new(west[i + 1][1], west[i + 1][2])
		local sk = L.skin(pod, "PodiumFront", a, b, G - 1, G + PH, 0.1, nil, 26, 26, { left = true, extend = 0.1, color = Color3.fromRGB(62, 64, 70) })
		local tx = Instance.new("Texture")
		tx.Texture = TEX.shop
		tx.Face = Enum.NormalId.Front
		tx.StudsPerTileU = sk.Size.X / math.max(1, math.round(sk.Size.X / 26))
		tx.StudsPerTileV = 26
		tx.OffsetStudsV = 26 - ((PH + 1) % 26) -- (the shop glass on the ground, a second storey of panels above)
		tx.Parent = sk
	end
	local endA, endB = Vector2.new(35038, 25338), Vector2.new(35093, 25338)
	local se = L.skin(pod, "PodiumEnd", endA, endB, G - 1, G + PH, 0.1, nil, 16, 12, { left = true, extend = 0.1, color = Color3.fromRGB(150, 150, 146) })
	L.tex(se, TEX.stone, 18, 11.3, { Enum.NormalId.Front }, nil, false)
	for k = 0, 6 do
		L.part(pod, "RoofUnit", Vector3.new(6, 3.4, 5), CFrame.new(35088 - (k % 2) * 9, G + PH + 1.7, 25090 + k * 34), Color3.fromRGB(178, 182, 186), Enum.Material.Metal, L.deco())
	end
	-- the LED screen (two storeys, gold frame) on the south end, the letters beside it
	local scr = L.part(pod, "LEDScreen", Vector3.new(30, 17, 0.6), CFrame.lookAt(Vector3.new(35074, G + 21.5, 25338.7), Vector3.new(35074, G + 21.5, 25400)), Color3.fromRGB(20, 20, 24), Enum.Material.SmoothPlastic, L.deco())
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.LightInfluence = 0
	gui.Brightness = 1.3
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 16
	gui.MaxDistance = 1500
	gui.Parent = scr
	local im = Instance.new("ImageLabel")
	im.Size = UDim2.fromScale(1, 1)
	im.BackgroundTransparency = 1
	im.Image = TEX.led
	im.Parent = gui
	local msg = Instance.new("TextLabel")
	msg.Size = UDim2.fromScale(0.8, 0.3)
	msg.Position = UDim2.fromScale(0.1, 0.35)
	msg.BackgroundTransparency = 1
	msg.Text = "THE CENTRAL BOULEVARD"
	msg.TextColor3 = Color3.new(1, 1, 1)
	msg.Font = Enum.Font.GothamBold
	msg.TextScaled = true
	msg.Parent = gui
	for _, e in { { 0, 9.1, 31.6, 1.2 }, { 0, -9.1, 31.6, 1.2 }, { -15.4, 0, 1.2, 19.4 }, { 15.4, 0, 1.2, 19.4 } } do
		L.part(pod, "LEDFrame", Vector3.new(e[3], e[4], 1), scr.CFrame * CFrame.new(e[1], e[2], -0.1), Color3.fromRGB(190, 150, 86), Enum.Material.Metal, L.deco())
	end
	local wl = L.part(pod, "WallLetters", Vector3.new(15, 2.6, 0.15), CFrame.lookAt(Vector3.new(35048, G + 15, 25338.5), Vector3.new(35048, G + 15, 25400)), Color3.fromRGB(150, 150, 146), Enum.Material.SmoothPlastic, L.deco())
	L.text(wl, Enum.NormalId.Front, "THE CENTRAL", Color3.fromRGB(70, 60, 52), 30, Enum.Font.GothamBold, 0.6)
	task.wait()

	---------------------------------------------------------------- 5. The Central Boulevard: the shop units
	local shops = L.folder(root, "Boulevard")
	local H = 26
	for i, u in D.units do
		local front = Vector3.new(u.fx, 0, u.fz)
		local pos = Vector3.new(u.x, G + H / 2 - 2.5, u.z)
		local cf = CFrame.lookAt(pos, pos + front)
		local body = L.part(shops, "Unit", Vector3.new(u.w - 0.15, H + 5, u.d), cf, Color3.fromRGB(62, 64, 70), Enum.Material.SmoothPlastic, { CastShadow = true })
		local tx = Instance.new("Texture")
		tx.Texture = TEX.shop
		tx.Face = Enum.NormalId.Front
		tx.StudsPerTileU = u.w - 0.15
		tx.StudsPerTileV = H
		tx.Parent = body
		L.tex(body, TEX.stone, 16, 12, { Enum.NormalId.Left, Enum.NormalId.Right }, Color3.fromRGB(110, 112, 118), false)
		-- flat dark roof inside a parapet, a roof unit
		L.part(shops, "Roof", Vector3.new(u.w - 1.6, 0.4, u.d - 1.6), cf * CFrame.new(0, H / 2 + 2.6, 0), CHAR, Enum.Material.Concrete, L.deco())
		L.part(shops, "RoofUnit", Vector3.new(5, 3, 4), cf * CFrame.new((i % 3 - 1) * 5, H / 2 + 4.3, 3), Color3.fromRGB(178, 182, 186), Enum.Material.Metal, L.deco())
		-- the steel canopy over the shopfront (a real slab), the sign panel with a plain name
		L.part(shops, "Canopy", Vector3.new(u.w - 1, 0.5, 5.5), cf * CFrame.new(0, -H / 2 + 2.5 + 12.9, -u.d / 2 - 2.6), Color3.fromRGB(36, 38, 42), Enum.Material.Metal, L.deco({ CastShadow = true }))
		local sign = L.part(shops, "Sign", Vector3.new(u.w * 0.6, 1.5, 0.15), cf * CFrame.new(0, -H / 2 + 2.5 + 10.75, -u.d / 2 - 0.12), Color3.fromRGB(14, 14, 16), Enum.Material.SmoothPlastic, L.deco())
		L.text(sign, Enum.NormalId.Front, SHOPS[(i * 5) % #SHOPS + 1], Color3.fromRGB(250, 250, 250), 30, Enum.Font.GothamBold, 0.5)
	end
	task.wait()
	-- cars parked along the shop fronts (Oct 2026 photo), fan palms between them
	local street = L.folder(root, "Street")
	local cars = 0
	for i, u in D.units do
		local f = Vector2.new(u.fx, u.fz)
		local c = Vector2.new(u.x, u.z) + f * (u.d / 2 + 13)
		if L.inside(D.boulevard, c.X, c.Y) then
			local yaw = math.deg(math.atan2(u.ax, u.az))
			if (i * 7) % 5 < 3 and cars < 12 then
				L.car(street, L.EVERYDAY[(i * 3) % #L.EVERYDAY + 1], Vector3.new(c.X, G, c.Y), yaw)
				cars += 1
			elseif i % 2 == 0 then
				L.fan(street, Vector3.new(c.X, G, c.Y), i * 40, 0.75)
			end
			if i % 2 == 1 then
				local q = Vector2.new(u.x, u.z) + f * (u.d / 2 + 5) + Vector2.new(u.ax, u.az) * (u.w / 2)
				local py = L.part(street, "Pylon", Vector3.new(1.3, 13, 1.3), CFrame.new(q.X, G + 6.5, q.Y) * CFrame.Angles(0, math.atan2(u.ax, u.az), 0), Color3.fromRGB(132, 96, 62), Enum.Material.Metal, L.deco({ CanCollide = true }))
				local glowP = L.part(street, "PylonGlow", Vector3.new(1.34, 9, 0.5), py.CFrame * CFrame.new(0, 1, 0), Color3.fromRGB(255, 220, 160), Enum.Material.Neon, L.deco())
				L.lamp(glowP, 18, 0.6)
			end
		end
	end

	---------------------------------------------------------------- 6. the round glass corner building with the LED band
	local drum = L.folder(root, "Rotunda")
	local dc = Vector2.new(34979, 25497)
	local R, N, DH = 21, 24, 34
	L.cyl(drum, "Core", dc.X, dc.Y, G - 3, G + DH, (R - 0.6) * 2, Color3.fromRGB(60, 72, 80), Enum.Material.SmoothPlastic, { CastShadow = true })
	for k = 0, N - 1 do
		local a0, a1 = k / N * math.pi * 2, (k + 1) / N * math.pi * 2
		local p = dc + Vector2.new(math.cos(a0), math.sin(a0)) * R
		local q = dc + Vector2.new(math.cos(a1), math.sin(a1)) * R
		local skin = L.skin(drum, "Glass", p, q, G, G + DH, 0, nil, 16, 17, { left = false, extend = 0.05, color = Color3.fromRGB(96, 124, 140), props = L.deco({ Reflectance = 0.1 }) })
		local tx = Instance.new("Texture")
		tx.Texture = TEX.curtain
		tx.Face = Enum.NormalId.Front
		tx.StudsPerTileU = skin.Size.X * 2
		tx.StudsPerTileV = 17
		tx.Parent = skin
		-- the LED band: one picture wrapped round the top
		local band = L.skin(drum, "LED", p, q, G + DH, G + DH + 8, 0.9, nil, 16, 8, { left = false, extend = 0.14, color = Color3.fromRGB(40, 30, 90) })
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.LightInfluence = 0
		gui.Brightness = 1.6
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 20
		gui.MaxDistance = 1500
		gui.Parent = band
		local im = Instance.new("ImageLabel")
		im.Size = UDim2.fromScale(1, 1)
		im.BackgroundTransparency = 1
		im.Image = TEX.led
		im.ImageRectSize = Vector2.new(1024 * 4 / N, 512)
		im.ImageRectOffset = Vector2.new((k * 1024 * 4 / N) % 1024, 256)
		im.Parent = gui
	end
	L.cyl(drum, "Canopy", dc.X, dc.Y, G + 15.6, G + 16.2, (R + 2.4) * 2, Color3.fromRGB(44, 48, 54), Enum.Material.Metal, L.deco())
	L.cyl(drum, "Roof", dc.X, dc.Y, G + DH + 8, G + DH + 8.6, (R + 1) * 2, CHAR, Enum.Material.Concrete, L.deco())
	local glow = L.part(drum, "LEDLight", Vector3.new(1, 1, 1), CFrame.new(dc.X - 26, G + DH + 4, dc.Y + 22), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, L.deco({ Transparency = 1 }))
	L.lamp(glow, 46, 0.9, Color3.fromRGB(150, 130, 255))

	---------------------------------------------------------------- 7. the corner lawn and the copper letters
	local lawn = L.folder(root, "CornerSign")
	local sc = Vector3.new(34984, G, 25528) -- the middle of the sign's foot
	local r = Vector3.new(0.8, 0, 0.6) -- reading direction (seen from the junction, to the south-west)
	local f = Vector3.new(-0.6, 0, 0.8) -- the way the letters face
	local SF = CFrame.fromMatrix(sc, r, Vector3.yAxis)
	-- the lawn: a long rounded bed with a low hedge round it
	local bed = {}
	for k = 0, 23 do
		local a = k / 24 * math.pi * 2
		local p = SF * Vector3.new(math.cos(a) * 46, 0, math.sin(a) * 17 + 4)
		table.insert(bed, { p.X, p.Z })
	end
	L.fill(lawn, "Lawn", bed, function()
		return G + 1.1
	end, 1.4, Color3.fromRGB(86, 150, 60), Enum.Material.Grass, { CanTouch = false })
	for k = 0, 35 do
		local a = k / 36 * math.pi * 2
		local p = SF * Vector3.new(math.cos(a) * 45, 1.0, math.sin(a) * 16 + 4)
		L.shrub(lawn, p, 3, 0.8) -- (i = 3: the low hedge piece)
		if k % 3 == 0 then
			local b = SF * Vector3.new(math.cos(a) * 49, 0, math.sin(a) * 20 + 4)
			L.cyl(lawn, "Bollard", b.X, b.Z, G, G + 2.6, 0.7, Color3.fromRGB(206, 208, 210), Enum.Material.Metal, L.deco({ CanCollide = true }))
		end
	end
	-- letters: slab strokes in the sign's plane (x along the reading direction, y up), 2.4 deep
	local letters = L.folder(lawn, "Letters")
	local DEPTH = 2.4
	local function stroke(x0: number, y0: number, x1: number, y1: number)
		L.part(letters, "Stroke", Vector3.new(math.abs(x1 - x0), math.abs(y1 - y0), DEPTH), SF * CFrame.new((x0 + x1) / 2, 1.1 + (y0 + y1) / 2, 0), COPPER, Enum.Material.Metal, { CastShadow = true })
	end
	local function slant(x0: number, y0: number, x1: number, y1: number, t: number)
		local dx, dy = x1 - x0, y1 - y0
		local len = math.sqrt(dx * dx + dy * dy)
		L.part(letters, "Stroke", Vector3.new(t, len, DEPTH), SF * CFrame.new((x0 + x1) / 2, 1.1 + (y0 + y1) / 2, 0) * CFrame.Angles(0, 0, -math.atan2(dx, dy)), COPPER, Enum.Material.Metal, { CastShadow = true })
	end
	local function letter(ch: string, x: number, h: number): number
		local t = h * 0.2
		local w = h * 0.62
		if ch == "T" then
			stroke(x, h - t, x + w, h)
			stroke(x + w / 2 - t / 2, 0, x + w / 2 + t / 2, h - t)
		elseif ch == "H" then
			stroke(x, 0, x + t, h)
			stroke(x + w - t, 0, x + w, h)
			stroke(x + t, h / 2 - t / 2, x + w - t, h / 2 + t / 2)
		elseif ch == "E" then
			stroke(x, 0, x + t, h)
			stroke(x + t, h - t, x + w, h)
			stroke(x + t, h / 2 - t / 2, x + w * 0.85, h / 2 + t / 2)
			stroke(x + t, 0, x + w, t)
		elseif ch == "N" then
			w = h * 0.7
			stroke(x, 0, x + t, h)
			stroke(x + w - t, 0, x + w, h)
			slant(x + t * 0.6, h - t * 0.2, x + w - t * 0.6, t * 0.2, t)
		elseif ch == "R" then
			stroke(x, 0, x + t, h)
			stroke(x + t, h - t, x + w - t * 0.4, h)
			stroke(x + t, h / 2 - t / 2, x + w - t * 0.4, h / 2 + t / 2)
			stroke(x + w - t, h / 2, x + w, h - t * 0.4)
			slant(x + w * 0.45, h / 2 - t / 2, x + w - t / 2, 0, t)
		elseif ch == "A" then
			w = h * 0.74
			slant(x + t / 2, 0, x + w / 2, h, t)
			slant(x + w - t / 2, 0, x + w / 2, h, t)
			stroke(x + w * 0.26, h * 0.26, x + w * 0.74, h * 0.26 + t * 0.8)
		elseif ch == "L" then
			stroke(x, 0, x + t, h)
			stroke(x + t, 0, x + w, t)
		end
		return x + w + h * 0.16
	end
	-- THE (small, low, at the left), the ring C with its disc, ENTRAL
	local x = -45.5
	for _, ch in { "T", "H", "E" } do
		x = letter(ch, x, 6)
	end
	local ringX, ringY, RO = -18, 10.5, 10.5
	for k = 0, 27 do
		local a = math.rad(42 + k * (276 / 27)) -- open on the right, toward the E
		local seg = SF * CFrame.new(ringX + math.cos(a) * (RO - 1.3), 1.1 + ringY + math.sin(a) * (RO - 1.3), 0) * CFrame.Angles(0, 0, a)
		L.part(letters, "Ring", Vector3.new(2.6, 2.4, DEPTH + 0.6), seg, COPPER, Enum.Material.Metal, { CastShadow = true })
	end
	L.part(letters, "Disc", Vector3.new(1.4, 12.4, 12.4), SF * CFrame.new(ringX, 1.1 + ringY, 0) * CFrame.Angles(0, math.pi / 2, 0), COPPER, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder, CastShadow = true })
	x = -6.5
	for _, ch in { "E", "N", "T", "R", "A", "L" } do
		x = letter(ch, x, 10.5)
	end
	-- toddy palms behind the lawn (photo), two floodlights on it
	for k = -1, 1 do
		local p = SF * Vector3.new(k * 30 + 8, 0, -26)
		if L.inside(D.boulevard, p.X, p.Z) then
			L.palm(lawn, Vector3.new(p.X, G, p.Z), k * 77, 0.6)
		end
	end
	for _, sx in { -24, 22 } do
		local p = SF * Vector3.new(sx, 1.2, 12)
		local lampPart = L.part(lawn, "Uplight", Vector3.new(1.2, 0.5, 1.2), CFrame.new(p), Color3.fromRGB(40, 40, 44), Enum.Material.Metal, L.deco())
		local sl = Instance.new("SpotLight")
		sl.Face, sl.Angle, sl.Range, sl.Brightness, sl.Color = Enum.NormalId.Top, 100, 36, 1.4, Color3.fromRGB(255, 226, 180)
		sl.Parent = lampPart
	end
	task.wait()

	-- (8. the east surface car park seen on the satellite is not built here: the map's own service loop runs through it,
	-- and no dated ground photo shows it.)
	table.insert(notes, cars .. " cars at the shops")

	---------------------------------------------------------------- 9. the gallery showroom (a glass box, green roof)
	local show = L.folder(root, "Showroom")
	local sp = D.showroom
	local sarea = 0
	for i = 1, #sp do
		local a, b = sp[i], sp[i % #sp + 1]
		sarea += a[1] * b[2] - b[1] * a[2]
	end
	for i = 1, #sp do
		local p, q = Vector2.new(sp[i][1], sp[i][2]), Vector2.new(sp[i % #sp + 1][1], sp[i % #sp + 1][2])
		local skin = L.skin(show, "Wall", p, q, G - 3, G + 17, 0, TEX.curtain, 16, 20, { left = sarea < 0, thick = 0.8, extend = 0.4, color = Color3.fromRGB(96, 124, 140), props = { CanTouch = false, Reflectance = 0.08 } })
		skin.CastShadow = true
		L.skin(show, "Fascia", p, q, G + 17, G + 19.5, 0.3, nil, 16, 2, { left = sarea < 0, extend = 0.8, color = Color3.fromRGB(238, 238, 234) })
	end
	L.fill(show, "GreenRoof", sp, function()
		return G + 18.6
	end, 1.5, Color3.fromRGB(96, 150, 70), Enum.Material.Grass, { CanTouch = false })
	local sname = L.part(show, "Name", Vector3.new(34, 3, 0.2), CFrame.lookAt(Vector3.new(35004.5, G + 22, 24848), Vector3.new(34900, G + 22, 24835)), Color3.fromRGB(238, 238, 234), Enum.Material.SmoothPlastic, L.deco())
	L.text(sname, Enum.NormalId.Front, "THE CENTRAL GALLERY", Color3.fromRGB(120, 72, 54), 24, Enum.Font.GothamMedium, 0.4)

	root.Parent = lm
	return string.format("TheCentral built: %d parts; %s", L.count(), table.concat(notes, "; "))
end

return M
