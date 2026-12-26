--[[ StationPlace (26 Dec 2026): puts the City Police station with the jail on the map, from the three imported models.
	Edit, in your Studio turn. First insert the assets of ids.json (insert_asset, parentPath ServerStorage) as JailHold_Station,
	JailHold_StationInside, JailHold_StationBits. Then run this file. Running it again makes everything anew.
	Boxes and marks come from plan.json (run.py). Kinds: w = a wall: solid, seen, throws the shadow, stops the camera (it stands
	inside the drawn wall); s = solid, not seen; c = solid, not seen, a camera or a look goes through (bars, glass, high wire). ]]
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local v, rgb = Vector3.new, Color3.fromRGB
local JD = require(RS.Shared.JailData:Clone())
local F = JD.Frame
local M = Enum.Material
local WHITE = Color3.new(1, 1, 1)
local BOXES = {
	{"Maina0","w",-47.87,0,56.13,-17.13,27.27,57.07},
	{"Maint0","w",-17.13,10.13,56.13,-6.87,27.27,57.07},
	{"Mainz","w",-6.87,0,56.13,23.87,27.27,57.07},
	{"Mainz","w",22.93,0,56.13,23.87,27.27,99.87},
	{"Maina0","w",-47.87,0,56.13,-46.93,27.27,71.87},
	{"Maint0","w",-47.87,9.13,71.87,-46.93,27.27,78.13},
	{"Mainz","w",-47.87,0,78.13,-46.93,27.27,99.87},
	{"Maina0","w",-47.87,0,98.93,-31.13,27.27,99.87},
	{"Maint0","w",-31.13,10.13,98.93,-21.87,27.27,99.87},
	{"Mainz","w",-21.87,0,98.93,23.87,27.27,99.87},
	{"MainRoof","w",-47.8,13.2,56.2,23.8,25.4,99.8},
	{"Post","w",-23.7,0,46.1,-21.9,10.8,47.9},
	{"Post","w",-2.1,0,46.1,-0.3,10.8,47.9},
	{"PorchRoof","w",-24.9,11,45.1,0.9,12.2,56},
	{"PorchFloor","s",-24.6,-1,45.4,0.6,0.4,56},
	{"Leaf","c",-16.92,0.4,57.35,-16.68,9.4,61.4},
	{"Leaf","c",-7.32,0.4,57.35,-7.08,9.4,61.4},
	{"Garagea0","w",-95.87,0,60.13,-94.13,13.87,61.07},
	{"Garaget0","w",-94.13,10.53,60.13,-80.67,13.87,61.07},
	{"Garagea1","w",-80.67,0,60.13,-78.73,13.87,61.07},
	{"Garaget1","w",-78.73,10.53,60.13,-65.27,13.87,61.07},
	{"Garagea2","w",-65.27,0,60.13,-63.33,13.87,61.07},
	{"Garaget2","w",-63.33,10.53,60.13,-49.87,13.87,61.07},
	{"Garagez","w",-49.87,0,60.13,-48.13,13.87,61.07},
	{"Garagez","w",-95.87,0,60.13,-94.93,13.87,95.87},
	{"Garagez","w",-95.87,0,94.93,-48.13,13.87,95.87},
	{"GarageRoof","w",-95.8,12.5,60.2,-48,12.93,95.8},
	{"Cellsa0","w",-47.87,0,100.13,-46.93,14.27,103.52},
	{"Cellsb0","w",-47.87,0,103.52,-46.93,4.77,109.18},
	{"Cellst0","w",-47.87,9.03,103.52,-46.93,14.27,109.18},
	{"Cellsa1","w",-47.87,0,109.18,-46.93,14.27,116.22},
	{"Cellsb1","w",-47.87,0,116.22,-46.93,4.77,121.88},
	{"Cellst1","w",-47.87,9.03,116.22,-46.93,14.27,121.88},
	{"Cellsa2","w",-47.87,0,121.88,-46.93,14.27,128.92},
	{"Cellsb2","w",-47.87,0,128.92,-46.93,4.77,134.58},
	{"Cellst2","w",-47.87,9.03,128.92,-46.93,14.27,134.58},
	{"Cellsa3","w",-47.87,0,134.58,-46.93,14.27,141.62},
	{"Cellsb3","w",-47.87,0,141.62,-46.93,4.77,147.28},
	{"Cellst3","w",-47.87,9.03,141.62,-46.93,14.27,147.28},
	{"Cellsz","w",-47.87,0,147.28,-46.93,14.27,151.87},
	{"Cellsz","w",-47.87,0,150.93,-18.13,14.27,151.87},
	{"Cellsa0","w",-19.07,0,100.13,-18.13,14.27,102.47},
	{"Cellst0","w",-19.07,9.53,102.47,-18.13,14.27,109.33},
	{"Cellsz","w",-19.07,0,109.33,-18.13,14.27,151.87},
	{"CellWin1","c",-47.7,4.9,103.65,-47.3,8.9,109.05},
	{"CellWin2","c",-47.7,4.9,116.35,-47.3,8.9,121.75},
	{"CellWin3","c",-47.7,4.9,129.05,-47.3,8.9,134.45},
	{"CellWin4","c",-47.7,4.9,141.75,-47.3,8.9,147.15},
	{"CellRoof","w",-47.8,12.9,100,-18.2,13.73,151.8},
	{"RoofWire","c",-47.65,14.4,107.8,-47.15,27,151.7},
	{"RoofWire","c",-47.15,14.4,151.15,-18.3,27,151.65},
	{"Yardz","w",24.13,0,62.13,60.87,15.17,63.07},
	{"YardTop","c",24,15,62.4,61,34,62.8},
	{"Yardz","w",87.13,0,62.13,99.07,15.17,63.07},
	{"YardTop","c",87,15,62.4,99.2,34,62.8},
	{"Yardz","w",98.13,0,63.33,99.07,15.17,151.87},
	{"YardTop","c",98.4,15,63.2,98.8,34,152},
	{"Yardz","w",-17.87,0,152.13,99.07,15.17,153.07},
	{"YardTop","c",-18,15,152.4,99.2,34,152.8},
	{"GatePost","s",60,0,61.6,62,34,63.6},
	{"GatePost","s",86,0,61.6,88,34,63.6},
	{"GateTop","c",62,14,62.4,86,34,62.8},
	{"Tower","w",85.3,0,139.3,95.9,23.2,149.9},
	{"TowerCabin","w",86.3,23.4,140.3,94.9,31.8,148.9},
	{"Front","s",-100,0,0.3,-89,5.4,1.1},
	{"Front","s",-55,0,0.3,60,5.4,1.1},
	{"Front","s",88,0,0.3,100,5.4,1.1},
	{"Stone","s",-50.5,0,-30,-31.5,6.5,-27.5},
	{"Ground","s",-101,-4,-22,101,0,156},
	{"PartAa0","w",-33.87,0,57.33,-32.93,12.27,61.87},
	{"PartAt0","w",-33.87,9.53,61.87,-32.93,12.27,70.13},
	{"PartAz","w",-33.87,0,70.13,-32.93,12.27,98.67},
	{"PartBa0","w",-32.67,0,83.73,7.87,12.27,84.67},
	{"PartBt0","w",7.87,10.13,83.73,17.13,12.27,84.67},
	{"PartBz","w",17.13,0,83.73,22.67,12.27,84.67},
	{"Floor","s",-48,-1,56,24,0.4,100},
	{"Floor","s",-48,-1,100,-18,0.4,152},
	{"Ceil","s",-47,12.4,57,23,13.1,99.5},
	{"Step","s",-49.6,-1,71.6,-48,0.4,78.4},
	{"Step","s",-18,-1,102.2,-16.4,0.4,109.6},
	{"Tools","s",-84.4,0,92.3,-79.1,5.1,94.8},
	{"Tyres","s",-94,0,91,-87.6,2.5,94.8},
	{"Bench","s",-73.9,0,91.9,-58.1,3.4,94.7},
	{"Part","w",-47,0,112.4,-32.65,12.7,113},
	{"Part","w",-47,0,125.1,-32.65,12.7,125.7},
	{"Part","w",-47,0,137.8,-32.65,12.7,138.4},
	{"Bars","c",-32.72,0,100,-32.48,12.4,104.65},
	{"Bars","c",-32.72,0,110.05,-32.48,12.4,112.3},
	{"Bars","c",-32.72,9.2,104.65,-32.48,12.4,110.05},
	{"Bunk","s",-46.8,0,109.3,-38.5,2.3,112.3},
	{"Bars","c",-32.72,0,113.1,-32.48,12.4,117.35},
	{"Bars","c",-32.72,0,122.75,-32.48,12.4,125},
	{"Bars","c",-32.72,9.2,117.35,-32.48,12.4,122.75},
	{"Bunk","s",-46.8,0,122,-38.5,2.3,125},
	{"Bars","c",-32.72,0,125.8,-32.48,12.4,130.05},
	{"Bars","c",-32.72,0,135.45,-32.48,12.4,137.7},
	{"Bars","c",-32.72,9.2,130.05,-32.48,12.4,135.45},
	{"Bunk","s",-46.8,0,134.7,-38.5,2.3,137.7},
	{"Bars","c",-32.72,0,138.5,-32.48,12.4,142.75},
	{"Bars","c",-32.72,0,148.15,-32.48,12.4,150.8},
	{"Bars","c",-32.72,9.2,142.75,-32.48,12.4,148.15},
	{"Bunk","s",-46.8,0,147.8,-38.5,2.3,150.8},
	{"Bench","s",-20.7,0,124,-19.2,2,136},
	{"Desk","s",-26,0,73,2,3.8,75.4},
	{"Chairs","s",20.2,0,61,22.8,3,73.4},
	{"Water","s",-31.6,0,80.4,-30,5,82},
	{"Files","s",-15.6,0,96.5,-9.2,5.8,98.8},
	{"Files","s",-0.6,0,84.8,3.6,5.8,87.1},
	{"Boxes","s",18.4,0,93.1,22.8,3.6,98.8},
	{"Lockers","s",-46.8,0,79.4,-45,7.4,97.6},
	{"Bench","s",-41.6,0,82,-39.8,2,95},
	{"Crate","s",-17.7,0,134.9,-13.1,4.7,139.5},
	{"Crate","s",-17.7,0,139.9,-13.1,9.4,149.5},
	{"Crate","s",-12.6,0,140.1,-8,4.7,144.7},
	{"Shade","s",-17.9,9.2,113.5,-7.6,9.6,126.5},
	{"ShadePost","s",-8,0,114,-7.4,8.6,114.8},
	{"ShadePost","s",-8,0,125.2,-7.4,8.6,126},
	{"Bench","s",-17.7,0,116,-15.9,1.9,124},
	{"NetPost","s",21.7,0,127.7,22.3,6,128.3},
	{"NetPost","s",41.7,0,127.7,42.3,6,128.3},
	{"Net","c",22,3.6,127.85,42,6.1,128.15},
	{"LinePost","s",29.7,0,71.7,30.3,7,72.3},
	{"LinePost","s",29.7,0,91.7,30.3,7,92.3},
	{"Trough","s",8,0,100,14,2.2,102.2},
	{"Bench","s",52,0,118,54,1.9,126},
}
local MARKS = { Sign=v(-12,24.8,54.9),GateLamp=v(61,16.6,62.6),SearchLamp=v(81.7,27.9,136.6),Stone=v(-41,3.65,-29.82),CellDoor1=v(-32.18,0.4,107.35),Cell1=v(-39,0.4,106.95),CellDoor2=v(-32.18,0.4,120.05),Cell2=v(-39,0.4,119.65),CellDoor3=v(-32.18,0.4,132.75),Cell3=v(-39,0.4,132.35),CellDoor4=v(-32.18,0.4,145.45),Cell4=v(-39,0.4,145.05),Desk=v(-12,3.2,72.4),Tube1=v(-20,11.2,66),Tube2=v(8,11.2,66),Tube3=v(-10,11.2,79),Tube4=v(-18,11.2,91.8),Tube5=v(10,11.2,91.8),Tube6=v(-40.4,11.2,78),Tube7=v(-26,11.2,110),Tube8=v(-26,11.2,137),Tube9=v(-80,11.2,78),Tube10=v(-60,11.2,78),Tube11=v(-40,11.2,106.35),Tube12=v(-40,11.2,119.05),Tube13=v(-40,11.2,131.75),Tube14=v(-40,11.2,144.45) }

