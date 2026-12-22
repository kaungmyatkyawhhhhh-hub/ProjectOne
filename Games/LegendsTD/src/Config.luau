--!strict
-- LTD.Config: every number of the legends tower defense. What belongs to one legend (map, enemies, waves, powers) sits in C.Legends;
-- C.use(name) lays it over C, so all code reads C.Path, C.Waves, ... of the legend being played.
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
C.UnitCap = 16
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
C.LegendOrder = { "Silbon", "Yaga" }
C.Legends = {
	Silbon = {
		Title = "EL SILBÓN", Sub = "The Whistler of the Plains", Home = "Beat him. Then he is yours.", Won = "Now he is yours!", Own = "Beat him first", Away = "You beat El Silbón! He won't join you yet.", Him = "him",
		Path = { V3(-104, 0, 22), V3(-55, 0, 22), V3(-55, 0, -34), V3(-4, 0, -34), V3(-4, 0, 26), V3(46, 0, 26), V3(46, 0, -18), V3(82, 0, -18) },
		Spawn = V3(-30, 0, 4), Blocks = { { 94, -18, 17 } }, -- { x, z, radius } no unit here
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
			Sub = "In his feast clothes", Tough = 1.5, WinGold = 150, DropChance = 0.5, MissStep = 2,
			Throw = { First = 9, Every = 13, Time = 8, Say = "His hat covers your best unit. Tap it off!" },
		},
		Look = {
			Light = { ClockTime = 17.62, GeographicLatitude = 20, Brightness = 3.2, ExposureCompensation = 0.42, Ambient = Color3.new(0.45, 0.4, 0.48), OutdoorAmbient = Color3.new(0.8, 0.74, 0.78), ColorShift_Top = rgb(120, 70, 30) },
			Atmosphere = { Density = 0.27, Offset = 0.75, Color = rgb(255, 190, 150), Decay = rgb(210, 96, 92), Glare = 0.4, Haze = 1.6 },
			Grade = { Saturation = 0.12, Contrast = 0.12, TintColor = rgb(255, 244, 234) },
			Bloom = { Intensity = 0.3, Threshold = 1.7 },
		},
	},
	Yaga = {
		Title = "BABA YAGA", Sub = "The Witch of the Walking Hut", Home = "Beat her. Then her hut is yours.", Won = "Now her hut is yours!", Own = "Beat her first", Away = "You beat Baba Yaga! She won't join you yet.", Him = "her", Need = "Silbon",
		Path = { V3(104, 0, -40), V3(-60, 0, -40), V3(-60, 0, 34), V3(50, 0, 34), V3(50, 0, -4), V3(-20, 0, -4) },
		Spawn = V3(16, 0, 14), Blocks = { { -32, -4, 14 } },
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
		Hop = { First = 7, Every = 9, Far = 20, Crouch = 0.45, Air = 0.75 }, -- the hut jumps along the road, over your units' range
		Bag = { At = { 0.75, 0.5, 0.25 }, Count = 8, Kind = "Goose", Say = "Her geese fly out!" },
		OmenWaves = { [3] = "The ground shakes. Something big is walking...", [6] = "Did that house just move?" },
		Look = {
			Light = { ClockTime = 9.1, GeographicLatitude = 38, Brightness = 2.3, ExposureCompensation = -0.16, Ambient = rgb(104, 114, 152), OutdoorAmbient = rgb(124, 142, 192), ColorShift_Top = rgb(70, 46, 18) },
			Atmosphere = { Density = 0.27, Offset = 0.6, Color = rgb(206, 226, 250), Decay = rgb(150, 180, 226), Glare = 0.2, Haze = 1.4 },
			Grade = { Saturation = 0.16, Contrast = 0.1, TintColor = rgb(252, 250, 255) },
			Bloom = { Intensity = 0.2, Threshold = 2.2 },
		},
	},
}

-- REWARDS. Gold is earned only by playing. Odds are shown in the game.
C.CrateCost = 100
C.StartGold = 100 -- the first crate is free
C.WaveGold = 10
C.CopyGold = 25 -- a copy above five stars turns into gold
C.CrateOdds = { { "Abuela", 50 }, { "Capybara", 30 }, { "Gallo", 15 }, { "Chupacabra", 5 } }
C.DropChance = 0.25
C.DropSure = 3 -- the third win gives the legend for sure

-- shrink every distance and speed with the map (the balance stays the same)
for _, u in C.Units do
	for i, r in u.Range do
		u.Range[i] = r * S
	end
	u.Splash = u.Splash and u.Splash * S
end
for _, l in C.Legends do
	for i, p in l.Path do
		l.Path[i] = p * S
	end
	for _, b in l.Blocks do
		b[1], b[2], b[3] = b[1] * S, b[2] * S, b[3] * S
	end
	l.Spawn = V3(l.Spawn.X * S, 3, l.Spawn.Z * S)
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
-- HOME. Where the legends stand, seen from the spawn point, in LegendOrder. Every map keeps this ground free.
C.HomeSpots = { V3(-6.4, 0, -2.5), V3(6.4, 0, -2.5) }
-- what the star bar says. miss = wins without a copy since the last one
function C.nextStar(stars: number, miss: number, step: number?): string
	if stars >= C.MaxStars then
		return `All {C.MaxStars} stars! A copy is now {C.CopyGold} gold.`
	end
	local left = math.max(1, math.ceil((C.DropSure - miss) / (step or 1)))
	return `{if stars == 0 then "Yours" else "Next star"} for sure {if left == 1 then "with your next win!" else `in {left} wins.`}`
end
-- what a statue says. get = the player's attributes by name
function C.statueLine(name: string, get: (string) -> any): string
	local l = C.Legends[name]
	if l.Need and (get("W_" .. l.Need) or 0) == 0 then
		return `Beat {C.Units[l.Need].Name} first`
	end
	return if (get("W_" .. name) or 0) == 0 then l.Own else C.nextStar(0, get("M_" .. name) or 0)
end
function C.hardOpen(name: string, get: (string) -> any): boolean
	return C.Legends[name].HardSide ~= nil and (get("W_" .. name) or 0) > 0
end
local usual = { Hard = false, Tough = 1, MissStep = 1, Throw = false, DropChance = C.DropChance }
function C.use(name: string, hard: boolean?)
	local l = C.Legends[name]
	C.Legend = name
	for _, side in { usual, l, hard and l.HardSide or {} } do
		for k, v in side do
			C[k] = v
		end
	end
	C.Hard = hard == true and l.HardSide ~= nil
	segs, total = {}, 0
	for i = 1, #l.Path - 1 do
		local a, b = l.Path[i], l.Path[i + 1]
		table.insert(segs, { a = a, dir = (b - a).Unit, from = total, len = (b - a).Magnitude })
		total += (b - a).Magnitude
	end
	C.PathLength = total
end
C.use("Silbon")
return C
