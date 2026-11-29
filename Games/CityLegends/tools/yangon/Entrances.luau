--!strict
--[[
	Entrances (Studio; 2026-11-29). Owner: "Main point is make every venues look like real life 1:1"; after the Novotel
	entrance was redone from his photo: "do the same for sedona and melia", "and also the central".
	Each function rebuilds ONE venue's entrance from dated photos of that exact place into its own model in
	Workspace.Yangon1to1.Landmarks, and `undo(name)` removes it. Shared helpers: ClaudeTools.LandmarkLook.

	Entrances.sedona()   Landmarks.SedonaEntrance   (photos: build/landmarks/sedona/refs/ext_2025-03 drone, ext_2026-08
	                     vlog frames, ext_2024-04 aerial, ext_2024-10 night)
	  Real: a low entrance pavilion against the middle of the building's road side: stacked red tile roofs in three
	  tiers with a small front gable, plain white round columns, a white ceiling with downlights; a covered way to
	  the glass doors between white planter walls; a raised round fountain whose wall is black and white chequered
	  tile, with a ring of white jets; a row of flagpoles facing the road; clipped ball trees and toddy palms.
	  The game had one flat roof on fat columns, standing alone on the lawn 36 studs from the building.
]]
local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")

local M = {}
local TILE = Color3.fromRGB(182, 72, 52)
local WHITE = Color3.fromRGB(246, 244, 238)
local CHECKER = "rbxassetid://119687118638757"

local function look(): any
	return require(ServerStorage.ClaudeTools.LandmarkLook:Clone())
end
local function night(p: BasePart): BasePart
	CollectionService:AddTag(p, "LampGlow")
	return p
end
local function nightLamp(L: any, p: BasePart, range: number, bright: number, color: Color3?)
	L.lamp(p, range, bright, color)
	local l = p:FindFirstChildOfClass("PointLight")
	if l then
		CollectionService:AddTag(l, "DayOff")
	end
end
-- a gable roof (two wedges, ridge along `along`) over a w x d rectangle centred at c, eave at y, rise h
local function gable(L: any, parent: Instance, name: string, cx: number, y: number, cz: number, ridgeAlongX: boolean, lenAlong: number, span: number, h: number, color: Color3)
	for _, s in { -1, 1 } do
		-- a WedgePart slopes down toward its -Z face; its high edge is at +Z
		local cf: CFrame
		if ridgeAlongX then
			cf = CFrame.new(cx, y + h / 2, cz + s * span / 4) * CFrame.Angles(0, if s > 0 then math.pi else 0, 0)
		else
			cf = CFrame.new(cx + s * span / 4, y + h / 2, cz) * CFrame.Angles(0, if s > 0 then -math.pi / 2 else math.pi / 2, 0)
		end
		L.part(parent, name, Vector3.new(lenAlong, h, span / 2), cf, color, Enum.Material.ClayRoofTiles, L.deco({ CastShadow = true }), "WedgePart")
	end
end

function M.undo(name: string): string
	if name == "MeliaEntrance" then
		local st = ServerStorage:FindFirstChild("MeliaOld")
		local sg = st and st:FindFirstChild("Melia_Canopy")
		local to = workspace.Yangon1to1.Landmarks:FindFirstChild("IrlSigns21Nov")
		if sg and to then
			sg.Parent = to
		end
	end
	local old = workspace.Yangon1to1.Landmarks:FindFirstChild(name)
	if old then
		old:Destroy()
		return "removed " .. name
	end
	return "nothing to remove"
end