-- piece = { material, variant, colour, reflectance, transparency }
local PLASTER, WEATHER = { M.Plaster, "YgnRenderPainted" }, { M.Concrete, "YgnConcreteBare" }
local LOOK = {
	Station = {
		Render = PLASTER, Concrete = WEATHER, InWalls = PLASTER,
		Paving = { M.Pavement, "YgnConcreteLaneSlab" }, Ground = { M.Asphalt, "YgnAsphaltWorn" }, YardGround = { M.Ground, "YgnDirtPacked" }, Lawn = { M.Grass, "", rgb(164, 169, 124) },
		Lines = { M.SmoothPlastic, "CL_RoadPaintWorn" }, Roof = { M.Metal, "YgnSteelPainted" }, Steel = { M.Metal, "YgnSteelPainted" },
		Glass = { M.SmoothPlastic, "", WHITE, 0.12 }, GlassLit = { M.SmoothPlastic, "", rgb(214, 222, 255) }, InGlassDark = { M.SmoothPlastic, "", WHITE, 0.1 }, Wire = { M.SmoothPlastic, "" }, Tanks = { M.SmoothPlastic, "", WHITE, 0.03 }, Things = { M.SmoothPlastic, "" },
	},
	StationInside = {
		InInWalls = PLASTER, Ceiling = PLASTER, InConcrete = WEATHER, Lobby = { M.Granite, "YgnTerrazzoGrey" }, InFloor = { M.Concrete, "YgnConcreteBare" },
		InInGlassDark = { M.SmoothPlastic, "", WHITE, 0.1 }, InLines = { M.SmoothPlastic, "" }, InThings = { M.SmoothPlastic, "" }, Wood = { M.WoodPlanks, "YgnWoodPainted" }, Bars = { M.Metal, "YgnSteelPainted" },
		InGlass = { M.Glass, "", rgb(196, 226, 236), 0.05, 0.55 }, Tubes = { M.Neon, "", rgb(214, 220, 222) },
		YardWood = { M.WoodPlanks, "YgnWoodRaw" }, YardThings = { M.SmoothPlastic, "" }, YardRoof = { M.Metal, "YgnSteelPainted" },
	},
	StationBits = {
		CellDoor = { M.Metal, "YgnSteelPainted" }, Gate = { M.Metal, "YgnSteelPainted" }, YardGate = { M.Metal, "YgnSteelPainted" }, CamArm = { M.SmoothPlastic, "" }, CamHead = { M.SmoothPlastic, "" },
		CamEye = { M.Neon, "", rgb(255, 52, 40) }, LampHead = { M.SmoothPlastic, "" }, LampGlass = { M.Neon, "", rgb(255, 242, 208) }, Truck = { M.SmoothPlastic, "", WHITE, 0.05 }, TruckDoorL = { M.SmoothPlastic, "", WHITE, 0.05 }, TruckDoorR = { M.SmoothPlastic, "", WHITE, 0.05 },
	},
}
-- where build_bits.py laid the moving pieces out
local OFF = { CellDoor = v(-22, 0, 0), Gate = v(-12, 0, 0), YardGate = v(6, 0, 0), CamArm = v(-26, 14, 0), CamHead = v(-26, 14, 0), CamEye = v(-26, 14, 0), LampHead = v(-18, 15, 0), LampGlass = v(-18, 15, 0), Truck = v(34, 0, 2), TruckDoorL = v(37.6, 2.1, 9.06), TruckDoorR = v(30.4, 2.1, 9.06) }

