--!strict
-- LTD.Config: every number of the legends tower defense. What belongs to a legend (enemies, waves, powers) sits in C.Legends, what belongs
-- to a place (road, light, gold) in C.Maps. C.use(legend, hard, map) lays both over C, so all code reads C.Waves, C.Path, ... of the match being played.
local C = {} :: any
local V3, rgb = Vector3.new, Color3.fromRGB

-- MAP: ground top is y = 0. Distances are written for a full-size map and shrunk by Scale at the end: the player is a giant on it
C.Scale = 0.45
C.Bounds = { X = 98, Z = 68 }
C.PathWidth = 11
local S = C.Scale
C.Bounds = { X = C.Bounds.X * S, Z = C.Bounds.Z * S }
C.PathWidth *= S
local segs, total = {} :: any, 0
function C.pointAt(d: number): (Vector3, Vector3)
	d = math.clamp(d, 0, total)
	for _, s in segs do
		if d <= s.from + s.len then
			return s.a + s.dir * (d - s.from), s.dir
		end
	end
	return C.Path[#C.Path], segs[#segs].dir
end
function C.canPlace(p: Vector3, others: { Vector3 }): (boolean, string?)
	if not (math.abs(p.X) <= C.Bounds.X - 3 * S and math.abs(p.Z) <= C.Bounds.Z - 3 * S) then -- nan fails too
		return false, "Too far away!"
	end
	for _, o in others do
		if (o.X - p.X) ^ 2 + (o.Z - p.Z) ^ 2 < 30 * S * S then
			return false, "Too close!"
		end
	end
	local road = C.PathWidth / 2 + 2.5 * S
	for _, s in segs do
		local k = math.clamp((p.X - s.a.X) * s.dir.X + (p.Z - s.a.Z) * s.dir.Z, 0, s.len)
		if (s.a.X + s.dir.X * k - p.X) ^ 2 + (s.a.Z + s.dir.Z * k - p.Z) ^ 2 < road * road then
			return false, "Not on the road!"
		end
	end
	for _, b in C.Blocks do
		if (b[1] - p.X) ^ 2 + (b[2] - p.Z) ^ 2 < b[3] * b[3] then
			return false, "Something is there!"
		end
	end
	return true, nil
end

-- RARITY
C.Rarity = {
	Common = { Color = rgb(150, 200, 120), Order = 1 }, Uncommon = { Color = rgb(86, 200, 110), Order = 2 }, Rare = { Color = rgb(64, 156, 255), Order = 3 },
	Epic = { Color = rgb(178, 92, 255), Order = 4 }, Legendary = { Color = rgb(255, 178, 40), Order = 5 }, Mythic = { Color = rgb(255, 62, 84), Order = 6 },
}
-- UNITS. Kind: "one" hits the first enemy, "splash" everything near it, "around" everything in range. Stats per level 1-4.
C.UnitOrder = { "Llanero", "Abuela", "Capybara", "Gallo", "Chupacabra", "Silbon", "Yaga" }
C.Units = {
	Llanero = { Name = "Llanero", Line = "Fast slingshot", Rarity = "Common", Kind = "one", Cost = 50, Up = { 60, 120, 240 },
		Damage = { 9, 17, 31, 60 }, Rate = { 0.6, 0.55, 0.5, 0.42 }, Range = { 26, 28, 31, 35 } },
	Abuela = { Name = "Abuela", Line = "Flying slippers", Rarity = "Uncommon", Kind = "one", Cost = 85, Up = { 95, 180, 340 },
		Damage = { 34, 66, 122, 230 }, Rate = { 1.6, 1.5, 1.4, 1.2 }, Range = { 32, 35, 39, 44 } },
	Capybara = { Name = "Capybara", Line = "Oranges slow them", Rarity = "Rare", Kind = "splash", Cost = 100, Up = { 110, 200, 360 },
		Damage = { 9, 18, 34, 66 }, Rate = { 1.15, 1.1, 1.0, 0.9 }, Range = { 25, 27, 30, 34 }, Splash = 8, Slow = { 0.35, 0.42, 0.5, 0.6 } },
	Gallo = { Name = "Gallo", Line = "Crows at everyone", Rarity = "Epic", Kind = "around", Cost = 140, Up = { 150, 280, 500 },
		Damage = { 17, 33, 62, 118 }, Rate = { 1.5, 1.4, 1.3, 1.15 }, Range = { 18, 20, 22, 25 } },
	Chupacabra = { Name = "Chupacabra", Line = "Crazy fast bites", Rarity = "Legendary", Kind = "one", Cost = 200, Up = { 220, 400, 720 },
		Damage = { 27, 52, 98, 185 }, Rate = { 0.45, 0.42, 0.38, 0.32 }, Range = { 24, 26, 29, 33 } },
	Silbon = { Name = "El Silbón", Line = "His whistle hits all", Rarity = "Mythic", Kind = "around", Cost = 320, Up = { 350, 620, 1100 },
		Damage = { 44, 84, 158, 300 }, Rate = { 1.5, 1.4, 1.3, 1.1 }, Range = { 32, 35, 39, 44 }, Slow = { 0.2, 0.25, 0.3, 0.35 } },
	Yaga = { Name = "Baba Yaga", Line = "Her pestle hits groups", Rarity = "Mythic", Kind = "splash", Cost = 340, Up = { 370, 660, 1150 },
		Damage = { 78, 150, 280, 530 }, Rate = { 1.5, 1.4, 1.3, 1.15 }, Range = { 30, 33, 37, 42 }, Splash = 11 },
}
C.Loadout = 5
C.UnitCaps = { 16, 12, 10, 8 } -- units each, alone or with 1, 2, 3 friends. The bot wins 67, 75, 83, 92 of 100 with this and CoopHP (23 Dec)
-- FOR ROBUX. Fixed things only: no gold, no luck, no rolls (owner). Id = 0: not made on Roblox yet, so nobody sees it. Want = the price we would ask, the real one comes from Roblox
C.Shop = {
	{ Key = "Pack", Id = 0, Pass = true, Want = 99, Title = "RANCH TEAM", Line = "Capybara and Gallo", Units = { "Capybara", "Gallo" }, Color = rgb(64, 156, 255) },
	{ Key = "Slot", Id = 0, Pass = true, Want = 149, Title = "6TH UNIT", Line = "Bring six, not five", Color = rgb(178, 92, 255) },
	{ Key = "Fast", Id = 0, Pass = true, Want = 199, Title = "3X SPEED", Line = "For your whole match", Color = rgb(255, 150, 40) },
	{ Key = "Life", Id = 0, Pass = false, Want = 29, Title = "2ND CHANCE", Line = "Base lost? Play on", Color = rgb(62, 184, 78) },
}
function C.selling(test: boolean): { any }
	local l = {}
	for _, q in C.Shop do
		if q.Id > 0 or test then
			table.insert(l, q)
		end
	end
	return l
end
function C.slots(get: (string) -> any): number
	return C.Loadout + (if get("P_Slot") then 1 else 0)
end
function C.nextSpeed(now: number, fast: boolean): number
	return if now >= (if fast then 3 else 2) then 1 else now + 1
end
C.StarPower = 0.2 -- every extra copy: +20% damage, up to 5 stars
C.MaxStars = 5
C.SellBack = 0.6
C.CoopHP = 1.1
C.WaveBonus = 80
C.StartCoins = 150
C.BaseHP = 40
C.CountTime = 6
C.CountFrom = 3 -- the first unit starts at least this many seconds of countdown
C.RestTime = 3

-- LEGENDS. Enemies: the index in KindOrder is the byte in snapshots. Waves: { kind, count, gap, start second }.
-- Burst = what climbs out when it is beaten. Dash = runs once after its first hit, not while slowed. Say = the hint, once a match.
-- Whistle, Hop, Bag = OUR boss rules, not the old tales. Need = the legend you must beat first. BossScene = seconds the match waits for the entrance.
-- Mode = the gamemode this legend is: what you choose once you are on the map
C.Modes = { EASY = rgb(74, 200, 84), NORMAL = rgb(255, 176, 40), HARD = rgb(236, 62, 70), ENDLESS = rgb(150, 86, 240) }
C.VoteTime = 20 -- seconds to choose
C.ModeOrder = { "Silbon", "Yaga", "Silbon!", "Endless" } -- what the cards offer, easiest first. "!" = his hard side. Endless = against the legend of this map
function C.mode(m: string, map: string?): (string, boolean, boolean) -- which legend, hard?, endless?
	if m == "Endless" then
		for _, name in C.LegendOrder do
			if C.Legends[name].Map == (map or C.Map) then
				return name, false, true
			end
		end
		return C.LegendOrder[1], false, true
	end
	return (m:gsub("!", "")), m:sub(-1) == "!", false
end
function C.modeOpen(m: string, get: (string) -> any): boolean
	local name, hard, endless = C.mode(m)
	return C.open(C.Legends[name], get) and (not hard or C.hardOpen(name, get)) and (not endless or (get("W_" .. name) or 0) > 0)
end
C.LegendOrder = { "Silbon", "Yaga" }
C.Legends = {
	Silbon = {
		Title = "EL SILBÓN", Mode = "EASY", Sub = "The Whistler of the Plains", Home = "Beat him. Then he is yours.", Won = "Now he is yours!", Own = "Beat him to unlock", Away = "You beat El Silbón! He won't join you yet.", Him = "him",
		Map = "Plains", -- where he comes from: his scenes are written on this road
		KindOrder = { "Sack", "Hat", "Big", "Boss" },
		Enemies = {
			Sack = { HP = 26, Speed = 12, Coins = 4, Leak = 1 },
			Hat = { HP = 18, Speed = 20, Coins = 4, Leak = 1 },
			Big = { HP = 150, Speed = 8.5, Coins = 14, Leak = 4, Burst = { "Sack", 2 }, Say = "Big sacks burst! Two small ones hop out." },
			Boss = { HP = 2800, Speed = 4.6, Coins = 0, Leak = 99 },
		},
		HPGrowth = 1.2, WinGold = 60, BossScene = 7.6,
		Waves = {
			{ { "Sack", 9, 0.9, 0 } },
			{ { "Sack", 18, 0.55, 0 } },
			{ { "Hat", 14, 0.4, 0 }, { "Sack", 14, 0.5, 5 } },
			{ { "Big", 3, 2.5, 0 }, { "Sack", 22, 0.42, 3 } },
			{ { "Hat", 34, 0.28, 0 }, { "Big", 3, 2, 5 } },
			{ { "Sack", 38, 0.3, 0 }, { "Big", 6, 1.8, 4 } },
			{ { "Big", 9, 1.5, 0 }, { "Hat", 36, 0.24, 6 } },
			{ { "Boss", 1, 1, 0 }, { "Sack", 24, 0.6, 9 } },
		},
		Whistle = { First = 6, Every = 9, Range = 30, Stun = 2 }, -- stuns units near him
		Hop = false,
		Bag = { At = { 0.66, 0.33 }, Count = 8, Kind = "Sack", Say = "His bag opens!" }, -- at these HP shares more climb out
		OmenWaves = { [3] = "You hear a loud whistle. He is still far away...", [6] = "The whistle is quieter. He is getting close!" },
		-- the hard side of a legend: laid over all this. Tough = HP of every enemy. Throw = he throws his hat on the unit you paid most for (our rule, not the tale)
		HardSide = {
			Sub = "In his feast clothes", Tough = 1.3, WinGold = 150, DropChance = 0.5, MissStep = 2,
			Throw = { First = 9, Every = 13, Time = 8, Say = "His hat covers your best unit. Tap it off!" },
		},
	},
	Yaga = {
		Title = "BABA YAGA", Mode = "NORMAL", Sub = "The Witch of the Walking Hut", Home = "Beat her. Then her hut is yours.", Won = "Now her hut is yours!", Own = "Beat her to unlock", Away = "You beat Baba Yaga! She won't join you yet.", Him = "her", Need = "Silbon",
		Map = "Forest",
		KindOrder = { "Broom", "Goose", "Mortar", "Boss" },
		Enemies = {
			Broom = { HP = 34, Speed = 12.5, Coins = 4, Leak = 1 },
			Goose = { HP = 22, Speed = 22, Coins = 4, Leak = 1, Dash = { Time = 1, Speed = 1.8 }, Say = "Hit a goose and it runs! Slowed ones can't." },
			Mortar = { HP = 210, Speed = 8.5, Coins = 15, Leak = 4 },
			Boss = { HP = 4300, Speed = 5, Coins = 0, Leak = 99 },
		},
		HPGrowth = 1.2, WinGold = 90, BossScene = 8.4,
		Waves = {
			{ { "Broom", 10, 0.85, 0 } },
			{ { "Broom", 14, 0.6, 0 }, { "Goose", 6, 0.5, 6 } },
			{ { "Goose", 20, 0.35, 0 }, { "Broom", 12, 0.5, 5 } },
			{ { "Mortar", 3, 2.4, 0 }, { "Broom", 24, 0.42, 3 } },
			{ { "Goose", 38, 0.26, 0 }, { "Mortar", 3, 2, 5 } },
			{ { "Broom", 40, 0.3, 0 }, { "Mortar", 6, 1.8, 4 } },
			{ { "Goose", 30, 0.24, 0 }, { "Broom", 30, 0.3, 4 }, { "Mortar", 4, 1.8, 8 } },
			{ { "Mortar", 11, 1.4, 0 }, { "Goose", 34, 0.24, 6 } },
			{ { "Boss", 1, 1, 0 }, { "Broom", 26, 0.6, 9 }, { "Goose", 20, 0.5, 20 } },
		},
		Whistle = false,
		Hop = { First = 7, Every = 9, Far = 20, Crouch = 0.45, Air = 0.75, Say = "The hut can jump! Put units further down the road." }, -- the hut jumps along the road, over your units' range
		Bag = { At = { 0.75, 0.5, 0.25 }, Count = 8, Kind = "Goose", Say = "Her geese fly out!" },
		OmenWaves = { [3] = "The ground shakes. Something big is walking...", [6] = "Did that house just move?" },
	},
	-- the river spirit of Japan: the water in the bowl on his head is his strength, and he is so polite that he always bows back (the tale). Not in LegendOrder yet: his body and his map come first
	Kappa = {
		Title = "KAPPA", Mode = "FALLEN", Sub = "The Spirit of the River", Home = "Beat him. Then he is yours.", Won = "Now he is yours!", Own = "Beat him to unlock", Away = "You beat the Kappa! He won't join you yet.", Him = "him", Need = "Yaga",
		Map = "River",
		KindOrder = { "Lantern", "Umbrella", "Daruma", "Boss" },
		Enemies = {
			Lantern = { HP = 44, Speed = 12.5, Coins = 4, Leak = 1 },
			Umbrella = { HP = 30, Speed = 21, Coins = 4, Leak = 1 },
			Daruma = { HP = 170, Speed = 9, Coins = 15, Leak = 4, Rise = 0.4, Say = "A daruma always gets up again. Once." },
			Boss = { HP = 5600, Speed = 5, Coins = 0, Leak = 99 },
		},
		HPGrowth = 1.16, WinGold = 120, BossScene = 8,
		Waves = {
			{ { "Lantern", 10, 0.85, 0 } },
			{ { "Lantern", 14, 0.55, 0 }, { "Umbrella", 8, 0.45, 5 } },
			{ { "Umbrella", 22, 0.34, 0 }, { "Lantern", 14, 0.5, 4 } },
			{ { "Daruma", 3, 2.4, 0 }, { "Lantern", 24, 0.42, 3 } },
			{ { "Umbrella", 38, 0.26, 0 }, { "Daruma", 3, 2, 5 } },
			{ { "Lantern", 42, 0.3, 0 }, { "Daruma", 5, 1.8, 4 } },
			{ { "Umbrella", 32, 0.24, 0 }, { "Lantern", 30, 0.3, 4 }, { "Daruma", 4, 1.8, 8 } },
			{ { "Daruma", 8, 1.5, 0 }, { "Lantern", 40, 0.28, 5 } },
			{ { "Daruma", 10, 1.3, 0 }, { "Umbrella", 40, 0.22, 6 } },
			{ { "Boss", 1, 1, 0 }, { "Lantern", 28, 0.6, 9 }, { "Umbrella", 20, 0.5, 20 } },
		},
		Whistle = false,
		Hop = { First = 7, Every = 10, Far = 18, Crouch = 0.5, Air = 1.1, Under = true, Say = "He dives! Nobody can hit him under water." }, -- he dives: nobody can hit him until he comes up
		Bow = { At = { 0.7, 0.35 }, Open = 7, Time = 5, Harm = 1.6, Say = "He is very polite. BOW!" }, -- at these HP shares you can bow. He bows back, his water runs out: he stands still and takes Harm times the damage
		Bag = { At = { 0.5 }, Count = 8, Kind = "Lantern", Say = "He calls the lanterns!" },
		OmenWaves = { [3] = "Something splashed. Who took the cucumbers?", [7] = "Wet footprints, all along the road..." },
	},
}

-- ENDLESS: the waves you know, then the same again and again, from the third one on and with more of them. The legend comes back at the end of every lap
C.EndlessWaves, C.LapMore, C.LapBoss = 200, 0.12, 2.6
for _, l in C.Legends do
	local lap, list = #l.Waves, {}
	for i = 1, C.EndlessWaves do
		local turn, groups = (i - 1) // lap, {}
		for _, g in l.Waves[math.max((i - 1) % lap + 1, if turn > 0 then 3 else 1)] do
			table.insert(groups, { g[1], if g[1] == "Boss" then 1 else math.floor(g[2] * (1 + C.LapMore * math.min(turn, 4))), g[3], g[4] })
		end
		list[i] = groups
	end
	l.EndlessSide = { Endless = true, Waves = list, BossGrowth = C.LapBoss }
end

-- how close the legend is, 0 = a calm day, 1 = he is here (light and weather follow it)
function C.mood(wave: number, phase: string, result: string): number
	if wave == 0 or phase == "Ready" or phase == "Vote" or phase == "Count" or result == "Win" then
		return 0
	end
	local x = ((wave - 1) % C.Lap) / (C.Lap - 1)
	return if wave > C.Lap then 0.3 + 0.7 * x else x
end

-- MAPS. Any legend can be fought on any map. A shorter road is harder and pays more. Need = the legend you must beat to open it.
-- Stage = where a legend makes his entrance, looking down the road; the road stays straight for 24 studs from there. Blocks = { x, z, radius } no unit here
C.MapOrder = { "Plains", "Forest" }
C.Maps = {
	Plains = {
		Title = "THE PLAINS", Line = "Short road", Tag = "HARDER", Why = "Short road, less time to shoot", Pay = 1.25,
		Path = { V3(-104, 0, 22), V3(-55, 0, 22), V3(-55, 0, -34), V3(-4, 0, -34), V3(-4, 0, 26), V3(46, 0, 26), V3(46, 0, -18), V3(82, 0, -18) },
		Spawn = V3(-30, 0, 4), Blocks = { { 94, -18, 17 } }, Stage = CFrame.lookAt(V3(-81.4, -1.2, 22), V3(0, -1.2, 22)),
		Look = {
			Light = { ClockTime = 17.62, GeographicLatitude = 20, Brightness = 3.2, ExposureCompensation = 0.42, Ambient = Color3.new(0.45, 0.4, 0.48), OutdoorAmbient = Color3.new(0.8, 0.74, 0.78), ColorShift_Top = rgb(120, 70, 30) },
			Atmosphere = { Density = 0.27, Offset = 0.75, Color = rgb(255, 190, 150), Decay = rgb(210, 96, 92), Glare = 0.4, Haze = 1.6 },
			Grade = { Saturation = 0.12, Contrast = 0.12, TintColor = rgb(255, 244, 234) },
			Bloom = { Intensity = 0.3, Threshold = 1.7 },
			Late = { -- a pink evening. Not orange and dark: that is Halloween
				Light = { ClockTime = 17.74, Brightness = 2.9, ExposureCompensation = 0.6, Ambient = rgb(134, 112, 176), OutdoorAmbient = rgb(204, 180, 240), ColorShift_Top = rgb(56, 20, 60) },
				Atmosphere = { Density = 0.34, Color = rgb(255, 176, 196), Decay = rgb(206, 96, 170), Haze = 2.1 },
				Grade = { Saturation = 0.14, Contrast = 0.1, TintColor = rgb(255, 238, 250) },
			},
		},
	},
	Forest = {
		Title = "SNOW FOREST", Line = "Long road", Tag = "EASIER", Why = "Long road, more time to shoot", Pay = 1, Need = "Silbon",
		Path = { V3(104, 0, -40), V3(-60, 0, -40), V3(-60, 0, 34), V3(50, 0, 34), V3(50, 0, -4), V3(-20, 0, -4) },
		Spawn = V3(16, 0, 14), Blocks = { { -32, -4, 14 } }, Stage = CFrame.lookAt(V3(82, -1.2, -40), V3(0, -1.2, -40)),
		Look = {
			Light = { ClockTime = 9.1, GeographicLatitude = 38, Brightness = 2.3, ExposureCompensation = -0.16, Ambient = rgb(104, 114, 152), OutdoorAmbient = rgb(124, 142, 192), ColorShift_Top = rgb(70, 46, 18) },
			Atmosphere = { Density = 0.27, Offset = 0.6, Color = rgb(206, 226, 250), Decay = rgb(150, 180, 226), Glare = 0.2, Haze = 1.4 },
			Grade = { Saturation = 0.16, Contrast = 0.1, TintColor = rgb(252, 250, 255) },
			Bloom = { Intensity = 0.2, Threshold = 2.2 },
			Late = { -- a blue snowstorm
				Light = { ClockTime = 7.6, Brightness = 1.8, ExposureCompensation = -0.12, Ambient = rgb(100, 112, 176), OutdoorAmbient = rgb(118, 142, 216), ColorShift_Top = rgb(40, 40, 60) },
				Atmosphere = { Density = 0.36, Color = rgb(166, 198, 250), Decay = rgb(116, 128, 226), Haze = 2.4 },
				Grade = { Saturation = 0.18, Contrast = 0.12, TintColor = rgb(236, 242, 255) },
			},
		},
	},
}

-- THE LOBBY: a round hall. A gate for every map with a pad in front of it, and a place for every legend. Walk on a pad or press PLAY.
-- Sizes here are real studs, the hall is not shrunk. The start is in the south and looks north
local function round(degrees: number, far: number): Vector3 -- clockwise from north
	return V3(far * math.sin(math.rad(degrees)), 0, -far * math.cos(math.rad(degrees)))
end
C.PadSize, C.PadTime, C.PadMax = 4.6, 10, 4
C.Lobby = {
	Title = "THE LOBBY", Line = "", Pay = 1, Spawn = V3(0, 3, 30), Blocks = {}, Stage = CFrame.new(),
	Gates = { Plains = round(-60, 35.2), Forest = round(60, 35.2) }, -- where art/lobby/layout.json has the pads
	Spots = { round(-30, 36), round(30, 36) }, -- in LegendOrder
	Look = {
		Light = { ClockTime = 13.2, GeographicLatitude = 12, Brightness = 2.4, ExposureCompensation = -0.06, Ambient = rgb(150, 136, 136), OutdoorAmbient = rgb(150, 140, 140), ColorShift_Top = rgb(70, 46, 18) },
		Atmosphere = { Density = 0.18, Offset = 0.4, Color = rgb(255, 226, 190), Decay = rgb(200, 150, 110), Glare = 0.1, Haze = 0.6 },
		Grade = { Saturation = 0.06, Contrast = 0.1, TintColor = rgb(255, 248, 240) },
		Bloom = { Intensity = 0.18, Threshold = 1.8 },
	},
	Stage5 = CFrame.new(36.3, 2.2, 3.815) * CFrame.Angles(0, math.rad(-96), 0), -- five places for your team on an arc (art/lobby/lobby.py)
	Chest = CFrame.lookAt(V3(-13.5, 1.1, 20), V3(-4, 1.1, 40)), -- beside the CHEST button, not behind it
}
-- REWARDS. Gold is earned only by playing. Odds are shown in the game.
C.CrateCost = 100
C.StartGold = 100 -- the first crate is free
C.WaveGold = 10
C.CopyGold = 25 -- a copy above five stars turns into gold
C.CrateOdds = { { "Abuela", 50 }, { "Capybara", 30 }, { "Gallo", 15 }, { "Chupacabra", 5 } }
C.Jolt = 0.34
function C.jolts(kind: string): { Color3 } -- the chest jolts once per step of rarity: these colours, the last one is his own
	local out = {}
	for _, r in C.Rarity do
		if r.Order <= C.Rarity[C.Units[kind].Rarity].Order then
			out[r.Order] = r.Color
		end
	end
	return out
end
function C.more(kind: string): boolean -- can you ever get another one of these?
	for _, o in C.CrateOdds do
		if o[1] == kind then
			return true
		end
	end
	return C.Legends[kind] ~= nil
end
C.DropChance = 0.25
C.DropSure = 3 -- the third win gives the legend for sure

-- shrink every distance and speed with the map (the balance stays the same)
for _, u in C.Units do
	for i, r in u.Range do
		u.Range[i] = r * S
	end
	u.Splash = u.Splash and u.Splash * S
end
for _, m in C.Maps do
	for i, p in m.Path do
		m.Path[i] = p * S
	end
	for _, b in m.Blocks do
		b[1], b[2], b[3] = b[1] * S, b[2] * S, b[3] * S
	end
	m.Spawn = V3(m.Spawn.X * S, 3, m.Spawn.Z * S)
end
for _, l in C.Legends do
	for _, e in l.Enemies do
		e.Speed *= S
	end
	if l.Whistle then
		l.Whistle.Range *= S
	end
	if l.Hop then
		l.Hop.Far *= S
	end
end
C.Lobby.Path = C.Maps.Plains.Path -- nobody walks it, but every place has a road
-- the words on a gamemode card: a title of its own and one small line
function C.modeWords(m: string): (string, string)
	local name, hard, endless = C.mode(m)
	local l = C.Legends[name]
	if endless then
		return "ENDLESS", "The waves never stop"
	elseif hard then
		return "HARD", `{C.Units[name].Name}, {#l.Waves} waves`
	end
	return l.Title, `{#l.Waves} waves`
end
-- what the star bar says. miss = wins without a copy since the last one
function C.nextStar(stars: number, miss: number, step: number?, name: string?): string
	if stars >= C.MaxStars then
		return `All {C.MaxStars} stars! A copy is now {C.CopyGold} gold.`
	end
	local left = math.max(1, math.ceil((C.DropSure - miss) / (step or 1)))
	return `Win {left} more: {if stars == 0 then `{name or "the legend"} is yours` elseif name then `{name} +1 star` else "+1 star"}!`
end
-- may you pick this legend or this map? get = the player's attributes by name
function C.open(what: any, get: (string) -> any): boolean
	return not what.Need or (get("W_" .. what.Need) or 0) > 0
end
-- who gets a place on a pad: those who had one keep it
function C.fill(was: { any }, now: { any }, max: number): { any }
	local on = {}
	for _, list in { was, now } do
		for _, p in list do
			if #on < max and table.find(now, p) and not table.find(on, p) then
				table.insert(on, p)
			end
		end
	end
	return on
end
-- a match only begins with a first unit, so somebody else in the team must cost no more than you start with
function C.mayTakeOut(kind: string, get: (string) -> any): boolean
	for _, k in C.UnitOrder do
		if k ~= kind and get("E_" .. k) and C.Units[k].Cost <= C.StartCoins then
			return true
		end
	end
	return false
end
-- what a statue says
function C.statueLine(name: string, get: (string) -> any): string
	local l = C.Legends[name]
	if not C.open(l, get) then
		return `Beat {C.Units[l.Need].Name} first`
	end
	return if (get("W_" .. name) or 0) == 0 then l.Own else C.nextStar(0, get("M_" .. name) or 0, 1, C.Units[name].Name)
end
function C.hardOpen(name: string, get: (string) -> any): boolean
	return C.Legends[name].HardSide ~= nil and (get("W_" .. name) or 0) > 0
end
local usual = { Bow = false, Hard = false, Tough = 1, MissStep = 1, Throw = false, DropChance = C.DropChance, Endless = false, BossGrowth = 1 }
function C.use(name: string, hard: boolean?, map: string?, endless: boolean?) -- no map = where the legend comes from
	local l = C.Legends[name]
	local place = map or l.Map
	local m = C.Maps[place] or C.Lobby
	for _, side in { usual, l, endless and l.EndlessSide or hard and l.HardSide or {} } do
		for k, v in side do
			C[k] = v
		end
	end
	C.Legend, C.Map, C.Hard, C.Lap = name, place, hard == true and l.HardSide ~= nil and not endless, #l.Waves
	C.Path, C.Spawn, C.Blocks, C.Look, C.Pay = m.Path, m.Spawn, m.Blocks, m.Look, m.Pay
	segs, total = {}, 0
	for i = 1, #m.Path - 1 do
		local a, b = m.Path[i], m.Path[i + 1]
		table.insert(segs, { a = a, dir = (b - a).Unit, from = total, len = (b - a).Magnitude })
		total += (b - a).Magnitude
	end
	C.PathLength = total
end
-- moves a scene from the road it was written on to the road of the map you are on (full-size studs)
function C.stage(): CFrame
	return C.Maps[C.Map].Stage * C.Maps[C.Legends[C.Legend].Map].Stage:Inverse()
end
-- the gold for a match, in steps of 5. In Endless the first lap pays like a win, the second twice as much, and so on
C.Guest = { Host = 150, New = 100, Max = 10 } -- gold for bringing somebody new, for coming that way, and how many count (Invite)
function C.together(gold: number, friends: number): number -- more gold for a match with friends: 10% for each, three at most
	return math.floor(gold * 0.1 * math.min(friends, 3) / 5 + 0.5) * 5
end
function C.gold(win: boolean, wave: number): number
	local wins = if win then 1 elseif C.Endless then math.max(0, wave - 1) // C.Lap else 0
	wins = wins * (wins + 1) / 2
	return math.floor((C.WaveGold * (if win then #C.Waves else math.max(0, wave - 1)) + wins * C.WinGold) * C.Pay / 5 + 0.5) * 5
end
C.use("Silbon")
return C