function M.sedona(): string
	M.undo("SedonaEntrance")
	local L = look()
	local lm = workspace.Yangon1to1.Landmarks
	local root = Instance.new("Model")
	root.Name = "SedonaEntrance"
	root:SetAttribute("Built", "2026-11-29")
	root:SetAttribute("Source", "tools/yangon/Entrances.luau")
	local function gy(x: number, z: number): number -- the site's ground plane (SedonaLook's fit)
		return 46.2 - 0.0122 * (x - 34950) - 0.0075 * (z - 26800)
	end
	-- the old flat roof: x 34791..34836, z 26833..26943, soffit at 61; its mesh roof rises to about 67
	local CX, CZ, EAVE = 34813.5, 26888, 61.1
	local pav = L.folder(root, "Pavilion")
	-- tier 2: a white clerestory band and a tiled hip roof; tier 3 smaller; a finial
	L.part(pav, "Band2", Vector3.new(30, 6.5, 70), CFrame.new(CX, 67.4, CZ), WHITE, Enum.Material.SmoothPlastic, L.deco({ CastShadow = true }))
	for z = CZ - 30, CZ + 30, 10 do
		for _, sx in { -15.06, 15.06 } do
			L.part(pav, "BandWindow", Vector3.new(0.1, 3, 6), CFrame.new(CX + sx, 67.6, z), Color3.fromRGB(70, 110, 96), Enum.Material.SmoothPlastic, L.deco())
		end
	end
	L.part(pav, "Eave2", Vector3.new(40, 0.7, 80), CFrame.new(CX, 71, CZ), Color3.fromRGB(240, 236, 226), Enum.Material.SmoothPlastic, L.deco())
	L.pyramid(pav, "Roof2", CX, 71.35, CZ, 0, 40, 80, 7, TILE, Enum.Material.ClayRoofTiles)
	L.part(pav, "Band3", Vector3.new(14, 5, 30), CFrame.new(CX, 77.5, CZ), WHITE, Enum.Material.SmoothPlastic, L.deco())
	L.part(pav, "Eave3", Vector3.new(22, 0.6, 38), CFrame.new(CX, 80.3, CZ), Color3.fromRGB(240, 236, 226), Enum.Material.SmoothPlastic, L.deco())
	L.pyramid(pav, "Roof3", CX, 80.6, CZ, 0, 22, 38, 6, TILE, Enum.Material.ClayRoofTiles)
	L.cyl(pav, "Finial", CX, CZ, 86.4, 90.5, 0.6, Color3.fromRGB(70, 50, 40), Enum.Material.Metal, L.deco())
	-- the small front gable over the drop-off, facing the road (west), with a white carved face
	gable(L, pav, "FrontGable", 34795, 62.6, CZ, true, 12, 26, 6.5, TILE)
	L.part(pav, "GableFace", Vector3.new(0.4, 4.6, 18), CFrame.new(34788.8, 64.6, CZ), WHITE, Enum.Material.SmoothPlastic, L.deco())
	L.part(pav, "GableBeam", Vector3.new(0.8, 1, 27), CFrame.new(34789, 62.2, CZ), WHITE, Enum.Material.SmoothPlastic, L.deco())
	-- the white ceiling under the old roof with rows of downlights
	L.part(pav, "Ceiling", Vector3.new(42, 0.3, 106), CFrame.new(CX, EAVE - 0.72, CZ), WHITE, Enum.Material.SmoothPlastic, L.deco())
	for z = CZ - 44, CZ + 44, 11 do
		for _, x in { CX - 12, CX, CX + 12 } do
			night(L.cyl(pav, "Downlight", x, z, EAVE - 0.94, EAVE - 0.88, 1.3, Color3.fromRGB(255, 244, 220), Enum.Material.SmoothPlastic, L.deco()))
		end
	end
	for _, z in { CZ - 30, CZ, CZ + 30 } do
		local src = L.part(pav, "LightSource", Vector3.new(0.4, 0.4, 0.4), CFrame.new(CX, EAVE - 3, z), WHITE, Enum.Material.SmoothPlastic, L.deco({ Transparency = 1 }))
		nightLamp(L, src, 36, 0.9, Color3.fromRGB(255, 240, 214))
	end

	-- the covered way from the pavilion to the doors: tiled gable roof, white ceiling, slim white columns, pavers,
	-- white planter walls with tropical plants on both sides
	local way = L.folder(root, "CoveredWay")
	local X0, X1, Z0, Z1 = 34836, 34871.2, 26874, 26906
	local zc = (Z0 + Z1) / 2
	gable(L, way, "Roof", (X0 + X1) / 2, EAVE + 0.4, zc, true, X1 - X0 + 1, Z1 - Z0 + 8, 6, TILE)
	L.part(way, "Ceiling", Vector3.new(X1 - X0, 0.3, Z1 - Z0 + 6), CFrame.new((X0 + X1) / 2, EAVE + 0.25, zc), WHITE, Enum.Material.SmoothPlastic, L.deco())
	for _, x in { X0 + 4, (X0 + X1) / 2, X1 - 4 } do
		for _, z in { Z0, Z1 } do
			L.cyl(way, "Column", x, z, gy(x, z) - 0.5, EAVE + 0.25, 1.5, WHITE, Enum.Material.SmoothPlastic, L.deco({ CanCollide = true }))
		end
		night(L.cyl(way, "Downlight", x, zc, EAVE + 0.04, EAVE + 0.1, 1.3, Color3.fromRGB(255, 244, 220), Enum.Material.SmoothPlastic, L.deco()))
	end
	-- the paved floor follows the ground's fall toward the doors
	do
		local ya, yb = gy(X0, zc) + 0.12, gy(X1, zc) + 0.1
		local len = X1 - X0
		local ang = math.atan2(yb - ya, len)
		L.part(way, "Pavers", Vector3.new(len / math.cos(ang), 1, Z1 - Z0 - 3), CFrame.new((X0 + X1) / 2, (ya + yb) / 2 - 0.5, zc) * CFrame.Angles(0, 0, ang), Color3.fromRGB(96, 96, 100), Enum.Material.Pavement, { CanTouch = false, MaterialVariant = L.variant("CentralPaving") })
	end
	for _, z in { Z0 - 3.2, Z1 + 3.2 } do
		L.box(way, "PlanterWall", X0 + 6, X1 - 1, gy(X1, z) - 1, gy(X0, z) + 2.4, z - 1.6, z + 1.6, WHITE, Enum.Material.SmoothPlastic, { CanTouch = false })
		local n = 0
		for x = X0 + 9, X1 - 4, 6.5 do
			n += 1
			if n % 2 == 1 then
				L.prop(way, "NovotelKit", "Areca", Vector3.new(x, gy(X0, z) + 1.2, z), 0, 1, 1.1, { collide = false })
			else
				L.shrub(way, Vector3.new(x, gy(X0, z) + 2.3, z), n, 1.2)
			end
		end
	end
	-- the name on a grey stone panel beside the doors, halo-lit at night (Oct 2024 night frames)
	local stone = L.box(way, "NameStone", X1 - 0.5, X1, gy(X1, Z0) + 1.5, gy(X1, Z0) + 9, Z0 - 17, Z0 - 2, Color3.fromRGB(150, 148, 142), Enum.Material.SmoothPlastic, L.deco())
	local nameP = L.box(way, "Name", X1 - 0.62, X1 - 0.5, gy(X1, Z0) + 3.6, gy(X1, Z0) + 6.8, Z0 - 16, Z0 - 3, Color3.fromRGB(150, 148, 142), Enum.Material.SmoothPlastic, L.deco())
	L.text(nameP, Enum.NormalId.Left, "SEDONA", Color3.fromRGB(255, 252, 244), 30, Enum.Font.Garamond, 0.3)
	local halo = L.part(way, "NameLight", Vector3.new(0.3, 0.3, 0.3), CFrame.new(X1 - 3, gy(X1, Z0) + 5, Z0 - 9.5), WHITE, Enum.Material.SmoothPlastic, L.deco({ Transparency = 1 }))
	nightLamp(L, halo, 14, 0.8, Color3.fromRGB(255, 236, 200))
	local _ = stone

	-- the raised round fountain: black and white chequered wall, a ring of white jets
	local fo = L.folder(root, "Fountain")
	local FX, FZ, FR = 34762, 26877.5, 20
	local fyv = gy(FX, FZ)
	local N = 28
	for k = 0, N - 1 do
		local a0, a1 = k / N * math.pi * 2, (k + 1) / N * math.pi * 2
		local p = Vector2.new(FX + math.cos(a0) * FR, FZ + math.sin(a0) * FR)
		local q = Vector2.new(FX + math.cos(a1) * FR, FZ + math.sin(a1) * FR)
		local skin = L.skin(fo, "ChequerWall", p, q, fyv - 1, fyv + 4.6, 0, nil, 4, 4, { left = false, extend = 0.06, thick = 0.5, color = Color3.fromRGB(30, 30, 34), props = { CanTouch = false } })
		L.tex(skin, CHECKER, 4.5, 5.6, { Enum.NormalId.Front }, nil, false)
	end
	L.cyl(fo, "Coping", FX, FZ, fyv + 4.6, fyv + 5, (FR + 0.9) * 2, WHITE, Enum.Material.SmoothPlastic, L.deco())
	L.cyl(fo, "Water", FX, FZ, fyv + 5, fyv + 5.08, (FR - 0.6) * 2, Color3.fromRGB(70, 170, 200), Enum.Material.SmoothPlastic, L.deco({ Reflectance = 0.25 }))
	for k = 0, 19 do
		local a = k / 20 * math.pi * 2
		local jx, jz = FX + math.cos(a) * (FR - 3), FZ + math.sin(a) * (FR - 3)
		L.cyl(fo, "Jet", jx, jz, fyv + 5.08, fyv + 9 + (k % 2) * 1.2, 0.45, Color3.fromRGB(240, 248, 255), Enum.Material.SmoothPlastic, L.deco({ Transparency = 0.35 }))
	end
	L.cyl(fo, "JetMid", FX, FZ, fyv + 5.08, fyv + 13, 0.8, Color3.fromRGB(240, 248, 255), Enum.Material.SmoothPlastic, L.deco({ Transparency = 0.35 }))
	local fl = L.part(fo, "FountainLight", Vector3.new(0.4, 0.4, 0.4), CFrame.new(FX, fyv + 7, FZ), WHITE, Enum.Material.SmoothPlastic, L.deco({ Transparency = 1 }))
	nightLamp(L, fl, 30, 0.8, Color3.fromRGB(220, 240, 255))

	-- flagpoles in an arc on the fountain's south side, facing the road; clipped ball trees; toddy palms
	local gr = L.folder(root, "Grounds")
	local FLAGS = { Color3.fromRGB(250, 205, 60), Color3.fromRGB(40, 130, 80), Color3.fromRGB(200, 40, 50), Color3.fromRGB(245, 245, 240), Color3.fromRGB(30, 70, 150) }
	for k = 0, 7 do
		local a = math.rad(58 + k * 13)
		local x, z = FX + math.cos(a) * (FR + 7), FZ + math.sin(a) * (FR + 7)
		local y = gy(x, z)
		L.cyl(gr, "Flagpole", x, z, y - 0.5, y + 28, 0.4, Color3.fromRGB(226, 228, 230), Enum.Material.Metal, L.deco({ CanCollide = true }))
		L.box(gr, "Flag", x - 0.05, x + 0.05, y + 23, y + 27.4, z + 0.25, z + 6, FLAGS[k % #FLAGS + 1], Enum.Material.Fabric, L.deco())
	end
	local kit = ServerStorage:FindFirstChild("GreenEdgeKit")
	for _, p in { { 34771, 26846 }, { 34779, 26912 }, { 34846, 26862 }, { 34846, 26918 } } do
		local y = gy(p[1], p[2])
		L.cyl(gr, "BallTrunk", p[1], p[2], y - 0.4, y + 5, 0.9, Color3.fromRGB(92, 70, 52), Enum.Material.Wood, L.deco())
		L.green(gr, kit, "BUSH", Vector3.new(p[1], y + 4, p[2]), p[1] * 3, 2.3)
	end
	for _, p in { { 34783, 26836 }, { 34784, 26940 }, { 34850, 26850 } } do
		L.palm(gr, Vector3.new(p[1], gy(p[1], p[2]) - 0.3, p[2]), p[2] * 7, 0.75)
	end

	root.Parent = lm
	return string.format("SedonaEntrance built: %d parts", L.count())
end

--[[
	Entrances.melia()   Landmarks.MeliaEntrance   (photos: build/landmarks/melia/refs/: the hotel's straight-on dusk
	photo of the entrance (undated), its top-down forecourt photo (undated, about 2023), a drone frame of the entry
	(Apr 2025), the doors from inside (Aug 2026). No dated ground photo of the entrance was found.)
	  Real: there is NO canopy. The podium's upper floors overhang the drop-off and are its roof: bands of grey flamed
	  granite alternating with ribbons of clear glass, on square columns of polished black granite; a flat white
	  ceiling with downlights and long warm cove strips; MELIÃ YANGON in thin metal letters, halo-lit, on the lowest
	  granite band left of centre; behind, a frameless glass wall showing warm timber, one bronze-framed portal door.
	  Forecourt: grey stone paving, lawns with palms, a low hedge and bollard lights, a guard booth with a dark hip
	  roof and yellow and black barrier arms at the entry, a row of small flags along the road.
	  The game had a small white canopy on blue posts with gold letters in front of a blue and white striped wall.
	  The old sign part goes to ServerStorage.MeliaOld (undo puts it back).
]]
local NIGHT_GLASS = "rbxassetid://128824866822872"
local CURTAIN = "rbxassetid://96608371119569"
local STONE_TILE = "rbxassetid://78002373311346"

local function nightFace(p: BasePart, face: Enum.NormalId, tileU: number, tileV: number)
	local g = Instance.new("SurfaceGui")
	g.Name = "NightFace"
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 8
	g.LightInfluence = 0
	g.MaxDistance = 3000
	g.Enabled = false
	CollectionService:AddTag(g, "LampHalo")
	g.Parent = p
	local im = Instance.new("ImageLabel")
	im.Size = UDim2.fromScale(1, 1)
	im.BackgroundTransparency = 1
	im.Image = NIGHT_GLASS
	im.ScaleType = Enum.ScaleType.Tile
	im.TileSize = UDim2.fromOffset(tileU * 8, tileV * 8)
	im.Parent = g
end

function M.melia(): string
	M.undo("MeliaEntrance")
	local L = look()
	local Y = workspace.Yangon1to1
	local lm = Y.Landmarks
	local root = Instance.new("Model")
	root.Name = "MeliaEntrance"
	root:SetAttribute("Built", "2026-11-29")
	root:SetAttribute("Source", "tools/yangon/Entrances.luau")
	-- the old gold sign on the old canopy's edge
	local store = ServerStorage:FindFirstChild("MeliaOld") or Instance.new("Folder")
	store.Name = "MeliaOld"
	store.Parent = ServerStorage
	local signs = lm:FindFirstChild("IrlSigns21Nov")
	local oldSign = signs and signs:FindFirstChild("Melia_Canopy")
	if oldSign then
		oldSign.Parent = store
	end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { Y.Green, root }
	local function gy(x: number, z: number): number
		local r = workspace:Raycast(Vector3.new(x, 56, z), Vector3.new(0, -30, 0), rp)
		return if r then r.Position.Y else 40
	end
	-- the podium's wall stands at x 34649.5 and tops out at 120; the overhang comes 37 forward over the drop-off
	-- (as deep as the old canopy, which it swallows; the drive passes under it)
	local XW, X0, Z0, Z1 = 34649.5, 34612.5, 27698, 27866
	local SOF, TOP = 57.6, 120.4
	local GRAN = Color3.fromRGB(132, 126, 118) -- (warm: the daylight turns neutral greys lilac)
	local BLACK = Color3.fromRGB(42, 36, 34) -- (warm dark, no Reflectance: a mirror dark reads royal blue here)
	local WHITE2 = Color3.fromRGB(246, 244, 238)
	local pod = L.folder(root, "Overhang")
	-- bands (granite) and ribbons (glass), from the soffit up
	local levels = { { "band", SOF, SOF + 9.4 }, { "glass", SOF + 9.4, SOF + 25.4 }, { "band", SOF + 25.4, SOF + 34.8 }, { "glass", SOF + 34.8, SOF + 50.8 }, { "band", SOF + 50.8, TOP } }
	L.box(pod, "Core", X0 + 0.5, XW, SOF + 1, TOP - 0.6, Z0 + 0.5, Z1 - 0.5, Color3.fromRGB(60, 66, 72), Enum.Material.SmoothPlastic, { CanTouch = false, CastShadow = true })
	L.box(pod, "Roof", X0, XW, TOP - 0.6, TOP, Z0, Z1, Color3.fromRGB(150, 150, 148), Enum.Material.Concrete, L.deco())
	for _, lv in levels do
		for _, f in { { X0, X0 + 0.5, Z0, Z1, Enum.NormalId.Left }, { X0, XW, Z0, Z0 + 0.5, Enum.NormalId.Front }, { X0, XW, Z1 - 0.5, Z1, Enum.NormalId.Back } } do
			if lv[1] == "band" then
				local b = L.box(pod, "GraniteBand", f[1], f[2], lv[2], lv[3], f[3], f[4], GRAN, Enum.Material.SmoothPlastic, L.deco())
				L.tex(b, STONE_TILE, 24, (lv[3] - lv[2]) * 2, { f[5] }, Color3.fromRGB(206, 198, 186), false)
				for _, t in b:GetChildren() do
					if t:IsA("Texture") then
						t.Transparency = 0.4
					end
				end
			else
				local g = L.box(pod, "GlassRibbon", f[1], f[2], lv[2] + 0.5, lv[3], f[3], f[4], Color3.fromRGB(96, 124, 140), Enum.Material.SmoothPlastic, L.deco({ Reflectance = 0.08 }))
				L.tex(g, CURTAIN, 16.8, (lv[3] - lv[2] - 0.5) * 2, { f[5] }, nil, true)
				nightFace(g, f[5], 33.6, (lv[3] - lv[2] - 0.5) * 2)
				L.box(pod, "Sill", f[1] - (if f[5] == Enum.NormalId.Left then 0.3 else 0), f[2], lv[2], lv[2] + 0.5, f[3] - (if f[5] == Enum.NormalId.Front then 0.3 else 0), f[4] + (if f[5] == Enum.NormalId.Back then 0.3 else 0), WHITE2, Enum.Material.SmoothPlastic, L.deco())
			end
		end
	end
	-- the name on the lowest band, left of centre (seen from the road: toward -z), thin letters, halo-lit at night
	local nameP = L.box(pod, "Name", X0 - 0.14, X0, SOF + 3, SOF + 6.6, 27728, 27772, GRAN, Enum.Material.SmoothPlastic, L.deco())
	L.text(nameP, Enum.NormalId.Left, "M E L I Ã   Y A N G O N", Color3.fromRGB(255, 244, 222), 30, Enum.Font.Gotham, 0.15)
	local halo = L.part(pod, "NameLight", Vector3.new(0.3, 0.3, 0.3), CFrame.new(X0 - 4, SOF + 5, 27750), WHITE2, Enum.Material.SmoothPlastic, L.deco({ Transparency = 1 }))
	nightLamp(L, halo, 22, 0.7, Color3.fromRGB(255, 232, 196))

	-- the drop-off under it: white ceiling, cove strips, downlights; square black granite columns in two rows
	local drop = L.folder(root, "DropOff")
	L.box(drop, "Ceiling", X0, XW, SOF, SOF + 1, Z0, Z1, WHITE2, Enum.Material.SmoothPlastic, L.deco())
	for _, x in { X0 + 5, XW - 5 } do
		night(L.box(drop, "Cove", x - 0.35, x + 0.35, SOF - 0.08, SOF, Z0 + 10, Z1 - 10, Color3.fromRGB(255, 226, 170), Enum.Material.SmoothPlastic, L.deco()))
	end
	for z = Z0 + 12, Z1 - 12, 12 do
		night(L.cyl(drop, "Downlight", (X0 + XW) / 2, z, SOF - 0.07, SOF, 1.1, Color3.fromRGB(255, 244, 220), Enum.Material.SmoothPlastic, L.deco()))
	end
	for _, z in { 27730, 27782, 27834 } do
		local src = L.part(drop, "LightSource", Vector3.new(0.4, 0.4, 0.4), CFrame.new((X0 + XW) / 2, SOF - 4, z), WHITE2, Enum.Material.SmoothPlastic, L.deco({ Transparency = 1 }))
		nightLamp(L, src, 40, 0.9, Color3.fromRGB(255, 226, 180))
	end
	for z = 27701.5, 27863, 23 do -- (the pair at 27770.5 / 27793.5 swallows the old canopy's posts)
		for _, x in { X0 + 2.3, XW - 2.4 } do
			local y = gy(x, z + 4)
			L.box(drop, "Column", x - 2.2, x + 2.2, math.min(y, 41) - 0.5, SOF, z - 2.2, z + 2.2, BLACK, Enum.Material.SmoothPlastic, { CanTouch = false, CastShadow = true })
		end
	end
	-- the lobby's glass wall behind: warm timber seen through frameless glass; the bronze portal at the door
	local DOORZ = 27782
	for _, seg in { { Z0, DOORZ - 7 }, { DOORZ + 7, Z1 } } do
		local y0 = gy(XW - 6, (seg[1] + seg[2]) / 2)
		local wall = L.box(drop, "LobbyGlass", XW - 0.6, XW - 0.2, y0, SOF, seg[1], seg[2], Color3.fromRGB(188, 140, 88), Enum.Material.SmoothPlastic, L.deco())
		L.tex(wall, CURTAIN, 33.6, (SOF - y0) * 2, { Enum.NormalId.Left }, Color3.fromRGB(255, 206, 150), false)
		nightFace(wall, Enum.NormalId.Left, 33.6, (SOF - y0) * 2)
	end
	local BRONZE = Color3.fromRGB(176, 136, 78)
	local dy = gy(XW - 6, DOORZ)
	for _, z in { DOORZ - 7, DOORZ + 7 } do
		L.box(drop, "Portal", XW - 2.4, XW, dy, SOF - 4, z - 0.6, z + 0.6, BRONZE, Enum.Material.SmoothPlastic, { CanTouch = false })
	end
	L.box(drop, "Portal", XW - 2.4, XW, SOF - 5.2, SOF - 4, DOORZ - 7.6, DOORZ + 7.6, BRONZE, Enum.Material.SmoothPlastic, L.deco())
	L.box(drop, "PortalHead", XW - 0.6, XW - 0.2, SOF - 4, SOF, DOORZ - 7, DOORZ + 7, Color3.fromRGB(96, 124, 140), Enum.Material.SmoothPlastic, L.deco())

	-- the forecourt: planted kerbs along the front, palms, a low hedge with bollard lights, the guard booth with its
	-- barrier arms, a row of small flags by the road
	local gr = L.folder(root, "Forecourt")
	local kit = ServerStorage:FindFirstChild("GreenEdgeKit")
	for _, seg in { { Z0 + 4, DOORZ - 26 }, { DOORZ + 26, Z1 - 4 } } do
		local n = 0
		for z = seg[1], seg[2], 8 do
			n += 1
			local x = X0 - 5
			local y = gy(x, z)
			L.box(gr, "PlanterKerb", x - 2.6, x + 2.6, y - 0.3, y + 1, z - 4, z + 4, Color3.fromRGB(128, 128, 130), Enum.Material.SmoothPlastic, { CanTouch = false })
			L.box(gr, "Hedge", x - 2.2, x + 2.2, y + 1, y + 2.6, z - 3.8, z + 3.8, Color3.fromRGB(52, 104, 48), Enum.Material.Grass, L.deco())
			if n % 3 == 1 then
				L.fan(gr, Vector3.new(x, y + 2.2, z), z * 13, 0.9)
			elseif n % 3 == 2 then
				local b = night(L.cyl(gr, "Bollard", x - 3.4, z, y - 0.3, y + 2.6, 0.7, Color3.fromRGB(250, 246, 236), Enum.Material.SmoothPlastic, L.deco()))
				nightLamp(L, b, 10, 0.6, Color3.fromRGB(255, 236, 200))
			else
				L.green(gr, kit, "BUSH", Vector3.new(x, y + 2.2, z), z * 7, 0.7)
			end
		end
	end
	-- the guard booth at the entry (drone frame, Apr 2025): about 3 x 3 m, dark hip roof, yellow and black arms
	do
		local bx, bz = 34603, DOORZ + 40
		local y = gy(bx, bz)
		L.box(gr, "BoothBase", bx - 5.4, bx + 5.4, y - 0.3, y + 0.6, bz - 5.4, bz + 5.4, Color3.fromRGB(128, 128, 130), Enum.Material.SmoothPlastic, { CanTouch = false })
		L.box(gr, "Booth", bx - 4.4, bx + 4.4, y + 0.6, y + 9, bz - 4.4, bz + 4.4, Color3.fromRGB(236, 234, 228), Enum.Material.SmoothPlastic, { CanTouch = false, CastShadow = true })
		for _, f in { { bx - 4.46, bx - 4.4, bz - 3, bz + 3 }, { bx + 4.4, bx + 4.46, bz - 3, bz + 3 }, { bx - 3, bx + 3, bz - 4.46, bz - 4.4 }, { bx - 3, bx + 3, bz + 4.4, bz + 4.46 } } do
			L.box(gr, "BoothWindow", f[1], f[2], y + 4, y + 7.6, f[3], f[4], Color3.fromRGB(60, 84, 96), Enum.Material.SmoothPlastic, L.deco({ Reflectance = 0.1 }))
		end
		L.part(gr, "BoothEave", Vector3.new(12, 0.5, 12), CFrame.new(bx, y + 9.25, bz), Color3.fromRGB(60, 58, 58), Enum.Material.SmoothPlastic, L.deco())
		L.pyramid(gr, "BoothRoof", bx, y + 9.5, bz, 0, 12, 12, 3.6, Color3.fromRGB(58, 56, 58), Enum.Material.Slate)
		for _, s in { -1, 1 } do
			L.box(gr, "ArmPost", bx - 0.7, bx + 0.7, y, y + 3.6, bz + s * 6.6 - 0.7, bz + s * 6.6 + 0.7, Color3.fromRGB(236, 196, 40), Enum.Material.Metal, { CanTouch = false })
			local arm = L.part(gr, "Arm", Vector3.new(0.35, 13, 0.35), CFrame.new(bx, y + 3.2, bz + s * 6.6) * CFrame.Angles(math.rad(s * 14), 0, 0) * CFrame.new(0, 6.5, 0), Color3.fromRGB(236, 196, 40), Enum.Material.Metal, L.deco())
			for k = -2, 2 do
				L.part(gr, "ArmStripe", Vector3.new(0.37, 1.3, 0.37), arm.CFrame * CFrame.new(0, k * 2.6, 0), Color3.fromRGB(24, 24, 26), Enum.Material.Metal, L.deco())
			end
		end
	end
	local FLAGS = { Color3.fromRGB(250, 205, 60), Color3.fromRGB(40, 130, 80), Color3.fromRGB(200, 40, 50), Color3.fromRGB(245, 245, 240), Color3.fromRGB(30, 70, 150), Color3.fromRGB(240, 130, 40) }
	for i = 0, 13 do
		local x, z = 34600.5, Z0 + 6 + i * 4.6
		local y = gy(x, z)
		L.cyl(gr, "Flagpole", x, z, y - 0.3, y + 15, 0.28, Color3.fromRGB(226, 228, 230), Enum.Material.Metal, L.deco({ CanCollide = true }))
		L.box(gr, "Flag", x - 0.04, x + 0.04, y + 12.4, y + 14.8, z + 0.2, z + 3.4, FLAGS[i % #FLAGS + 1], Enum.Material.Fabric, L.deco())
	end

	root.Parent = lm
	return string.format("MeliaEntrance built: %d parts", L.count())
end

return M