local function find(hold, name)
	for _, d in hold:GetDescendants() do
		if d:IsA("MeshPart") and (d.Name == name or d.Name:match("^(.-)_Node") == name or d.Name:match("([^%.]+)$") == name) then return d end
	end
	error("no part " .. name .. " in " .. hold.Name)
end
local function pieces(which)
	local hold = SS:FindFirstChild("JailHold_" .. which)
	assert(hold, "insert JailHold_" .. which .. " first")
	local a, b = find(hold, "KitRef"), find(hold, "KitRefX")
	local d = b.Position - a.Position
	assert(math.abs(d.Magnitude - 100) < 0.05, "scale is off: " .. d.Magnitude)
	local origin = CFrame.new(a.Position) * CFrame.Angles(0, math.atan2(-d.Z, d.X), 0) * CFrame.new(0, 30, 0)
	local out = {}
	for name, look in LOOK[which] do
		local p = find(hold, name):Clone()
		p:ClearAllChildren()
		p.Name, p.TextureID = name, ""
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Material, p.MaterialVariant, p.Color, p.Reflectance, p.Transparency = look[1], look[2], look[3] or WHITE, look[4] or 0, look[5] or 0
		out[name] = { part = p, at = origin:ToObjectSpace(p.CFrame) }
	end
	return out
