--!nocheck
--[[
	GemsMuseumInside (Studio, Edit; 24 Dec 2026, owner on the old hall: "This look awful")
	The ground floor of the real Myanma Gems Museum and Gems Mart (Kabar Aye Pagoda Road): the lobby and the hall with
	twelve jewellery stalls, from dated photos (vault: City Legends/2026-12-24 Gems Museum inside - real photos and rebuild).
	Meshes: gems/build.py. What stands where: gems/pack_place.py writes the DATA block below.

	The old inside was never saved in the place: src/server/GemShowcase.lua drew it from plain parts at every server start.
	Now this model is saved in the place and GemShowcase finds it (Config.mapRoot().Interiors.GemsMuseumInside), draws
	nothing of its own and only adds the prompts, the glass splinters and the alarm. Without the model it draws the old hall.

	Use (Edit, under the studio lock; put this file in a ModuleScript in ServerStorage.ClaudeTools, take it out after):
		local G = require(ServerStorage.ClaudeTools.GemsMuseumInside:Clone())
		G.build()   -- loads the two models by id, places everything, returns what it moved and the counts
		G.check()   -- run it after build: must say 0 problems
		G.undo()    -- takes the new inside out and puts back what build() moved
]]

local PLAIN = Enum.Material.SmoothPlastic -- (the textured built-in materials render dark in Yangon)
local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")
local InsertService = game:GetService("InsertService")

-- Open Cloud ids (group 33151111), also in gems/ids.json
local IDS = { Kit = 111161093038822, Room = 101973156573998, atlas = 118511049477048, terrazzo = 140484521497056, granite = 94158059122732, ceiling = 104552017810490 }

-- Config.YangonVenues.Sites.gems, and the floor's height over it (GemShowcase FLOOR)
local SITE = { x = 35247.03, y = 68.92, z = 18346.35, fx = 0.9772, fz = -0.2125, floor = 1.2 }
local LOOK_RANGE = 260 -- studs from the hall's middle; WorldFx hides the look past it (half of that in low-end mode)
local LIGHT_RANGE = 240 -- WorldFx LodRange
local LIGHT = { hall = { Color3.fromRGB(255, 247, 234), 1.1 }, lobby = { Color3.fromRGB(255, 234, 208), 0.95 } }
-- the lit pieces: their own colours come with the mesh, these only take the glare off (full white Neon blooms)
local GLOW = { Tubes = Color3.fromRGB(214, 220, 222), Panels = Color3.fromRGB(196, 190, 172), HeartGem = Color3.fromRGB(236, 236, 236) }
local GLASS, GLASS_T = Color3.fromRGB(222, 236, 238), 0.8
-- (seen in Play, 24 Dec: on SmoothPlastic every lamp left a white blob on the ceiling and the floor)
local MATTE = { ceiling = Enum.Material.Fabric, terrazzo = Enum.Material.Rubber }
local HOLD = "GemsMuseumInside_old"

