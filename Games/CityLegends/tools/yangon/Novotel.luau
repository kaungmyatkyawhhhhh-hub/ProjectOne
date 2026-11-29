--[[
	Novotel (2026-11-28, owner: "Novotel Yangon Max is in the wrong position; the real one has an underground car park,
	a lobby and stuff", then "you dont need to build the rooms. just build the swimming pool area and car parking and
	hotel lobby", "also build the basketball court").

	The real Novotel Yangon Max, 459 Pyay Road (OSM way 471327865), on its real outline and facing Pyay Road (east).
	Built as Parts by this file into Workspace.Yangon1to1.Landmarks.NovotelYangonMax (or a staging parent):
	  * massing only for the towers and the front block (no rooms),
	  * the lobby (ground floor of the front block) from the current official photos,
	  * the pool deck and the sports court on the podium roof (the real pool is on the 6th floor),
	  * the car park under the lobby level: the site falls to the west, so it is entered at grade from the north lane
	    and lies below the Pyay Road forecourt,
	  * a lift B1 / L / 6 (tag "MallLift": src/server/MallMovers.server.lua runs it).
	Sources (dated): novotelyangonmax.com gallery (files of 2026-06 and 2026-08), all.accor.com/hotel/9045, the hotel's
	Google Maps owner photo of Jun 2026, Esri satellite. Notes: vault `City Legends/2026-11-28 Novotel Yangon Max -
	real layout.md`.

	Frame: a runs toward Pyay Road (east-north-east), b to the right of that (south-south-east), from the outline's
	south-west corner. All parts are square to that frame. Faces keep >= 0.05 apart or butt.
	Run in Studio Edit:  local N = require(ClaudeTools.Novotel:Clone())  N.build()  /  N.build(game.ServerStorage)  /  N.undo()
]]
local M = {}
local CollectionService = game:GetService("CollectionService")

local NAME = "NovotelYangonMax"
local ORIGIN = Vector3.new(27215.6, 0, 30211.9)
local U = Vector3.new(0.96044, 0, -0.27851)
local V = Vector3.new(0.27851, 0, 0.96044)
local F = CFrame.fromMatrix(ORIGIN, U, Vector3.yAxis, V)

-- levels
local YP = 54.5 -- car park floor (the lot plate's top)
local YL = 63.5 -- lobby floor
local YC = 85.5 -- lobby ceiling (double height)
local Y6 = 117.5 -- podium roof: pool deck, court
local YT = 190 -- towers' roof

local STONE = Color3.fromRGB(150, 146, 140)
local STONE_D = Color3.fromRGB(118, 114, 108)
local STONE_T = Color3.fromRGB(244, 232, 214) -- (tints NovoStone; warm: the map's daylight is cool)
local CHAMP = Color3.fromRGB(192, 168, 130) -- champagne-beige metal panels of the entrance front (Novotel-3.jpg)
local WHITE = Color3.fromRGB(236, 236, 230)
local TAUPE = Color3.fromRGB(146, 124, 108)
local GLASS = Color3.fromRGB(96, 124, 140)
local DARKGLASS = Color3.fromRGB(44, 56, 64)
local CHAR = Color3.fromRGB(46, 46, 50)
local CONC = Color3.fromRGB(158, 158, 156)
local CONC_D = Color3.fromRGB(110, 110, 112)
local MARBLE = Color3.fromRGB(226, 214, 190)
local TIMBER = Color3.fromRGB(198, 150, 92)
local TIMBER_D = Color3.fromRGB(128, 86, 50)
local BRONZE = Color3.fromRGB(150, 112, 64)
local BLUE = Color3.fromRGB(28, 92, 214)
local TILE = Color3.fromRGB(70, 190, 200)
local WATER = Color3.fromRGB(60, 190, 215)
local TERRA = Color3.fromRGB(160, 84, 60)
local DECK = Color3.fromRGB(120, 84, 62)
local COURT_R = Color3.fromRGB(150, 58, 46)
local COURT_G = Color3.fromRGB(36, 104, 58)
local LINE_W = Color3.fromRGB(240, 240, 236)
local LINE_Y = Color3.fromRGB(232, 200, 50)
local WARM = Color3.fromRGB(255, 226, 170)

-- generated MaterialVariants in the place (Studio's material generator, 2026-11-28); "" when one is missing
local MS = game:GetService("MaterialService")
local function variant(name: string): string
	return if MS:FindFirstChild(name, true) then name else "" -- (the generator files each one in its own folder)
end
local OAK, MARBLE_V, DECK_V, PAVER_V, POOL_V, STONE_V = variant("NovoOakLight"), variant("NovoMarble"), variant("NovoDeck"), variant("NovoPaver"), variant("NovoPoolTile"), variant("NovoStone")

local GRANITE_V, EPOXY_V, COURT_V, CARPET_V = variant("NovoGranite"), variant("NovoEpoxy"), variant("NovoCourt"), variant("NovoCarpet")

-- facade tiles drawn by tools/yangon/city/novotel_textures.py and uploaded to the group (29 Nov 2026). The owner on
-- the first build: "they dont look good, make them look a million times better with textures": plain parts with
-- colour strips read as boxes, so every wall carries a real tile and every prop is a mesh.
local TEX = {
	towerWhite = "rbxassetid://71582834479580", -- 2 bays x 2 floors
	towerTaupe = "rbxassetid://124788211599817",
	stone = "rbxassetid://78002373311346", -- 4 x 6 stone panels
	curtain = "rbxassetid://96608371119569", -- glass wall, 2 bays x 2 floors
	podium = "rbxassetid://73240503192793", -- stone with a shopfront window per bay
	mesh = "rbxassetid://70401561738649", -- white diamond mesh on clear (tinted per use)
}
local SIDES = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }
-- tile a texture over a part's side faces in whole tiles (so no window is cut at a corner)
local function tex(p: BasePart, id: string, su: number, sv: number, faces: { Enum.NormalId }?, color: Color3?, exact: boolean?)
	for _, face in faces or SIDES do
		local w = if face == Enum.NormalId.Left or face == Enum.NormalId.Right then p.Size.Z else p.Size.X
		local t = Instance.new("Texture")
		t.Texture = id
		t.Face = face
		t.StudsPerTileU = if exact then su else w / math.max(1, math.round(w / su))
		t.StudsPerTileV = if exact then sv else p.Size.Y / math.max(1, math.round(p.Size.Y / sv))
		if color then
			t.Color3 = color
		end
		t.Parent = p
	end
end

local count = 0
local function raw(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material?, props: { [string]: any }?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CastShadow = size.X * size.Y * size.Z > 4000
	for k, v in props or {} do
		(p :: any)[k] = v
	end
	p.Parent = parent
	count += 1
	return p
end
-- a box from a0..a1, y0..y1, b0..b1 in the hotel's frame
local function box(parent: Instance, name: string, a0: number, a1: number, y0: number, y1: number, b0: number, b1: number, color: Color3, mat: Enum.Material?, props: { [string]: any }?): Part
	return raw(parent, name, Vector3.new(a1 - a0, y1 - y0, b1 - b0), F * CFrame.new((a0 + a1) / 2, (y0 + y1) / 2, (b0 + b1) / 2), color, mat, props)
end
-- an upright cylinder
local function cyl(parent: Instance, name: string, a: number, b: number, y0: number, y1: number, d: number, color: Color3, mat: Enum.Material?, props: { [string]: any }?): Part
	local o = props or {}
	o.Shape = Enum.PartType.Cylinder
	return raw(parent, name, Vector3.new(y1 - y0, d, d), F * CFrame.new(a, (y0 + y1) / 2, b) * CFrame.Angles(0, 0, math.pi / 2), color, mat, o)
end
local NOHIT = { CanCollide = false, CanQuery = false, CanTouch = false }
local function deco(t: { [string]: any }?): { [string]: any }
	local o = table.clone(NOHIT)
	for k, v in t or {} do
		o[k] = v
	end
	return o
end
local function text(p: BasePart, face: Enum.NormalId, str: string, color: Color3, pps: number?, font: Enum.Font?, light: number?)
	local g = Instance.new("SurfaceGui")
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = pps or 20
	g.LightInfluence = light or 0.4
	g.MaxDistance = 600
	g.Parent = p
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.TextColor3 = color
	t.Font = font or Enum.Font.GothamMedium
	t.TextScaled = true
	t.Text = str
	t.Parent = g
end
local function lamp(p: BasePart, range: number, bright: number, color: Color3?)
	local l = Instance.new("PointLight")
	l.Range, l.Brightness, l.Shadows = range, bright, range > 40 -- (big lights cast shadows: without them they shine through the slabs into the floor below)
	l.Color = color or WARM
	l.Parent = p
end
-- glow parts lit only at night: WorldFx turns every part tagged LampGlow to Neon when the street lamps come on,
-- and keeps lights tagged DayOff off by day
local function night(p: BasePart): BasePart
	CollectionService:AddTag(p, "LampGlow")
	return p
end
-- A face that is lit only at night: a SurfaceGui that ignores the world's light, tagged LampHalo (WorldFx enables
-- those when the street lamps come on). A Neon pane reads as flat orange paint; a picture of lit rooms does not.
local NIGHT_GLASS = "rbxassetid://128824866822872" -- 4 bays x 2 floors of warm lit rooms (build/landmarks/novotel/night_tile.py)
local function nightGui(p: BasePart, face: Enum.NormalId): SurfaceGui
	local g = Instance.new("SurfaceGui")
	g.Name = "NightFace"
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 8
	g.LightInfluence = 0
	g.Brightness = 1
	g.MaxDistance = 3000
	g.Enabled = false
	CollectionService:AddTag(g, "LampHalo")
	g.Parent = p
	return g
end
local function nightGlass(p: BasePart, face: Enum.NormalId, tileU: number, tileV: number)
	local im = Instance.new("ImageLabel")
	im.Size = UDim2.fromScale(1, 1)
	im.BackgroundTransparency = 1
	im.Image = NIGHT_GLASS
	im.ScaleType = Enum.ScaleType.Tile
	im.TileSize = UDim2.fromOffset(tileU * 8, tileV * 8)
	im.Parent = nightGui(p, face)
end
-- a warm wash that is strongest at the foot and fades upward (uplit fins)
local function nightWash(p: BasePart, face: Enum.NormalId, color: Color3)
	local fr = Instance.new("Frame")
	fr.Size = UDim2.fromScale(1, 1)
	fr.BorderSizePixel = 0
	fr.BackgroundColor3 = color
	local gr = Instance.new("UIGradient")
	gr.Rotation = 90
	gr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(0.6, 0.35), NumberSequenceKeypoint.new(1, 0) })
	gr.Parent = fr
	fr.Parent = nightGui(p, face)
end
local function nightLamp(p: BasePart, range: number, bright: number, color: Color3?)
	lamp(p, range, bright, color)
	local l = p:FindFirstChildOfClass("PointLight")
	if l then
		CollectionService:AddTag(l, "DayOff")
	end
end
local function folder(parent: Instance, name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

---------------------------------------------------------------- props: generated meshes, the map's own kits, parked cars
local SSv = game:GetService("ServerStorage")
local RSv = game:GetService("ReplicatedStorage")
-- which way each generated piece faces inside its own box ("x": +X is the front, "z": +Z, "-z": -Z)
local FRONT = { Chair = "x", ChairTeal = "x", Sofa = "z", Desk = "z", Lounger = "z", Hoop = "-z" }
local function finish(m: Model, collide: boolean, shadow: boolean)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = collide
			d.CanTouch = false
			d.CastShadow = shadow
			count += 1
		elseif d:IsA("LuaSourceContainer") or d:IsA("ObjectValue") then
			d:Destroy()
		end
	end
	for _, d in m:GetDescendants() do
		for _, tag in CollectionService:GetTags(d) do
			CollectionService:RemoveTag(d, tag)
		end
	end
	for _, tag in CollectionService:GetTags(m) do
		CollectionService:RemoveTag(m, tag)
	end
end
-- stand a model's box on (a, y, b), turned by `yaw` degrees in the hotel's frame; `hang` hangs it from y instead
local function place(m: Model, a: number, y: number, b: number, yaw: number, hang: boolean?)
	local cf, size = m:GetBoundingBox()
	local yc = if hang then y - size.Y / 2 else y + size.Y / 2
	m:PivotTo(F * CFrame.new(a, yc, b) * CFrame.Angles(0, math.rad(yaw), 0) * cf:ToObjectSpace(m:GetPivot()))
end
-- a generated mesh from ServerStorage.NovotelKit (Studio's mesh generator, 29 Nov 2026), its front toward (da, db)
local function prop(parent: Instance, name: string, a: number, y: number, b: number, da: number, db: number, scale: number?, opts: { [string]: any }?): Model?
	local nk = SSv:FindFirstChild("NovotelKit")
	local src = nk and nk:FindFirstChild(name)
	if not (src and src:IsA("Model")) then
		return nil
	end
	local o = opts or {}
	local m = src:Clone()
	if scale and scale ~= 1 then
		m:ScaleTo(scale)
	end
	local f = FRONT[name] or "z"
	local yaw = if f == "x" then math.atan2(-db, da) elseif f == "-z" then math.atan2(-da, -db) else math.atan2(da, db)
	place(m, a, y, b, math.deg(yaw), o.hang)
	finish(m, o.collide ~= false, o.shadow == true)
	m.Parent = parent
	return m
end
-- a piece of the map's own planting kits (toddy palm, fan palm, shrubs)
local function green(parent: Instance, kit: Instance?, name: string, a: number, y: number, b: number, yaw: number, scale: number?): Model?
	local src = kit and kit:FindFirstChild(name)
	if not (src and src:IsA("Model")) then
		return nil
	end
	local m = src:Clone()
	if scale and scale ~= 1 then
		m:ScaleTo(scale)
	end
	place(m, a, y, b, yaw)
	finish(m, false, name == "ToddyPalm" or name == "FANPALM")
	m.Parent = parent
	return m
end
local function shrubRow(parent: Instance, a0: number, a1: number, b0: number, b1: number, y: number, step: number)
	local kit = RSv:FindFirstChild("MedianKit")
	local n = math.max(1, math.floor(math.max(a1 - a0, b1 - b0) / step))
	for i = 0, n - 1 do
		local t = (i + 0.5) / n
		green(parent, kit, if i % 4 == 3 then "Low" else "Shrub", a0 + (a1 - a0) * t, y, b0 + (b1 - b0) * t, i * 67, 1.15)
	end
end
-- a parked car: one of the map's own traffic models, still, nose toward `yaw` (0 = toward +b)
local function car(parent: Instance, name: string, a: number, y: number, b: number, yaw: number)
	local tm = RSv:FindFirstChild("TrafficModels")
	local src = tm and tm:FindFirstChild(name)
	if not (src and src:IsA("Model")) then
		return
	end
	local m = src:Clone()
	local _, s0 = m:GetBoundingBox()
	if s0.Z < 10 then
		m:ScaleTo(3.75) -- (some templates are kept at 1 stud = 1 m)
	end
	place(m, a, y, b, yaw)
	finish(m, true, false)
	m.Name = "ParkedCar"
	m.Parent = parent
end
local EVERYDAY = { "Traffic_A_suzaki_swift", "Traffic_E_toyoka_belta", "Traffic_A_probox", "Traffic_E_toyoka_camri", "Traffic_F_toyoka_lc200", "Traffic_E_byt_seal", "Traffic_B_toyoka_alfard", "Traffic_E_toyoka_crown", "Traffic_F_toyoka_lc300", "Traffic_C_hiace" }

---------------------------------------------------------------- massing (no rooms)
-- a tower: white render with window bays (the tile), taupe bays standing proud on every other tile, a roof with plant
local function tower(parent: Instance, name: string, a0: number, a1: number, b0: number, b1: number, y0: number, y1: number, bandColor: Color3)
	local t = folder(parent, name)
	local body = box(t, "Tower", a0, a1, y0, y1, b0, b1, WHITE, Enum.Material.SmoothPlastic)
	tex(body, TEX.towerWhite, 24, 20)
	local sv = (y1 - y0) / math.max(1, math.round((y1 - y0) / 20))
	local na, nb = math.max(1, math.round((a1 - a0) / 24)), math.max(1, math.round((b1 - b0) / 24))
	local ta, tb = (a1 - a0) / na, (b1 - b0) / nb
	for i = 1, na - 1, 2 do
		for _, s in { { b0 - 0.5, b0, Enum.NormalId.Front }, { b1, b1 + 0.5, Enum.NormalId.Back } } do
			local p = box(t, "TaupeBay", a0 + i * ta, a0 + (i + 1) * ta, y0, y1, s[1], s[2], bandColor, Enum.Material.SmoothPlastic, deco())
			tex(p, TEX.towerTaupe, ta, sv, { s[3] }, nil, true)
		end
	end
	for i = 1, nb - 1, 2 do
		for _, s in { { a0 - 0.5, a0, Enum.NormalId.Left }, { a1, a1 + 0.5, Enum.NormalId.Right } } do
			local p = box(t, "TaupeBay", s[1], s[2], y0, y1, b0 + i * tb, b0 + (i + 1) * tb, bandColor, Enum.Material.SmoothPlastic, deco())
			tex(p, TEX.towerTaupe, tb, sv, { s[3] }, nil, true)
		end
	end
	-- roof: a taupe cornice, a parapet, the stair head and plant
	box(t, "Cap", a0 - 0.6, a1 + 0.6, y1, y1 + 1.6, b0 - 0.6, b1 + 0.6, bandColor, Enum.Material.Concrete, deco())
	box(t, "RoofDeck", a0 + 1, a1 - 1, y1 + 1.6, y1 + 1.7, b0 + 1, b1 - 1, CONC_D, Enum.Material.Concrete, deco())
	local am, bm = (a0 + a1) / 2, (b0 + b1) / 2
	local head = box(t, "StairHead", am - 9, am + 9, y1 + 1.6, y1 + 11, bm - 7, bm + 7, WHITE, Enum.Material.Concrete, deco())
	tex(head, TEX.stone, 16, 12)
	for k = 0, 2 do
		box(t, "Chiller", a0 + 6 + k * 7, a0 + 11 + k * 7, y1 + 1.7, y1 + 5, b0 + 4, b0 + 9, Color3.fromRGB(176, 180, 184), Enum.Material.Metal, deco())
	end
	cyl(t, "Tank", a1 - 8, b1 - 8, y1 + 1.7, y1 + 8, 7, Color3.fromRGB(196, 198, 200), Enum.Material.Metal, deco())
end

local function massing(root: Instance)
	local m = folder(root, "Massing")
	-- towers (12 levels over the lobby level); the western two stand on the low ground
	tower(m, "TowerW1", 6, 62, -222, -150, 48, YT, TAUPE)
	tower(m, "TowerW2", 6, 62, -140, -76, 48, YT, TAUPE)
	tex(box(m, "TowerLink", 20, 50, 48, 160, -150, -140, TAUPE, Enum.Material.SmoothPlastic), TEX.towerTaupe, 24, 20, { Enum.NormalId.Left, Enum.NormalId.Right })
	tower(m, "TowerN", 70, 212, -222, -176, YL, YT, TAUPE)
	-- the middle block (its roof carries the small pool), the ballroom block (white roof), the court block
	tex(box(m, "MidBlock", 75, 215, YL, Y6, -168, -72, WHITE, Enum.Material.SmoothPlastic), TEX.towerWhite, 24, 20)
	local function stone(p: BasePart): BasePart
		tex(p, TEX.stone, 40, 30)
		for _, t in p:GetChildren() do
			if t:IsA("Texture") then
				t.Transparency = 0.45
			end
		end
		return p
	end
	stone(box(m, "LinkBlock", 215, 232, YL, Y6, -112, -72, STONE_T, Enum.Material.Limestone, { MaterialVariant = STONE_V }))
	box(m, "MidRoof", 76, 214, Y6, Y6 + 0.12, -167, -73, Color3.fromRGB(150, 150, 148), Enum.Material.Concrete, deco({ MaterialVariant = EPOXY_V }))
	box(m, "MidParapet", 75, 215, Y6, Y6 + 2.4, -168, -167.2, WHITE, Enum.Material.Concrete, deco())
	box(m, "MidParapet", 75, 75.8, Y6, Y6 + 2.4, -167.2, -72, WHITE, Enum.Material.Concrete, deco())
	for k = 0, 3 do
		box(m, "Chiller", 84 + k * 9, 90 + k * 9, Y6 + 0.12, Y6 + 4, -164, -158, Color3.fromRGB(176, 180, 184), Enum.Material.Metal, deco())
	end
	box(m, "BallroomRoof", 65, 127, 101.4, 101.5, -71, -18, Color3.fromRGB(150, 150, 148), Enum.Material.Concrete, deco({ MaterialVariant = EPOXY_V }))
	box(m, "SmallPoolDeck", 146, 182, Y6 + 0.12, Y6 + 0.3, -156, -120, DECK, Enum.Material.WoodPlanks, deco({ MaterialVariant = DECK_V }))
	box(m, "SmallPool", 150, 178, Y6 + 0.3, Y6 + 0.5, -152, -124, WATER, Enum.Material.SmoothPlastic, deco({ Reflectance = 0.2 }))
	stone(box(m, "Ballroom", 64, 128, YL, 100, -72, -17, WHITE, Enum.Material.Concrete))
	box(m, "BallroomCornice", 63.4, 128, 100, 101.4, -72.6, -16.4, TAUPE, Enum.Material.Concrete, deco())
	stone(box(m, "CourtBlock", 128, 232, YL, Y6 - 0.3, -72, -17, STONE_T, Enum.Material.Limestone, { MaterialVariant = STONE_V }))
	-- the pool podium (south-east); its east end stands on the ground by the drive
	stone(box(m, "PoolPodium", 232, 265, YL, Y6 - 3, -112, -17, STONE_T, Enum.Material.Limestone, { MaterialVariant = STONE_V }))
	local east = box(m, "PoolPodiumEast", 265, 348, 54, Y6 - 3, -112, -17, STONE_T, Enum.Material.Limestone, { MaterialVariant = STONE_V })
	tex(east, TEX.stone, 16, 12, { Enum.NormalId.Front, Enum.NormalId.Back })
	-- its street face: the shopfront tile between stone pilasters (5 tiles of 2 bays, 3 of 2 floors)
	local face = box(m, "PodiumFace", 348, 348.2, YL - 2.5, Y6 - 4.2, -112, -17, STONE_T, Enum.Material.SmoothPlastic, deco())
	tex(face, TEX.podium, 19, 18.3, { Enum.NormalId.Right })
	for i = 0, 10 do
		local b = -112 + i * 9.5
		box(m, "Pilaster", 348.2, 349, YL - 2.5, Y6 - 3, b - 0.9, b + 0.9, STONE_T, Enum.Material.Limestone, deco({ MaterialVariant = STONE_V }))
	end
	box(m, "PodiumLedge", 348, 349.3, YL + 15.6, YL + 16.6, -112, -17, STONE_T, Enum.Material.Limestone, deco({ MaterialVariant = STONE_V }))
	box(m, "PodiumCornice", 348, 349.4, Y6 - 4.2, Y6 - 3, -112, -17, STONE_T, Enum.Material.Limestone, deco({ MaterialVariant = STONE_V }))
	-- the south strip past the lot plate stands on the ground (retaining side of the car park)
	tex(box(m, "SouthSkirt", 62, 348, 53, Y6 - 3, -17, -6, STONE_T, Enum.Material.Limestone, { MaterialVariant = STONE_V }), TEX.podium, 24, 20, { Enum.NormalId.Back })
	-- front block above the lobby, notched round the lift shaft (217.4..225, -125.6..-118)
	box(m, "FrontBlock", 227, 300, YC, Y6, -222, -112, CHAMP, Enum.Material.SmoothPlastic)
	box(m, "FrontBlockW", 215, 227, YC, Y6, -222, -125.6, CHAMP, Enum.Material.SmoothPlastic)
	box(m, "FrontBlockS", 215, 227, YC, Y6, -118, -112, CHAMP, Enum.Material.SmoothPlastic)
	box(m, "FrontBlockLift", 225, 227, YC, Y6, -125.6, -118, CHAMP, Enum.Material.SmoothPlastic)
	box(m, "FrontRoofFill", 215, 217.4, YC, Y6, -125.6, -118, STONE_T, Enum.Material.Limestone, { MaterialVariant = STONE_V })
	box(m, "FrontRoof", 215.5, 300, Y6, Y6 + 0.1, -221.5, -126, Color3.fromRGB(150, 150, 148), Enum.Material.Concrete, deco({ MaterialVariant = EPOXY_V }))
	-- its glass wall to Pyay Road (three floors of glass with bronze fins), the parapet with the name
	-- The entrance box (owner's dusk photo + the hotel's day photo Novotel-3.jpg): the three upper floors come forward
	-- over the drop-off as a box in a thick champagne-beige frame. Its face: deep vertical fins over the left (south)
	-- third, blue-tinted glass in nine bays over the rest, the NOVOTEL letters on the beige head. Its underside is the
	-- porte-cochere's ceiling.
	local BX0, BX1, BB0, BB1 = 300, 328, -202, -152 -- how far it comes forward, its width
	local BY0, BY1 = YC, Y6 + 13
	local FINB = BB1 - 17 -- the fins cover b FINB..BB1, the glass BB0..FINB
	box(m, "EntranceBox", BX0, BX1 - 0.4, BY0 + 1, BY1 - 0.6, BB0 + 0.4, BB1 - 0.4, Color3.fromRGB(70, 78, 86), Enum.Material.SmoothPlastic, { CastShadow = true })
	box(m, "BoxFloor", BX0, BX1 + 0.4, BY0, BY0 + 2.6, BB0, BB1, CHAMP, Enum.Material.SmoothPlastic)
	box(m, "BoxHead", BX0, BX1 + 0.4, BY1 - 8, BY1, BB0, BB1, CHAMP, Enum.Material.SmoothPlastic, deco())
	for _, e in { { BB0, BB0 + 2 }, { BB1 - 2, BB1 } } do
		box(m, "BoxFrame", BX1 - 0.3, BX1 + 0.4, BY0, BY1, e[1], e[2], CHAMP, Enum.Material.SmoothPlastic, deco())
	end
	for b = BB0 + 6, BB1 - 2, 6 do -- panel joints on the head
		box(m, "BoxJoint", BX1 + 0.4, BX1 + 0.46, BY1 - 8, BY1, b - 0.06, b + 0.06, Color3.fromRGB(150, 140, 122), Enum.Material.SmoothPlastic, deco())
	end
	local nameP = box(m, "NameBand", BX1 + 0.46, BX1 + 0.6, BY1 - 7.4, BY1 - 0.8, BB0 + 5, FINB - 1, CHAMP, Enum.Material.SmoothPlastic, deco())
	text(nameP, Enum.NormalId.Right, "NOVOTEL", Color3.fromRGB(246, 248, 255), 12, Enum.Font.GothamMedium, 0)
	do
		local lbl = nameP:FindFirstChildWhichIsA("TextLabel", true)
		if lbl then
			lbl.TextStrokeTransparency = 0
			lbl.TextStrokeColor3 = Color3.fromRGB(44, 62, 110) -- (navy edge: the letters read blue-silver by day)
		end
	end
	-- the glass: nine bays, three storeys; lit rooms at night
	local g = box(m, "BoxGlass", BX1 - 0.4, BX1, BY0 + 2.6, BY1 - 8, BB0 + 2, FINB, GLASS, Enum.Material.SmoothPlastic, deco({ Reflectance = 0.08 }))
	local bay = (FINB - BB0 - 2) / 9
	tex(g, TEX.curtain, bay * 2, (BY1 - 8 - BY0 - 2.6) / 1.5, { Enum.NormalId.Right }, nil, true)
	nightGlass(g, Enum.NormalId.Right, bay * 4, (BY1 - 8 - BY0 - 2.6) / 1.5)
	for i = 0, 9 do
		box(m, "BoxMullion", BX1, BX1 + 0.35, BY0 + 2.6, BY1 - 8, BB0 + 2 + i * bay - 0.1, BB0 + 2 + i * bay + 0.1, Color3.fromRGB(196, 198, 200), Enum.Material.Metal, deco())
	end
	-- the fins: deep beige blades from the foot band to the head, a dark wall between, washed warm from the foot at night
	box(m, "FinWall", BX1 - 0.4, BX1, BY0 + 2.6, BY1 - 8, FINB, BB1 - 2, Color3.fromRGB(96, 90, 80), Enum.Material.SmoothPlastic, deco())
	for b = FINB + 1.2, BB1 - 2.4, 2.9 do
		local fin = box(m, "BoxFin", BX1, BX1 + 1.6, BY0 + 2.6, BY1 - 8, b - 0.3, b + 0.3, CHAMP, Enum.Material.SmoothPlastic, deco())
		nightWash(fin, Enum.NormalId.Right, Color3.fromRGB(255, 206, 130))
		nightWash(fin, Enum.NormalId.Back, Color3.fromRGB(246, 190, 112))
	end
	local wash = box(m, "BoxFinLight", BX1 + 2.6, BX1 + 3, BY0 + 4, BY0 + 4.4, (FINB + BB1) / 2 - 0.2, (FINB + BB1) / 2 + 0.2, WARM, Enum.Material.SmoothPlastic, deco({ Transparency = 1 }))
	nightLamp(wash, 30, 0.8, Color3.fromRGB(255, 206, 140))
	-- the box's south side also carries fins (day photo), the north side plain panels
	box(m, "BoxSideS", BX0, BX1, BY0 + 2.6, BY1 - 8, BB1, BB1 + 0.3, Color3.fromRGB(96, 90, 80), Enum.Material.SmoothPlastic, deco())
	for a = BX0 + 1.5, BX1 - 1, 2.9 do
		local fin = box(m, "BoxFin", a - 0.3, a + 0.3, BY0 + 2.6, BY1 - 8, BB1 + 0.3, BB1 + 1.9, CHAMP, Enum.Material.SmoothPlastic, deco())
		nightWash(fin, Enum.NormalId.Back, Color3.fromRGB(255, 206, 130))
	end
	-- the block left (south) of the box: nearly as tall, champagne panels, one tall glass slot with thin fins
	local leftB = box(m, "LeftBlock", 262, 300, Y6, Y6 + 8, BB1, -112, CHAMP, Enum.Material.SmoothPlastic, { CastShadow = true })
	local _ = leftB
	local slot = box(m, "FrontSlot", 300, 300.3, YC + 1, Y6 + 3, -140, -126, GLASS, Enum.Material.SmoothPlastic, deco({ Reflectance = 0.08 }))
	tex(slot, TEX.curtain, 14, (Y6 + 2 - YC) / 2, { Enum.NormalId.Right }, nil, true)
	nightGlass(slot, Enum.NormalId.Right, 28, (Y6 + 2 - YC) / 2)
	for b = -140, -126, 2 do
		box(m, "SlotFin", 300.3, 300.9, YC + 1, Y6 + 3, b - 0.1, b + 0.1, Color3.fromRGB(196, 198, 200), Enum.Material.Metal, deco())
	end
	-- panel joints on the front walls (a 2 x 1 m grid on the photo)
	for b = -222, -112, 6 do
		if b < BB0 or b > BB1 then
			box(m, "PanelJoint", 300, 300.06, YC, Y6 + (if b > BB1 then 8 else 0), b - 0.06, b + 0.06, Color3.fromRGB(150, 140, 122), Enum.Material.SmoothPlastic, deco())
		end
	end
	for y = YC + 6, Y6 + 6, 6 do
		box(m, "PanelJoint", 300, 300.06, y - 0.06, y + 0.06, BB1 + 0.3, -112, Color3.fromRGB(150, 140, 122), Enum.Material.SmoothPlastic, deco())
	end
	box(m, "Parapet", 214.5, 300.5, Y6, Y6 + 3.4, -222.5, -222, STONE, Enum.Material.Concrete)
	box(m, "ParapetW", 214.5, 215, Y6, Y6 + 3.4, -222, -112, STONE, Enum.Material.Concrete)
	box(m, "ParapetE", 300, 300.5, Y6, Y6 + 3.4, -222, -112, STONE, Enum.Material.Concrete)
	-- north skirt of the front block east of the lot plate, and the lobby's floor there
	box(m, "FrontSkirtN", 265, 300, 54, YL - 1, -222, -221, STONE_D, Enum.Material.Concrete)
	box(m, "FrontSkirtE", 299, 300, 54, YL - 1, -221, -112, STONE_D, Enum.Material.Concrete)
end

---------------------------------------------------------------- car park (under the lobby level)
local SA0, SA1, SB0, SB1 = 217.4, 225, -125.6, -118 -- the lift shaft's outer rectangle

local function carPark(root: Instance)
	local c = folder(root, "CarPark")
	local PAINT = Color3.fromRGB(226, 226, 222) -- white paint on walls, columns and the soffit
	-- ceiling slab = the lobby level's floor, in four pieces round the lift shaft
	local function slab(a0, a1, b0, b1)
		box(c, "Slab", a0, a1, YL - 1, YL, b0, b1, PAINT, Enum.Material.Concrete)
	end
	slab(64, SA0, -222, -17)
	slab(SA1, 265, -222, -17)
	slab(SA0, SA1, -222, SB0)
	slab(SA0, SA1, SB1, -17)
	box(c, "SlabEast", 265, 300, YL - 1, YL, -222, -112, CONC, Enum.Material.Concrete)
	-- walls; the gate (a 150..190) is in the north wall, on the north lane
	box(c, "WallN", 64, 150, YP, YL - 1, -222, -221, PAINT, Enum.Material.Concrete)
	box(c, "WallN", 190, 265, YP, YL - 1, -222, -221, PAINT, Enum.Material.Concrete)
	box(c, "WallW", 64, 65, YP, YL - 1, -221, -18, PAINT, Enum.Material.Concrete)
	box(c, "WallE", 264, 265, YP, YL - 1, -221, -18, PAINT, Enum.Material.Concrete)
	box(c, "WallS", 64, 265, YP, YL - 1, -18, -17, PAINT, Enum.Material.Concrete)
	local head = box(c, "GateHead", 150, 190, YL - 3, YL - 1, -222, -221, CHAR, Enum.Material.Metal)
	text(head, Enum.NormalId.Front, "P   CAR PARK", WHITE, 16, Enum.Font.GothamBold, 0.2)
	box(c, "HeightBar", 152, 188, YL - 3.6, YL - 3.2, -222.6, -222.2, LINE_Y, Enum.Material.Metal, deco())
	-- apron from the lane up to the plate (the lane is about 1 lower)
	box(c, "Apron", 148, 192, YP - 4.6, YP - 0.02, -225.9, -223.6, CONC_D, Enum.Material.Asphalt)
	-- epoxy floor finish on the plate, a green walkway to the lift
	box(c, "Floor", 65, 264, YP - 0.2, YP + 0.03, -221, -18, Color3.fromRGB(236, 236, 232), Enum.Material.Concrete, { MaterialVariant = EPOXY_V })
	box(c, "Walkway", 190, SA0 - 0.2, YP + 0.03, YP + 0.05, -124.5, -119, Color3.fromRGB(46, 128, 84), Enum.Material.SmoothPlastic, deco())
	for a = 192, 214, 4 do
		box(c, "WalkwayBar", a, a + 2, YP + 0.05, YP + 0.07, -124.5, -119, LINE_W, Enum.Material.SmoothPlastic, deco())
	end
	-- columns stand on the bay lines (never inside a bay)
	for _, a in { 88, 133, 207, 252 } do
		for b = -200, -40, 40 do
			if not (a > 150 and a < 190) and not (a > 210 and a < 232 and b > -130 and b < -110) then
				box(c, "Column", a - 0.9, a + 0.9, YP, YL - 1, b - 0.9, b + 0.9, PAINT, Enum.Material.Concrete)
				box(c, "ColumnBand", a - 0.95, a + 0.95, YP, YP + 3, b - 0.95, b + 0.95, LINE_Y, Enum.Material.SmoothPlastic, deco())
			end
		end
	end
	-- bays 9 x 18 on both sides of two cross aisles (b -192..-168 and -76..-52); the spine aisle is a 158..182
	local lines = folder(c, "Lines")
	for _, row in { { -210, -192 }, { -168, -150 }, { -94, -76 }, { -52, -34 } } do
		for _, span in { { 70, 151 }, { 189, 261 } } do
			local a = span[1]
			while a <= span[2] do
				box(lines, "BayLine", a - 0.2, a + 0.2, YP + 0.03, YP + 0.07, row[1], row[2], LINE_W, Enum.Material.SmoothPlastic, deco())
				a += 9
			end
		end
	end
	for k, b in { -180, -64 } do
		local dir = if k == 1 then 1 else -1 -- one way round: east on the north aisle, west on the south
		for a = 80, 250, 34 do
			if not (a > 150 and a < 190) then
				box(lines, "Arrow", a - 3, a + 3, YP + 0.03, YP + 0.07, b - 0.3, b + 0.3, LINE_W, Enum.Material.SmoothPlastic, deco())
				for _, sgn in { -1, 1 } do
					raw(lines, "ArrowHead", Vector3.new(2.6, 0.04, 0.6), F * CFrame.new(a + dir * 2.2, YP + 0.05, b + sgn * 0.75) * CFrame.Angles(0, math.rad(sgn * dir * 38), 0), LINE_W, Enum.Material.SmoothPlastic, deco())
				end
			end
		end
	end
	-- wheel stops, and parked cars in about one bay in three (the map's own traffic models, standing still)
	local rows = { { -210, -192, 1 }, { -168, -150, -1 }, { -94, -76, 1 }, { -52, -34, -1 } } -- (b0, b1, the side the aisle is on)
	local n = 0
	for r, row in rows do
		for _, span in { { 70, 151 }, { 189, 261 } } do
			local a = span[1]
			while a + 9 <= span[2] + 0.5 do
				local stopB = if row[3] > 0 then row[1] + 2.2 else row[2] - 2.2
				box(c, "WheelStop", a + 1.6, a + 7.4, YP + 0.03, YP + 0.5, stopB - 0.3, stopB + 0.3, Color3.fromRGB(228, 196, 40), Enum.Material.Concrete, deco())
				n += 1
				if (n * 7 + r * 3) % 3 == 0 then
					car(c, EVERYDAY[(n * 5 + r) % #EVERYDAY + 1], a + 4.5, YP + 0.03, (row[1] + row[2]) / 2 + row[3] * 0.6, if row[3] > 0 then 0 else 180)
				end
				a += 9
			end
		end
	end
	-- services under the slab: a red sprinkler main along each aisle, a duct across
	for _, b in { -176, -122, -60 } do
		raw(c, "SprinklerMain", Vector3.new(196, 0.32, 0.32), F * CFrame.new(165, YL - 1.6, b), Color3.fromRGB(168, 44, 40), Enum.Material.Metal, deco({ Shape = Enum.PartType.Cylinder }))
	end
	for _, a in { 112, 236 } do
		box(c, "Duct", a - 1.6, a + 1.6, YL - 2.5, YL - 1.3, -218, -22, Color3.fromRGB(170, 174, 178), Enum.Material.Metal, deco())
	end
	-- the gate: a ticket post and a raised arm on each side of an island
	box(c, "GateIsland", 168.6, 171.4, YP, YP + 0.5, -221, -211, LINE_Y, Enum.Material.Concrete)
	for _, sgn in { -1, 1 } do
		box(c, "BarrierCabinet", 169.2, 170.8, YP + 0.5, YP + 4, -217 + sgn * 3 - 0.7, -217 + sgn * 3 + 0.7, Color3.fromRGB(236, 190, 30), Enum.Material.Metal)
		local arm = raw(c, "BarrierArm", Vector3.new(6.5, 0.35, 0.3), F * CFrame.new(170 + sgn * 1, YP + 3.4, -217 + sgn * 3) * CFrame.Angles(0, 0, math.rad(if sgn > 0 then 78 else 102)) * CFrame.new(3.25, 0, 0), WHITE, Enum.Material.Metal, deco())
		for k = -2, 2 do
			raw(c, "BarrierStripe", Vector3.new(0.7, 0.37, 0.32), arm.CFrame * CFrame.new(k * 1.25, 0, 0), Color3.fromRGB(206, 44, 40), Enum.Material.Metal, deco())
		end
	end
	-- strip lights
	for _, b in { -180, -122, -64 } do
		for a = 100, 240, 70 do
			local l = box(c, "Light", a - 6, a + 6, YL - 1.25, YL - 1.05, b - 0.4, b + 0.4, Color3.fromRGB(240, 246, 255), Enum.Material.Neon, deco())
			lamp(l, 64, 2.2, Color3.fromRGB(236, 242, 255))
		end
	end
	-- extra strips without their own light, a blue and yellow band round the walls, EXIT over the gate inside
	for _, b in { -208, -151, -93, -35 } do
		for a = 100, 240, 70 do
			local ls = box(c, "LightStrip", a - 6, a + 6, YL - 1.25, YL - 1.05, b - 0.4, b + 0.4, Color3.fromRGB(240, 246, 255), Enum.Material.Neon, deco())
			local sl = Instance.new("SpotLight") -- (shines down only: a small point light would leak through the slab)
			sl.Face, sl.Angle, sl.Range, sl.Brightness, sl.Color = Enum.NormalId.Bottom, 170, 40, 3, Color3.fromRGB(236, 242, 255)
			sl.Parent = ls
		end
	end
	local BAND = Color3.fromRGB(28, 78, 160)
	box(c, "Band", 65, 150, YP + 2.6, YP + 4.2, -221, -220.9, BAND, Enum.Material.SmoothPlastic, deco())
	box(c, "Band", 190, 264, YP + 2.6, YP + 4.2, -221, -220.9, BAND, Enum.Material.SmoothPlastic, deco())
	box(c, "Band", 65, 264, YP + 2.6, YP + 4.2, -18.1, -18, BAND, Enum.Material.SmoothPlastic, deco())
	box(c, "Band", 65, 65.1, YP + 2.6, YP + 4.2, -221, -18, BAND, Enum.Material.SmoothPlastic, deco())
	box(c, "Band", 263.9, 264, YP + 2.6, YP + 4.2, -221, -18, BAND, Enum.Material.SmoothPlastic, deco())
	local exit = box(c, "ExitSign", 162, 178, YL - 2.6, YL - 1.2, -220.9, -220.75, Color3.fromRGB(24, 120, 60), Enum.Material.Neon, deco())
	text(exit, Enum.NormalId.Back, "EXIT", WHITE, 30, Enum.Font.GothamBold, 0)
	local sg = box(c, "LiftSign", SA1 + 0.3, SA1 + 0.4, YP + 6.9, YP + 7.9, SB0 - 2, SB1 + 2, BLUE, Enum.Material.SmoothPlastic, deco())
	text(sg, Enum.NormalId.Right, "LIFT   LOBBY · POOL", WHITE, 30, Enum.Font.GothamBold, 0.2)
end

---------------------------------------------------------------- lobby (from the official photos)
-- a ready-made piece from ServerStorage.VenueKit (cleaned Creator Store models saved in the place: pivot at the bottom
-- middle, facing -Z); `paint` may recolour each part
local function kitPiece(parent: Instance, name: string, a: number, y: number, b: number, yaw: number, scale: number?, paint: ((BasePart) -> ())?): Model?
	local vk = game:GetService("ServerStorage"):FindFirstChild("VenueKit")
	local src = vk and vk:FindFirstChild(name)
	if not (src and src:IsA("Model")) then
		return nil
	end
	local m = src:Clone()
	if scale and scale ~= 1 then
		m:ScaleTo(scale)
	end
	m:PivotTo(F * CFrame.new(a, y, b) * CFrame.Angles(0, math.rad(yaw), 0))
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CastShadow = false
			count += 1
			if paint then
				paint(d)
			end
		elseif d:IsA("LuaSourceContainer") then
			d:Destroy()
		end
	end
	m.Parent = parent
	return m
end
-- the kit's modern chair in two colours (seat shell, legs stay dark)
local function chairPaint(shell: Color3): (BasePart) -> ()
	return function(p: BasePart)
		-- the kit chair: a dark body (Plastic), a grey seat and two light cushions (Sand); small dark bits stay (legs)
		if p.Material == Enum.Material.Sand then
			p.Material = Enum.Material.Fabric
			p.Color = if p.Color.R > 0.5 then shell:Lerp(Color3.new(1, 1, 1), 0.4) else shell
		elseif p.Size.X * p.Size.Y * p.Size.Z > 6 then
			p.Material = Enum.Material.Fabric
			p.Color = shell
		end
	end
end

local function lobby(root: Instance)
	local l = folder(root, "Lobby")
	local WALL = Color3.fromRGB(255, 228, 176) -- (tints NovoOakLight: golden, as on the reception photo) -- honey timber, as on the reception photo
	local CEIL = Color3.fromRGB(255, 232, 186)
	local FLOOR = Color3.fromRGB(255, 238, 208) -- (tints NovoMarble)
	local DARK = Color3.fromRGB(64, 46, 38) -- (warm dark brown: neutral darks turn navy under the cool ambient light)
	local WALNUT = Color3.fromRGB(112, 80, 60) -- (tints the oak variant: dark walnut for the ring, panels and columns)
	-- floor finish (cream marble) on the slab, timber in the lounge half; both leave the lift shaft free
	box(l, "Marble", 216, 299, YL, YL + 0.12, -221, -160, FLOOR, Enum.Material.CeramicTiles, deco({ CanCollide = true, CanQuery = true, MaterialVariant = MARBLE_V }))
	box(l, "LoungeFloor", 227, 299, YL, YL + 0.12, -160, -113, TIMBER_D, Enum.Material.WoodPlanks, deco({ CanCollide = true, CanQuery = true }))
	box(l, "LoungeFloor", 216, 227, YL, YL + 0.12, -160, -127, TIMBER_D, Enum.Material.WoodPlanks, deco({ CanCollide = true, CanQuery = true }))
	-- walls in honey timber with a dark skirting; east = glass with the entrance (b -200..-184)
	box(l, "WallN", 215, 300, YL, YC, -222, -221, WALL, Enum.Material.Wood, { MaterialVariant = OAK })
	box(l, "WallS", 227, 300, YL, YC, -113, -112, WALL, Enum.Material.Wood, { MaterialVariant = OAK })
	box(l, "WallS", 215, 227, YL, YC, -116, -112, WALL, Enum.Material.Wood, { MaterialVariant = OAK })
	box(l, "WallW", 215, 216, YL, YC, -221, SB0, WALL, Enum.Material.Wood, { MaterialVariant = OAK })
	box(l, "WallW", 215, 217.4, YL, YC, SB1, -116, WALL, Enum.Material.Wood, { MaterialVariant = OAK })
	box(l, "Skirting", 216, 299.4, YL + 0.12, YL + 0.9, -221, -220.85, DARK, Enum.Material.SmoothPlastic, deco())
	box(l, "Skirting", 227, 299.4, YL + 0.12, YL + 0.9, -113.15, -113, DARK, Enum.Material.SmoothPlastic, deco())
	for a = 228, 292, 16 do -- timber joints on the long walls
		box(l, "Joint", a - 0.1, a + 0.1, YL + 0.9, YC - 0.6, -221, -220.92, TIMBER_D, Enum.Material.SmoothPlastic, deco())
		box(l, "Joint", a - 0.1, a + 0.1, YL + 0.9, YC - 0.6, -113.08, -113, TIMBER_D, Enum.Material.SmoothPlastic, deco())
	end
	local glass = { Transparency = 0.72 }
	box(l, "GlassE", 299.5, 299.8, YL, YC, -221, -200, GLASS, Enum.Material.SmoothPlastic, glass)
	box(l, "GlassE", 299.5, 299.8, YL, YC, -184, -113, GLASS, Enum.Material.SmoothPlastic, glass)
	box(l, "GlassHead", 299.5, 299.8, YL + 10, YC, -200, -184, GLASS, Enum.Material.SmoothPlastic, glass)
	for _, b in { -221, -200, -184, -160, -136, -113 } do
		box(l, "Mullion", 299.4, 299.9, YL, YC, b - 0.25, b + 0.25, WHITE, Enum.Material.Metal, deco())
	end
	box(l, "Transom", 299.4, 299.9, YL + 10, YL + 10.4, -221, -113, WHITE, Enum.Material.Metal, deco())
	box(l, "Mat", 289, 299, YL + 0.12, YL + 0.2, -199, -185, Color3.fromRGB(92, 64, 44), Enum.Material.Fabric, deco())
	-- by the door: the security scanner, two palms in dark pots, a luggage cart
	box(l, "Scanner", 292, 296, YL + 0.12, YL + 4.4, -182, -176, CHAR, Enum.Material.Metal)
	box(l, "ScannerBelt", 291.6, 296.4, YL + 2.2, YL + 2.5, -183.5, -174.5, DARK, Enum.Material.Rubber, deco())
	for _, b in { -203.5, -180.5 } do
		if not kitPiece(l, "PottedPalm", 296.2, YL + 0.12, b, 0, 1.7) then
			cyl(l, "Pot", 296.5, b, YL + 0.12, YL + 3.6, 3.4, Color3.fromRGB(40, 26, 20), Enum.Material.SmoothPlastic)
		end
	end
	kitPiece(l, "LuggageCart", 286, YL + 0.12, -206, 200, 0.8)
	-- timber ceiling with the dark ring over the reception, lit from inside the ring
	box(l, "Ceiling", 227, 299.4, YC - 0.5, YC, -221, -113, CEIL, Enum.Material.Wood, deco({ MaterialVariant = OAK }))
	box(l, "Ceiling", 216, 227, YC - 0.5, YC, -221, -127, CEIL, Enum.Material.Wood, deco({ MaterialVariant = OAK }))
	cyl(l, "CeilingRing", 240, -192, YC - 1.6, YC - 0.5, 46, WALNUT, Enum.Material.Wood, deco({ MaterialVariant = OAK }))
	cyl(l, "RingCove", 240, -192, YC - 1.64, YC - 1.6, 43.4, WARM, Enum.Material.Neon, deco())
	cyl(l, "CeilingDisc", 240, -192, YC - 1.8, YC - 1.64, 41, CEIL, Enum.Material.Wood, deco({ MaterialVariant = OAK }))
	local ringGlow = cyl(l, "RingGlow", 240, -192, YC - 1.84, YC - 1.8, 7, Color3.fromRGB(255, 240, 214), Enum.Material.Neon, deco())
	lamp(ringGlow, 60, 0.5)
	-- the reception wall: timber with tall dark panels (sparkle lights), two free dark columns in front
	for i = 0, 6 do
		local b0 = -219 + i * 8.2
		if i % 2 == 1 then
			local p = box(l, "DarkPanel", 216, 216.5, YL, YC - 1.8, b0, b0 + 8, WALNUT, Enum.Material.Wood, deco({ MaterialVariant = OAK }))
			for k = 1, 8 do
				local yy = YL + 1.6 + k * 2.2
				local bb = b0 + 1 + ((k * 37) % 60) / 10
				box(p, "Sparkle", 216.5, 216.56, yy, yy + 0.2, bb, bb + 0.2, Color3.fromRGB(255, 250, 235), Enum.Material.Neon, deco())
			end
		end
	end
	for _, b in { -214, -170 } do
		local col = box(l, "DarkColumn", 232, 234.4, YL + 0.12, YC - 0.5, b - 1.2, b + 1.2, WALNUT, Enum.Material.Wood, { MaterialVariant = OAK })
		for k = 1, 8 do
			local yy = YL + 1.6 + k * 2.2
			box(col, "Sparkle", 234.4, 234.46, yy, yy + 0.2, b - 0.8 + ((k * 23) % 14) / 10, b - 0.6 + ((k * 23) % 14) / 10, Color3.fromRGB(255, 250, 235), Enum.Material.Neon, deco())
		end
	end
	-- three desk pods (generated mesh: white top, oak front, light at the foot); plain boxes if the kit is missing
	for _, b in { -205, -192, -179 } do
		if not prop(l, "Desk", 226, YL + 0.12, b, 1, 0, 1.2) then
			box(l, "Desk", 224, 228, YL + 0.12, YL + 3.6, b - 4.4, b + 4.4, WHITE, Enum.Material.SmoothPlastic)
		end
		box(l, "DeskGlow", 228.3, 228.4, YL + 0.14, YL + 0.3, b - 3.4, b + 3.4, WARM, Enum.Material.Neon, deco())
	end
	local sign = box(l, "DeskSign", 216.6, 216.7, YL + 13.5, YL + 16.5, -198, -186, WHITE, Enum.Material.SmoothPlastic, deco())
	text(sign, Enum.NormalId.Right, "NOVOTEL", Color3.fromRGB(20, 40, 110), 30, Enum.Font.GothamMedium, 0.2)
	-- globe pendants over the desks
	for i, b in { -205, -192, -179 } do
		local ch = prop(l, "Chandelier", 232, YC - 1.75, b, 0, 1, 1.25 + (i % 2) * 0.2, { hang = true, collide = false })
		if ch then
			local src = box(l, "PendantLight", 231.8, 232.2, YC - 9, YC - 8.6, b - 0.2, b + 0.2, WARM, Enum.Material.Neon, deco({ Transparency = 1 }))
			lamp(src, 26, 0.45)
		end
	end
	-- the lounge in front of the desks: round dark rug, round black table with an orchid, four blue tub chairs
	cyl(l, "Rug", 258, -192, YL + 0.12, YL + 0.2, 26, Color3.fromRGB(122, 122, 130), Enum.Material.Carpet, deco({ MaterialVariant = CARPET_V }))
	if not prop(l, "Table", 258, YL + 0.2, -192, 0, 1, 2) then
		cyl(l, "Table", 258, -192, YL + 0.2, YL + 1.5, 7, Color3.fromRGB(40, 32, 30), Enum.Material.SmoothPlastic)
	end
	for i = 0, 3 do
		local ang = math.rad(45 + i * 90)
		local a, b = 258 + math.cos(ang) * 8.8, -192 + math.sin(ang) * 8.8
		if not prop(l, "Chair", a, YL + 0.2, b, -math.cos(ang), -math.sin(ang), 1.35) then
			cyl(l, "Chair", a, b, YL + 0.2, YL + 1.5, 3.6, Color3.fromRGB(150, 180, 216), Enum.Material.Fabric)
		end
	end
	-- the lobby lounge (south half, timber floor): turquoise chairs round low tables on purple rugs, sparkle balls,
	-- the deli counter on the south wall
	for i, pos in { { 248, -146 }, { 272, -146 }, { 248, -127 }, { 272, -127 } } do
		box(l, "PurpleRug", pos[1] - 8, pos[1] + 8, YL + 0.12, YL + 0.18, pos[2] - 6, pos[2] + 6, Color3.fromRGB(96, 60, 150), Enum.Material.Fabric, deco())
		if not prop(l, "Table", pos[1], YL + 0.18, pos[2], 0, 1, 1.15) then
			cyl(l, "LowTable", pos[1], pos[2], YL + 0.18, YL + 1.5, 3.4, Color3.fromRGB(110, 40, 36), Enum.Material.Wood)
		end
		for _, s in { -1, 1 } do
			if not prop(l, "ChairTeal", pos[1] + s * 5.4, YL + 0.18, pos[2], -s, 0, 1.3) then
				box(l, "Cushion", pos[1] + s * 5 - 1.2, pos[1] + s * 5 + 1.2, YL + 0.18, YL + 1.8, pos[2] - 1.3, pos[2] + 1.3, Color3.fromRGB(70, 196, 206), Enum.Material.Fabric)
			end
		end
		for k, off in { { 0, 0, 3.4 }, { 2.6, 1.8, 2.2 }, { -2.2, -1.6, 1.6 } } do
			raw(l, "SparkleBall", Vector3.new(off[3], off[3], off[3]), F * CFrame.new(pos[1] + off[1], YC - 5 - k * 1.7 - (i % 2), pos[2] + off[2]), Color3.fromRGB(255, 252, 240), Enum.Material.Neon, deco({ Shape = Enum.PartType.Ball, Transparency = 0.12 }))
		end
	end
	box(l, "Deli", 258, 292, YL + 0.12, YL + 3.6, -119, -114.5, Color3.fromRGB(60, 44, 36), Enum.Material.Wood)
	box(l, "DeliTop", 257.8, 292.2, YL + 3.6, YL + 3.8, -119.2, -114.3, Color3.fromRGB(32, 30, 30), Enum.Material.SmoothPlastic, deco())
	box(l, "DeliGlass", 262, 280, YL + 3.8, YL + 5.8, -118.6, -115.2, Color3.fromRGB(190, 220, 230), Enum.Material.SmoothPlastic, { Transparency = 0.6 })
	for a = 264, 278, 3.5 do
		box(l, "Pastry", a, a + 1.6, YL + 3.82, YL + 4.3, -117.6, -116.2, Color3.fromRGB(214, 160, 90), Enum.Material.SmoothPlastic, deco())
	end
	local menu = box(l, "DeliBoard", 262, 290, YL + 8, YL + 12, -113.25, -113.1, CHAR, Enum.Material.SmoothPlastic, deco())
	text(menu, Enum.NormalId.Front, "GOURMET BAR", WHITE, 24, Enum.Font.GothamMedium, 0.3)
	for _, a in { 232, 296 } do
		if not kitPiece(l, "SuitePlant", a, YL + 0.12, -116.5, 0, 1.4) then
			cyl(l, "Planter", a, -116.5, YL + 0.12, YL + 3, 2.4, DARK, Enum.Material.SmoothPlastic)
		end
	end
	-- warm light: ceiling spots as lit squares, and six hidden lights at mid height so walls and ceiling catch them
	for _, p in { { 262, -206 }, { 288, -192 }, { 262, -172 }, { 244, -138 }, { 276, -138 } } do
		box(l, "Downlight", p[1] - 0.8, p[1] + 0.8, YC - 0.56, YC - 0.5, p[2] - 0.8, p[2] + 0.8, WARM, Enum.Material.Neon, deco())
	end
	for _, p in { { 250, -206 }, { 284, -206 }, { 268, -178 }, { 240, -146 }, { 268, -134 }, { 290, -150 } } do
		local src = box(l, "LightSource", p[1] - 0.2, p[1] + 0.2, YL + 11.8, YL + 12.2, p[2] - 0.2, p[2] + 0.2, WARM, Enum.Material.Neon, deco({ Transparency = 1 }))
		lamp(src, 60, 0.55, Color3.fromRGB(255, 238, 210))
	end
	-- a timber slat screen between the reception hall and the lounge, a sofa group by the glass
	for a = 236, 260, 2 do
		box(l, "Slat", a, a + 0.9, YL + 0.12, YL + 15, -160.4, -159.6, WALL, Enum.Material.Wood, { MaterialVariant = OAK })
	end
	box(l, "SlatHead", 235.6, 261.3, YL + 15, YL + 15.6, -160.6, -159.4, TIMBER_D, Enum.Material.WoodPlanks, deco())
	prop(l, "Sofa", 284, YL + 0.12, -166, 0, -1, 1.5)
	prop(l, "Sofa", 292.5, YL + 0.12, -169.5, -1, 0, 1.5)
	prop(l, "Table", 283, YL + 0.12, -172, 0, 1, 1.2)
	box(l, "SofaRug", 274, 296, YL + 0.12, YL + 0.18, -180, -162, Color3.fromRGB(128, 128, 136), Enum.Material.Carpet, deco({ MaterialVariant = CARPET_V }))
	prop(l, "Areca", 270, YL + 0.12, -164, 0, 1, 1.5, { collide = false })
	prop(l, "Areca", 220, YL + 0.12, -165, 0, 1, 1.6, { collide = false })
	-- a dark stone border round the reception hall's marble
	local BORDER = Color3.fromRGB(74, 58, 50)
	box(l, "FloorBorder", 229.5, 298, YL + 0.12, YL + 0.135, -220.4, -219.4, BORDER, Enum.Material.SmoothPlastic, deco())
	box(l, "FloorBorder", 229.5, 298, YL + 0.12, YL + 0.135, -162, -161, BORDER, Enum.Material.SmoothPlastic, deco())
	box(l, "FloorBorder", 229.5, 230.5, YL + 0.12, YL + 0.135, -219.4, -162, BORDER, Enum.Material.SmoothPlastic, deco())
end

---------------------------------------------------------------- forecourt and porte-cochere
local function forecourt(root: Instance)
	local f = folder(root, "Forecourt")
	-- paved court from the doors down to the lane. The lane climbs south (about 60.3 at b -176, 61.8 at b -108), so
	-- the main court is one plane falling east (P) and rising south (Q); the door piece only falls east.
	local P, Q = -0.076, 0.025
	local PAVE = Color3.fromRGB(122, 122, 126) -- dark granite (owner's photo)
	local function plane(name: string, a0: number, a1: number, b0: number, b1: number, q: number, bRef: number)
		local ac, bc = (a0 + a1) / 2, (b0 + b1) / 2
		local top = YL + 0.1 + P * (ac - 300) + q * (bc - bRef)
		local xv = F:VectorToWorldSpace(Vector3.new(1, P, 0).Unit)
		local zv = F:VectorToWorldSpace(Vector3.new(0, q, 1).Unit)
		local yv = zv:Cross(xv).Unit
		local pos = F * Vector3.new(ac, top, bc) - yv * 0.5
		raw(f, name, Vector3.new(a1 - a0 + 0.1, 1, b1 - b0), CFrame.fromMatrix(pos, xv, yv), PAVE, Enum.Material.Pavement, { MaterialVariant = GRANITE_V })
	end
	plane("Paving", 300, 349, -180, -108, Q, -180)
	plane("PavingN", 300, 331, -214, -180, 0, -180)
	plane("PavingNW", 300, 322, -222, -214, 0, -180)
	box(f, "Fill", 300, 349, 54, 58.6, -180, -108, STONE_D, Enum.Material.Concrete)
	box(f, "FillN", 300, 331, 54, 60.1, -214, -180, STONE_D, Enum.Material.Concrete)
	box(f, "FillNW", 300, 322, 54, 60.8, -222, -214, STONE_D, Enum.Material.Concrete)
	box(f, "KerbN", 330.4, 331, 60.1, YL - 1.6, -214, -180, STONE, Enum.Material.Concrete)
	box(f, "KerbN3", 322, 330.4, 60.1, YL - 1.3, -214, -213.4, STONE, Enum.Material.Concrete)
	box(f, "KerbN4", 321.4, 322, 60.8, YL - 1.0, -222, -214, STONE, Enum.Material.Concrete)
	box(f, "KerbN2", 300, 321.4, 60.8, YL + 0.7, -222, -221.4, STONE, Enum.Material.Concrete)
	-- (nothing is planted against the facade; a black polished strip runs along its foot)
	box(f, "BlackStrip", 300, 303, YL + 0.1, YL + 0.16, -221, -112, Color3.fromRGB(26, 26, 30), Enum.Material.SmoothPlastic, deco({ Reflectance = 0.2 }))
	local function paveY(a: number, b: number): number
		return YL + 0.1 + P * (a - 300) + Q * (b + 180)
	end
	local function groundY(a: number, b: number): number -- the map's ground under a point of the court
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = { root, workspace.Yangon1to1.Landmarks, workspace.Yangon1to1.Green }
		local o = F * Vector3.new(a, 100, b)
		local r = workspace:Raycast(o, Vector3.new(0, -70, 0), rp)
		return if r then r.Position.Y else YL - 3
	end
	-- The court to the road is one flat paved surface (Novotel-3.jpg: no lawn). The map's grass between the hotel's
	-- lane and Pyay Road becomes paving; the old terrain is kept in ServerStorage.NovotelOld (TerrainBefore).
	do
		local store = SSv:FindFirstChild("NovotelOld") or Instance.new("Folder")
		store.Name = "NovotelOld"
		store.Parent = SSv
		local c0, c1 = F * Vector3.new(346, 50, -250), F * Vector3.new(409, 70, -95)
		local lo = Vector3.new(math.min(c0.X, c1.X) - 60, 48, math.min(c0.Z, c1.Z) - 30)
		local hi = Vector3.new(math.max(c0.X, c1.X) + 60, 72, math.max(c0.Z, c1.Z) + 30)
		if not store:FindFirstChild("TerrainBefore") then
			local r0 = Vector3int16.new(math.floor(lo.X / 4), math.floor(lo.Y / 4), math.floor(lo.Z / 4))
			local r1 = Vector3int16.new(math.ceil(hi.X / 4), math.ceil(hi.Y / 4), math.ceil(hi.Z / 4))
			local saved = workspace.Terrain:CopyRegion(Region3int16.new(r0, r1))
			saved.Name = "TerrainBefore"
			saved:SetAttribute("Corner", Vector3.new(r0.X, r0.Y, r0.Z))
			saved.Parent = store
		end
		for a = 346, 408, 4 do
			for b = -250, -96, 4 do
				local c = F * Vector3.new(a, 60, b)
				local x0, z0 = math.floor(c.X / 4) * 4, math.floor(c.Z / 4) * 4
				workspace.Terrain:ReplaceMaterial(Region3.new(Vector3.new(x0 - 4, 48, z0 - 4), Vector3.new(x0 + 8, 72, z0 + 8)), 4, Enum.Material.Grass, Enum.Material.Pavement)
			end
			task.wait()
		end
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = { root, workspace.Yangon1to1.Landmarks, workspace.Yangon1to1.Green }
		local function top(a: number, b: number): (number?, boolean)
			local r = workspace:Raycast(F * Vector3.new(a, 100, b), Vector3.new(0, -70, 0), rp)
			if not r then
				return nil, false
			end
			return r.Position.Y, r.Instance:IsA("Terrain")
		end
		for b = -248, -98, 4 do
			for a = 348, 408, 4 do
				local y, isTerrain = top(a, b)
				if y and isTerrain then
					-- the built surfaces to the west and east of this cell along the row
					local hw, dw, he, de
					for k = 1, 16 do
						local yy, t = top(a - k * 4, b)
						if yy and not t then
							hw, dw = yy, k
							break
						end
					end
					for k = 1, 16 do
						local yy, t = top(a + k * 4, b)
						if yy and not t then
							he, de = yy, k
							break
						end
					end
					local target = if hw and he then hw + (he - hw) * dw / (dw + de) elseif hw then hw else he
					local near = math.min(dw or 99, de or 99)
					if target and near >= 2 and target - 0.35 > y then
						local c = F * Vector3.new(a, 0, b)
						local t1 = target - 0.35
						workspace.Terrain:FillBlock(CFrame.new(c.X, (y - 3 + t1) / 2, c.Z) * F.Rotation, Vector3.new(4.4, t1 - (y - 3), 4.4), Enum.Material.Pavement)
					end
				end
			end
			task.wait()
		end
	end
	-- three smooth mirror-bronze round columns on dark granite drums along the box's front edge
	local BX1, BB0, BB1 = 328, -202, -152
	for _, b in { BB0 + 3, (BB0 + BB1) / 2, BB1 - 3 } do
		local a = BX1 - 4
		local py = paveY(a, math.max(b, -180))
		cyl(f, "ColumnDrum", a, b, py - 0.4, py + 3.2, 4.6, Color3.fromRGB(44, 44, 48), Enum.Material.Granite, { CanTouch = false })
		cyl(f, "Column", a, b, py + 3.2, YC, 3.8, Color3.fromRGB(176, 132, 84), Enum.Material.Metal, { Reflectance = 0.45, CanTouch = false, CastShadow = true })
		for _, yy in { py + 9, py + 15 } do
			cyl(f, "ColumnRing", a, b, yy, yy + 0.12, 3.86, Color3.fromRGB(120, 88, 56), Enum.Material.Metal, deco())
		end
		local up = night(box(f, "ColumnUplight", a + 2.9, a + 3.5, py + 0.1, py + 0.3, b - 0.3, b + 0.3, WARM, Enum.Material.SmoothPlastic, deco()))
		nightLamp(up, 16, 0.9, Color3.fromRGB(255, 196, 120))
	end
	-- the ceiling: flat white with downlights; a stepped round recess with two lit rings, a black lattice ring, a
	-- white disc and one long gold pendant
	box(f, "Soffit", 300, BX1, YC - 0.5, YC, BB0, BB1, Color3.fromRGB(246, 244, 238), Enum.Material.SmoothPlastic, deco())
	local rc = { 314, (BB0 + BB1) / 2 }
	cyl(f, "SoffitRing", rc[1], rc[2], YC - 0.9, YC - 0.5, 25, Color3.fromRGB(246, 244, 238), Enum.Material.SmoothPlastic, deco())
	night(cyl(f, "SoffitRingGlow", rc[1], rc[2], YC - 0.96, YC - 0.9, 23.4, Color3.fromRGB(255, 232, 190), Enum.Material.SmoothPlastic, deco()))
	cyl(f, "SoffitLattice", rc[1], rc[2], YC - 1.2, YC - 0.96, 21, Color3.fromRGB(30, 28, 28), Enum.Material.DiamondPlate, deco())
	night(cyl(f, "SoffitRingGlow", rc[1], rc[2], YC - 1.26, YC - 1.2, 13.4, Color3.fromRGB(255, 232, 190), Enum.Material.SmoothPlastic, deco()))
	cyl(f, "SoffitDisc", rc[1], rc[2], YC - 1.4, YC - 1.26, 12, Color3.fromRGB(246, 244, 238), Enum.Material.SmoothPlastic, deco())
	prop(f, "Chandelier", rc[1], YC - 1.4, rc[2], 0, 1, 1.5, { hang = true, collide = false })
	for _, a in { 305, 323 } do
		for b = BB0 + 6, BB1 - 6, 9.5 do
			night(cyl(f, "Downlight", a, b, YC - 0.56, YC - 0.5, 1, Color3.fromRGB(255, 244, 220), Enum.Material.SmoothPlastic, deco()))
		end
	end
	local glow = box(f, "CanopyLight", rc[1] - 1, rc[1] + 1, YC - 6, YC - 5.6, rc[2] - 1, rc[2] + 1, WARM, Enum.Material.SmoothPlastic, deco({ Transparency = 1 }))
	lamp(glow, 44, 0.5)
	-- the scanner arch and its table at the main doors (guest photos)
	box(f, "ScannerArch", 303.4, 304.2, YL + 0.1, YL + 7.2, -183.6, -183, Color3.fromRGB(236, 236, 232), Enum.Material.SmoothPlastic, deco({ CanCollide = true }))
	box(f, "ScannerArch", 303.4, 304.2, YL + 0.1, YL + 7.2, -180.4, -179.8, Color3.fromRGB(236, 236, 232), Enum.Material.SmoothPlastic, deco({ CanCollide = true }))
	box(f, "ScannerArch", 303.4, 304.2, YL + 6.6, YL + 7.2, -183.6, -179.8, Color3.fromRGB(236, 236, 232), Enum.Material.SmoothPlastic, deco())
	-- the second door, right (north) of the box: beige wall, bronze-framed glass doors, a thin flat canopy with small
	-- lit NOVOTEL letters on a dark band, a disc-top lamp on each side
	box(f, "SideDoorWall", 300, 300.5, YL, YC, -221, BB0, CHAMP, Enum.Material.SmoothPlastic, deco())
	box(f, "SideDoorGlass", 300.5, 300.7, YL + 0.1, YL + 8.6, -216, -208, Color3.fromRGB(70, 96, 104), Enum.Material.SmoothPlastic, deco({ Reflectance = 0.1 }))
	for _, b in { -216, -212, -208 } do
		box(f, "SideDoorFrame", 300.5, 300.9, YL + 0.1, YL + 8.8, b - 0.15, b + 0.15, BRONZE, Enum.Material.Metal, deco())
	end
	box(f, "SideCanopy", 300.5, 306.5, YL + 8.8, YL + 9.3, -219.5, -204.5, CHAMP, Enum.Material.SmoothPlastic, deco({ CastShadow = true }))
	local sg = box(f, "EntranceSign", 306.5, 306.7, YL + 9.3, YL + 11.6, -218.5, -205.5, Color3.fromRGB(70, 72, 78), Enum.Material.SmoothPlastic, deco())
	text(sg, Enum.NormalId.Right, "NOVOTEL", Color3.fromRGB(255, 255, 255), 30, Enum.Font.GothamMedium, 0)
	local function discLamp(a: number, b: number)
		local y = groundY(a, b)
		cyl(f, "LampPole", a, b, y, y + 11, 0.35, Color3.fromRGB(60, 62, 66), Enum.Material.Metal, deco({ CanCollide = true }))
		local d = night(cyl(f, "LampDisc", a, b, y + 11, y + 11.35, 3.2, Color3.fromRGB(250, 250, 246), Enum.Material.SmoothPlastic, deco()))
		nightLamp(d, 22, 0.8, Color3.fromRGB(255, 248, 232))
	end
	discLamp(309, -220.5)
	discLamp(309, -203.5)
	car(f, "Traffic_F_lexis_lx700", 316, paveY(316, -170), -170, 0)

	-- three black granite basins with rounded corners in a row parallel to the front, each in line with a column;
	-- a grid of small jets, lit red / green / white at night (official photos; the owner's dusk photo)
	local JET = { Color3.fromRGB(255, 90, 80), Color3.fromRGB(120, 255, 150), Color3.fromRGB(240, 246, 255) }
	for i, bc in { BB1 - 3, (BB0 + BB1) / 2, BB0 + 3 } do
		local a0, a1, b0, b1 = 334, 347, bc - 7.5, bc + 7.5
		local y = paveY(340, math.max(bc, -180)) - 0.2
		box(f, "BasinStep", a0 - 0.8, a1 + 0.8, y - 2.4, y + 0.5, b0 - 0.8, b1 + 0.8, Color3.fromRGB(34, 34, 38), Enum.Material.Granite, { CanTouch = false })
		box(f, "Basin", a0, a1, y + 0.5, y + 1.4, b0, b1, Color3.fromRGB(22, 22, 26), Enum.Material.SmoothPlastic, { CanTouch = false, Reflectance = 0.15 })
		box(f, "BasinWater", a0 + 0.8, a1 - 0.8, y + 1.4, y + 1.48, b0 + 0.8, b1 - 0.8, Color3.fromRGB(34, 50, 58), Enum.Material.SmoothPlastic, deco({ Reflectance = 0.3 }))
		for ja = 0, 4 do
			for jb = 0, 5 do
				local h = 1.6 + ((ja * 3 + jb * 5 + i) % 4) * 0.8
				local j = night(cyl(f, "Jet", a0 + 1.9 + ja * 2.3, b0 + 1.6 + jb * 2.36, y + 1.48, y + 1.48 + h, 0.3, Color3.fromRGB(232, 244, 255), Enum.Material.SmoothPlastic, deco({ Transparency = 0.4 })))
				if ja == 2 and jb == 2 then
					nightLamp(j, 16, 1.1, JET[i])
				end
			end
		end
	end

	-- the road edge (day photos): a low clipped hedge, shrub balls, fat fan palms and one row of steel flagpoles with
	-- gold ball tops, parallel to Pyay Road; twelve cars' worth of parking by the palms north of the way in
	local FLAGS = { { Color3.fromRGB(245, 245, 240), Color3.fromRGB(245, 245, 240) }, { Color3.fromRGB(250, 205, 60), Color3.fromRGB(40, 130, 80) }, { Color3.fromRGB(30, 70, 150), Color3.fromRGB(30, 70, 150) }, { Color3.fromRGB(200, 40, 50), Color3.fromRGB(245, 245, 240) }, { Color3.fromRGB(40, 130, 80), Color3.fromRGB(245, 245, 240) } }
	for i = 0, 13 do
		local a, b = 396, -172 + i * 5.4
		local y = groundY(a, b)
		cyl(f, "Flagpole", a, b, y - 0.3, y + 28, 0.45, Color3.fromRGB(214, 216, 220), Enum.Material.Metal, deco({ CanCollide = true, Reflectance = 0.2 }))
		raw(f, "FlagBall", Vector3.new(0.9, 0.9, 0.9), F * CFrame.new(a, y + 28.4, b), Color3.fromRGB(220, 180, 80), Enum.Material.Metal, deco({ Shape = Enum.PartType.Ball }))
		local c = FLAGS[i % #FLAGS + 1]
		box(f, "Flag", a - 0.05, a + 0.05, y + 24.4, y + 27.2, b + 0.3, b + 4.6, c[1], Enum.Material.Fabric, deco())
		box(f, "Flag", a - 0.05, a + 0.05, y + 21.6, y + 24.4, b + 0.3, b + 4.6, c[2], Enum.Material.Fabric, deco())
	end
	local gk2 = SSv:FindFirstChild("GreenEdgeKit")
	for _, seg in { { -174, -98 }, { -250, -204 } } do
		local n = 0
		for b = seg[1], seg[2], 5 do
			n += 1
			local y = groundY(404, b)
			box(f, "Hedge", 406, 408.4, y - 0.3, y + 1.9, b - 2.5, b + 2.5, Color3.fromRGB(52, 104, 48), Enum.Material.Grass, deco())
			if n % 2 == 0 then
				green(f, gk2, "BUSH", 402.5, y - 0.2, b, b * 17, 0.8)
			end
			if n % 4 == 1 then
				green(f, RSv:FindFirstChild("RoadsideKit"), "ToddyPalm", 403, y - 0.4, b + 2.5, b * 29, 0.62)
			end
		end
	end
	for i = 0, 5 do
		local b = -246 + i * 7.4
		car(f, EVERYDAY[(i * 3 + 2) % #EVERYDAY + 1], 392, groundY(392, b), b, 90)
	end

	-- THE GATE on Pyay Road (video frame, Sept 2026): an open drive with two navy totems (white top band NOVOTEL, then
	-- YANGON MAX and Welcome), a red and white boom pole standing raised, cones; beside it the low block with a grid of
	-- small sign boxes. (The real second totem stands on an island in the middle of the drive; here it stands on the
	-- north corner so the map's lane stays clear.)
	local gate = folder(f, "Gate")
	local function totem(a: number, b: number)
		local y = groundY(a, b)
		box(gate, "TotemPlinth", a - 1.1, a + 1.1, y - 0.3, y + 2, b - 2.4, b + 2.4, Color3.fromRGB(40, 40, 44), Enum.Material.Granite, { CanTouch = false })
		local body = box(gate, "Totem", a - 0.5, a + 0.5, y + 2, y + 11.4, b - 1.8, b + 1.8, Color3.fromRGB(34, 48, 96), Enum.Material.SmoothPlastic, { CanTouch = false })
		local top = box(gate, "TotemTop", a - 0.52, a + 0.52, y + 11.4, y + 13.4, b - 1.82, b + 1.82, Color3.fromRGB(246, 246, 244), Enum.Material.SmoothPlastic, deco())
		for _, face in { Enum.NormalId.Right, Enum.NormalId.Left } do
			text(top, face, "NOVOTEL", Color3.fromRGB(34, 48, 96), 40, Enum.Font.GothamMedium, 0.6)
			local gui = Instance.new("SurfaceGui")
			gui.Face = face
			gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			gui.PixelsPerStud = 40
			gui.LightInfluence = 0.6
			gui.Parent = body
			for k, row in { { "YANGON", 0.08, 0.11 }, { "MAX", 0.2, 0.11 }, { "Welcome", 0.5, 0.07 } } do
				local t = Instance.new("TextLabel")
				t.Size = UDim2.fromScale(0.8, row[3])
				t.Position = UDim2.fromScale(0.1, row[2])
				t.BackgroundTransparency = 1
				t.Text = row[1]
				t.TextColor3 = Color3.fromRGB(246, 246, 244)
				t.Font = if k == 3 then Enum.Font.Gotham else Enum.Font.GothamMedium
				t.TextScaled = true
				t.Parent = gui
			end
		end
		if b > -190 then -- the yellow arrow strip low on the pavement-side totem
			box(gate, "TotemArrow", a + 0.5, a + 0.56, y + 3, y + 3.6, b - 1.2, b + 1.2, Color3.fromRGB(240, 200, 50), Enum.Material.SmoothPlastic, deco())
		end
	end
	totem(404, -179)
	totem(404, -202)
	do -- the boom: a yellow-topped post and the red and white pole standing raised
		local a, b = 398, -201
		local y = groundY(a, b)
		box(gate, "BoomPost", a - 0.6, a + 0.6, y, y + 3.4, b - 0.6, b + 0.6, Color3.fromRGB(236, 236, 232), Enum.Material.Metal, { CanTouch = false })
		box(gate, "BoomPostTop", a - 0.62, a + 0.62, y + 3.4, y + 3.9, b - 0.62, b + 0.62, Color3.fromRGB(240, 200, 50), Enum.Material.SmoothPlastic, deco())
		local arm = raw(gate, "BoomArm", Vector3.new(0.3, 12, 0.3), F * CFrame.new(a, y + 3.2, b + 0.5) * CFrame.Angles(math.rad(12), 0, 0) * CFrame.new(0, 6, 0), Color3.fromRGB(246, 246, 244), Enum.Material.Metal, deco())
		for k = -2, 2 do
			raw(gate, "BoomStripe", Vector3.new(0.32, 1.2, 0.32), arm.CFrame * CFrame.new(0, k * 2.4, 0), Color3.fromRGB(206, 44, 40), Enum.Material.Metal, deco())
		end
		for k = 0, 2 do
			local ca, cb = 384 - k * 4, -199.5
			local cy = groundY(ca, cb)
			raw(gate, "Cone", Vector3.new(1, 2, 1), F * CFrame.new(ca, cy + 1, cb), Color3.fromRGB(236, 110, 40), Enum.Material.SmoothPlastic, deco())
		end
	end
	do -- the low sign block north of the way in: beige panels below, a grid of small lit sign boxes above
		local a0, a1, b0, b1 = 372, 396, -216, -206
		local y = groundY(384, -211)
		box(gate, "SignBlock", a0, a1, y - 0.3, y + 9, b0, b1, CHAMP, Enum.Material.SmoothPlastic, { CanTouch = false, CastShadow = true })
		local NAMES = { "CITY POST", "SPA", "PAY", "TRAVEL", "CAFE", "GOLD", "MOBILE", "CLINIC", "TOURS", "BAKERY", "EXPRESS", "STUDIO" }
		for r = 0, 2 do
			for c = 0, 3 do
				local sa = a0 + 1 + c * 5.7
				local sy = y + 4.4 + r * 1.5
				local bx = box(gate, "SignBox", sa, sa + 5, sy, sy + 1.3, b1, b1 + 0.2, Color3.fromRGB(240, 240, 236), Enum.Material.SmoothPlastic, deco())
				text(bx, Enum.NormalId.Back, NAMES[r * 4 + c + 1], Color3.fromRGB(40, 60, 120), 40, Enum.Font.GothamBold, 0.3)
			end
		end
		local hy = groundY(368, -211)
		cyl(gate, "Hydrant", 368, -208, hy, hy + 2.4, 1, Color3.fromRGB(196, 40, 36), Enum.Material.Metal, deco({ CanCollide = true }))
	end

end

---------------------------------------------------------------- pool deck (6th floor) and the roof walk from the lift
local function poolDeck(root: Instance)
	local d = folder(root, "PoolDeck")
	local y0, y1 = Y6 - 3, Y6
	-- deck round the pool (main a 244..340, b -78..-52; shallow wing a 244..290, b -52..-34)
	box(d, "DeckN", 232, 348, y0, y1, -112, -78, Color3.fromRGB(230, 214, 200), Enum.Material.WoodPlanks, { MaterialVariant = DECK_V })
	box(d, "DeckS", 232, 348, y0, y1, -34, -17, Color3.fromRGB(236, 214, 204), Enum.Material.Brick, { MaterialVariant = PAVER_V })
	box(d, "DeckS2", 232, 348, y0, y1, -17, -6, Color3.fromRGB(236, 214, 204), Enum.Material.Brick, { MaterialVariant = PAVER_V })
	box(d, "DeckW", 232, 244, y0, y1, -78, -34, Color3.fromRGB(230, 214, 200), Enum.Material.WoodPlanks, { MaterialVariant = DECK_V })
	box(d, "DeckE", 340, 348, y0, y1, -78, -52, Color3.fromRGB(236, 214, 204), Enum.Material.Brick, { MaterialVariant = PAVER_V })
	box(d, "DeckSE", 290, 348, y0, y1, -52, -34, Color3.fromRGB(236, 214, 204), Enum.Material.Brick, { MaterialVariant = PAVER_V })
	box(d, "PoolFloor", 244, 340, y0, y0 + 0.2, -78, -52, Color3.fromRGB(226, 246, 248), Enum.Material.CeramicTiles, { MaterialVariant = POOL_V })
	box(d, "PoolFloor", 244, 290, y0, y0 + 0.2, -52, -34, Color3.fromRGB(226, 246, 248), Enum.Material.CeramicTiles, { MaterialVariant = POOL_V })
	local water = { Transparency = 0.45, Reflectance = 0.25, CanCollide = false, CanTouch = false }
	box(d, "Water", 244, 340, y0 + 0.2, y1 - 0.4, -78, -52, WATER, Enum.Material.Glass, water)
	box(d, "Water", 244, 290, y0 + 0.2, y1 - 0.4, -51.95, -34, WATER, Enum.Material.Glass, water)
	for _, e in { { 244, 340, -78.3, -78 }, { 290, 340, -52, -51.7 }, { 244, 290, -34, -33.7 } } do
		box(d, "Coping", e[1], e[2], y1, y1 + 0.12, e[3], e[4], WHITE, Enum.Material.SmoothPlastic, deco())
	end
	-- glass rail round the deck's open edges, hedge planters along the north edge
	local rail = { Transparency = 0.7, Reflectance = 0.15 }
	box(d, "Rail", 347.7, 348, y1, y1 + 3.8, -112, -6, GLASS, Enum.Material.SmoothPlastic, rail)
	box(d, "Rail", 232, 347.7, y1, y1 + 3.8, -6.3, -6, GLASS, Enum.Material.SmoothPlastic, rail)
	box(d, "Rail", 300.5, 347.7, y1, y1 + 3.8, -112, -111.7, GLASS, Enum.Material.SmoothPlastic, rail)
	for a = 306, 340, 17 do
		box(d, "Planter", a, a + 12, y1, y1 + 1.6, -110.5, -107.5, Color3.fromRGB(96, 100, 104), Enum.Material.Concrete)
		box(d, "Soil", a + 0.3, a + 11.7, y1 + 1.3, y1 + 1.62, -110.2, -107.8, Color3.fromRGB(70, 52, 40), Enum.Material.Ground, deco())
		shrubRow(d, a + 0.6, a + 11.4, -109, -109, y1 + 1.5, 3.6)
	end
	-- loungers (blue pads on dark frames) along both long sides, square blue umbrellas, palms in planters
	local function lounger(a: number, b0: number, dir: number)
		-- dir +1: head toward -b (north side, feet to the pool); -1: the other way
		if not prop(d, "Lounger", a + 1.3, y1, b0 + 3.5, 0, -dir, 1.5) then
			box(d, "Lounger", a, a + 2.6, y1 + 0.5, y1 + 0.9, b0, b0 + 7, BLUE, Enum.Material.Fabric)
		end
	end
	local function umbrella(a: number, b: number)
		if not prop(d, "Parasol", a, y1, b, 0, 1, 1.15, { shadow = true }) then
			cyl(d, "UmbrellaPole", a, b, y1, y1 + 8.6, 0.3, Color3.fromRGB(200, 200, 204), Enum.Material.Metal, deco({ CanCollide = true }))
			box(d, "Umbrella", a - 5, a + 5, y1 + 7.6, y1 + 7.9, b - 5, b + 5, BLUE, Enum.Material.Fabric, deco())
		end
	end
	for a = 250, 334, 12 do
		lounger(a, -90, 1)
		lounger(a + 5.4, -90, 1)
		prop(d, "SideTable", a + 4, y1, -89, 0, 1, 1.3)
	end
	for a = 296, 332, 12 do
		lounger(a, -48, -1)
		lounger(a + 5.4, -48, -1)
		prop(d, "SideTable", a + 4, y1, -42, 0, 1, 1.3)
	end
	for a = 259, 331, 24 do
		umbrella(a + 3.3, -94)
	end
	for _, pos in { { 247, -100 }, { 294, -104 }, { 342, -100 }, { 342, -40 } } do
		box(d, "PalmPlanter", pos[1] - 2.2, pos[1] + 2.2, y1, y1 + 2.2, pos[2] - 2.2, pos[2] + 2.2, Color3.fromRGB(96, 100, 104), Enum.Material.Concrete)
		if not green(d, SSv:FindFirstChild("GreenEdgeKit"), "FANPALM", pos[1], y1 + 2.1, pos[2], pos[1] * 13, 0.85) then
			kitPiece(d, "PottedPalm", pos[1], y1 + 2.2, pos[2], 0, 2.2)
		end
	end
	-- two white cabanas with blue daybeds on the terracotta side
	for _, a in { 300, 322 } do
		if not prop(d, "Cabana", a + 5, y1, -26, 0, -1, 1.25, { shadow = true }) then
			box(d, "CabanaBed", a + 1, a + 9, y1, y1 + 1.4, -29, -23, BLUE, Enum.Material.Fabric)
		end
	end
	-- pool details: dark lane lines on the floor, lights under the water, a chrome ladder
	for b = -73, -57, 8 do
		box(d, "LaneLine", 250, 334, y0 + 0.2, y0 + 0.24, b - 0.4, b + 0.4, Color3.fromRGB(20, 70, 150), Enum.Material.SmoothPlastic, deco())
	end
	for a = 256, 328, 24 do
		local pl = box(d, "PoolLight", a - 0.6, a + 0.6, y0 + 0.9, y0 + 1.7, -77.98, -77.9, Color3.fromRGB(210, 250, 255), Enum.Material.Neon, deco())
		lamp(pl, 22, 1.1, Color3.fromRGB(150, 235, 255))
	end
	for _, la in { 337.2, 338.8 } do
		cyl(d, "Ladder", la, -51.4, y1 - 2, y1 + 2.6, 0.22, Color3.fromRGB(214, 216, 220), Enum.Material.Metal, deco({ Reflectance = 0.2 }))
	end
	-- stools at the bar, bottles on the back shelf
	for b = -67, -47, 5 do
		prop(d, "Stool", 242.4, y1, b, -1, 0, 1.15, { collide = false })
	end
	box(d, "BarShelf", 233.2, 234.4, y1 + 4.6, y1 + 4.8, -66, -48, TIMBER_D, Enum.Material.Wood, deco())
	box(d, "BarShelf", 233.2, 234.4, y1 + 6.4, y1 + 6.6, -66, -48, TIMBER_D, Enum.Material.Wood, deco())
	for k = 0, 17 do
		local hue = ({ Color3.fromRGB(40, 110, 60), Color3.fromRGB(150, 90, 30), Color3.fromRGB(210, 210, 220), Color3.fromRGB(120, 30, 40), Color3.fromRGB(40, 70, 130) })[k % 5 + 1]
		local yy = y1 + (if k % 2 == 0 then 4.8 else 6.6)
		cyl(d, "Bottle", 233.8, -65.4 + k * 1, yy, yy + 1 + (k % 3) * 0.15, 0.36, hue, Enum.Material.Glass, deco({ Transparency = 0.15 }))
	end
	box(d, "BarCounterTop", 238.6, 241.6, y1 + 3.6, y1 + 3.8, -70.4, -43.6, TIMBER, Enum.Material.Wood, deco({ MaterialVariant = OAK }))
	-- the pool bar pavilion at the west end (white, gold lattice screen)
	box(d, "BarBack", 232, 233, y1, y1 + 9, -74, -40, WHITE, Enum.Material.SmoothPlastic)
	box(d, "BarRoof", 232, 243, y1 + 9, y1 + 9.6, -75, -39, WHITE, Enum.Material.SmoothPlastic)
	box(d, "BarCounter", 239, 241, y1, y1 + 3.6, -70, -44, WHITE, Enum.Material.SmoothPlastic)
	box(d, "BarLattice", 233, 233.2, y1 + 1, y1 + 8, -66, -48, Color3.fromRGB(196, 160, 70), Enum.Material.DiamondPlate, deco())
	for _, b in { -74.5, -39.5 } do
		box(d, "BarPost", 242.2, 242.8, y1, y1 + 9, b - 0.3, b + 0.3, WHITE, Enum.Material.SmoothPlastic)
	end
	-- the walk from the lift over the front block's roof to the deck
	box(d, "RoofWalk", 226, 240, Y6, Y6 + 0.15, -126, -112, DECK, Enum.Material.WoodPlanks, deco({ CanCollide = true, CanQuery = true }))
	local sg = box(d, "PoolSign", 232.2, 232.4, y1 + 10, y1 + 12.4, -68, -46, WHITE, Enum.Material.SmoothPlastic, deco())
	text(sg, Enum.NormalId.Right, "POOL BAR", BLUE, 24, Enum.Font.GothamMedium, 0.3)
end

---------------------------------------------------------------- the court (tennis + basketball lines, as on the photo)
local function court(root: Instance)
	local c = folder(root, "Court")
	local y = Y6
	local ACR = Enum.Material.Concrete
	local RED_T, GREEN_T = Color3.fromRGB(186, 72, 56), Color3.fromRGB(44, 128, 72)
	box(c, "Surround", 128, 232, y - 0.3, y, -72, -17, RED_T, ACR)
	box(c, "CourtDeckS", 128, 232, y - 3, y, -17, -6, RED_T, ACR)
	-- tennis court 71.3 x 32.9 (doubles), centred a 180, b -40
	local ca, cb = 180, -40
	local L, W, S = 35.65, 16.45, 12.35 -- half length, half width (doubles), singles half width
	box(c, "Green", ca - L - 9, ca + L + 9, y, y + 0.04, cb - W - 5, cb + W + 5, GREEN_T, ACR, deco())
	local function line(a0, a1, b0, b1, color)
		box(c, "Line", a0, a1, y + 0.04, y + 0.08, b0, b1, color or LINE_W, Enum.Material.SmoothPlastic, deco())
	end
	local t = 0.25
	line(ca - L, ca + L, cb - W - t, cb - W + t) line(ca - L, ca + L, cb + W - t, cb + W + t)
	line(ca - L, ca + L, cb - S - t, cb - S + t) line(ca - L, ca + L, cb + S - t, cb + S + t)
	line(ca - L - t, ca - L + t, cb - W, cb + W) line(ca + L - t, ca + L + t, cb - W, cb + W)
	line(ca - 19.2 - t, ca - 19.2 + t, cb - S, cb + S) line(ca + 19.2 - t, ca + 19.2 + t, cb - S, cb + S)
	line(ca - 19.2, ca + 19.2, cb - t, cb + t)
	-- the net
	for _, b in { cb - W - 2.7, cb + W + 2.7 } do
		cyl(c, "NetPost", ca, b, y, y + 3.4, 0.4, CHAR, Enum.Material.Metal)
	end
	local net = box(c, "Net", ca - 0.05, ca + 0.05, y + 0.3, y + 3.1, cb - W - 2.7, cb + W + 2.7, Color3.fromRGB(30, 30, 32), Enum.Material.SmoothPlastic, { Transparency = 1 })
	tex(net, TEX.mesh, 1.6, 1.6, { Enum.NormalId.Left, Enum.NormalId.Right }, Color3.fromRGB(24, 24, 26), true)
	box(c, "NetTape", ca - 0.1, ca + 0.1, y + 3.1, y + 3.3, cb - W - 2.7, cb + W + 2.7, WHITE, Enum.Material.Fabric, deco())
	-- basketball lines in yellow (boundary and a three-point arc at each end) and a hoop at each end
	local BL, BW = 42, 21.5
	line(ca - BL, ca + BL, cb - BW - t, cb - BW + t, LINE_Y) line(ca - BL, ca + BL, cb + BW - t, cb + BW + t, LINE_Y)
	line(ca - BL - t, ca - BL + t, cb - BW, cb + BW, LINE_Y) line(ca + BL - t, ca + BL + t, cb - BW, cb + BW, LINE_Y)
	for _, s in { -1, 1 } do
		local hoopA = ca + s * (BL - 4.7)
		local R = 20.2
		for k = -8, 7 do
			local t0, t1 = math.rad(k * 10), math.rad((k + 1) * 10)
			local a0, b0 = hoopA - s * math.cos(t0) * R, cb + math.sin(t0) * R
			local a1, b1 = hoopA - s * math.cos(t1) * R, cb + math.sin(t1) * R
			local mid = F * CFrame.new((a0 + a1) / 2, y + 0.06, (b0 + b1) / 2)
			local dir = F:VectorToWorldSpace(Vector3.new(a1 - a0, 0, b1 - b0))
			raw(c, "Arc", Vector3.new(0.5, 0.04, dir.Magnitude + 0.1), CFrame.lookAt(mid.Position, mid.Position + dir), LINE_Y, Enum.Material.SmoothPlastic, deco())
		end
		-- the hoop (generated mesh: post, arm, glass board, rim and net); its rim over the court, 4.7 in from the line
		if not prop(c, "Hoop", ca + s * (BL + 1.4), y, cb, -s, 0, 1.5) then
			cyl(c, "HoopPole", ca + s * (BL + 3), cb, y, y + 10.5, 0.7, CHAR, Enum.Material.Metal)
		end
	end
	-- floodlights on four masts, two benches by the fence
	for _, pp in { { 134, -68 }, { 226, -68 }, { 134, -10 }, { 226, -10 } } do
		cyl(c, "Mast", pp[1], pp[2], y, y + 26, 0.7, Color3.fromRGB(196, 198, 202), Enum.Material.Metal, deco({ CanCollide = true }))
		local headCF = CFrame.lookAt((F * CFrame.new(pp[1], y + 26, pp[2])).Position, (F * CFrame.new(ca, y, cb)).Position)
		local hd = raw(c, "Floodlight", Vector3.new(3.4, 1.8, 0.7), headCF, Color3.fromRGB(60, 62, 66), Enum.Material.Metal, deco())
		raw(c, "FloodLens", Vector3.new(3, 1.4, 0.1), headCF * CFrame.new(0, 0, -0.4), Color3.fromRGB(255, 250, 235), Enum.Material.Neon, deco())
		local sl = Instance.new("SpotLight")
		sl.Face, sl.Angle, sl.Range, sl.Brightness, sl.Color = Enum.NormalId.Front, 80, 60, 1.2, Color3.fromRGB(255, 248, 230)
		sl.Parent = hd
	end
	for _, ba in { 160, 200 } do
		box(c, "BenchSeat", ba - 5, ba + 5, y + 1.5, y + 1.75, -69.6, -68, TIMBER, Enum.Material.WoodPlanks, deco({ CanCollide = true }))
		box(c, "BenchBack", ba - 5, ba + 5, y + 2.4, y + 3.4, -70.1, -69.9, TIMBER, Enum.Material.WoodPlanks, deco())
		for _, la in { ba - 4.4, ba + 4.2 } do
			box(c, "BenchLeg", la, la + 0.2, y, y + 3.4, -70.1, -69.9, CHAR, Enum.Material.Metal, deco())
			box(c, "BenchLeg", la, la + 0.2, y, y + 1.5, -68.4, -68.2, CHAR, Enum.Material.Metal, deco())
			box(c, "BenchLeg", la, la + 0.2, y + 1.3, y + 1.5, -69.9, -68.4, CHAR, Enum.Material.Metal, deco())
		end
	end
	-- white kerb and the tall dark-green mesh fence
	local fenceC = Color3.fromRGB(34, 60, 44)
	for _, e in { { 128, 232, -72, -71.6 }, { 128, 232, -6.4, -6 }, { 128, 128.4, -71.6, -6.4 }, { 231.6, 232, -71.6, -42 }, { 231.6, 232, -30, -6.4 } } do
		box(c, "Kerb", e[1], e[2], y, y + 0.6, e[3], e[4], WHITE, Enum.Material.Concrete)
		local mesh = { Transparency = 1, CastShadow = false }
		if e[2] - e[1] > e[4] - e[3] then
			local bm = (e[3] + e[4]) / 2
			local fp = box(c, "Fence", e[1], e[2], y + 0.6, y + 12, bm - 0.05, bm + 0.05, fenceC, Enum.Material.SmoothPlastic, mesh)
			tex(fp, TEX.mesh, 3, 3, { Enum.NormalId.Front, Enum.NormalId.Back }, fenceC, true)
			box(c, "FenceRail", e[1], e[2], y + 11.9, y + 12.2, bm - 0.15, bm + 0.15, fenceC, Enum.Material.Metal, deco())
			for a = e[1], e[2], 13 do
				cyl(c, "FencePost", a, bm, y, y + 12.2, 0.4, fenceC, Enum.Material.Metal, deco())
			end
		else
			local am = (e[1] + e[2]) / 2
			local fp = box(c, "Fence", am - 0.05, am + 0.05, y + 0.6, y + 12, e[3], e[4], fenceC, Enum.Material.SmoothPlastic, mesh)
			tex(fp, TEX.mesh, 3, 3, { Enum.NormalId.Left, Enum.NormalId.Right }, fenceC, true)
			box(c, "FenceRail", am - 0.15, am + 0.15, y + 11.9, y + 12.2, e[3], e[4], fenceC, Enum.Material.Metal, deco())
			for b = e[3], e[4], 13 do
				cyl(c, "FencePost", am, b, y, y + 12.2, 0.4, fenceC, Enum.Material.Metal, deco())
			end
		end
	end
end

---------------------------------------------------------------- the lift B1 / L / 6 (MCLift's layout, turned to this frame)
local function lift(root: Instance)
	local T = 0.3
	local OPEN_W, OPEN_H, CAR_W, CAR_H = 3.6, 6.7, 6.8, 7.4
	local STOPS = { { "B1", YP }, { "L", YL }, { "6", Y6 } }
	local TOP = Y6 + 9
	local ca, cb = (SA0 + SA1) / 2, (SB0 + SB1) / 2
	local H = (SA1 - SA0) / 2
	-- lift frame: +z is the door side (toward Pyay Road), x is the doors' slide axis
	local LF = F * CFrame.new(ca, 0, cb) * CFrame.Angles(0, math.pi / 2, 0)
	local function part(parent: Instance, name: string, x0: number, x1: number, y0: number, y1: number, z0: number, z1: number, color: Color3, props: { [string]: any }?): Part
		return raw(parent, name, Vector3.new(x1 - x0, y1 - y0, z1 - z0), LF * CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), color, Enum.Material.SmoothPlastic, props)
	end
	local LW, GREY, STEEL, DARK = Color3.fromRGB(236, 236, 232), Color3.fromRGB(196, 198, 200), Color3.fromRGB(150, 154, 160), Color3.fromRGB(40, 40, 44)
	local Lm = Instance.new("Model")
	Lm.Name = "Lift"
	Lm:SetAttribute("CarHeight", CAR_H)
	Lm:SetAttribute("DoorSlide", OPEN_W / 2 - 0.2)
	Lm:SetAttribute("At", 2)
	local shaft = folder(Lm, "Shaft")
	part(shaft, "WallBack", -H, H, YP, TOP, -H, -H + T, LW)
	part(shaft, "WallL", -H, -H + T, YP, TOP, -H + T, H - T, LW)
	part(shaft, "WallR", H - T, H, YP, TOP, -H + T, H - T, LW)
	part(shaft, "Roof", -H, H, TOP, TOP + 0.4, -H, H, LW)
	local ox0, ox1 = -OPEN_W / 2, OPEN_W / 2
	part(shaft, "Jamb", -H, ox0, YP, TOP, H - T, H, LW)
	part(shaft, "Jamb", ox1, H, YP, TOP, H - T, H, LW)
	local stops = Instance.new("Folder")
	stops.Name = "Stops"
	stops.Parent = Lm
	for i, s in STOPS do
		local yTop = s[2] + OPEN_H
		local yNext = STOPS[i + 1] and STOPS[i + 1][2] or TOP
		part(shaft, "Lintel", ox0, ox1, yTop, yNext, H - T, H, LW)
		local d0, d1 = H + 0.02, H + 0.14
		part(Lm, "DoorL" .. i, ox0, 0, s[2], s[2] + OPEN_H, d0, d1, STEEL, { Reflectance = 0.08 })
		part(Lm, "DoorR" .. i, 0, ox1, s[2], s[2] + OPEN_H, d0, d1, STEEL, { Reflectance = 0.08 })
		local panel = part(Lm, "Call" .. i, ox1 + 0.5, ox1 + 1.1, s[2] + 3.4, s[2] + 4.4, H, H + 0.12, DARK)
		local pr = Instance.new("ProximityPrompt")
		pr.ActionText = "Call lift"
		pr.ObjectText = "Lift " .. s[1]
		pr.HoldDuration = 0
		pr.MaxActivationDistance = 10
		pr.RequiresLineOfSight = false
		pr.Parent = panel
		part(panel, "Light", ox1 + 0.68, ox1 + 0.92, s[2] + 3.78, s[2] + 4.02, H + 0.12, H + 0.16, Color3.fromRGB(255, 214, 120), { Material = Enum.Material.Neon, CanCollide = false })
		local sg = part(Lm, "Sign" .. i, ox0 - 0.4, ox1 + 0.4, s[2] + OPEN_H + 0.3, s[2] + OPEN_H + 1.1, H, H + 0.06, GREY, { CanCollide = false })
		text(sg, Enum.NormalId.Back, "LIFT  B1 · L · 6", Color3.fromRGB(40, 42, 46), 50, Enum.Font.GothamBold, 0.3)
		local stop = Instance.new("Part")
		stop.Name = "Stop" .. i
		stop.Anchored, stop.CanCollide, stop.CanQuery, stop.CanTouch = true, false, false, false
		stop.Transparency = 1
		stop.Size = Vector3.new(1, 0.2, 1)
		stop.CFrame = LF * CFrame.new(0, s[2], 0)
		stop:SetAttribute("Label", s[1])
		stop.Parent = stops
	end
	local car = Instance.new("Model")
	car.Name = "Car"
	car.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local y = STOPS[2][2]
	local c0, c1 = -CAR_W / 2, CAR_W / 2
	local wall = Color3.fromRGB(172, 174, 178)
	local floor = part(car, "Floor", c0, c1, y - 0.4, y, c0, c1, Color3.fromRGB(58, 58, 62), { Material = Enum.Material.Slate })
	part(car, "Roof", c0, c1, y + CAR_H, y + CAR_H + 0.3, c0, c1, LW)
	part(car, "Back", c0, c1, y, y + CAR_H, c0, c0 + 0.2, wall, { Reflectance = 0.05 })
	part(car, "SideL", c0, c0 + 0.2, y, y + CAR_H, c0 + 0.2, c1, wall, { Reflectance = 0.05 })
	part(car, "SideR", c1 - 0.2, c1, y, y + CAR_H, c0 + 0.2, c1, wall, { Reflectance = 0.05 })
	part(car, "Front", c0 + 0.2, ox0, y, y + CAR_H, c1 - 0.2, c1, wall)
	part(car, "Front", ox1, c1 - 0.2, y, y + CAR_H, c1 - 0.2, c1, wall)
	part(car, "FrontHead", ox0, ox1, y + OPEN_H, y + CAR_H, c1 - 0.2, c1, wall)
	local lm = part(car, "Lamp", -1.6, 1.6, y + CAR_H - 0.06, y + CAR_H, -1.6, 1.6, Color3.fromRGB(255, 246, 228), { Material = Enum.Material.Neon, CanCollide = false })
	lamp(lm, 10, 1.2, Color3.fromRGB(255, 246, 228))
	part(car, "CarDoorL", ox0, 0, y, y + OPEN_H, c1 - 0.42, c1 - 0.3, STEEL, { Reflectance = 0.08 })
	part(car, "CarDoorR", 0, ox1, y, y + OPEN_H, c1 - 0.42, c1 - 0.3, STEEL, { Reflectance = 0.08 })
	car.PrimaryPart = floor
	car.Parent = Lm
	Lm.Parent = root
	CollectionService:AddTag(Lm, "MallLift")
end

function M.frame(): CFrame
	return F
end

function M.undo(): string
	local n = 0
	for _, parent in { workspace.Yangon1to1.Landmarks, game:GetService("ServerStorage") } do
		local old = parent:FindFirstChild(NAME)
		if old then
			old:Destroy()
			n += 1
		end
	end
	return "removed " .. n
end

function M.build(parent: Instance?): string
	M.undo()
	count = 0
	local root = Instance.new("Model")
	root.Name = NAME
	root:SetAttribute("Built", "2026-11-29")
	root:SetAttribute("Source", "tools/yangon/Novotel.luau")
	massing(root)
	task.wait()
	carPark(root)
	task.wait()
	lobby(root)
	task.wait()
	forecourt(root)
	poolDeck(root)
	task.wait()
	court(root)
	lift(root)
	-- marker parts for the game's venue code (src/server/Hotel.lua, buildReal): LookVector = the way the piece faces
	local marks = folder(root, "Markers")
	local function mark(name: string, a: number, y: number, b: number, da: number, db: number)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.Transparency = 1
		p.Size = Vector3.new(1, 1, 1)
		local pos = F * Vector3.new(a, y, b)
		p.CFrame = CFrame.lookAt(pos, pos + F:VectorToWorldSpace(Vector3.new(da, 0, db)))
		p.Parent = marks
	end
	mark("ValetBay", 318, YL - 1.25, -192, 0, 1) -- on the paving under the canopy; cars leave to the south
	mark("Entrance", 304, YL, -192, -1, 0) -- outside the doors, facing in
	mark("ValetStand", 303.4, YL - 0.15, -180, 1, 0) -- by the doors, facing the court
	mark("SuiteGallery", 244, YL + 0.12, -217.5, 0, 1) -- first plinth on the north wall; the next ones follow toward Pyay Road
	mark("SuiteLift", 290, YL + 0.12, -221, 0, 1) -- the suites' lift door on the north wall
	mark("Board", 262, YL + 14, -221, 0, 1) -- the residents' board over the plinths
	mark("LobbyStop", 290, YL + 3.2, -214, 0, 1) -- where you arrive from your suite
	mark("Route1", 318, YL - 1.5, -150, 0, 1) -- the valet's way off the court
	mark("Route2", 346, YL - 3.2, -124, 1, 0)
	mark("CarParkGate", 170, YP, -226, 0, -1)
	mark("Desk1", 222, YL + 0.12, -205, 1, 0) -- a receptionist stands here, facing the hall
	mark("Desk2", 222, YL + 0.12, -192, 1, 0) -- a receptionist stands here, facing the hall
	mark("Desk3", 222, YL + 0.12, -179, 1, 0) -- a receptionist stands here, facing the hall
	mark("SuiteFrame", 150, YL, -120, 1, 0) -- the suite floors' frame (they stand high above the hotel)
	root.Parent = parent or workspace.Yangon1to1.Landmarks
	return string.format("%s built: %d parts in %s", NAME, count, root.Parent:GetFullName())
end

return M