end
local later = {} -- (fidelity sticks only once the part is in the place)

local map = workspace:FindFirstChild("Yangon") or workspace:FindFirstChild("Yangon1to1")
local old = map:FindFirstChild("PoliceStation")
if old then old:Destroy() end
local station = Instance.new("Model")
station.Name = "PoliceStation"
local function group(name, center, range)
	local f = Instance.new("Folder")
	f.Name = name
	if range then
		f:SetAttribute("Center", F:PointToWorldSpace(center))
		f:SetAttribute("Range", range)
		f:AddTag("LOD")
	end
	f.Parent = station
	return f
end
local solid, clear = group("Solid"), group("Clear")
local shell, inside, yard = group("Shell", v(0, 10, 70), 950), group("Inside", v(-30, 6, 100), 250), group("YardThings", v(20, 5, 110), 300)

for _, b in BOXES do
	local lo, hi = v(b[3], b[4], b[5]), v(b[6], b[7], b[8])
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = b[1], hi - lo, F * CFrame.new((lo + hi) / 2)
	p.Anchored, p.CanTouch = true, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Material, p.Color = M.SmoothPlastic, if string.find(b[1], "^Yard") or string.find(b[1], "^Cell") or string.find(b[1], "^Tower") then rgb(176, 174, 166) else rgb(214, 206, 186)
	p.Transparency = if b[2] == "w" then 0 else 1
	p.CastShadow = b[2] == "w"
	p.CanQuery = b[2] ~= "c"
	p.Parent = if b[2] == "c" then clear else solid