-- DATA (written by gems/pack_place.py; do not edit by hand)
local DATA = {
	triangles = 59918,
	-- mesh = { middle x, y, z, size x, y, z, triangles, look }
	Kit = {
		StallBody = { 0, 4, -0.025, 12.6, 8, 8.05, 1798, "atlas" },
		SideGlass = { 0, 2.575, 0.05, 12.3, 0.95, 7.9, 20, "glass" },
		CaseGlass = { 0, 2.575, -3.103, 9.017, 0.95, 1.595, 4, "glass" },
		Tubes = { 0, 4.74, 0.034, 11.87, 3.67, 7.439, 78, "glow" },
		StonesA = { 0, 2.487, -3.12, 8.46, 0.865, 1.4, 728, "atlas" },
		StonesB = { 0.015, 2.485, -3.085, 8.29, 0.86, 1.47, 1062, "atlas" },
		Column = { 0, 6, 0, 3.6, 12, 3.6, 264, "atlas" },
		MosaicColumn = { 0, 6.6, 0, 3.44, 13.2, 3.44, 400, "atlas" },
		Stool = { 0, 1.133, 0, 1.304, 2.274, 1.304, 232, "atlas" },
		Statue = { 0, 2.72, -0.057, 1.7, 5.44, 1.772, 642, "atlas" },
		Tree = { 0.012, 3.22, 0.022, 2.776, 6.439, 2.613, 928, "atlas" },
		HeartGem = { 0, -0.305, 0, 2, 1.29, 2, 46, "glow" },
	},
	Room = {
		FloorHall = { 0, 0, 24, 84.8, 0, 76, 3456, "terrazzo" },
		FloorLobby = { 21.2, 0, -27.6, 42.4, 0, 27.2, 372, "granite" },
		Walls = { 0, 6.6, 11.2, 84.8, 13.2, 101.6, 2100, "plain" },
		Ceiling = { 0, 12, 24, 84.8, 0, 76, 480, "ceiling" },
		Boards = { 21.2, 13.02, -27.3, 42.4, 0.48, 24.6, 710, "atlas" },
		Panels = { 3.775, 12.51, 9.132, 70.65, 1.24, 86.835, 138, "glow" },
		PanelFrames = { 3.805, 12.565, 9.095, 70.83, 1.27, 87.03, 908, "atlas" },
		Joinery = { 0, 8.2, 10.825, 84.8, 16.4, 102.35, 1532, "atlas" },
		Lobby = { 20.61, 6.49, -27.268, 41.18, 12.98, 24.496, 4356, "atlas" },
		DoorGlass = { 21.3, 4.17, -27.498, 31.689, 7.14, 23.301, 24, "glass" },
		Dressing = { 0, 3.91, 24, 84.76, 7.82, 75.96, 1372, "atlas" },
		ShowStand = { 0, 2, 52, 10.967, 4, 10.884, 2424, "atlas" },
		Signs = { 0, 7.36, 28, 67.7, 1.28, 52.5, 24, "atlas" },
	},
	stalls = { -- x, z, turn
		{ 37.15, 4, 90 },
		{ 37.15, 20, 90 },
		{ 37.15, 36, 90 },
		{ 37.15, 52, 90 },
		{ -37.15, 4, -90 },
		{ -37.15, 20, -90 },
		{ -37.15, 36, -90 },
		{ -37.15, 52, -90 },
		{ 4.15, 7, -90 },
		{ -4.15, 7, 90 },
		{ 4.15, 31, -90 },
		{ -4.15, 31, 90 },
	},
	pieces = { -- mesh, x, z, turn
		{ "Column", -21, 0, 0 },
		{ "Column", -21, 14, 0 },
		{ "Column", -21, 28, 0 },
		{ "Column", -21, 42, 0 },
		{ "Column", -21, 56, 0 },
		{ "Column", 21, 0, 0 },
		{ "Column", 21, 14, 0 },
		{ "Column", 21, 28, 0 },
		{ "Column", 21, 42, 0 },
		{ "Column", 21, 56, 0 },
		{ "MosaicColumn", 13, -23.6, 0 },
		{ "MosaicColumn", 35.2, -23.6, 0 },
		{ "Stool", 31.4, 6.6, 0 },
		{ "Stool", 31.4, 18, 0 },
		{ "Stool", 31.2, 38.8, 0 },
		{ "Stool", -31.4, 1.6, 0 },
		{ "Stool", -31.4, 33.4, 0 },
		{ "Stool", -31.2, 54.2, 0 },
		{ "Stool", 10.2, 9.6, 0 },
		{ "Stool", -10.2, 28.2, 0 },
		{ "Statue", 15.3, -17, 12 },
		{ "Statue", 27.3, -17, -12 },
		{ "Tree", 13.05, -16.8, 0 },
		{ "Tree", 29.55, -16.8, 0 },
	},
	boxes = { -- name, S solid (hidden behind a mesh, stops the camera) / C clear, B box / Y upright cylinder, middle, size, turn
		{ "FloorHall", "C", "B", 0, -0.5, 23.75, 84.8, 1, 76.5, 0 },
		{ "FloorLobby", "C", "B", 21.2, -0.5, -27.55, 42.4, 1, 26.1, 0 },
		{ "Right", "S", "B", 42.625, 6.6, 11.2, 0.25, 13.2, 101.6, 0 },
		{ "Left", "S", "B", -42.625, 6.6, 24, 0.25, 13.2, 76, 0 },
		{ "Back", "S", "B", 0, 6.6, 62.55, 84.8, 13.2, 0.9, 0 },
		{ "Middle", "S", "B", -18.6, 6.6, -14.5, 47.6, 13.2, 0.8, 0 },
		{ "Middle", "S", "B", 21.3, 6.6, -14.5, 18.8, 13.2, 0.8, 0 },
		{ "Middle", "S", "B", 39.9, 6.6, -14.5, 5, 13.2, 0.8, 0 },
		{ "Lintel", "S", "B", 8.55, 10.85, -14.5, 6.7, 4.7, 0.8, 0 },
		{ "Lintel", "S", "B", 34.05, 10.85, -14.5, 6.7, 4.7, 0.8, 0 },
		{ "LobbyLeft", "S", "B", -0.55, 6.6, -27.3, 0.9, 13.2, 24.6, 0 },
		{ "FrontA", "S", "B", 9.45, 6.6, -40.1, 18.9, 13.2, 0.8, 0 },
		{ "FrontB", "S", "B", 35.75, 6.6, -40.1, 13.3, 13.2, 0.8, 0 },
		{ "TopHall", "S", "B", 0, 12.5, 24, 84.8, 0.6, 76, 0 },
		{ "TopLobby", "S", "B", 21.2, 13.75, -27.3, 42.4, 0.5, 24.6, 0 },
		{ "Column", "S", "B", -21, 6, 0, 2.48, 11.8, 2.48, 0 },
		{ "Column", "S", "B", -21, 6, 14, 2.48, 11.8, 2.48, 0 },
		{ "Column", "S", "B", -21, 6, 28, 2.48, 11.8, 2.48, 0 },
		{ "Column", "S", "B", -21, 6, 42, 2.48, 11.8, 2.48, 0 },
		{ "Column", "S", "B", -21, 6, 56, 2.48, 11.8, 2.48, 0 },
		{ "Column", "S", "B", 21, 6, 0, 2.48, 11.8, 2.48, 0 },
		{ "Column", "S", "B", 21, 6, 14, 2.48, 11.8, 2.48, 0 },
		{ "Column", "S", "B", 21, 6, 28, 2.48, 11.8, 2.48, 0 },
		{ "Column", "S", "B", 21, 6, 42, 2.48, 11.8, 2.48, 0 },
		{ "Column", "S", "B", 21, 6, 56, 2.48, 11.8, 2.48, 0 },
		{ "Column", "S", "Y", 13, 6.35, -23.6, 2.36, 12.5, 2.36, 0 },
		{ "Column", "S", "Y", 35.2, 6.35, -23.6, 2.36, 12.5, 2.36, 0 },
		{ "Counter", "C", "B", 34, 1.55, 4, 10, 3.1, 1.7, 90 },
		{ "Counter", "C", "B", 37.775, 1.55, 9.375, 1.75, 3.1, 6.75, 90 },
		{ "Counter", "C", "B", 37.775, 1.55, -1.375, 1.75, 3.1, 6.75, 90 },
		{ "Counter", "C", "B", 34, 1.55, 20, 10, 3.1, 1.7, 90 },
		{ "Counter", "C", "B", 37.775, 1.55, 25.375, 1.75, 3.1, 6.75, 90 },
		{ "Counter", "C", "B", 37.775, 1.55, 14.625, 1.75, 3.1, 6.75, 90 },
		{ "Counter", "C", "B", 34, 1.55, 36, 10, 3.1, 1.7, 90 },
		{ "Counter", "C", "B", 37.775, 1.55, 41.375, 1.75, 3.1, 6.75, 90 },
		{ "Counter", "C", "B", 37.775, 1.55, 30.625, 1.75, 3.1, 6.75, 90 },
		{ "Counter", "C", "B", 34, 1.55, 52, 10, 3.1, 1.7, 90 },
		{ "Counter", "C", "B", 37.775, 1.55, 57.375, 1.75, 3.1, 6.75, 90 },
		{ "Counter", "C", "B", 37.775, 1.55, 46.625, 1.75, 3.1, 6.75, 90 },
		{ "Counter", "C", "B", -34, 1.55, 4, 10, 3.1, 1.7, -90 },
		{ "Counter", "C", "B", -37.775, 1.55, -1.375, 1.75, 3.1, 6.75, -90 },
		{ "Counter", "C", "B", -37.775, 1.55, 9.375, 1.75, 3.1, 6.75, -90 },
		{ "Counter", "C", "B", -34, 1.55, 20, 10, 3.1, 1.7, -90 },
		{ "Counter", "C", "B", -37.775, 1.55, 14.625, 1.75, 3.1, 6.75, -90 },
		{ "Counter", "C", "B", -37.775, 1.55, 25.375, 1.75, 3.1, 6.75, -90 },
		{ "Counter", "C", "B", -34, 1.55, 36, 10, 3.1, 1.7, -90 },
		{ "Counter", "C", "B", -37.775, 1.55, 30.625, 1.75, 3.1, 6.75, -90 },
		{ "Counter", "C", "B", -37.775, 1.55, 41.375, 1.75, 3.1, 6.75, -90 },
		{ "Counter", "C", "B", -34, 1.55, 52, 10, 3.1, 1.7, -90 },
		{ "Counter", "C", "B", -37.775, 1.55, 46.625, 1.75, 3.1, 6.75, -90 },
		{ "Counter", "C", "B", -37.775, 1.55, 57.375, 1.75, 3.1, 6.75, -90 },
		{ "Counter", "C", "B", 7.3, 1.55, 7, 10, 3.1, 1.7, -90 },
		{ "Counter", "C", "B", 3.525, 1.55, 1.625, 1.75, 3.1, 6.75, -90 },
		{ "Counter", "C", "B", 3.525, 1.55, 12.375, 1.75, 3.1, 6.75, -90 },
		{ "Counter", "C", "B", -7.3, 1.55, 7, 10, 3.1, 1.7, 90 },
		{ "Counter", "C", "B", -3.525, 1.55, 12.375, 1.75, 3.1, 6.75, 90 },
		{ "Counter", "C", "B", -3.525, 1.55, 1.625, 1.75, 3.1, 6.75, 90 },
		{ "Counter", "C", "B", 7.3, 1.55, 31, 10, 3.1, 1.7, -90 },
		{ "Counter", "C", "B", 3.525, 1.55, 25.625, 1.75, 3.1, 6.75, -90 },
		{ "Counter", "C", "B", 3.525, 1.55, 36.375, 1.75, 3.1, 6.75, -90 },
		{ "Counter", "C", "B", -7.3, 1.55, 31, 10, 3.1, 1.7, 90 },
		{ "Counter", "C", "B", -3.525, 1.55, 36.375, 1.75, 3.1, 6.75, 90 },
		{ "Counter", "C", "B", -3.525, 1.55, 25.625, 1.75, 3.1, 6.75, 90 },
		{ "Desk", "C", "B", 4.65, 1.45, -31.4, 7.2, 2.9, 2.7, -90 },
		{ "Desk", "C", "B", 37.75, 1.45, -31.4, 7.2, 2.9, 2.7, 90 },
		{ "Board", "C", "B", 9.374, 3.2, -27.341, 5, 6.4, 0.37, -24 },
		{ "ShowStand", "C", "Y", 0, 1.475, 52, 6.6, 2.95, 6.6, 0 },
		{ "Statue", "C", "Y", 15.3, 2.7, -17, 1.7, 5.4, 1.7, 0 },
		{ "Statue", "C", "Y", 27.3, 2.7, -17, 1.7, 5.4, 1.7, 0 },
		{ "Tree", "C", "Y", 13.05, 1.1, -16.8, 2, 2.2, 2, 0 },
		{ "Tree", "C", "Y", 29.55, 1.1, -16.8, 2, 2.2, 2, 0 },
	},
	lights = { -- x, y, z, range, where
		{ -27, 8.6, 8, 36, "hall" },
		{ -27, 8.6, 40, 36, "hall" },
		{ 27, 8.6, 8, 36, "hall" },
		{ 27, 8.6, 40, 36, "hall" },
		{ 0, 8.6, 19, 36, "hall" },
		{ 0, 9.2, 51, 34, "hall" },
		{ 21.2, 9.4, -28, 32, "lobby" },
		{ 21.2, 9.8, -19.5, 20, "lobby" },
	},
	points = {
		ShopDesk = { 6.6, 3, -31.4 },
		VipDesk = { 35.8, 3, -31.4 },
		Alarm = { 0, 11, 19 },
		AlarmLobby = { 21.2, 11.6, -28 },
	},
	show = { 0, 52 },
}
-- END DATA

