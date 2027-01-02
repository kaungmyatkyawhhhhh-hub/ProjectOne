--[[
	Minimap (client)
	A round minimap like Highway Legends / GTA (owner, 2026-10-23: "add a mini map to the game"):
	bottom left, clear of the side buttons, the cash pill and the rev counter (on phones: above the
	steering arrows). It turns with the camera (the way you look is up, an N marks north), the
	player's arrow sits in the middle, and it zooms out the faster you go.

	The map is drawn once from the real layout (Config.City, CityLayout, Config.West, WestLayout):
	water and land, the city and Downtown grids, the east highway, the Legends Loop, the coastal
	highway, the causeway, the island bridges and ring roads. About 90 frames, in world studs, under
	one pivot frame; each frame only that pivot turns and one container moves, and a UIScale zooms.
	A CanvasGroup with round corners clips it (ClipsDescendants doesn't clip turned frames).

	Signs (kept upright, on a layer above): the other players (client/PlayerDots), ONE goal (held on the rim when far) with
	the way to it along the roads (client/RouteLine) and the distance left, and the few signs of client/MapSigns: the
	robberies, the police station, the hideout, your home, your job, the car dealer, petrol, ATMs that are open.
	The rim flashes red and blue while you're wanted. N or its X hides it (a MAP pill brings it
	back); a click or tap on it opens the full map (owner, 2026-10-23): north up, centred on you,
	scroll or + / - to zoom, drag to move, X or a click outside it to close.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CityLayout = require(Shared:WaitForChild("CityLayout"))
local WestLayout = require(Shared:WaitForChild("WestLayout"))
local IsleLayout = require(Shared:WaitForChild("IsleLayout"))
local ActivityData = require(Shared:WaitForChild("ActivityData"))
local MapPlaces = require(Shared:WaitForChild("MapPlaces"))

local Driving = require(script.Parent:WaitForChild("Driving"))
local Police = require(script.Parent:WaitForChild("Police"))
local Activities = require(script.Parent:WaitForChild("Activities"))
local GoalLight = require(script.Parent:WaitForChild("GoalLight"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local MapSigns = require(script.Parent:WaitForChild("MapSigns"))
local RouteLine = require(script.Parent:WaitForChild("RouteLine"))
local Audio = require(script.Parent:WaitForChild("Audio"))

local Minimap = {}

-- the Monaco map as picture tiles, the rim and the arrow (owner, 2026-11-03: "make the mini map look
-- way better and smoother"; tools/minimap_art.py draws them: shaded hills, the shore, every building,
-- roads with pavements and edges). Without it the old frame-drawn map is used.
local okArt, Art = pcall(function()
	return require(script.Parent:WaitForChild("MinimapArt", 3)) :: any
end)
if not okArt then
	Art = nil
end
-- the 1:1 Yangon map (2026-11-18, tools/yangon/city/minimap_1to1.py): detail tiles over an overview, in the
-- same world-stud space (it is only data: loaded whether or not the map has streamed in yet)
local okYArt, YArt = pcall(function()
	return require(script.Parent:WaitForChild("YangonMapArt", 3)) :: any
end)
if not okYArt then
	YArt = nil
end

local player = Players.LocalPlayer
local C = Config.City
local W = Config.West
local MM = Config.Minimap
local Theme = Config.Theme

local N = C.Blocks
local HR = C.RoadWidth / 2
local HW = C.HighwayWidth / 2

local isTouch = (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) or (RunService:IsStudio() and workspace:GetAttribute("PreviewPhone") == true)

-- colours: a dark night map with light roads (like the HUD)
local COL = {
	back = Color3.fromRGB(22, 28, 30), -- land
	water = Color3.fromRGB(14, 34, 58),
	block = Color3.fromRGB(36, 40, 50), -- city blocks
	sand = Color3.fromRGB(78, 72, 56),
	road = Color3.fromRGB(128, 136, 154),
	highway = Color3.fromRGB(196, 180, 128),
	island = Color3.fromRGB(40, 58, 42),
}

---------------------------------------------------------------------
-- Drawing the map (world studs: x right, z down = north up)
---------------------------------------------------------------------
local function rect(parent: Instance, x0: number, z0: number, x1: number, z1: number, color: Color3, z: number)
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = color
	f.Position = UDim2.fromOffset(math.min(x0, x1), math.min(z0, z1))
	f.Size = UDim2.fromOffset(math.abs(x1 - x0), math.abs(z1 - z0))
	f.ZIndex = z
	f.Parent = parent
end

local function line(parent: Instance, a: Vector3, b: Vector3, width: number, color: Color3, z: number)
	local d = Vector2.new(b.X - a.X, b.Z - a.Z)
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = color
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Z + b.Z) / 2)
	-- a little longer, so pieces meet without gaps at bends
	f.Size = UDim2.fromOffset(d.Magnitude + width * 0.5, width)
	f.Rotation = math.deg(math.atan2(d.Y, d.X))
	f.ZIndex = z
	f.Parent = parent
end

local function disc(parent: Instance, c: Vector3, r: number, color: Color3, z: number): Frame
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = color
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromOffset(c.X, c.Z)
	f.Size = UDim2.fromOffset(r * 2, r * 2)
	f.ZIndex = z
	local k = Instance.new("UICorner")
	k.CornerRadius = UDim.new(0.5, 0)
	k.Parent = f
	f.Parent = parent
	return f
end

-- a ring road: a circle's outline (the stroke sits outside the frame's edge)
local function ringRoad(parent: Instance, c: Vector3, r: number, width: number, color: Color3, z: number)
	local f = disc(parent, c, r - width / 2, color, z)
	f.BackgroundTransparency = 1
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = width
	s.Parent = f
end

type Tile = { label: ImageLabel, image: string, centre: Vector3, half: Vector2, whole: boolean }
-- (owner, 2026-11-20: "make sure the minimap never fails to load") every tile label is watched: a picture that was
-- asked for and still hasn't loaded 9 s later is asked for again (a failed fetch never retries by itself), for as
-- long as it takes. Weak keys: labels of a closed map view drop out.
local watched: { [ImageLabel]: number } = setmetatable({}, { __mode = "k" }) :: any
task.spawn(function()
	while true do
		task.wait(3)
		local now = os.clock()
		for label, since in watched do
			if label.Image == "" or label.IsLoaded or not label.Parent then
				watched[label] = now
			elseif now - since > 9 then
				watched[label] = now
				local image = label.Image
				label.Image = ""
				task.defer(function()
					if label.Image == "" then
						label.Image = image
					end
				end)
			end
		end
	end
end)
-- picture tiles of a map art module (MinimapArt's format) into `list`, over its backing colour (nil: no backing);
-- `whole` marks the set the whole-map views load at once
local function artTiles(map: Frame, art: any, back: Color3?, list: { Tile }, z: number?, whole: boolean?)
	local x1 = art.x0 + art.tileStuds.X * art.cols
	local z1 = art.z0 + art.tileStuds.Y * art.rows
	if back then
		rect(map, art.x0 - 6000, art.z0 - 6000, x1 + 6000, z1 + 6000, back, 1)
	end
	for _, t in art.tiles do
		local img = Instance.new("ImageLabel")
		img.Name = "Tile"
		img.BackgroundTransparency = 1
		img.BorderSizePixel = 0
		img.Position = UDim2.fromOffset(art.x0 + t.col * art.tileStuds.X, art.z0 + t.row * art.tileStuds.Y)
		img.Size = UDim2.fromOffset(art.tileStuds.X + 1, art.tileStuds.Y + 1)
		img.ScaleType = Enum.ScaleType.Stretch
		img.ZIndex = z or 2
		img.Parent = map
		watched[img] = os.clock()
		table.insert(list, { label = img, image = t.image, centre = Vector3.new(art.x0 + (t.col + 0.5) * art.tileStuds.X, 0, art.z0 + (t.row + 0.5) * art.tileStuds.Y), half = art.tileStuds / 2, whole = whole ~= false })
	end
end
-- the 1:1 Yangon map: the overview (whole P1-P12) under the sharp detail tiles of the districts in the game
local function yangonTiles(map: Frame, list: { Tile })
	if YArt.detail then
		artTiles(map, YArt.overview, YArt.back, list, 2, true)
		artTiles(map, YArt.detail, nil, list, 3, false)
	else
		artTiles(map, YArt, YArt.back, list)
	end
end
-- puts the picture on each tile whose box comes within `reach` of `here`; a sharp (not `whole`) tile whose box is
-- further than `drop` loses it again (2026-11-19: phones' memory; a negative reach / drop loads none / drops all)
local function loadNear(list: { Tile }, here: Vector3, reach: number, drop: number?)
	for _, t in list do
		local dx = math.max(math.abs(here.X - t.centre.X) - t.half.X, 0)
		local dz = math.max(math.abs(here.Z - t.centre.Z) - t.half.Y, 0)
		local d = math.sqrt(dx * dx + dz * dz)
		if t.label.Image == "" then
			if d < reach then
				t.label.Image = t.image
			end
		elseif drop and not t.whole and d > drop then
			t.label.Image = ""
		end
	end
end
-- the whole-map set (the overview) on at once and fetched ahead, so a view is never an empty rectangle
-- (2026-11-19, owner: "the minimap rarely loads all of it"); the sharp tiles come on top as they load
local ContentProvider = game:GetService("ContentProvider")
local preloaded = false
local function showWhole(list: { Tile })
	local want = {}
	for _, t in list do
		if t.whole then
			t.label.Image = t.image
			table.insert(want, t.label)
		end
	end
	if not preloaded and #want > 0 then
		preloaded = true
		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync(want)
			end)
		end)
	end
end
-- a view `span` studs across shows the sharp tiles only when it is close enough to need them
local SHARP_SPAN = 9000
local function sharpen(list: { Tile }, here: Vector3, span: number)
	if span < SHARP_SPAN then
		loadNear(list, here, span * 0.75, span * 2)
	else
		loadNear(list, here, -1, -1)
	end
end
local function drawMap(map: Frame): { Tile }
	-- Yangon on its own (Monaco moved out, build step 11)
	if YArt and not workspace:FindFirstChild("Riviera") then
		local list = {}
		yangonTiles(map, list)
		return list
	end
	-- (Monaco only: just Monaco)
	if not Config.monacoOnly() then
	local E = C.HalfExtent + HR -- the city's road edge
	local O = E + C.OuterRingDepth -- the city island's edge
	local Wh = O + 1500 -- the harbour's outer edge
	-- water: the harbour round the city, the river, the sea
	rect(map, -Wh, -Wh, Wh, Wh, COL.water, 1)
	rect(map, -O, -O, O, O, COL.back, 2)
	rect(map, O, -O, Wh, O, COL.back, 2) -- the east spur is land
	rect(map, W.River[2], -W.HalfZ - 1600, W.River[1], W.HalfZ + 1600, COL.water, 2)
	rect(map, W.SeaWest, -W.HalfZ - 1600, W.BeachWest, W.HalfZ + 1600, COL.water, 2)
	rect(map, WestLayout.DowntownWest, -W.HalfZ, W.BeachWest, W.HalfZ, COL.sand, 3)

	-- the two street grids: blocks, then their roads
	for _, ib in CityLayout.GridBases do
		local x0, x1 = CityLayout.roadCoord(ib) - HR, CityLayout.roadCoord(ib + N) + HR
		local z0, z1 = CityLayout.roadCoord(0) - HR, CityLayout.roadCoord(N) + HR
		rect(map, x0, z0, x1, z1, COL.block, 3)
		for i = ib, ib + N do
			local x = CityLayout.roadCoord(i)
			line(map, Vector3.new(x, 0, z0), Vector3.new(x, 0, z1), C.RoadWidth, COL.road, 5)
		end
		for j = 0, N do
			local z = CityLayout.roadCoord(j)
			line(map, Vector3.new(x0, 0, z), Vector3.new(x1, 0, z), C.RoadWidth, COL.road, 5)
		end
	end

	-- the east highway out to the loop
	local zH = CityLayout.roadCoord(CityLayout.HighwayJ)
	line(map, Vector3.new(E, 0, zH), Vector3.new(C.LoopHalf, 0, zH), C.HighwayWidth, COL.highway, 6)
	-- the Legends Loop: four straights and the rounded corners in short pieces
	local R = C.LoopCorner
	local side = 2 * (C.LoopHalf - R)
	local arc = math.pi / 2 * R
	local s = 0
	for _ = 1, 4 do
		line(map, CityLayout.loopSample(s + 0.01), CityLayout.loopSample(s + side - 0.01), C.HighwayWidth, COL.highway, 6)
		s += side
		local steps = 8
		for k = 0, steps - 1 do
			line(map, CityLayout.loopSample(s + arc * k / steps), CityLayout.loopSample(s + arc * (k + 1) / steps), C.HighwayWidth, COL.highway, 6)
		end
		s += arc
	end
	-- the coastal highway west to Downtown and the causeway
	line(map, Vector3.new(-E, 0, zH), Vector3.new(WestLayout.DowntownEast, 0, zH), C.HighwayWidth, COL.highway, 6)
	line(map, Vector3.new(WestLayout.DowntownWest, 0, zH), Vector3.new(WestLayout.CausewayEnd, 0, zH), C.LaneWidth * C.LanesPerSide * 2 + 12, COL.road, 6)
	-- Legends Isle: its uneven shore (wedges out to the beach), the mountain (darker the higher),
	-- its ring roads and climbs
	local I = W.Isle
	local c = IsleLayout.Center
	local WEDGES = 72
	local wedge = 2 * math.pi * IsleLayout.MaxShore / WEDGES * 1.15
	for k = 0, WEDGES - 1 do
		local a = k / WEDGES * 2 * math.pi
		local sh = IsleLayout.shore(a)
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		-- line() runs a quarter width past each end: pull the ends in by that
		local w = wedge * sh / IsleLayout.MaxShore
		line(map, c, c + dir * (sh - w / 4), w, COL.sand, 3)
		line(map, c, c + dir * (sh - 90 - w / 4), w, COL.island, 4)
	end
	disc(map, c, I.Foot * 0.7, COL.island:Lerp(Color3.new(0, 0, 0), 0.25), 4)
	disc(map, c, I.Mid.inner, COL.island:Lerp(Color3.new(0, 0, 0), 0.45), 4)
	for _, ring in IsleLayout.Rings do
		ringRoad(map, c, ring.radius + IsleLayout.Road / 2, IsleLayout.Road, COL.road, 6)
	end
	for _, rd in IsleLayout.Roads do
		for k = 1, #rd.pts - 1 do
			line(map, rd.pts[k], rd.pts[k + 1], IsleLayout.Road, COL.road, 6)
		end
	end
	end
	-- Monaco (the Riviera) when it is in the place: sea, the land in 128-stud runs, the roads (the
	-- three long routes in the highway colour); tools/map_plan/export_minimap.py makes RivieraMap
	if workspace:FindFirstChild("Riviera") and Art then
		-- the picture tiles, in world studs (a stud of overlap hides the seams); their images are put
		-- on by the caller (only the ones near you on the minimap: phones' memory)
		local list = {}
		artTiles(map, Art, COL.water, list)
		if YArt then
			yangonTiles(map, list)
		end
		return list
	elseif workspace:FindFirstChild("Riviera") then
		local ok, rm = pcall(function()
			return require(Shared:WaitForChild("RivieraMap", 3))
		end)
		if ok and type(rm) == "table" then
			rect(map, 10300, -3000, 17900, 2100, COL.water, 1)
			for _, r in rm.land do
				rect(map, r[1], r[2], r[3], r[4], COL.back, 2)
			end
			for _, rd in rm.roads do
				local pts = rd.pts
				local col = if rd.kind == "route" then COL.highway else COL.road
				for k = 1, #pts // 2 - 1 do
					line(map, Vector3.new(pts[2 * k - 1], 0, pts[2 * k]), Vector3.new(pts[2 * k + 1], 0, pts[2 * k + 2]), 64, col, 6)
				end
			end
		end
	end
	local _ = HW
	return {}
end

-- the whole world drawn into `frame` for the loading screen (owner, 2026-10-30: "remove the intro
-- instead just add a loading screen of the map"): returns the middle and size of what's worth
-- showing (Legends Isle in the west to the Legends Loop in the east), in world studs
local wholeLists: { [Frame]: { Tile } } = setmetatable({}, { __mode = "k" }) :: any
-- (2026-11-26, the driving-game study's "roads not driven yet": Forza Horizon tints them) the 512-stud cells you
-- haven't been to yet are drawn darker on every map. The server marks them (server/Explore) and sends the bitset as
-- player attribute "Explored"; each map redraws only the rows that changed (runs of dark cells = one frame each)
local ExploreGrid = require(Shared:WaitForChild("Explore"))
local FOG = Color3.fromRGB(6, 10, 22)
type Fog = { folder: Folder, rows: { [number]: { Frame } }, bits: { boolean }? }
local fogMaps: { [Frame]: Fog } = setmetatable({}, { __mode = "k" }) :: any -- (weak: a map frame that goes is dropped)
local function fogRow(fog: Fog, r: number, bits: { boolean })
	for _, f in fog.rows[r] or {} do
		f:Destroy()
	end
	local list = {}
	local run: number? = nil
	local G = ExploreGrid
	for c = 0, G.COLS do
		local dark = c < G.COLS and not bits[r * G.COLS + c + 1]
		if dark and not run then
			run = c
		elseif not dark and run then
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.BackgroundColor3 = FOG
			f.BackgroundTransparency = 0.68 -- (26 Dec: at 0.5 the squares looked like a drawing fault)
			f.Position = UDim2.fromOffset(G.X0 + run * G.CELL, G.Z0 + r * G.CELL)
			f.Size = UDim2.fromOffset((c - run) * G.CELL, G.CELL)
			f.ZIndex = 4 -- (over the tiles 2-3, under the names 8)
			f.Parent = fog.folder
			table.insert(list, f)
			run = nil
		end
	end
	fog.rows[r] = list
end
local function fogUpdate()
	local raw = player:GetAttribute("Explored")
	if type(raw) ~= "string" then
		return -- (nothing from the server yet: no fog rather than a wholly dark map)
	end
	local bits = ExploreGrid.decode(raw)
	local G = ExploreGrid
	-- (every map, parented or not yet: the menu's map pane is drawn before it is put on screen)
	for _, fog in fogMaps do
		local old = fog.bits
		for r = 0, G.ROWS - 1 do
			local changed = old == nil
			if old then
				for i = r * G.COLS + 1, (r + 1) * G.COLS do
					if bits[i] ~= old[i] then
						changed = true
						break
					end
				end
			end
			if changed then
				fogRow(fog, r, bits)
			end
		end
		fog.bits = bits
	end
end
player:GetAttributeChangedSignal("Explored"):Connect(fogUpdate)
local function addFog(map: Frame)
	if not (YArt and Config.activeMap() == "Yangon") or fogMaps[map] then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "Fog"
	folder.Parent = map
	fogMaps[map] = { folder = folder, rows = {}, bits = nil }
	fogUpdate()
end
-- (27 Dec) the other players (client/PlayerDots sets both): every frame this map shows, and a whole map just made
Minimap.dots = nil :: ((layer: Frame, place: (GuiObject, Vector3, boolean) -> (), hide: (GuiObject) -> ()) -> ())?
Minimap.onWhole = nil :: ((frame: Frame) -> ())?
function Minimap.exploredPct(): number?
	local v = player:GetAttribute("ExploredPct")
	return if type(v) == "number" then v else nil
end

function Minimap.drawWhole(frame: Frame): (Vector2, Vector2)
	if Minimap.onWhole then
		task.spawn(Minimap.onWhole, frame)
	end
	-- the overview at once; the sharp tiles only through Minimap.sharpen (a zoomed-in menu map)
	local list = drawMap(frame)
	addFog(frame)
	showWhole(list)
	wholeLists[frame] = list
	-- the places' names, in world studs like the map (so they scale with it)
	local function name(text: string, x: number, z: number)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.Position = UDim2.fromOffset(x, z)
		l.Size = UDim2.fromOffset(2400, 300)
		l.Font = Enum.Font.GothamBlack
		l.Text = text
		l.TextScaled = true
		l.TextColor3 = Color3.fromRGB(236, 226, 200)
		l.TextTransparency = 0.1
		l.ZIndex = 8
		l.Parent = frame
	end
	-- Yangon (build step 9): its own frame
	if YArt and Config.activeMap() == "Yangon" then
		local m = YArt.map -- (1 Jan 2027: no names of its own, a sign's name shows on a touch)
		return Vector2.new((m.x0 + m.x1) / 2, (m.z0 + m.z1) / 2), Vector2.new(m.x1 - m.x0, m.z1 - m.z0)
	end
	local z0 = CityLayout.roadCoord(0)
	local above = z0 - 400
	name("THE CITY", (CityLayout.roadCoord(0) + CityLayout.roadCoord(N)) / 2, above)
	name("DOWNTOWN", (WestLayout.DowntownWest + WestLayout.DowntownEast) / 2, above)
	name("LEGENDS ISLE", IsleLayout.Center.X, IsleLayout.Center.Z - IsleLayout.MaxShore - 330)
	name("LEGENDS LOOP", (CityLayout.roadCoord(0) + CityLayout.roadCoord(N)) / 2, C.LoopHalf - 330)
	local x0 = IsleLayout.Center.X - IsleLayout.MaxShore - 200
	local x1 = C.LoopHalf + 200
	local zr = math.max(C.LoopHalf, W.HalfZ) + 200
	return Vector2.new((x0 + x1) / 2, 0), Vector2.new(x1 - x0, zr * 2)
end

-- a drawWhole frame's sharp tiles for a view centred on world (x, z), `span` studs across: loaded near the view
-- when zoomed in, dropped when zoomed out (the main menu's world map calls it on every redraw)
function Minimap.sharpen(frame: Frame, x: number, z: number, span: number)
	local list = wholeLists[frame]
	if list then
		sharpen(list, Vector3.new(x, 0, z), span)
	end
end
-- the zoom that fits the whole map into `size` pixels (the full map's and the menu's furthest zoom-out)
function Minimap.fitScale(size: number): number
	if YArt and YArt.map then
		local m = YArt.map
		return size / (math.max(m.x1 - m.x0, m.z1 - m.z0) * 1.05)
	end
	return size / 16000
end

---------------------------------------------------------------------
-- Blips
---------------------------------------------------------------------
type Blip = { frame: Frame, pos: Vector3, edge: boolean }

-- (24 Dec) a place = a dull square with a white sign (the kit's drawing `kind`, or a letter), as on the menu's map: the
-- strong colours are for what is on now (`live`: a round mark) and for where you are going (the pins)
local SIGN = if isTouch then 1 else 1.35 -- (a PC's map is twice as big)
local function makeBlip(parent: Instance, glyph: string, color: Color3, size: number, z: number, kind: string?, live: boolean?): Frame
	size *= SIGN
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Size = UDim2.fromOffset(size, size)
	f.BackgroundColor3 = if live then color else color:Lerp(Pack.DARK, 0.5)
	f.BorderSizePixel = 0
	f.ZIndex = z
	if live then
		local k = Instance.new("UICorner")
		k.CornerRadius = UDim.new(0.5, 0)
		k.Parent = f
	end
	local cell = if kind then MapPlaces.CELL[kind] else nil
	if cell then -- (1 Jan 2027: pagoda, bridge, hall, park)
		local img = Instance.new("ImageLabel")
		img.BackgroundTransparency = 1
		img.Image = MapPlaces.SHEET
		img.ImageRectOffset = Vector2.new(cell * 128, 0)
		img.ImageRectSize = Vector2.new(128, 128)
		img.AnchorPoint = Vector2.new(0.5, 0.5)
		img.Position = UDim2.fromScale(0.5, 0.5)
		img.Size = UDim2.fromScale(0.9, 0.9)
		img.ZIndex = z + 1
		img.Parent = f
	elseif kind then
		Pack.icon(kind, size * 0.84, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = z + 1, Parent = f })
	end
	local st = Instance.new("UIStroke")
	st.Color = Color3.fromRGB(10, 12, 16)
	st.Thickness = 1.5
	st.Parent = f
	if glyph ~= "" then
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Text = glyph
		t.TextScaled = true
		t.Font = Enum.Font.GothamBlack
		t.TextColor3 = if live then Color3.fromRGB(12, 14, 18) else Pack.WHITE
		t.ZIndex = z + 1
		t.Parent = f
	end
	f.Parent = parent
	return f
end

---------------------------------------------------------------------
-- Start
---------------------------------------------------------------------
local started = false
local shown = true

function Minimap.setVisible(on: boolean)
	shown = on
end
function Minimap.isVisible(): boolean
	return shown
end

-- the main menu's settings (2026-11-02): which corner it sits in
local corner = "TopRight"
local relayout: (() -> ())? = nil
function Minimap.getCorner(): string
	return corner
end
function Minimap.setCorner(c: string)
	if c == "TopRight" or c == "TopLeft" or c == "BottomRight" or c == "BottomLeft" then
		corner = c
		if relayout then
			relayout()
		end
	end
end

-- the world map's SET WAYPOINT: a mint blip (held on the rim when far) and a light beam at the
-- spot, until you get there or set another (nil clears it)
-- (1 Jan 2027) live = the thing drives (the cash truck, a player): the pin is tied to it and goes with it, no beam, until live()
-- says nil (robbed, gone)
local waypoint: Vector3? = nil
local tied: (() -> Vector3?)? = nil
local beacon: Part? = nil
function Minimap.setWaypoint(pos: Vector3?, noBeam: boolean?, live: (() -> Vector3?)?)
	waypoint, tied = pos, if pos then live else nil
	noBeam = noBeam or tied ~= nil
	if beacon then
		beacon:Destroy()
		beacon = nil
	end
	if pos and not noBeam and GoalLight.On then
		GoalLight.set("waypoint", pos)
	else
		GoalLight.clear("waypoint")
	end
	if pos and not noBeam and not GoalLight.On then
		local b = Instance.new("Part")
		b.Name = "Waypoint"
		b.Anchored = true
		b.CanCollide = false
		b.CanQuery = false
		b.CanTouch = false
		b.CastShadow = false
		b.Material = Enum.Material.Neon
		b.Color = Color3.fromRGB(74, 234, 172)
		b.Transparency = 0 -- (Playbook: parts 0 or 1; it's thin)
		b.Size = Vector3.new(0.8, 400, 0.8)
		b.CFrame = CFrame.new(pos + Vector3.new(0, 200, 0))
		b.Parent = workspace.CurrentCamera
		beacon = b
	end
end
-- a tap on the minimap (Main.client: the menu's MAP page)
Minimap.onOpen = nil :: (() -> ())?
-- what is on right now: an open vault, races, the meet, wanted players (set by start)
Minimap.liveEvents = function(): { { pos: Vector3, glyph: string, color: Color3 } }
	return {}
end
local function moved(): Vector3?
	local live = tied
	if live then
		local at = live()
		if at then
			waypoint = at
		else
			Minimap.setWaypoint(nil)
		end
	end
	return waypoint
end
function Minimap.getWaypoint(): Vector3?
	return moved()
end
-- what the pin is tied to (the function it was given), nil = a place, or no pin
function Minimap.tiedTo(): (() -> Vector3?)?
	return tied
end
-- where you are going now, the one place the line leads to: a bag's drop-off, your job's place, your waypoint. A race shows
-- its own gates. The second value: it is the waypoint
function Minimap.goal(): (Vector3?, boolean)
	local drop = UI.dropAt -- (26 Dec: the nearer of the two, client/BankClient)
	if typeof(drop) == "Vector3" then
		return drop, false
	end
	local target = Activities.getTarget()
	if target then
		return target, false
	end
	local at = moved()
	return at, at ~= nil
end

function Minimap.start()
	if started or not MM.Enabled then
		return
	end
	started = true
	local pg = player:WaitForChild("PlayerGui")
	local gui = Instance.new("ScreenGui")
	gui.Name = "Minimap"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 9 -- under the main UI's panels
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = pg

	local holder = Instance.new("Frame")
	holder.Name = "Holder"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(1, 0)
	holder.Parent = gui

	-- the round window
	local clip = Instance.new("CanvasGroup")
	clip.Name = "Clip"
	clip.Size = UDim2.fromScale(1, 1)
	clip.BackgroundColor3 = COL.back
	clip.BorderSizePixel = 0
	clip.Parent = holder
	local ck = Instance.new("UICorner")
	ck.CornerRadius = UDim.new(0.5, 0)
	ck.Parent = clip

	-- the pivot sits in the middle of the window; the map hangs off it in world studs
	local pivot = Instance.new("Frame")
	pivot.Name = "Pivot"
	pivot.BackgroundTransparency = 1
	pivot.AnchorPoint = Vector2.new(0.5, 0.5)
	pivot.Position = UDim2.fromScale(0.5, 0.5)
	pivot.Size = UDim2.fromOffset(0, 0)
	pivot.Parent = clip
	local zoom = Instance.new("UIScale")
	zoom.Scale = MM.ZoomNear
	zoom.Parent = pivot
	local map = Instance.new("Frame")
	map.Name = "Map"
	map.BackgroundTransparency = 1
	map.Size = UDim2.fromOffset(0, 0)
	map.Parent = pivot
	local tiles = drawMap(map)
	addFog(map)
	-- the overview always underneath; the sharp tiles near you get their picture (checked twice a second) and
	-- lose it again far behind you
	showWhole(tiles)
	local tileCheck = 0

	-- blips (upright, placed by hand each frame)
	local layer = Instance.new("Frame")
	layer.Name = "Blips"
	layer.BackgroundTransparency = 1
	layer.Size = UDim2.fromScale(1, 1)
	layer.ZIndex = 20
	layer.Parent = clip

	-- the signs: looked at twice a second, see pickNearby
	local marks: { [string]: any } = {}
	local signSize = if isTouch then 26 else 38 -- (1 Jan 2027: pictures without a tile)
	-- (green = where the goal light stands)
	local goalPin = Pack.icon("pin", 21 * SIGN, { Name = "Goal", ImageColor3 = GoalLight.COLOR, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 24, Visible = false, Parent = layer })
	local policePool: { Frame } = {}
	for _ = 1, 8 do
		local f = makeBlip(layer, "", Color3.fromRGB(255, 40, 40), 9, 25, nil, true)
		f.Visible = false
		table.insert(policePool, f)
	end

	-- live markers (owner, 2026-10-30): a race forming or on, the meet, another player the police are after. They pulse,
	-- and hang on the rim when far, so you know which way to go. The robberies have their own signs (MapSigns)
	local landmarkPos: { [string]: Vector3 } = {}
	for _, pl in WestLayout.places() do
		landmarkPos[pl.id] = pl.cf.Position
	end
	local function liveEvents(): { { pos: Vector3, glyph: string, color: Color3 } }
		local list = {}
		-- (2026-11-17) GG Gaming Fest is on: YCC pulses
		if workspace:GetAttribute("GGFestLive") == true and landmarkPos.ggfest then
			table.insert(list, { pos = landmarkPos.ggfest, glyph = "G", color = Color3.fromRGB(236, 38, 150) })
		end
		local meetCount = workspace:GetAttribute("MeetCount")
		local meetPos = workspace:GetAttribute("MeetSpot")
		if type(meetCount) == "number" and meetCount >= 2 and typeof(meetPos) == "Vector3" then
			table.insert(list, { pos = meetPos, glyph = "M", color = Color3.fromRGB(255, 110, 220) })
		end
		for _, l in Activities.getLive() do
			table.insert(list, { pos = l.pos, glyph = "R", color = if l.racing then Color3.fromRGB(255, 120, 40) else Color3.fromRGB(255, 180, 60) })
		end
		local cars = workspace:FindFirstChild("PlayerCars")
		for _, p in if Minimap.dots then {} else Players:GetPlayers() do -- (PlayerDots shows them)
			if p ~= player and ((p:GetAttribute("Wanted") :: number?) or 0) > 0 then
				local car = cars and cars:FindFirstChild(p.Name)
				local character = p.Character
				local at = if car and car:IsA("Model") then car:GetPivot().Position elseif character and character.PrimaryPart then character.PrimaryPart.Position else nil
				if at then
					table.insert(list, { pos = at, glyph = "★", color = Color3.fromRGB(255, 60, 60) })
				end
			end
		end
		return list
	end
	Minimap.liveEvents = liveEvents
	local livePool: { Frame } = {}
	for _ = 1, 10 do
		local f = makeBlip(layer, "!", Color3.fromRGB(255, 160, 40), 16, 26, nil, true)
		f.Visible = false
		table.insert(livePool, f)
	end
	-- a vault opening is news for everyone
	workspace:GetAttributeChangedSignal("LiveBank"):Connect(function()
		if workspace:GetAttribute("LiveBank") == true then
			UI.toast("LIVE · The bank vault is open: green $ on the map", Color3.fromRGB(80, 255, 140))
		end
	end)

	-- the player's arrow in the middle (the drawn arrow: white edge, gold inside)
	local arrow: GuiObject
	if Art then
		local a = Instance.new("ImageLabel")
		a.Image = Art.arrow
		a.Size = UDim2.fromOffset(26, 26)
		arrow = a
	else
		local a = Instance.new("TextLabel")
		a.Text = "▲"
		a.TextScaled = true
		a.Font = Enum.Font.GothamBlack
		a.TextColor3 = Theme.Accent
		a.Size = UDim2.fromOffset(18, 18)
		local arrowStroke = Instance.new("UIStroke")
		arrowStroke.Color = Color3.fromRGB(0, 0, 0)
		arrowStroke.Thickness = 1.5
		arrowStroke.Parent = a
		arrow = a
	end
	arrow.AnchorPoint = Vector2.new(0.5, 0.5)
	arrow.Position = UDim2.fromScale(0.5, 0.5)
	arrow.BackgroundTransparency = 1
	arrow.ZIndex = 30
	arrow.Parent = clip

	-- the rim (outside the clip, so it isn't cut) and north
	local rim = Instance.new("Frame")
	rim.Size = UDim2.fromScale(1, 1)
	rim.BackgroundTransparency = 1
	rim.ZIndex = 40
	rim.Parent = holder
	local rk = Instance.new("UICorner")
	rk.CornerRadius = UDim.new(0.5, 0)
	rk.Parent = rim
	local rimStroke = Instance.new("UIStroke")
	rimStroke.Color = Theme.Stroke
	rimStroke.Thickness = 3
	rimStroke.Transparency = if Art then 1 else 0.1 -- (with the drawn rim: only while wanted)
	rimStroke.Parent = rim
	if Art then
		-- the drawn rim: a dark bevelled ring and a soft shadow over the map's edge
		local rimImg = Instance.new("ImageLabel")
		rimImg.BackgroundTransparency = 1
		rimImg.Image = Art.rim
		rimImg.Size = UDim2.fromScale(1, 1)
		rimImg.ZIndex = 39
		-- (24 Dec) the approved look: a thick black ring with a white one inside it (our own picture)
		if Pack.IDS.sheet ~= "" then
			Pack.paint(rimImg, "rim")
			rimImg.AnchorPoint = Vector2.new(0.5, 0.5)
			rimImg.Position = UDim2.fromScale(0.5, 0.5)
			rimImg.Size = UDim2.new(1, 4, 1, 4)
		end
		rimImg.Parent = holder
	end
	local north = Pack.text("N", if isTouch then 13 else 22, if isTouch then 3.6 else 6, { Name = "North", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(26, 26), ZIndex = 41, Parent = holder })
	-- how far it still is, along the road: on the rim's lower edge
	local leftWord = Pack.text("", if isTouch then 13 else 22, if isTouch then 3.6 else 6, { Name = "Left", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.97), Size = UDim2.fromOffset(if isTouch then 80 else 150, if isTouch then 16 else 28), ZIndex = 42, Visible = false, Parent = holder })

	-- size and place: top right, under Roblox's top bar (owner, 2026-10-23). The gui's "Bottom"
	-- attribute tells the cards that sit under it where the map ends.
	-- (24 Dec) the very corner now: the money left it. 96 px on a 390-high phone, 218 on a 900-high PC screen
	local TOP, RIGHT = 14, 14
	local function layout()
		local k = Pack.scaleNow()
		local size = (if isTouch then 96 else 218) * k
		TOP = (if isTouch then 14 else 36) * k
		RIGHT = TOP
		holder.Size = UDim2.fromOffset(size, size)
		-- (the menu's setting: any corner; the left ones stand clear of the tiles, the money and the arrows, the bottom
		-- right one over the dial)
		local left = corner == "TopLeft" or corner == "BottomLeft"
		local bottom = corner == "BottomRight" or corner == "BottomLeft"
		holder.AnchorPoint = Vector2.new(if left then 0 else 1, if bottom then 1 else 0)
		local leftX = if isTouch then (if bottom then 14 else 268) else (if bottom then 36 else 152)
		local upY = if isTouch then (if left then 104 else 214) else (if left then 200 else 508)
		local x = if left then UDim.new(0, leftX * k) else UDim.new(1, -RIGHT)
		local y = if bottom then UDim.new(1, -upY * k) else UDim.new(0, TOP)
		holder.Position = UDim2.new(x, y)
		gui:SetAttribute("Bottom", if bottom then TOP else TOP + size)
		return size
	end
	local radius = layout() / 2
	local radiusNew = true -- (the frame loop places everything again)
	relayout = function()
		radius = layout() / 2
		radiusNew = true
	end
	local cam0 = workspace.CurrentCamera
	if cam0 then
		cam0:GetPropertyChangedSignal("ViewportSize"):Connect(relayout :: any)
	end

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.N then
			shown = not shown
		end
	end)

	-- hidden (N, or Settings > Minimap): a small MAP tile in its place brings it back
	-- (24 Dec: the round X on the map itself is gone, the approved drawing has a clean map)
	local pill = Pack.button("tile", "MAP", if isTouch then 14 else 22, { Name = "MapButton", AnchorPoint = Vector2.new(1, 0), Size = if isTouch then UDim2.fromOffset(70, 46) else UDim2.fromOffset(110, 54), Visible = false, Parent = gui })
	pill.Activated:Connect(function()
		shown = true
	end)
	local function pillThere()
		pill.AnchorPoint, pill.Position = holder.AnchorPoint, holder.Position
	end
	pillThere()
	holder:GetPropertyChangedSignal("Position"):Connect(pillThere)

	-- a tap on the minimap opens the menu's map (24 Dec: it was a second, plainer map of its own, with its own copy of every tile)
	local opener = Instance.new("TextButton")
	opener.AutoButtonColor = false
	opener.Text = ""
	opener.BackgroundTransparency = 1
	opener.Size = UDim2.fromScale(1, 1)
	opener.ZIndex = 39
	opener.Parent = holder
	opener.Activated:Connect(function()
		if Minimap.onOpen then
			Minimap.onOpen()
		end
	end)

	-- the HUD frame of the main UI (the minimap shows only with the HUD)
	local hudFrame: GuiObject? = nil
	local function hudVisible(): boolean
		if not hudFrame or not hudFrame.Parent then
			local main = pg:FindFirstChild("CityLegendsUI")
			hudFrame = if main then main:FindFirstChild("HUD") :: GuiObject? else nil
		end
		return hudFrame ~= nil and (hudFrame :: GuiObject).Visible and not (hudFrame :: GuiObject):GetAttribute("FirstDrive")
	end

	local scale = MM.ZoomNear
	local smoothHeading: number? = nil
	-- (24 Dec, weak phones) this runs every frame: a property is only written when it changes by something you could see.
	-- What the map shows now, in the numbers last written: the marks are placed with the same ones, so they stay on it
	local mapX, mapZ, mapScale, mapAngle = 0, 0, -1, -1000 -- (angle: degrees)
	local cosH, sinH = 1, 0
	local arrowAngle = -1000
	local northX, northY = 0, 0
	local wasOn: boolean?, wasPill: boolean? = nil, nil
	local rimNow = ""
	-- per mark: false = hidden, else its place (x, y in quarter px)
	local put: { [any]: any } = {}
	local CLEAR = if isTouch then 16 else 27 -- (no mark closer to the N than this)
	local function hide(f: GuiObject)
		if put[f] ~= false then
			put[f] = false
			f.Visible = false
		end
	end
	local RIM = if isTouch then 8 else 14 -- (a mark on the rim stays whole)
	-- a world point -> its spot in the window (offset from the middle); far ones hide, or wait on the rim (`edge`)
	local function place(f: GuiObject, p: Vector3, edge: boolean)
		local dx, dz = (p.X - mapX) * mapScale, (p.Z - mapZ) * mapScale
		local d = math.sqrt(dx * dx + dz * dz)
		local maxR = radius - RIM
		if d > maxR then
			if not edge then
				hide(f)
				return
			end
			dx, dz = dx / d * maxR, dz / d * maxR
		end
		-- turn by -heading: the camera's forward becomes up
		local sx = dx * cosH + dz * sinH
		local sy = -dx * sinH + dz * cosH
		-- the N keeps its place on the rim: a sign under it goes, one that shows the way moves in a little
		local nx, ny = sx - northX, sy - northY
		local near = math.sqrt(nx * nx + ny * ny)
		if near < CLEAR then
			if not edge then
				hide(f)
				return
			end
			local inward = (CLEAR - near) / radius
			sx, sy = sx - northX * inward, sy - northY * inward
		end
		sx, sy = math.floor(sx * 4 + 0.5) / 4, math.floor(sy * 4 + 0.5) / 4
		local was = put[f]
		if not was then
			put[f] = { sx, sy }
			f.Visible = true
		elseif was[1] ~= sx or was[2] ~= sy then
			was[1], was[2] = sx, sy
		else
			return
		end
		f.Position = UDim2.new(0.5, sx, 0.5, sy)
	end
	-- the signs that can come into view before the next look (twice a second); the others are hidden and left alone. Two that
	-- would lie on each other: the more important one stays
	local nearby: { Blip } = {}
	local function pickNearby(here: Vector3)
		local reach = radius / math.min(MM.ZoomFar, MM.ZoomNear) + 400
		local cop = player:GetAttribute("Officer") ~= nil
		local goal = Minimap.goal()
		local apart = signSize * 1.05 / math.max(mapScale, 0.02)
		local list = MapSigns.list()
		table.sort(list, function(a, b)
			return if a.rank ~= b.rank then a.rank < b.rank else a.id < b.id
		end)
		table.clear(nearby)
		local stays: { [string]: boolean } = {}
		for _, s in list do
			if s.main or s.group == "fuel" or s.group == "atm" or s.id == "guncrate" then
				local dx, dz = s.at.X - here.X, s.at.Z - here.Z
				local edge = cop and s.rob == "busy" -- (a robbery going on is the police's business wherever it is)
				if edge or dx * dx + dz * dz < reach * reach then
					local free = true
					-- (the gun store in the hideout's yard: next to its sign, not under it)
					local at = s.at
					for _, b in if s.beside then nearby else {} do
						if (b :: any).id == s.beside and math.abs(b.pos.X - at.X) < apart and math.abs(b.pos.Z - at.Z) < apart then
							at = Vector3.new(b.pos.X + (if at.X < b.pos.X then -1.02 else 1.02) * apart, at.Y, b.pos.Z)
							break
						end
					end
					for _, b in nearby do
						if not edge and math.abs(b.pos.X - at.X) < apart and math.abs(b.pos.Z - at.Z) < apart then
							free = false
							break
						end
					end
					if free then
						local m = marks[s.id]
						if not m then
							m = MapSigns.make(layer, signSize, 21)
							marks[s.id] = m
						end
						MapSigns.paint(m, s, { cop = cop, goal = goal ~= nil and math.abs(s.to.X - goal.X) + math.abs(s.to.Z - goal.Z) < 60 })
						stays[s.id] = true
						table.insert(nearby, { frame = m.box, pos = at, edge = edge, id = s.id, live = s.live } :: any)
					end
				end
			end
		end
		for id, m in marks do
			if not stays[id] then
				hide(m.box)
			end
		end
	end
	-- what is on now: looked up ten times a second, it pulses every frame
	local events: { any } = {}
	local eventsIn = 0
	local glyphNow: { [any]: string } = {}
	local colorNow: { [any]: Color3 } = {}
	local function tint(f: any, c: Color3)
		if colorNow[f] ~= c then
			colorNow[f] = c
			f.BackgroundColor3 = c
		end
	end
	local COP_RED, COP_BLUE = Color3.fromRGB(255, 40, 40), Color3.fromRGB(60, 120, 255)
	local NOBODY: { Vector3 } = {}
	local hereNow, facingNow, walking = Vector3.zero, Vector3.new(0, 0, -1), false
	local leftIn = 0
	-- the line along the roads (a race: its whole way, client/RouteLine). None when the place is right there
	RouteLine.start({
		map = map,
		width = if isTouch then 4 else 7,
		radius = function(): number
			return radius
		end,
		scale = function(): number
			return if mapScale > 0 then mapScale else 0
		end,
		here = function(): (Vector3, Vector3, boolean)
			return hereNow, facingNow, walking
		end,
		race = Activities.getRace,
		-- (2 Jan 2027, owner: "as a firefighter, when the way point shows to the fire, they can go the roads backwards") only with the siren on
		against = function(): boolean
			local cars = workspace:FindFirstChild("PlayerCars")
			local car = cars and cars:FindFirstChild(Players.LocalPlayer.Name)
			return car ~= nil and not walking and car:GetAttribute("JobCar") == "fire" and car:GetAttribute("Siren") == true
		end,
		goal = function(): Vector3?
			local goal = Minimap.goal()
			if not goal or hereNow == Vector3.zero or (goal == Activities.getTarget() and goal ~= Activities.getGoal()) then
				return nil
			end
			local dx, dz, near = goal.X - hereNow.X, goal.Z - hereNow.Z, if walking then 300 else 90
			return if dx * dx + dz * dz < near * near then nil else goal
		end,
	})
	RunService.RenderStepped:Connect(function(dt)
		local hud = hudVisible()
		local on = shown and hud
		if on ~= wasOn then
			wasOn = on
			holder.Visible = on
		end
		local back = hud and not shown
		if back ~= wasPill then
			wasPill = back
			pill.Visible = back
		end
		if not on then
			return
		end
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		-- where we are and which way the camera looks
		local model = Driving.getModel()
		local character = player.Character
		local hrp = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
		local here: Vector3
		local facing: Vector3
		if model and model.PrimaryPart then
			here = model.PrimaryPart.Position
			facing = model.PrimaryPart.CFrame.LookVector
		elseif hrp then
			here = hrp.Position
			facing = hrp.CFrame.LookVector
		else
			here = cam.Focus.Position
			facing = cam.CFrame.LookVector
		end
		hereNow, facingNow, walking = here, facing, model == nil
		local look = cam.CFrame.LookVector
		-- 0 = north, clockwise; smoothed, so the camera's shake and sway don't jiggle the map
		local wantHeading = math.atan2(look.X, -look.Z)
		if smoothHeading == nil then
			smoothHeading = wantHeading
		end
		local turn = (wantHeading - smoothHeading + math.pi) % (2 * math.pi) - math.pi
		smoothHeading = (smoothHeading :: number) + turn * math.min(1, dt * 9)
		local heading = smoothHeading :: number
		tileCheck -= dt
		if tileCheck <= 0 then
			tileCheck = 0.5
			-- (2026-11-18: by the tile's box, not its middle; the 1:1 tiles are 5,120 studs wide and never came near)
			loadNear(tiles, here, 2600, 7000)
			pickNearby(here)
		end
		-- zoom out with speed
		local mph = Config.spsToMph(Driving.getSpeed())
		local want = MM.ZoomNear + (MM.ZoomFar - MM.ZoomNear) * math.clamp(mph / MM.FarMph, 0, 1)
		scale += (want - scale) * math.min(1, dt * 2.5)
		local turned = false
		if math.abs(scale - mapScale) > 0.0002 then
			mapScale, turned = scale, true
			zoom.Scale = scale
		end
		if math.abs(here.X - mapX) > 0.25 or math.abs(here.Z - mapZ) > 0.25 then
			mapX, mapZ, turned = here.X, here.Z, true
			map.Position = UDim2.fromOffset(-mapX, -mapZ)
		end
		local angle = math.deg(heading)
		if math.abs(angle - mapAngle) > 0.05 or radiusNew then
			mapAngle, turned, radiusNew = angle, true, false
			pivot.Rotation = -angle
			cosH, sinH = math.cos(heading), math.sin(heading)
			-- north on the rim
			northX, northY = -sinH * radius, -cosH * radius
			north.Position = UDim2.new(0.5, northX, 0.5, northY)
		end
		-- the arrow points where the car (or you) faces, relative to the camera
		local carAngle = math.deg(math.atan2(facing.X, -facing.Z) - heading)
		if math.abs(carAngle - arrowAngle) > 0.2 then
			arrowAngle = carAngle
			arrow.Rotation = carAngle
		end
		for _, b in nearby do
			local live = (b :: any).live
			if live then
				b.pos = live() or b.pos
			end
			if turned or live then
				place(b.frame, b.pos, b.edge)
			end
		end
		-- the menu's waypoint: gone once you're there
		local wp = moved()
		if wp and not tied and Vector3.new(wp.X - here.X, 0, wp.Z - here.Z).Magnitude < 40 then
			Minimap.setWaypoint(nil)
			if not player:GetAttribute("Guide") then -- (it hid the guide's "Stop next to the DELIVERY sign")
				Audio.ui("Confirm", 1.15)
				UI.toast("You've arrived", Color3.fromRGB(74, 234, 172))
			end
		end
		-- the goal: a bag's drop-off, the race's gate, the delivery, or the waypoint
		local goal = Minimap.goal()
		if goal then
			place(goalPin, goal, true)
		else
			hide(goalPin)
		end
		leftIn -= dt
		if leftIn <= 0 then
			leftIn = 0.25
			local far = if goal then RouteLine.left() or Vector3.new(goal.X - here.X, 0, goal.Z - here.Z).Magnitude else 0
			local words = if goal and Activities.getTarget() == Activities.getGoal() then UI.distText(far) else ""
			-- (never on the N: driving south it stands at the top)
			local low = northY < 0 or math.abs(northX) > radius * 0.55
			if leftWord:GetAttribute("Low") ~= low then
				leftWord:SetAttribute("Low", low)
				leftWord.Position = UDim2.fromScale(0.5, if low then 0.97 else 0.05)
			end
			if leftWord:GetAttribute("Says") ~= words then
				leftWord:SetAttribute("Says", words)
				leftWord.Text = words
				leftWord.Visible = words ~= ""
			end
		end
		-- live markers: far ones on the rim
		eventsIn -= dt
		if eventsIn <= 0 then
			eventsIn = 0.1
			events = liveEvents()
		end
		local flash = math.floor(os.clock() * 4) % 2 == 0
		local big = 16 * SIGN * (1 + 0.25 * math.sin(os.clock() * 6))
		for i, f in livePool do
			local e = events[i]
			if e then
				if glyphNow[f] ~= e.glyph then
					glyphNow[f] = e.glyph;
					(f:FindFirstChildOfClass("TextLabel") :: TextLabel).Text = e.glyph
				end
				tint(f, if e.glyph == "★" and not flash then COP_BLUE else e.color)
				f.Size = UDim2.fromOffset(big, big)
				place(f, e.pos, true)
			else
				hide(f)
			end
		end
		-- the other players; without them the police cars, flashing red and blue
		if Minimap.dots then
			Minimap.dots(layer, place :: any, hide)
		end
		local cops = if Minimap.dots then NOBODY else Police.getUnitPositions()
		for i, f in policePool do
			local p = cops[i]
			if p then
				tint(f, if flash then COP_RED else COP_BLUE)
				place(f, p, false)
			else
				hide(f)
			end
		end
		-- the rim flashes while you're wanted
		local rimWant = if Police.getWanted() <= 0 then "calm" elseif flash then "red" else "blue"
		if rimWant ~= rimNow then
			rimNow = rimWant
			if rimWant == "calm" then
				rimStroke.Color = Theme.Stroke
				rimStroke.Thickness = 3
				rimStroke.Transparency = if Art then 1 else 0.1
			else
				rimStroke.Color = if flash then COP_RED else COP_BLUE
				rimStroke.Thickness = 4
				rimStroke.Transparency = 0.1
			end
		end
	end)
end

return Minimap