end
for which, home in { Station = shell, StationInside = inside } do
	for name, q in pieces(which) do
		q.part.CFrame = F * q.at
		q.part.Parent = if string.find(name, "^Yard") and which == "StationInside" then yard else home
		table.insert(later, q.part)
		if name == "GlassLit" then q.part:AddTag("LampGlow") end -- (client/WorldFx: Neon at night, plain by day)
	end
end

-- the words on the board and on the name stone
local function words(name, size, at, big, small, en, my)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, F * CFrame.new(at) -- (front = -Z, toward the road)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.Brightness, g.MaxDistance = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 24, 0.35, 1.2, 900
	for _, w in { { "Big", en or "CITY POLICE", big }, { "Small", my or "မြို့တော်ရဲ", small } } do
		local t = Instance.new("TextLabel")
		t.Name, t.Text, t.BackgroundTransparency, t.TextScaled = w[1], w[2], 1, true
		t.Font, t.TextColor3 = Enum.Font.GothamBold, rgb(246, 248, 250)
		t.Position, t.Size = UDim2.fromScale(w[3][1], w[3][2]), UDim2.fromScale(w[3][3], w[3][4])
		t:SetAttribute("NoTranslate", true)
		t.Parent = g
	end
	g.Parent = p
	p.Parent = shell
