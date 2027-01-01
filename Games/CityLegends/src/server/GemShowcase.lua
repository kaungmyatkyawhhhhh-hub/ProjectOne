--[[
	GemShowcase (server)
	The Myanmar Gems Museum on Legends Boulevard, Downtown (owner, 2026-10-22: rare, visible flex
	items like custom gems and accessories, and you can steal from it).
	  * Outside: a white stone gallery with a gold-framed glass front, a gold awning, the name in
	    gold, a glowing diamond on the roof, palms and a giant turning gem over a reflecting pool.
	  * Inside: white marble and gold, chandeliers, twelve lit glass cases (necklaces on velvet
	    busts, crowns and shades on stands, watches on cushions, trays of loose stones) and, under
	    a glass dome at the back, the Legends Heart.
	  * Shopping: the concierge desk opens the shop (Luxe / LuxeClient): buy a piece and wear it.
	  * Smash-and-grab: smash a case (alarm, 3 stars), grab its stones into your bag; cutting the
	    dome for the Legends Heart is worth the most and brings 4 stars. Cash in at the bank's
	    drop-off. Smashed cases are mended and refilled after a while.

	CityBuilder calls GemShowcase.buildWorld(kit, parent) once Downtown is built; Main.server calls
	GemShowcase.init(ctx, Police, Luxe).

	In Yangon the inside is the real Myanma Gems Museum's ground floor, saved in the place as
	Interiors.GemsMuseumInside (24 Dec 2026, owner on the old hall: "This look awful"; made by
	tools/yangon/GemsMuseumInside.luau): `wire` hangs the prompts, splinters and alarm on it. Without
	that model the hall below is built from parts as before.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Money = require(Shared:WaitForChild("Money"))
local WestLayout = require(Shared:WaitForChild("WestLayout"))
local Flex = require(Shared:WaitForChild("Flex"))
local RD = require(Shared:WaitForChild("RobData"))
local Garden = require(script.Parent:WaitForChild("Garden"))
local Rob = require(script.Parent:WaitForChild("Rob"))
local Guns = require(script.Parent:WaitForChild("Guns"))
local Hum = require(script.Parent:WaitForChild("Hum"))

local L = Config.Luxe
local S = L.Showcase

local GemShowcase = {}

-- (2026-11-04 remodel, `Prompts/Remodel the venues.md`: "a small luxury jewellery house: black stone
-- and bronze front, tall narrow windows with lit displays; inside: glass display cases on marble,
-- spotlights on each gem, a velvet-dark room, security glass")
local STONE = Color3.fromRGB(36, 34, 38) -- black stone
local STONE_DARK = Color3.fromRGB(24, 22, 26)
local MARBLE = Color3.fromRGB(46, 42, 46) -- the dark polished floor
local MARBLE_LIGHT = Color3.fromRGB(236, 232, 226) -- the window displays' marble stands
local BLACK = Color3.fromRGB(16, 14, 18)
local GOLD = Color3.fromRGB(176, 132, 72) -- bronze
local VELVET = Color3.fromRGB(14, 12, 20)
local WARM = Color3.fromRGB(255, 226, 186)
local PLINTH_MAT = Enum.Material.Marble -- (Wood in the real Gems Mart: its glass counters stand on wooden cabinets)

local FLOOR = 1.2
local H = 30
local HX = 70
local Z_FRONT, Z_BACK = -40, 70

type Case = {
	model: Model,
	glass: BasePart,
	contents: Instance, -- (what a grab takes out)
	smash: ProximityPrompt,
	grab: ProximityPrompt,
	shards: ParticleEmitter,
	state: string, -- "whole" | "smashed" | "empty"
	smashedAt: number,
	showpiece: boolean,
	cutter: Player?, -- his hands are on it
}
local cases: { Case } = {}
local shopPrompt: ProximityPrompt? = nil
local vipPrompt: ProximityPrompt? = nil -- the VIP card desk (moved here from the casino, 2026-11-03)
local alarm: Sound? = nil
local alarmLights: { Light } = {}
local alarmUntil = 0

local function prompt(parent: Instance, action: string, object: string, hold: number, range: number?): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.ActionText = action
	p.ObjectText = object
	p.HoldDuration = hold
	p.MaxActivationDistance = range or 9
	p.RequiresLineOfSight = false
	p.KeyboardKeyCode = Enum.KeyCode.E
	p.Parent = parent
	return p
end

local money = Money.cash

-- a cut stone, standing on its point
local function stone(kit: any, parent: Instance, s: number, cf: CFrame, color: Color3): BasePart
	local g = kit.deco(parent, Vector3.new(s, s, s * 0.62), cf * CFrame.Angles(0, 0, math.rad(45)), color, Enum.Material.Neon, { transparency = 0.12 })
	return g
end

-- an item from the shop's catalogue, built round a display stand of the given size
local function display(kit: any, parent: Instance, itemId: string, at: CFrame)
	local item = Flex.ById[itemId]
	if not item then
		return
	end
	local deco = kit.deco
	local size: Vector3
	local origin: CFrame
	if item.slot == "Neck" then
		-- a black velvet bust
		size = Vector3.new(2.6, 2.2, 1.3)
		origin = at * CFrame.new(0, 1.6, 0)
		deco(parent, size, origin, VELVET, Enum.Material.SmoothPlastic)
		deco(parent, Vector3.new(0.9, 0.9, 0.9), origin * CFrame.new(0, size.Y / 2 + 0.4, 0) * CFrame.Angles(0, 0, math.rad(90)), VELVET, Enum.Material.SmoothPlastic, { shape = Enum.PartType.Cylinder })
	elseif item.slot == "Wrist" or item.slot == "Hand" then
		-- a velvet cushion with a roll the piece sits round (the roll lies along X; the piece's
		-- band runs round it, its face or stone on top)
		deco(parent, Vector3.new(3, 0.6, 2.2), at * CFrame.new(0, 0.3, 0), VELVET, Enum.Material.SmoothPlastic)
		local roll = if item.slot == "Wrist" then 0.8 else 0.3
		size = if item.slot == "Wrist" then Vector3.new(0.8, 1, 0.8) else Vector3.new(0.55, 0.6, 0.3)
		origin = at * CFrame.new(0, 0.6 + roll / 2, 0) * CFrame.Angles(0, 0, math.rad(-90))
		deco(parent, Vector3.new(2.4, roll, roll), at * CFrame.new(0, 0.6 + roll / 2, 0), VELVET, Enum.Material.SmoothPlastic, { shape = Enum.PartType.Cylinder })
	else
		-- a head on a slim stand
		size = Vector3.new(1.3, 1.3, 1.3)
		origin = at * CFrame.new(0, 2.6, 0)
		deco(parent, Vector3.new(0.3, 2, 0.3), at * CFrame.new(0, 1, 0), GOLD, Enum.Material.Metal)
		deco(parent, size, origin, VELVET, Enum.Material.SmoothPlastic, { shape = Enum.PartType.Ball })
	end
	local m = Flex.build(item, size)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.CFrame = origin * p.CFrame
		end
	end
	m.Parent = parent
	-- the price card
	local card = deco(parent, Vector3.new(2.6, 0.9, 0.08), at * CFrame.new(0, 0.5, -1.3) * CFrame.Angles(math.rad(-25), 0, 0), Color3.fromRGB(250, 248, 244), Enum.Material.SmoothPlastic)
	kit.surfaceText(card, Enum.NormalId.Front, item.name .. "\n" .. money(item.price), Color3.fromRGB(60, 46, 20), nil, nil, Enum.Font.Garamond, Vector2.new(260, 90))
end

-- a lit glass case: a black plinth, a glass box with what's for show inside
local function glassCase(kit: any, parent: Instance, cf: CFrame, w: number, d: number, fill: (contents: Model, top: CFrame) -> (), name: string): Case
	local mk, deco = kit.mk, kit.deco
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	local plinthH = 3.4
	mk(model, Vector3.new(w, plinthH, d), cf * CFrame.new(0, plinthH / 2, 0), BLACK, PLINTH_MAT, { name = "Plinth" })
	deco(model, Vector3.new(w + 0.2, 0.25, d + 0.2), cf * CFrame.new(0, plinthH, 0), GOLD, Enum.Material.Metal)
	deco(model, Vector3.new(w - 0.6, 0.08, d - 0.6), cf * CFrame.new(0, plinthH + 0.16, 0), Color3.fromRGB(26, 20, 36), Enum.Material.SmoothPlastic)
	local glassH = 4.6
	local glass = mk(model, Vector3.new(w, glassH, d), cf * CFrame.new(0, plinthH + glassH / 2 + 0.1, 0), Color3.fromRGB(230, 244, 255), Enum.Material.Glass, { transparency = 0.82, reflectance = 0.15, name = "Glass" })
	-- gold corner posts and a lit top
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			deco(model, Vector3.new(0.18, glassH, 0.18), cf * CFrame.new(sx * w / 2, plinthH + glassH / 2 + 0.1, sz * d / 2), GOLD, Enum.Material.Metal)
		end
	end
	local lid = deco(model, Vector3.new(w + 0.1, 0.3, d + 0.1), cf * CFrame.new(0, plinthH + glassH + 0.25, 0), GOLD, Enum.Material.Metal)
	kit.addLight("SpotLight", lid, Color3.fromRGB(255, 244, 228), 9, 3, Enum.NormalId.Bottom, 90)
	local contents = Instance.new("Model")
	contents.Name = "Contents"
	contents.Parent = model
	fill(contents, cf * CFrame.new(0, plinthH + 0.2, 0))
	-- shards for when it's smashed
	local shards = Instance.new("ParticleEmitter")
	shards.Color = ColorSequence.new(Color3.fromRGB(220, 240, 255))
	shards.LightEmission = 0.4
	shards.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0.1) })
	shards.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	shards.Lifetime = NumberRange.new(0.6, 1.2)
	shards.Speed = NumberRange.new(10, 18)
	shards.SpreadAngle = Vector2.new(180, 180)
	shards.Acceleration = Vector3.new(0, -60, 0)
	shards.Rotation = NumberRange.new(0, 360)
	shards.RotSpeed = NumberRange.new(-300, 300)
	shards.Rate = 0
	shards.Parent = glass
	local smash = prompt(glass, "Smash the case", "Myanmar Gems Museum", S.SmashSeconds, 8)
	local grab = prompt(glass, "Grab the stones", "Myanmar Gems Museum", S.GrabSeconds, 8)
	grab.Enabled = false
	local c: Case = { model = model, glass = glass, contents = contents, smash = smash, grab = grab, shards = shards, state = "whole", smashedAt = 0, showpiece = false }
	table.insert(cases, c)
	return c