local M = {}
local V = Vector3.new

local function room(): CFrame
	local c = V(SITE.x, SITE.y, SITE.z)
	return CFrame.lookAt(c, c + V(SITE.fx, 0, SITE.fz).Unit) * CFrame.new(0, SITE.floor, 0)
end

local function interiors(make: boolean?): Instance?
	local map = workspace:FindFirstChild("Yangon1to1")
	assert(map, "Workspace.Yangon1to1 is not here: wrong place")
	local f = map:FindFirstChild("Interiors")
	if not f and make then
		f = Instance.new("Folder")
		f.Name = "Interiors"
		f.Parent = map
	end
	return f
end

local function find(hold: Instance, name: string): MeshPart?
	for _, d in hold:GetDescendants() do
		if d:IsA("MeshPart") and (d.Name == name or d.Name:match("^(.-)_Node") == name or d.Name:match("([^%.]+)$") == name) then
			return d
		end
	end
	return nil
end

-- the imported meshes, each with its place in the model's own space (the import's turn is read from the two markers)
local function load(which: string): { [string]: { part: MeshPart, cf: CFrame } }
	local hold = ServerStorage:FindFirstChild("GemsHold_" .. which)
	local own = false
	if not hold then
		assert(IDS[which] ~= 0, "no asset id for " .. which)
		hold, own = InsertService:LoadAsset(IDS[which]), true
	end
	local a, b = find(hold, "KitRef"), find(hold, "KitRefX")
	assert(a and b, which .. ": the KitRef markers are missing")
	local d = b.Position - a.Position
	assert(math.abs(d.Magnitude - 100) < 0.05, which .. ": the scale is off, " .. d.Magnitude)
	local origin = CFrame.new(a.Position) * CFrame.Angles(0, math.atan2(-d.Z, d.X), 0) * CFrame.new(0, 30, 0)
	local out = {}
	for name, want in DATA[which] do
		local p = find(hold, name)
		assert(p, which .. ": no part " .. name)
		assert((p.Size - V(want[4], want[5], want[6])).Magnitude < 0.2, which .. "." .. name .. ": wrong size " .. tostring(p.Size))
		local c = p:Clone()
		c:ClearAllChildren()
		out[name] = { part = c, cf = origin:ToObjectSpace(p.CFrame) }
	end
	if own then
		hold:Destroy()
	end
	return out