end
words("SignWords", v(29, 3.4, 0.05), v(-12, 24.8, 54.84), { 0.03, 0.12, 0.52, 0.76 }, { 0.58, 0.06, 0.39, 0.88 })
words("StoneWords", v(15.6, 3.7, 0.05), v(-41, 3.65, -29.86), { 0.04, 0.05, 0.92, 0.5 }, { 0.14, 0.53, 0.72, 0.42 })
words("JailWords", v(28.6, 3.5, 0.05), v(42.5, 10.6, 61.08), { 0.03, 0.12, 0.44, 0.76 }, { 0.52, 0.06, 0.45, 0.88 }, "CITY JAIL", "အချုပ်ခန်း")

-- lights: a few, no shadows; inside only near, outside only at night
local function light(name, at, home, kind, props, night)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, v(0.4, 0.4, 0.4), F * CFrame.new(at)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
	local l = Instance.new(kind)
	l.Shadows = false
	for k, x in props do l[k] = x end
	l:AddTag("LODLight")
	if night then l:AddTag("DayOff") else l:SetAttribute("LodRange", 150) end
	l.Parent = p
	p.Parent = home
end
local COLD, WARM = rgb(236, 242, 255), rgb(255, 226, 178)
for name, at in { Desk1 = v(-18, 10.5, 68), Desk2 = v(8, 10.5, 68), Hall = v(-4, 10.5, 91.8), Cells1 = v(-29, 10.5, 111), Cells2 = v(-29, 10.5, 139), Lockers = v(-40.4, 10.5, 78), Garage1 = v(-84, 10.5, 78), Garage2 = v(-60, 10.5, 78) } do
	light(name, at, inside, "PointLight", { Color = COLD, Range = 30, Brightness = 0.9 })
end
light("Porch", v(-12, 10.4, 50), shell, "PointLight", { Color = WARM, Range = 26, Brightness = 1.3 }, true)
light("SignLight", v(-12, 27.5, 47), shell, "PointLight", { Color = COLD, Range = 22, Brightness = 1.1 }, true)
light("GateLight", v(61, 16.2, 60), shell, "PointLight", { Color = COLD, Range = 40, Brightness = 1.6 }, true)
light("JailLight", v(42.5, 14, 56), shell, "PointLight", { Color = COLD, Range = 24, Brightness = 1.2 }, true)
light("GarageLight", v(-72, 10, 57), shell, "PointLight", { Color = COLD, Range = 34, Brightness = 1.2 }, true)
light("YardLight", v(20, 15, 104), shell, "PointLight", { Color = COLD, Range = 46, Brightness = 1.1 }, true)
light("DriveLight", v(-72, 13, -4), shell, "PointLight", { Color = COLD, Range = 40, Brightness = 1 }, true)

inside:SetAttribute("Pieces", #inside:GetChildren()) -- (client/JailClient waits for all of them before you see the cell)
station.Parent = map
-- the grass under it goes 12 studs lower: from afar Roblox draws the ground coarser and it came up through the floor
for _, z in { { -35, -18, -1.5 }, { -18, 152, -0.6 } } do
	workspace.Terrain:FillBlock(F * CFrame.new(0, z[3] - 6, (z[1] + z[2]) / 2), v(194, 12, z[2] - z[1]), M.Air)
end

-- the moving pieces: client/JailClient clones them
local kit = RS:FindFirstChild("JailKit")
if kit then kit:Destroy() end
kit = Instance.new("Folder")
kit.Name = "JailKit"
for name, q in pieces("StationBits") do
	q.part:SetAttribute("Off", CFrame.new(-OFF[name]) * q.at)
	q.part.CFrame = q.at
	q.part.Parent = kit
	table.insert(later, q.part)
end
kit.Parent = RS
for _, p in later do
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.RenderFidelity = Enum.RenderFidelity.Precise
	task.wait()
end
local parts, tris = 0, 0
for _, d in station:GetDescendants() do if d:IsA("BasePart") then parts += 1 end end
return ("station: %d parts (%d solid, %d clear), shell %d, inside %d, yard %d, kit %d"):format(parts, #solid:GetChildren(), #clear:GetChildren(), #shell:GetChildren(), #inside:GetChildren(), #yard:GetChildren(), #kit:GetChildren())