end

local GEM_COLORS = { "diamond", "emerald", "sapphire", "ruby", "pink" }

local function looseStones(kit: any, contents: Model, top: CFrame, w: number, d: number, seed: number)
	local rng = Random.new(seed)
	-- velvet trays of stones in rows
	for row = -1, 1, 2 do
		kit.deco(contents, Vector3.new(w * 0.8, 0.2, d * 0.3), top * CFrame.new(0, 0.1, row * d * 0.2), VELVET, Enum.Material.SmoothPlastic)
		for k = 0, 4 do
			local x = (k - 2) * w * 0.16
			local col = L.GemColors[GEM_COLORS[rng:NextInteger(1, #GEM_COLORS)]]
			stone(kit, contents, rng:NextNumber(0.35, 0.6), top * CFrame.new(x, 0.55, row * d * 0.2), col)
		end
	end
end

---------------------------------------------------------------------
-- The saved inside (tools/yangon/GemsMuseumInside.luau): Look.Cases holds a model per stall and the
-- Showpiece, each with Glass and Contents; Points marks the two desks and the alarm
---------------------------------------------------------------------
local function wire(kit: any, saved: Instance): boolean
	local look, points = saved:FindFirstChild("Look"), saved:FindFirstChild("Points")
	local group = look and look:FindFirstChild("Cases")
	local shop, vip = points and points:FindFirstChild("ShopDesk"), points and points:FindFirstChild("VipDesk")
	if not (group and shop and vip) then
		warn("[CityLegends] GemsMuseumInside is not complete: the old hall is built instead")
		return false
	end
	for _, m in group:GetChildren() do
		local glass, contents = m:FindFirstChild("Glass"), m:FindFirstChild("Contents")
		if not (glass and contents) then
			continue
		end
		local big = m.Name == "Showpiece"
		local shards = Instance.new("ParticleEmitter")
		shards.Color = ColorSequence.new(Color3.fromRGB(220, 240, 255))
		shards.LightEmission = 0.4
		shards.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0.1) })
		shards.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
		shards.Lifetime = NumberRange.new(0.6, 1.2)
		shards.Speed = NumberRange.new(10, 18)
		shards.SpreadAngle = Vector2.new(180, 180)
		shards.Acceleration = Vector3.new(0, -60, 0)
		shards.Rotation = NumberRange.new(0, 360)
		shards.RotSpeed = NumberRange.new(-300, 300)
		shards.Rate = 0
		shards.Parent = glass
		local name = if big then "The Legends Heart" else "Myanmar Gems Museum"
		local smash = prompt(glass, if big then "Cut the glass dome" else "Smash the case", name, if big then S.ShowpieceSeconds else S.SmashSeconds, if big then 9 else 8)
		local grab = prompt(glass, if big then "Take the Legends Heart" else "Grab the stones", name, S.GrabSeconds, if big then 9 else 8)
		grab.Enabled = false
		if big then
			kit.addLight("PointLight", contents, Color3.fromRGB(255, 90, 170), 9, 0.7)
			local hs = Instance.new("Sparkles")
			hs.SparkleColor = Color3.fromRGB(255, 160, 210)
			hs.Parent = contents
		end
		table.insert(cases, { model = m, glass = glass, contents = contents, smash = smash, grab = grab, shards = shards, state = "whole", smashedAt = 0, showpiece = big })
	end
	shopPrompt = prompt(shop, "Browse the collection", "Myanmar Gems Museum", 0, 10)
	vipPrompt = prompt(vip, "VIP membership", "Myanmar Gems Museum", 0, 10) -- (a desk of its own: E, like the shop's)
	for _, name in { "Alarm", "AlarmLobby" } do
		local at = points:FindFirstChild(name)
		if at then
			local l = Instance.new("PointLight")
			l.Color = Color3.fromRGB(255, 20, 20)
			l.Range = 40
			l.Brightness = 0
			l.Parent = at
			table.insert(alarmLights, l)
			if not alarm then
				local snd = Instance.new("Sound")
				snd.Name = "Alarm"
				snd.SoundId = Config.Sounds.Alarm
				snd.PlaybackRegionsEnabled, snd.LoopRegion = true, NumberRange.new(1, 26) -- (the file ends in 8 s of silence)
				snd.Looped = true
				snd.Volume = 0.9
				snd.RollOffMaxDistance = 600
				snd.Parent = at
				alarm = snd
			end
		end
	end
	return true
end

---------------------------------------------------------------------
-- The building
---------------------------------------------------------------------
local function build(kit: any, parent: Instance, base: CFrame, lot: number)
	local map = Config.mapRoot()
	local interiors = map and map:FindFirstChild("Interiors")
	local saved = interiors and interiors:FindFirstChild("GemsMuseumInside")
	if saved and wire(kit, saved) then
		return
	end
	local mk, deco = kit.mk, kit.deco
	local model = Instance.new("Model")
	model.Name = "LegendsGemShowcase"
	model.Parent = parent
	local function at(x: number, y: number, z: number): CFrame
		return base * CFrame.new(x, y, z) -- -z is the front (the street)
	end
	local half = lot / 2
	local inside = kit.lodGroup(model, "ShowcaseInterior", base.Position, 600)
	-- (30 Nov 2026, owner: venues 1:1 from Google Maps) in Yangon the venue is the real Myanma Gems Museum and Gems
	-- Mart: its ground floor (the Gems Mart, jewellery shops with glass counters: Google Maps photos Jul 2024) inside
	-- the landmark Landmarks.GemsMuseum (tools/yangon/GemsMuseum.luau). No building of its own; lighter colours.
	local sd = WestLayout.siteData("gems")
	local root = sd and sd.inside and Config.mapRoot()
	local museum = root and root:FindFirstChild("Landmarks") and root.Landmarks:FindFirstChild(sd.inside) ~= nil
	if museum then
		HX, H = (sd.hw or 84) / 2, sd.hh or 20
		Z_FRONT, Z_BACK = -40, (sd.hd or 110) - 40
		STONE = Color3.fromRGB(222, 210, 182) -- cream walls
		STONE_DARK = Color3.fromRGB(196, 188, 176) -- light granite floor
		MARBLE = Color3.fromRGB(204, 196, 184)
		BLACK = Color3.fromRGB(104, 66, 40) -- wooden counters
		GOLD = Color3.fromRGB(196, 198, 204) -- aluminium trims
		PLINTH_MAT = Enum.Material.Wood
	end

	-- plaza, palms, the giant turning gem over a reflecting pool
	if not museum then
	mk(model, Vector3.new(lot, 0.3, lot), at(0, 0.15, 0), Color3.fromRGB(214, 208, 198), Enum.Material.Marble, { name = "Plaza" })
	local poolCF = at(0, 0.3, -half + 34)
	mk(model, Vector3.new(1.4, 34, 34), poolCF * CFrame.new(0, 0.7, 0) * CFrame.Angles(0, 0, math.rad(90)), STONE, Enum.Material.Marble, { shape = Enum.PartType.Cylinder, name = "Pool" })
	local water = deco(model, Vector3.new(0.2, 32, 32), poolCF * CFrame.new(0, 1.45, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(30, 120, 220), Enum.Material.Glass, { shape = Enum.PartType.Cylinder, transparency = 0.3 })
	water.Reflectance = 0.4
	mk(model, Vector3.new(6, 6, 6), poolCF * CFrame.new(0, 4, 0), BLACK, Enum.Material.Marble, { name = "Plinth" })
	deco(model, Vector3.new(6.3, 0.4, 6.3), poolCF * CFrame.new(0, 7, 0), GOLD, Enum.Material.Metal)
	local big = deco(model, Vector3.new(8, 8, 5), poolCF * CFrame.new(0, 13, 0) * CFrame.Angles(0, 0, math.rad(45)), Color3.fromRGB(190, 230, 255), Enum.Material.Glass, { transparency = 0.15, reflectance = 0.45 })
	big.Name = "SpinGem"
	big:SetAttribute("Home", big.CFrame)
	CollectionService:AddTag(big, "SpinGem")
	kit.addLight("PointLight", big, Color3.fromRGB(150, 220, 255), 40, 2)
	for _, s in { -1, 1 } do
		for k, z in { -half + 8, -half + 44, Z_FRONT - 6, 0, 40, half - 10 } do
			Garden.palm(kit, model, at(s * (half - 10), 0.3, z).Position, 28 + (k % 3) * 4, 400 + k * 13 + (if s > 0 then 5 else 0))
		end
		local lamp = deco(model, Vector3.new(1.6, 1, 1.6), at(s * 50, 0.8, Z_FRONT - 6), Color3.fromRGB(30, 30, 34), Enum.Material.Metal)
		kit.addLight("SpotLight", lamp, WARM, 60, 2.6, Enum.NormalId.Top, 45)
	end
	-- steps and bollards at the doors
	mk(model, Vector3.new(40, 0.6, 4), at(0, 0.6, Z_FRONT - 3), STONE, Enum.Material.Marble)
	for x = -10, 10, 4 do
		mk(model, Vector3.new(2.4, 1.3, 1.3), at(x, 1.5, Z_FRONT - 7) * CFrame.Angles(0, 0, math.rad(90)), GOLD, Enum.Material.Metal, { shape = Enum.PartType.Cylinder, name = "Bollard" })
	end
	end -- (not museum)

	-- floor, walls, roof
	local floorMat = if museum then Enum.Material.SmoothPlastic else Enum.Material.Marble -- (Marble renders near-black in Yangon)
	local fl = mk(model, Vector3.new(HX * 2, FLOOR, Z_BACK - Z_FRONT), at(0, FLOOR / 2, (Z_FRONT + Z_BACK) / 2), STONE_DARK, floorMat, { name = "Floor" })
	if museum then
		fl.Reflectance = 0.1 -- (polished granite)
	else
		deco(inside, Vector3.new(HX * 2 - 4, 0.06, Z_BACK - Z_FRONT - 4), at(0, FLOOR + 0.03, (Z_FRONT + Z_BACK) / 2), MARBLE, Enum.Material.Marble)
		-- black marble border lines
		for _, s in { -1, 1 } do
			deco(inside, Vector3.new(1, 0.07, Z_BACK - Z_FRONT - 10), at(s * 26, FLOOR + 0.05, (Z_FRONT + Z_BACK) / 2), BLACK, Enum.Material.Marble)
		end
		deco(inside, Vector3.new(53, 0.07, 1), at(0, FLOOR + 0.05, Z_FRONT + 6), BLACK, Enum.Material.Marble)
	end
	for _, s in { -1, 1 } do
		mk(model, Vector3.new(3, H, Z_BACK - Z_FRONT), at(s * (HX - 1.5), FLOOR + H / 2, (Z_FRONT + Z_BACK) / 2), STONE, if museum then Enum.Material.SmoothPlastic else Enum.Material.Marble, { name = "Wall" })
		-- slender lit windows down the sides
		for z = Z_FRONT + 12, if museum then Z_FRONT else Z_BACK - 10, 14 do
			deco(model, Vector3.new(0.3, 16, 3), at(s * (HX + 0.05), FLOOR + 12, z), Color3.fromRGB(255, 220, 170), Enum.Material.Glass, { transparency = 0.2 })
			deco(model, Vector3.new(0.5, 17, 0.6), at(s * (HX + 0.2), FLOOR + 12, z - 1.8), GOLD, Enum.Material.Metal)
			deco(model, Vector3.new(0.5, 17, 0.6), at(s * (HX + 0.2), FLOOR + 12, z + 1.8), GOLD, Enum.Material.Metal)
		end
	end
	mk(model, Vector3.new(HX * 2, H, 3), at(0, FLOOR + H / 2, Z_BACK - 1.5), STONE, if museum then Enum.Material.SmoothPlastic else Enum.Material.Marble, { name = "Wall" })
	if museum then
		-- the floor plan board inside the door (Google Maps photo, Jul 2024: a wooden board on two posts)
		local bp = at(sd.doorX or 24, FLOOR, Z_FRONT + 10) * CFrame.Angles(0, math.rad(25), 0)
		for _, s in { -1, 1 } do
			deco(model, Vector3.new(0.6, 8.6, 0.6), bp * CFrame.new(s * 3.4, 4.3, 0), Color3.fromRGB(96, 44, 26), Enum.Material.Wood)
		end
		deco(model, Vector3.new(7.4, 4.6, 0.4), bp * CFrame.new(0, 6, 0), Color3.fromRGB(96, 44, 26), Enum.Material.Wood)
		local board = deco(model, Vector3.new(6.8, 4, 0.1), bp * CFrame.new(0, 6, -0.25), Color3.fromRGB(30, 24, 20), Enum.Material.SmoothPlastic)
		kit.surfaceText(board, Enum.NormalId.Front, "MYANMA GEMS MUSEUM\nFLOOR PLAN\nGROUND FLOOR - Gems & Jewellery Shops\nFIRST FLOOR - Gems & Jewellery Shops\nSECOND FLOOR - Gems & Jewellery Shops\nTOP FLOOR - Gems Museum", Color3.fromRGB(230, 196, 120), nil, nil, Enum.Font.Garamond, Vector2.new(420, 250))
	end
	-- the glass front in a gold frame, the doors in the middle
	local doorHalf, doorH = 10, 16
	if not museum then
	local glassTop = 22
	for _, s in { -1, 1 } do
		mk(model, Vector3.new(HX - doorHalf, glassTop, 1.2), at(s * (HX + doorHalf) / 2, FLOOR + glassTop / 2, Z_FRONT), Color3.fromRGB(200, 214, 226), Enum.Material.Glass, { transparency = 0.45, reflectance = 0.2, name = "Facade" })
	end
	mk(model, Vector3.new(doorHalf * 2, glassTop - doorH, 1.2), at(0, FLOOR + doorH + (glassTop - doorH) / 2, Z_FRONT), Color3.fromRGB(200, 214, 226), Enum.Material.Glass, { transparency = 0.45, reflectance = 0.2, name = "Facade" })
	for x = -HX + 3, HX - 3, 7 do
		if math.abs(x) > doorHalf then
			deco(model, Vector3.new(0.6, glassTop, 1.4), at(x, FLOOR + glassTop / 2, Z_FRONT - 0.3), GOLD, Enum.Material.Metal)
		end
	end
	for _, s in { -1, 1 } do
		deco(model, Vector3.new(1, doorH, 1.6), at(s * doorHalf, FLOOR + doorH / 2, Z_FRONT), GOLD, Enum.Material.Metal)
	end
	deco(model, Vector3.new(HX * 2, 0.8, 1.6), at(0, FLOOR + doorH, Z_FRONT - 0.2), GOLD, Enum.Material.Metal)
	-- the stone band with the name
	local band = mk(model, Vector3.new(HX * 2 + 2, H - glassTop, 2.4), at(0, FLOOR + glassTop + (H - glassTop) / 2, Z_FRONT - 0.4), STONE, Enum.Material.Marble, { name = "NameBand" })
	kit.surfaceText(band, Enum.NormalId.Front, "LEGENDS  GEM  SHOWCASE", GOLD, nil, nil, Enum.Font.Garamond, Vector2.new(1800, 110))
	deco(model, Vector3.new(HX * 2 + 3, 0.6, 3), at(0, FLOOR + glassTop + 0.3, Z_FRONT - 0.4), GOLD, Enum.Material.Metal)
	deco(model, Vector3.new(HX * 2 + 4, 1.2, 3.4), at(0, FLOOR + H + 0.6, Z_FRONT - 0.4), STONE_DARK, Enum.Material.Marble)
	-- the gold awning over the doors
	local awning = mk(model, Vector3.new(28, 0.8, 10), at(0, FLOOR + doorH + 1.4, Z_FRONT - 5), GOLD, Enum.Material.Metal, { name = "Awning" })
	kit.addLight("SpotLight", awning, WARM, 24, 2.4, Enum.NormalId.Bottom, 90)
	-- roof, parapet, the glowing diamond on top
	mk(model, Vector3.new(HX * 2, 2, Z_BACK - Z_FRONT), at(0, FLOOR + H + 1, (Z_FRONT + Z_BACK) / 2), STONE_DARK, Enum.Material.Marble, { name = "Roof" })
	local dc = at(0, FLOOR + H + 16, Z_FRONT + 6)
	for k = 0, 3 do
		local a = math.rad(45 + k * 90)
		local mid = dc * CFrame.new(math.cos(a) * 6, math.sin(a) * 6, 0)
		deco(model, Vector3.new(12.6, 1.2, 1.2), mid * CFrame.Angles(0, 0, a + math.rad(90)), GOLD, Enum.Material.Metal)
	end
	deco(model, Vector3.new(12, 0.8, 0.8), dc * CFrame.new(0, 2.5, 0), GOLD, Enum.Material.Metal)
	-- (the bronze diamond is floodlit warm from the roof at night)
	local roofLamp = deco(model, Vector3.new(1, 0.5, 1), at(0, FLOOR + H + 2.2, Z_FRONT + 10), BLACK, Enum.Material.Metal)
	CollectionService:AddTag(kit.addLight("SpotLight", roofLamp, WARM, 30, 2, Enum.NormalId.Top, 50), "DayOff")
	end -- (not museum)

	-- inside: a coffered ceiling with chandeliers (the Gems Mart: a white ceiling)
	deco(inside, Vector3.new(HX * 2 - 4, 0.5, Z_BACK - Z_FRONT - 4), at(0, FLOOR + H - 1, (Z_FRONT + Z_BACK) / 2), if museum then Color3.fromRGB(240, 238, 232) else Color3.fromRGB(28, 22, 30), if museum then Enum.Material.SmoothPlastic else Enum.Material.SmoothPlastic)
	for x = -HX + 12, HX - 12, 16 do
		deco(inside, Vector3.new(0.6, 1, Z_BACK - Z_FRONT - 8), at(x, FLOOR + H - 1.6, (Z_FRONT + Z_BACK) / 2), GOLD, Enum.Material.Metal)
	end
	for _, z in { -14, 18, 46 } do
		local ch = at(0, FLOOR + H - 8, z)
		local hub = deco(inside, Vector3.new(2, 2, 2), ch, GOLD, Enum.Material.Metal)
		deco(inside, Vector3.new(0.2, 6, 0.2), ch * CFrame.new(0, 4, 0), GOLD, Enum.Material.Metal)
		for k = 0, 13 do
			local a = k / 14 * math.pi * 2
			deco(inside, Vector3.new(0.4, 2.6, 0.4), ch * CFrame.new(math.cos(a) * 4.5, -1.4, math.sin(a) * 4.5), Color3.fromRGB(240, 248, 255), Enum.Material.Glass, { transparency = 0.15, reflectance = 0.5 })
			deco(inside, Vector3.one * 0.4, ch * CFrame.new(math.cos(a) * 4.5, 0, math.sin(a) * 4.5), WARM, Enum.Material.Glass, { shape = Enum.PartType.Ball })
		end
		kit.addLight("PointLight", hub, WARM, 40, 1.4)
	end

	-- the cases: four along each side wall, four islands in the middle
	local wallShow = { "pendant_midnight", "crown_imperial", "cuban_iced", "watch_tourbillon", "pendant_emerald", "crown_gold", "shades_iced", "ring_black" }
	local k = 0
	for _, s in { -1, 1 } do
		for _, z in { -22, -4, 14, 32 } do
			k += 1
			local cf = at(s * (HX - 7), FLOOR, z) * CFrame.Angles(0, if s < 0 then math.rad(-90) else math.rad(90), 0)
			local show = wallShow[k]
			glassCase(kit, inside, cf, 12, 6, function(contents, top)
				display(kit, contents, show, top * CFrame.new(-2.6, 0, 0.6))
				looseStones(kit, contents, top * CFrame.new(3.2, 0, 0), 4.6, 5, k * 17)
			end, "WallCase" .. k)
		end
	end
	local islandShow = { "watch_iced", "studs_pink", "ring_ruby", "pendant_legend" }
	local n = 0
	for _, z in { 0, 24 } do
		for _, x in { -16, 16 } do
			n += 1
			local show = islandShow[n]
			glassCase(kit, inside, at(x, FLOOR, z), 9, 9, function(contents, top)
				display(kit, contents, show, top * CFrame.new(0, 0, -1.4))
				looseStones(kit, contents, top * CFrame.new(0, 0, 2.6), 7, 3, 300 + n)
			end, "IslandCase" .. n)
		end
	end

	-- the showpiece: the Legends Heart under a glass dome, red lasers round it
	local sp = at(0, FLOOR, 54)
	local spModel = Instance.new("Model")
	spModel.Name = "Showpiece"
	spModel.Parent = inside
	mk(spModel, Vector3.new(4, 9, 9), sp * CFrame.new(0, 2, 0) * CFrame.Angles(0, 0, math.rad(90)), BLACK, PLINTH_MAT, { shape = Enum.PartType.Cylinder, name = "Plinth" })
	deco(spModel, Vector3.new(0.4, 9.4, 9.4), sp * CFrame.new(0, 4, 0) * CFrame.Angles(0, 0, math.rad(90)), GOLD, Enum.Material.Metal, { shape = Enum.PartType.Cylinder })
	local dome = mk(spModel, Vector3.new(8, 8, 8), sp * CFrame.new(0, 4.2, 0), Color3.fromRGB(230, 244, 255), Enum.Material.Glass, { shape = Enum.PartType.Ball, transparency = 0.8, reflectance = 0.2, name = "Glass" })
	local heartContents = Instance.new("Model")
	heartContents.Name = "Contents"
	heartContents.Parent = spModel
	local heart = deco(heartContents, Vector3.new(2.6, 2.6, 1.6), sp * CFrame.new(0, 6.4, 0) * CFrame.Angles(0, 0, math.rad(45)), Color3.fromRGB(255, 90, 170), Enum.Material.Neon, { transparency = 0.05 })
	heart.Name = "SpinGem"
	heart:SetAttribute("Home", heart.CFrame)
	CollectionService:AddTag(heart, "SpinGem")
	kit.addLight("PointLight", heart, Color3.fromRGB(255, 90, 170), 18, 2.2)
	local hs = Instance.new("Sparkles")
	hs.SparkleColor = Color3.fromRGB(255, 160, 210)
	hs.Parent = heart
	for j = 0, 11 do
		local a = j / 12 * math.pi * 2
		deco(spModel, Vector3.new(0.12, 0.12, 4.4), sp * CFrame.new(math.cos(a) * 9, 1.4, math.sin(a) * 9) * CFrame.Angles(0, -a, 0), Color3.fromRGB(255, 20, 30), Enum.Material.Neon)
	end
	local plaque = deco(spModel, Vector3.new(6, 1.4, 0.1), sp * CFrame.new(0, 1.6, -4.6), Color3.fromRGB(250, 248, 244), Enum.Material.SmoothPlastic)
	kit.surfaceText(plaque, Enum.NormalId.Front, "THE LEGENDS HEART  ·  NOT FOR SALE", Color3.fromRGB(60, 46, 20), nil, nil, Enum.Font.Garamond, Vector2.new(500, 70))
	local spot = deco(spModel, Vector3.new(2, 0.3, 2), sp * CFrame.new(0, H - 2, 0), WARM, Enum.Material.Glass)
	kit.addLight("SpotLight", spot, Color3.fromRGB(255, 240, 230), 34, 3, Enum.NormalId.Bottom, 30)
	local shards = Instance.new("ParticleEmitter")
	shards.Color = ColorSequence.new(Color3.fromRGB(220, 240, 255))
	shards.Size = NumberSequence.new(0.3)
	shards.Lifetime = NumberRange.new(0.6, 1.2)
	shards.Speed = NumberRange.new(10, 18)
	shards.SpreadAngle = Vector2.new(180, 180)
	shards.Acceleration = Vector3.new(0, -60, 0)
	shards.Rate = 0
	shards.Parent = dome
	local cut = prompt(dome, "Cut the glass dome", "The Legends Heart", S.ShowpieceSeconds, 9)
	local take = prompt(dome, "Take the Legends Heart", "The Legends Heart", S.GrabSeconds, 9)
	take.Enabled = false
	table.insert(cases, { model = spModel, glass = dome, contents = heartContents, smash = cut, grab = take, shards = shards, state = "whole", smashedAt = 0, showpiece = true })

	-- the concierge desk (the shop) with armchairs (in the museum: front middle, clear of the wall cases)
	local dx0 = if museum then 0 else 38
	local desk = at(dx0, FLOOR, -24)
	mk(inside, Vector3.new(14, 3.8, 4), desk * CFrame.new(0, 1.9, 0), BLACK, PLINTH_MAT, { name = "Concierge" })
	deco(inside, Vector3.new(14.4, 0.3, 4.4), desk * CFrame.new(0, 3.95, 0), GOLD, Enum.Material.Metal)
	local ds = deco(inside, Vector3.new(16, 3, 0.4), desk * CFrame.new(0, 10, 2.6), STONE, Enum.Material.Marble)
	kit.surfaceText(ds, Enum.NormalId.Front, "CONCIERGE  ·  THE COLLECTION", GOLD, nil, nil, Enum.Font.Garamond, Vector2.new(700, 100))
	local shopPart = deco(inside, Vector3.new(2, 2, 2), desk * CFrame.new(0, 3, -3.4), Color3.new(), Enum.Material.SmoothPlastic, { transparency = 1 })
	shopPrompt = prompt(shopPart, "Browse the collection", "Myanmar Gems Museum", 0, 10)
	-- the VIP cards are sold at the same desk (Luxe: a title and money off the collection)
	local vipPart = deco(inside, Vector3.new(2, 2, 2), desk * CFrame.new(5, 3, -3.4), Color3.new(), Enum.Material.SmoothPlastic, { transparency = 1 })
	local vp = prompt(vipPart, "VIP membership", "Myanmar Gems Museum", 0, 10)
	vp.KeyboardKeyCode = Enum.KeyCode.R
	vp.GamepadKeyCode = Enum.KeyCode.ButtonY
	vipPrompt = vp
	for _, dx in { -5, 5 } do
		local chair = at(dx0 + dx, FLOOR, -12)
		deco(inside, Vector3.new(3.4, 1.6, 3.4), chair * CFrame.new(0, 1, 0), Color3.fromRGB(110, 14, 40), Enum.Material.SmoothPlastic)
		deco(inside, Vector3.new(3.4, 3, 0.8), chair * CFrame.new(0, 2.4, 1.4), Color3.fromRGB(110, 14, 40), Enum.Material.SmoothPlastic)
	end
	deco(inside, Vector3.new(2.4, 1.4, 2.4), at(dx0, FLOOR + 0.7, -12), GOLD, Enum.Material.Metal)

	GemShowcase.dress(kit, model, inside, at, museum)

	-- the alarm
	local alarmPart = deco(model, Vector3.new(1, 1, 1), at(0, FLOOR + 16, 10), Color3.new(), Enum.Material.SmoothPlastic, { transparency = 1 })
	local snd = Instance.new("Sound")
	snd.Name = "Alarm"
	snd.SoundId = Config.Sounds.Alarm
	snd.PlaybackRegionsEnabled, snd.LoopRegion = true, NumberRange.new(1, 26) -- (the file ends in 8 s of silence)
	snd.Looped = true
	snd.Volume = 0.9
	snd.RollOffMaxDistance = 600
	snd.Parent = alarmPart
	alarm = snd
	for _, p in { { -HX + 5, -30 }, { HX - 5, -30 }, { -HX + 5, 60 }, { HX - 5, 60 } } do
		local bcn = deco(model, Vector3.new(1.2, 1.2, 1.2), at(p[1], FLOOR + H - 5, p[2]), Color3.fromRGB(120, 0, 0), Enum.Material.Glass)
		local l = Instance.new("PointLight")
		l.Color = Color3.fromRGB(255, 20, 20)
		l.Range = 40
		l.Brightness = 0
		l.Parent = bcn
		table.insert(alarmLights, l)
	end
end

---------------------------------------------------------------------
-- The remodel's extra dressing (2026-11-04): the front's black stone piers with tall narrow
-- windows, each with a lit display; velvet walls inside; a spotlight over every case; security
-- glass doors. Looks only (the cases, prompts and alarm are built as before).
---------------------------------------------------------------------
function GemShowcase.dress(kit: any, model: Model, inside: Instance, at: (number, number, number) -> CFrame, museum: boolean?)
	local deco = kit.deco
	local glassTop, doorHalf = 22, 10
	if museum then
		-- (in the real building: cream walls with an aluminium rail, a spot over every case; no front of its own)
		for _, sx in { -1, 1 } do
			deco(inside, Vector3.new(0.5, 0.3, Z_BACK - Z_FRONT - 6), at(sx * (HX - 3.4), FLOOR + 4, (Z_FRONT + Z_BACK) / 2), GOLD, Enum.Material.Metal)
		end
		local floorY = at(0, FLOOR, 0).Position.Y
		for _, c in cases do
			local g = c.glass.CFrame.Position
			local lamp = deco(inside, Vector3.new(0.8, 0.6, 0.8), CFrame.new(g.X, floorY + H - 3, g.Z), Color3.fromRGB(240, 240, 240), Enum.Material.Metal)
			kit.addLight("SpotLight", lamp, Color3.fromRGB(255, 246, 236), H, 1.6, Enum.NormalId.Bottom, 34)
		end
		return
	end
	-- piers in front of the glass: windows 6 wide between 5-wide piers
	for x = -HX + 2.5, HX - 2.5, 11 do
		if math.abs(x) > doorHalf + 2 then
			deco(model, Vector3.new(5, glassTop, 2), at(x, FLOOR + glassTop / 2, Z_FRONT - 1.4), STONE, Enum.Material.Marble)
			deco(model, Vector3.new(5.6, 1, 2.6), at(x, FLOOR + 0.5, Z_FRONT - 1.6), STONE_DARK, Enum.Material.Marble)
		end
	end
	-- a lit display behind each window: a marble stand, a bronze post, a gem, a spot from above
	local cols = { Color3.fromRGB(180, 230, 255), Color3.fromRGB(255, 120, 150), Color3.fromRGB(120, 240, 170), Color3.fromRGB(255, 220, 120) }
	local k = 0
	for x = -HX + 8, HX - 8, 11 do
		if math.abs(x) > doorHalf + 4 then
			k += 1
			deco(inside, Vector3.new(4, 4, 2.6), at(x, FLOOR + 2, Z_FRONT + 2.4), MARBLE_LIGHT, Enum.Material.Marble)
			deco(inside, Vector3.new(0.4, 1.6, 0.4), at(x, FLOOR + 4.8, Z_FRONT + 2.4), GOLD, Enum.Material.Metal)
			stone(kit, inside, 1.1, at(x, FLOOR + 6.2, Z_FRONT + 2.4), cols[(k - 1) % #cols + 1])
			deco(inside, Vector3.new(4.4, 0.3, 3), at(x, FLOOR + 14, Z_FRONT + 2.4), BLACK, Enum.Material.Metal)
			local lamp = deco(inside, Vector3.new(0.6, 0.4, 0.6), at(x, FLOOR + 13.7, Z_FRONT + 2.4), WARM, Enum.Material.Glass)
			kit.addLight("SpotLight", lamp, Color3.fromRGB(255, 244, 230), 14, 2.2, Enum.NormalId.Bottom, 40)
		end
	end
	-- the doors: security glass in thick bronze frames, a black stone surround
	for _, sx in { -1, 1 } do
		deco(model, Vector3.new(doorHalf - 0.4, 15.4, 0.6), at(sx * doorHalf / 2, FLOOR + 7.7, Z_FRONT + 0.2), Color3.fromRGB(170, 190, 200), Enum.Material.Glass, { transparency = 0.55 })
		deco(model, Vector3.new(0.8, 15.4, 0.8), at(sx * 0.4, FLOOR + 7.7, Z_FRONT + 0.2), GOLD, Enum.Material.Metal)
		deco(model, Vector3.new(0.3, 3, 0.3), at(sx * 1.6, FLOOR + 8, Z_FRONT - 0.3), GOLD, Enum.Material.Metal)
		deco(model, Vector3.new(3, glassTop + 1, 2.4), at(sx * (doorHalf + 1.5), FLOOR + glassTop / 2, Z_FRONT - 1.4), STONE_DARK, Enum.Material.Marble)
	end
	-- velvet walls inside, a bronze rail
	local velvet = VELVET:Lerp(Color3.fromRGB(60, 20, 40), 0.35)
	for _, sx in { -1, 1 } do
		deco(inside, Vector3.new(0.3, H - 4, Z_BACK - Z_FRONT - 6), at(sx * (HX - 3.2), FLOOR + (H - 4) / 2, (Z_FRONT + Z_BACK) / 2), velvet, Enum.Material.SmoothPlastic)
		deco(inside, Vector3.new(0.5, 0.3, Z_BACK - Z_FRONT - 6), at(sx * (HX - 3.4), FLOOR + 4, (Z_FRONT + Z_BACK) / 2), GOLD, Enum.Material.Metal)
	end
	deco(inside, Vector3.new(HX * 2 - 6, H - 4, 0.3), at(0, FLOOR + (H - 4) / 2, Z_BACK - 3.2), velvet, Enum.Material.SmoothPlastic)
	-- a spot over every case
	local floorY = at(0, FLOOR, 0).Position.Y
	for _, c in cases do
		local g = c.glass.CFrame.Position
		local lamp = deco(inside, Vector3.new(0.8, 0.6, 0.8), CFrame.new(g.X, floorY + H - 3, g.Z), BLACK, Enum.Material.Metal)
		kit.addLight("SpotLight", lamp, Color3.fromRGB(255, 246, 236), H, 1.8, Enum.NormalId.Bottom, 34)
	end
end

-- builds the showcase on its Downtown site
function GemShowcase.buildWorld(kit: any, parent: Instance)
	local frame, lot = WestLayout.site("gems")
	build(kit, parent, frame, lot)
end

---------------------------------------------------------------------
-- The smash-and-grab
---------------------------------------------------------------------
local function setWhole(c: Case)
	c.state = "whole"
	c.glass:SetAttribute("Shot", nil)
	c.glass:SetAttribute("GunTarget", "case") -- (the player's game aims at it: client/GunsClient)
	c.glass.Transparency = if c.showpiece then 0.75 else 0.82
	c.glass.CanCollide = true
	c.contents.Parent = c.model
	c.smash.Enabled = true
	c.grab.Enabled = false
end

function GemShowcase.init(ctx: any, Police: any, Luxe: any)
	if shopPrompt then
		shopPrompt.Triggered:Connect(function(who: Player)
			Luxe.fire(who, { kind = "openShop" })
		end)
	end
	if vipPrompt then
		vipPrompt.Triggered:Connect(function(who: Player)
			Luxe.fire(who, { kind = "openVip" })
		end)
	end
	-- (26 Dec) quiet: two taps a case, its stones go straight into the bag and nobody hears it; every case makes the next
	-- one harder. A miss or a shot at the glass: the alarm, stars, and the shutter comes down
	local locks = Rob.on("Locks")
	local loud = false
	local emptied: { [Player]: number } = {}
	Players.PlayerRemoving:Connect(function(p)
		emptied[p] = nil
	end)
	-- the shutter is down: nobody is inside, and a shot through it does nothing
	local function shutNow(): boolean
		return (Rob.shutterLeft("gems") or 1) <= 0
	end
	local function noise(who: Player, showpiece: boolean)
		if shutNow() then
			return
		end
		local stars = if showpiece then S.ShowpieceStars else S.Stars
		Police.setWanted(who, math.max(Police.getWanted(who), stars), "gems")
		if loud then
			return
		end
		loud = true
		Police.robbed("gems", who)
		alarmUntil = os.clock() + 60
		if alarm and not alarm.IsPlaying then
			alarm:Play()
		end
		Luxe.fireAll({ kind = if showpiece then "heartRobbery" else "gemsRobbery", by = who.DisplayName })
		Rob.startShutter("gems", RD.Shutter.gems.loud)
		for _, p in Players:GetPlayers() do
			local root = Rob.rootOf(p)
			if root and Rob.inside("gems", root.Position) then
				Rob.loud(p)
			end
		end
	end
	local function miss(who: Player, showpiece: boolean)
		if loud then
			Rob.moveShutter("gems", -RD.Shutter.gems.miss)
		end
		noise(who, showpiece)
	end
	if Rob.on("Hum") then
		Hum.init(ctx, function(who: Player)
			noise(who, false)
		end)
	end
	local function closes()
		if not workspace:GetAttribute("Rob_gems") then
			workspace:SetAttribute("Rob_gems", workspace:GetServerTimeNow() + S.RestockSeconds)
		end
	end
	local function broken(c: Case)
		closes()
		c.state = "smashed"
		c.smashedAt = os.clock()
		c.glass:SetAttribute("GunTarget", nil)
		c.glass.Transparency = 1
		c.glass.CanCollide = false
		c.smash.Enabled = false
		c.shards:Emit(if c.showpiece then 60 else 40)
		c.grab.Enabled = true
		if c.cutter then
			Rob.letgo(c.cutter) -- (somebody shot it open under his hands)
		end
	end
	-- the stones into the bag (false: it is full)
	local function take(c: Case, who: Player): boolean
		local carried = (who:GetAttribute("Loot") :: number?) or 0
		if carried >= Rob.cap(who, S.MaxLoot) then
			Luxe.fire(who, { kind = "full" })
			return false
		end
		c.state = "empty"
		c.smashedAt = os.clock()
		c.glass:SetAttribute("GunTarget", nil)
		c.smash.Enabled, c.grab.Enabled = false, false
		c.contents.Parent = nil
		local amount = if c.showpiece then S.ShowpieceLoot else math.random(S.CaseMin, S.CaseMax)
		local total, added = Rob.addLoot(who, Luxe.levelBoost(who, amount), S.MaxLoot, loud or not locks, "gems")
		emptied[who] = (emptied[who] or 0) + 1
		Luxe.fire(who, { kind = "grab", amount = added, total = total, what = if c.showpiece then "THE LEGENDS HEART" else "STONES GRABBED" })
		return true
	end
	if Rob.on("Shutter") then
		-- (the doorway of the Gems Mart: 10 wide, 17 high, measured in the place on 26 Dec)
		local frame = WestLayout.site("gems")
		local sd = WestLayout.siteData("gems")
		if frame and sd and sd.hw then
			Rob.addShutter("gems", {
				cf = frame * CFrame.new(0, 12, sd.hd / 2 - 40),
				size = Vector3.new(sd.hw, 30, sd.hd),
				out = frame * CFrame.new(sd.doorX, 4.2, -49),
				doorCF = frame * CFrame.new(sd.doorX + 0.25, 9.4, -39),
				doorSize = Vector3.new(10.8, 18, 0.5),
				onShut = function()
					loud = false
				end,
			})
		end
	end
	for _, c in cases do
		local function whole(): boolean
			return c.state == "whole"
		end
		Guns.target(c.glass, {
			at = function()
				return if whole() then c.glass.Position else nil
			end,
			radius = math.max(c.glass.Size.X, c.glass.Size.Z) / 2,
			model = c.model,
			may = function(who: Player): boolean
				return not who:GetAttribute("Officer")
			end,
			hit = function(who: Player, power: number): (number, number)
				if not whole() or shutNow() or not Police.mayRob(who) then
					return 0, RD.CaseShots
				end
				local shot = ((c.glass:GetAttribute("Shot") :: number?) or 0) + power
				c.glass:SetAttribute("Shot", shot)
				noise(who, c.showpiece)
				if shot >= RD.CaseShots then
					broken(c)
				end
				return math.max(0, RD.CaseShots - shot), RD.CaseShots
			end,
		})
		c.glass:SetAttribute("GunTarget", if whole() then "case" else nil)
		c.glass:AddTag("GunTarget")
		if locks then
			c.grab.HoldDuration = 0
			c.smash.HoldDuration = 0
			c.smash.ActionText = "Open the case"
		end
		c.smash.Triggered:Connect(function(who: Player)
			if c.state ~= "whole" or not Police.mayRob(who) then
				return
			end
			if locks then
				if ((who:GetAttribute("Loot") :: number?) or 0) >= Rob.cap(who, S.MaxLoot) then
					Luxe.fire(who, { kind = "full" })
					return
				end
				local function back()
					c.cutter = nil
					c.smash.Enabled = whole()
				end
				c.cutter = who
				if Rob.on("Hum") then -- (1 Jan 2027) "The hum": one touch, and the floor listens (server/Hum)
					if shutNow() then
						back()
						return
					end
					c.smash.Enabled = false
					local began = Hum.cut(who, c.glass.Position, c.showpiece, function()
						if whole() and Police.mayRob(who) then
							closes()
							take(c, who)
						end
						back()
					end, back)
					if not began then
						back()
					end
					return
				end
				c.smash.Enabled = not Rob.openLock(who, {
					kind = if c.showpiece then "dome" else "case",
					at = c.glass.Position,
					part = c.glass,
					narrow = math.max(RD.Narrowest, RD.Narrower ^ (emptied[who] or 0)),
					miss = function()
						miss(who, c.showpiece)
					end,
					done = function()
						if whole() then
							closes()
							take(c, who)
						end
						back()
					end,
					letgo = back,
				})
				if c.smash.Enabled then -- (it didn't open)
					c.cutter = nil
				end
				return
			end
			if not workspace:GetAttribute("Rob_gems") then
				Police.robbed("gems", who)
			end
			workspace:SetAttribute("Rob_gems", workspace:GetServerTimeNow() + S.RestockSeconds)
			c.state = "smashed"
			c.smashedAt = os.clock()
			c.glass.Transparency = 1
			c.glass.CanCollide = false
			c.shards:Emit(if c.showpiece then 60 else 40)
			c.smash.Enabled = false
			c.grab.Enabled = true
			alarmUntil = os.clock() + 60
			if alarm and not alarm.IsPlaying then
				alarm:Play()
			end
			local stars = if c.showpiece then S.ShowpieceStars else S.Stars
			Police.setWanted(who, math.max(Police.getWanted(who), stars), "gems")
			if c.showpiece then
				Luxe.fireAll({ kind = "heartRobbery", by = who.DisplayName })
			else
				Luxe.fireAll({ kind = "gemsRobbery", by = who.DisplayName })
			end
		end)
		c.grab.Triggered:Connect(function(who: Player)
			if c.state ~= "smashed" or not Police.mayRob(who) then
				return
			end
			if locks then
				-- shot open: stuff the stones into the bag as fast as you can
				if ((who:GetAttribute("Loot") :: number?) or 0) >= Rob.cap(who, S.MaxLoot) then
					Luxe.fire(who, { kind = "full" })
					return
				end
				local function back()
					c.grab.Enabled = c.state == "smashed"
				end
				c.grab.Enabled = not Rob.openLock(who, {
					kind = "scoop",
					at = c.glass.Position,
					part = c.glass,
					miss = function() end,
					done = function()
						if c.state == "smashed" and Police.mayRob(who) then
							take(c, who)
						end
						back()
					end,
					letgo = back,
				})
				return
			end
			if not take(c, who) then
				return
			end
			local stars = if c.showpiece then S.ShowpieceStars else S.Stars
			Police.setWanted(who, math.max(Police.getWanted(who), stars), "gems")
		end)
	end
	-- restocking, the alarm and its lights
	task.spawn(function()
		local blink = false
		while true do
			task.wait(0.25)
			local now = os.clock()
			for _, c in cases do
				if c.state ~= "whole" and now > c.smashedAt + S.RestockSeconds then
					setWhole(c)
				end
			end
			local reopens = workspace:GetAttribute("Rob_gems") :: number?
			if reopens and workspace:GetServerTimeNow() > reopens then
				workspace:SetAttribute("Rob_gems", nil)
				loud = false
				table.clear(emptied)
			end
			local ringing = now < alarmUntil
			if loud and not ringing and not Rob.shutterLeft("gems") then
				loud = false -- (no shutter in this server: quiet again when the bell stops)
			end
			if alarm and not ringing and alarm.IsPlaying then
				alarm:Stop()
			end
			blink = not blink
			for _, l in alarmLights do
				l.Brightness = if ringing and blink then 5 else 0
			end
		end
	end)
end

return GemShowcase