end

local function dress(p: MeshPart, name: string, look: string)
	p.Name = name
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material, p.MaterialVariant, p.Reflectance, p.Transparency = PLAIN, "", 0, 0
	p.Color, p.TextureID = Color3.new(1, 1, 1), ""
	if look == "glass" then
		p.Color, p.Transparency = GLASS, GLASS_T
	elseif look == "glow" then
		p.Material, p.Color = Enum.Material.Neon, GLOW[name]
	elseif look ~= "plain" then
		p.TextureID = "rbxassetid://" .. IDS[look]
		p.Material = MATTE[look] or PLAIN
	end
end

local function clear(p: Part)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Transparency = 1
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
end

local function turned(x: number, z: number, turn: number?): CFrame
	return CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(turn or 0), 0)
end

function M.build(): string
	for k, id in IDS do
		assert(id ~= 0, "no asset id for " .. k)
	end
	local kit, rm = load("Kit"), load("Room") -- (first: if a model does not load, nothing has been touched)
	local base = room()
	local moved = {}
	-- whatever stands for this inside in the place goes to a holding folder (undo puts it back)
	local home = interiors(true) :: Instance
	local before = home:FindFirstChild("GemsMuseumInside")
	if before then
		before:Destroy() -- (an earlier run of this tool)
	end
	for _, d in workspace:GetDescendants() do
		if d.Name == "LegendsGemShowcase" and d:IsA("Model") then
			table.insert(moved, d)
		end
	end
	if #moved > 0 then
		local hold = ServerStorage:FindFirstChild(HOLD) or Instance.new("Folder")
		hold.Name = HOLD
		hold.Parent = ServerStorage
		for i, d in moved do
			local from = Instance.new("ObjectValue")
			from.Name, from.Value = "From", d.Parent
			from.Parent = d
			moved[i] = d:GetFullName()
			d.Parent = hold
		end
	end

	local model = Instance.new("Model")
	model.Name = "GemsMuseumInside"
	model:SetAttribute("Source", "tools/yangon/GemsMuseumInside.luau")
	model:SetAttribute("LitRoom", V(84.8, 17, 104)) -- (client/DayCycle: shop light at every hour)
	model:SetAttribute("LitAt", base * CFrame.new(0, 7, 11.2))
	local look = Instance.new("Model")
	look.Name = "Look"
	look:SetAttribute("Center", (base * CFrame.new(0, 5, 12)).Position)
	look:SetAttribute("Range", LOOK_RANGE)
	CollectionService:AddTag(look, "LOD")
	look.Parent = model

	local precise = {}
	local function put(from, name: string, at: CFrame, parent: Instance, as: string?): MeshPart
		local src = from[name]
		local p = src.part:Clone()
		dress(p, name, (DATA.Kit[name] or DATA.Room[name])[8])
		p.Name = as or name
		p.CFrame = base * at * src.cf
		p.Parent = parent
		table.insert(precise, p)
		return p
	end
	for name in DATA.Room do
		put(rm, name, CFrame.identity, look)
	end
	for _, q in DATA.pieces do
		put(kit, q[1], turned(q[2], q[3], q[4]), look)
	end
	-- the stalls: Glass is the front pane (smashed in a robbery), Contents the stones behind it
	local cases = Instance.new("Folder")
	cases.Name = "Cases"
	cases.Parent = look
	for i, s in DATA.stalls do
		local m, at = Instance.new("Model"), turned(s[1], s[2], s[3])
		m.Name = "Stall" .. i
		m.Parent = cases
		put(kit, "StallBody", at, m)
		put(kit, "SideGlass", at, m)
		put(kit, "Tubes", at, m)
		put(kit, "CaseGlass", at, m, "Glass")
		put(kit, if i % 2 == 1 then "StonesA" else "StonesB", at, m, "Contents")
	end
	-- the Legends Heart under its dome
	local heart = Instance.new("Model")
	heart.Name = "Showpiece"
	heart.Parent = cases
	local dome = Instance.new("Part")
	clear(dome)
	dome.Name, dome.Shape, dome.Size = "Glass", Enum.PartType.Ball, V(5.6, 5.6, 5.6)
	dome.Material, dome.Color, dome.Transparency = Enum.Material.Glass, GLASS, 0.75
	dome.CFrame = base * CFrame.new(DATA.show[1], 4.31, DATA.show[2])
	dome.CanCollide = true
	dome.Parent = heart
	local gem = put(kit, "HeartGem", CFrame.identity, heart, "Contents")
	gem.Size *= 0.8
	gem.Material, gem.Color, gem.Reflectance = PLAIN, Color3.new(1, 1, 1), 0.25 -- (Neon drew it as one flat pink shape)
	gem.CFrame = base * CFrame.new(DATA.show[1], 5.05, DATA.show[2])
	gem:SetAttribute("Home", gem.CFrame)
	CollectionService:AddTag(gem, "SpinGem") -- (LuxeClient turns it)

	-- the lights, and the points the server hangs its prompts and alarm on
	local lamps = Instance.new("Part")
	clear(lamps)
	lamps.Name, lamps.Size, lamps.CFrame = "Lamps", V(1, 1, 1), base * CFrame.new(0, 8, 20)
	lamps.Parent = look
	for i, l in DATA.lights do
		local a = Instance.new("Attachment")
		a.Name = "Lamp" .. i
		a.Parent = lamps
		a.WorldPosition = (base * CFrame.new(l[1], l[2], l[3])).Position
		local p = Instance.new("PointLight")
		p.Color, p.Brightness, p.Range, p.Shadows = LIGHT[l[5]][1], LIGHT[l[5]][2], l[4], false
		p:SetAttribute("LodRange", LIGHT_RANGE)
		p.Parent = a
		CollectionService:AddTag(p, "LODLight")
	end
	local points = Instance.new("Folder")
	points.Name = "Points"
	points.Parent = model
	for name, q in DATA.points do
		local p = Instance.new("Part")
		clear(p)
		p.Name, p.Size, p.CFrame = name, V(1, 1, 1), base * CFrame.new(q[1], q[2], q[3])
		p.Parent = points
	end

	-- plain boxes: S = solid, just behind the wall / ceiling / column meshes (they stop players, the camera and the sun);
	-- C = clear (floor, counters, desks)
	local solid = Instance.new("Folder")
	solid.Name = "Solid"
	solid.Parent = model
	for _, b in DATA.boxes do
		local p = Instance.new("Part")
		clear(p)
		p.Name = b[1]
		p.CanCollide, p.CanQuery = true, true
		local cf = base * CFrame.new(b[4], b[5], b[6]) * CFrame.Angles(0, math.rad(b[10]), 0)
		if b[3] == "Y" then
			p.Shape, p.Size, cf = Enum.PartType.Cylinder, V(b[8], b[7], b[9]), cf * CFrame.Angles(0, 0, math.rad(90))
		else
			p.Size = V(b[7], b[8], b[9])
		end
		p.Material, p.Color = PLAIN, Color3.fromRGB(150, 146, 134)
		if b[2] == "S" then
			p.Transparency, p.CastShadow = 0, true
		end
		p.CFrame = cf
		p.Parent = solid
	end

	model.WorldPivot = base
	model.Parent = home
	-- (these two stick only once the part is in the place)
	for i, p in precise do
		p.CollisionFidelity = Enum.CollisionFidelity.Box
		if DATA.Room[p.Name] then
			p.RenderFidelity = Enum.RenderFidelity.Precise -- (big flat meshes lose triangles on Automatic)
		end
		if i % 12 == 0 then
			task.wait()
		end
	end
	local n = 0
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return ("built: %d parts, %d instances, %d triangles in the meshes, %d lights. Moved to ServerStorage.%s: %s"):format(
		n, #model:GetDescendants(), DATA.triangles, #DATA.lights, HOLD, if #moved > 0 then table.concat(moved, ", ") else "nothing (the old hall was never saved in the place)")
end

function M.undo(): string
	local home = interiors()
	local model = home and home:FindFirstChild("GemsMuseumInside")
	if model then
		model:Destroy()
	end
	if home and #home:GetChildren() == 0 then
		home:Destroy()
	end
	local hold, back = ServerStorage:FindFirstChild(HOLD), 0
	if hold then
		for _, d in hold:GetChildren() do
			local from = d:FindFirstChild("From")
			local parent = from and from.Value
			if from then
				from:Destroy()
			end
			d.Parent = parent or workspace
			back += 1
		end
		hold:Destroy()
	end
	return ("undone: new inside %s, %d old models put back"):format(if model then "removed" else "was not there", back)
end

-- everything stands where the offline checks (gems/build.py flicker, gems/pack_place.py) had it, nothing else is in the
-- rooms, no face of the building lies within 0.05 of ours, and a body 6 studs wide gets everywhere
function M.check(): string
	local home = interiors()
	local model = home and home:FindFirstChild("GemsMuseumInside")
	if not model then
		return "1 problem: GemsMuseumInside is not in the place"
	end
	local base, bad = room(), {}
	local function say(s: string)
		if #bad < 40 then
			table.insert(bad, s)
		end
	end
	-- 1. each mesh where it was planned
	local function expect(p: BasePart?, name: string, at: CFrame, label: string)
		if not p then
			return say(label .. " is missing")
		end
		local want = DATA.Kit[name] or DATA.Room[name]
		local off = ((base * at * CFrame.new(want[1], want[2], want[3])).Position - p.Position).Magnitude
		if off > 0.05 then
			say(("%s is %.2f studs off"):format(label, off))
		end
		if p.CollisionFidelity ~= Enum.CollisionFidelity.Box then
			say(label .. " has no Box collision")
		end
		if want[8] ~= "plain" and want[8] ~= "glass" and want[8] ~= "glow" and p.TextureID == "" then
			say(label .. " has no picture")
		end
	end
	local look, tris, meshes = model.Look, 0, 0
	for name in DATA.Room do
		expect(look:FindFirstChild(name), name, CFrame.identity, name)
	end
	for i, s in DATA.stalls do
		local m, at = look.Cases:FindFirstChild("Stall" .. i), turned(s[1], s[2], s[3])
		if not m then
			say("Stall" .. i .. " is missing")
			continue
		end
		for part, mesh in { StallBody = "StallBody", SideGlass = "SideGlass", Tubes = "Tubes", Glass = "CaseGlass", Contents = if i % 2 == 1 then "StonesA" else "StonesB" } do
			expect(m:FindFirstChild(part), mesh, at, m.Name .. "." .. part)
		end
	end
	local free = {}
	for _, p in look:GetChildren() do
		if DATA.Kit[p.Name] then
			free[p] = true
		end
	end
	for _, q in DATA.pieces do
		local want, at, hit = DATA.Kit[q[1]], turned(q[2], q[3], q[4]), nil
		local spot = (base * at * CFrame.new(want[1], want[2], want[3])).Position
		for p in free do
			if p.Name == q[1] and (p.Position - spot).Magnitude < 0.05 then
				hit = p
				break
			end
		end
		if hit then
			free[hit] = nil
		else
			say(("%s at %.1f, %.1f is missing or off"):format(q[1], q[2], q[3]))
		end
	end
	for p in free do
		say("one " .. p.Name .. " too many")
	end
	for _, name in { "ShopDesk", "VipDesk", "Alarm", "AlarmLobby" } do
		if not model.Points:FindFirstChild(name) then
			say("the point " .. name .. " is missing")
		end
	end
	-- 2. counts
	local parts = 0
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
		end
		if d:IsA("MeshPart") then
			meshes += 1
			local name = if d.Name == "Glass" then "CaseGlass" elseif d.Name == "Contents" then (if d.Parent.Name == "Showpiece" then "HeartGem" elseif tonumber(d.Parent.Name:match("%d+")) % 2 == 1 then "StonesA" else "StonesB") else d.Name
			tris += (DATA.Kit[name] or DATA.Room[name])[7]
		end
	end
	if tris ~= DATA.triangles then
		say(("%d triangles, planned %d"):format(tris, DATA.triangles))
	end
	-- 3. foreign parts in the rooms, and faces of the building within 0.05 of a floor, wall or ceiling of ours
	local over = OverlapParams.new()
	over.FilterType = Enum.RaycastFilterType.Exclude
	over.FilterDescendantsInstances = { model }
	over.MaxParts = 200
	local planes = { { "Y", 0 }, { "Y", 12 }, { "Y", 13.2 }, { "X", -42.4 }, { "X", 42.4 }, { "X", 0 }, { "Z", 62 }, { "Z", -14 }, { "Z", -15 }, { "Z", -39.6 } }
	local foreign, blocks = {}, {}
	for _, r in { { V(-42.3, 0.15, -13.9), V(42.3, 11.9, 61.9) }, { V(0.1, 0.15, -39.5), V(42.3, 13.1, -15.1) } } do
		for _, p in workspace:GetPartBoundsInBox(base * CFrame.new((r[1] + r[2]) / 2), r[2] - r[1], over) do
			if p.Transparency < 1 or p.CanCollide then
				-- (a mesh's box can cover the rooms while its faces do not: the building's own skin is listed, not failed)
				if p:IsA("MeshPart") and p.Size.Magnitude > 60 then
					foreign["skin " .. p.Name] = (foreign["skin " .. p.Name] or 0) + 1
				else
					say("in the rooms: " .. p:GetFullName())
				end
			end
		end
	end
	for _, p in workspace:GetPartBoundsInBox(base * CFrame.new(0, 6, 11), V(88, 16, 106), over) do
		if p:IsA("Part") and p.Shape == Enum.PartType.Block then
			local cf = base:ToObjectSpace(p.CFrame)
			local h = p.Size / 2
			local e = V(math.abs(cf.RightVector.X) * h.X + math.abs(cf.UpVector.X) * h.Y + math.abs(cf.LookVector.X) * h.Z, math.abs(cf.RightVector.Y) * h.X + math.abs(cf.UpVector.Y) * h.Y + math.abs(cf.LookVector.Y) * h.Z, math.abs(cf.RightVector.Z) * h.X + math.abs(cf.UpVector.Z) * h.Y + math.abs(cf.LookVector.Z) * h.Z)
			local square = math.max(math.abs(cf.RightVector.X), math.abs(cf.RightVector.Y), math.abs(cf.RightVector.Z)) > 0.9999
			local lo, hi = cf.Position - e, cf.Position + e
			if p.CanCollide and hi.Y > 0.3 and lo.Y < 5 then
				table.insert(blocks, { lo, hi })
			end
			if p.Transparency < 1 and square then
				for _, q in planes do
					for _, f in { lo[q[1]], hi[q[1]] } do
						if math.abs(f - q[2]) < 0.05 then
							say(("%s has a face %.3f from our plane %s = %s"):format(p:GetFullName(), math.abs(f - q[2]), q[1], q[2]))
						end
					end
				end
			end
		end
	end
	-- 4. walk paths for a body 6 studs wide, from the street door (half-stud steps: the inner doorways are 6.7 wide)
	for _, p in model.Solid:GetChildren() do
		local cf = base:ToObjectSpace(p.CFrame)
		if cf.Position.Y + p.Size.Y / 2 > 0.3 and (p.Name ~= "Lintel" and p.Name ~= "TopHall" and p.Name ~= "TopLobby") then
			table.insert(blocks, { cf, p.Size, p.Shape == Enum.PartType.Cylinder })
		end
	end
	local function dist(x: number, z: number): number
		local best = 99
		for _, b in blocks do
			local d
			if typeof(b[1]) == "CFrame" then
				if b[3] then
					d = (V(x, 0, z) - V(b[1].X, 0, b[1].Z)).Magnitude - b[2].Y / 2
				else
					local l = b[1]:PointToObjectSpace(V(x, b[1].Y, z))
					local ex, ez = math.abs(l.X) - b[2].X / 2, math.abs(l.Z) - b[2].Z / 2
					d = V(math.max(ex, 0), 0, math.max(ez, 0)).Magnitude + math.min(math.max(ex, ez), 0)
				end
			else
				local ex, ez = math.max(b[1].X - x, x - b[2].X), math.max(b[1].Z - z, z - b[2].Z)
				d = V(math.max(ex, 0), 0, math.max(ez, 0)).Magnitude + math.min(math.max(ex, ez), 0)
			end
			best = math.min(best, d)
		end
		return best
	end
	local seen, line, reached = {}, { { 24, -37 } }, {}
	seen["24,-37"] = true
	if dist(24, -37) < 3 then
		say("the street door is blocked")
	end
	while #line > 0 do
		local c = table.remove(line)
		table.insert(reached, c)
		for _, s in { { 0.5, 0 }, { -0.5, 0 }, { 0, 0.5 }, { 0, -0.5 } } do
			local x, z = c[1] + s[1], c[2] + s[2]
			local k = x .. "," .. z
			if not seen[k] and math.abs(x) < 42 and z > -41 and z < 62 then
				seen[k] = true
				if dist(x, z) >= 2.98 then
					table.insert(line, { x, z })
				end
			end
		end
	end
	local worst = 0
	local function reach(label: string, p: BasePart?, limit: number)
		if not p then
			return
		end
		local l, near = base:PointToObjectSpace(p.Position), 999
		for _, c in reached do
			near = math.min(near, (V(c[1], 3, c[2]) - l).Magnitude)
		end
		worst = math.max(worst, near)
		if near > limit then
			say(("%s cannot be reached: %.1f studs from the nearest free spot"):format(label, near))
		end
	end
	for i in DATA.stalls do
		reach("Stall" .. i, look.Cases["Stall" .. i]:FindFirstChild("Glass"), 7.5)
	end
	reach("the Legends Heart", look.Cases.Showpiece:FindFirstChild("Glass"), 8.5)
	reach("the shop desk", model.Points:FindFirstChild("ShopDesk"), 9.5)
	reach("the VIP desk", model.Points:FindFirstChild("VipDesk"), 9.5)
	local skins = {}
	for k in foreign do
		table.insert(skins, k)
	end
	return ("%d problems. %d parts (%d meshes), %d instances, %d triangles, %d floor spots reached, farthest prompt %.1f studs. Building skin round the rooms: %s%s"):format(
		#bad, parts, meshes, #model:GetDescendants(), tris, #reached, worst, if #skins > 0 then table.concat(skins, ", ") else "none", if #bad > 0 then "\n" .. table.concat(bad, "\n") else "")
end

return M
