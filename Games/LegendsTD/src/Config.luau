--!strict
-- LTD.Config: every number of the legends tower defense (first legend: El Silbon).
local C = {}
local V3, rgb = Vector3.new, Color3.fromRGB

-- MAP: ground top is y = 0. Everything below is written for the full-size map and shrunk by Scale at the end: the player is a giant on it
C.Scale = 0.45
C.Bounds = { X = 98, Z = 68 }
C.PathWidth = 11
C.Path = { V3(-104, 0, 22), V3(-55, 0, 22), V3(-55, 0, -34), V3(-4, 0, -34), V3(-4, 0, 26), V3(46, 0, 26), V3(46, 0, -18), V3(82, 0, -18) }
C.Spawn = V3(-30, 3, 4)
C.Blocks = { { 94, -18, 17 } } -- { x, z, radius } no unit here; the map builder adds more through BlockList
local S = C.Scale
C.Bounds = { X = C.Bounds.X * S, Z = C.Bounds.Z * S }
C.PathWidth *= S
C.Spawn = V3(C.Spawn.X * S, 3, C.Spawn.Z * S)
for i, p in C.Path do
	C.Path[i] = p * S
end
for _, b in C.Blocks do
	b[1], b[2], b[3] = b[1] * S, b[2] * S, b[3] * S
end
local segs, total = {}, 0
for i = 1, #C.Path - 1 do
	local a, b = C.Path[i], C.Path[i + 1]
	table.insert(segs, { a = a, dir = (b - a).Unit, from = total, len = (b - a).Magnitude })
	total += (b - a).Magnitude
end
C.PathLength = total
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
C.UnitOrder = { "Llanero", "Abuela", "Capybara", "Gallo", "Chupacabra", "Silbon" }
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
}
C.Loadout = 5
C.UnitCap = 16
C.StarPower = 0.2 -- every extra copy: +20% damage, up to 5 stars
C.MaxStars = 5
C.SellBack = 0.6

-- ENEMIES: things out of his sack. The index in KindOrder is the byte in snapshots.
C.KindOrder = { "Sack", "Hat", "Big", "Boss" }
C.Enemies = {
	Sack = { HP = 26, Speed = 12, Coins = 4, Leak = 1 },
	Hat = { HP = 18, Speed = 20, Coins = 4, Leak = 1 },
	Big = { HP = 150, Speed = 8.5, Coins = 14, Leak = 4 },
	Boss = { HP = 2800, Speed = 4.6, Coins = 0, Leak = 99 },
}
C.BossScene = 7.6 -- seconds the match waits for the boss entrance
C.HPGrowth = 1.2
C.CoopHP = 1.1
-- { kind, count, gap, start second }
C.Waves = {
	{ { "Sack", 9, 0.9, 0 } },
	{ { "Sack", 18, 0.55, 0 } },
	{ { "Hat", 14, 0.4, 0 }, { "Sack", 14, 0.5, 5 } },
	{ { "Big", 3, 2.5, 0 }, { "Sack", 22, 0.42, 3 } },
	{ { "Hat", 34, 0.28, 0 }, { "Big", 3, 2, 5 } },
	{ { "Sack", 38, 0.3, 0 }, { "Big", 6, 1.8, 4 } },
	{ { "Big", 9, 1.5, 0 }, { "Hat", 36, 0.24, 6 } },
	{ { "Boss", 1, 1, 0 }, { "Sack", 24, 0.6, 9 } },
}
C.WaveBonus = 80
C.StartCoins = 150
C.BaseHP = 40
C.CountTime = 6
C.RestTime = 3
-- OUR boss rules (not the legend): his whistle stuns units near him, and at these HP shares more sacks climb out of his bag
C.Whistle = { First = 6, Every = 9, Range = 30, Stun = 2 }
C.SackAt = { 0.66, 0.33 }
C.SackCount = 8
C.OmenWaves = { [3] = "You hear a loud whistle. He is still far away...", [6] = "The whistle is quieter. He is getting close!" }

-- REWARDS. Gold is earned only by playing. Odds are shown in the game.
C.CrateCost = 100
C.StartGold = 100 -- the first crate is free
C.WaveGold = 10
C.WinGold = 60
C.CopyGold = 25 -- a copy above five stars turns into gold
C.CrateOdds = { { "Abuela", 50 }, { "Capybara", 30 }, { "Gallo", 15 }, { "Chupacabra", 5 } }
C.DropChance = 0.25
C.DropSure = 3 -- the third win gives him for sure
-- shrink every distance and speed with the map (the balance stays the same)
for _, u in C.Units :: any do
	for i, r in u.Range do
		u.Range[i] = r * S
	end
	u.Splash = u.Splash and u.Splash * S
end
for _, e in C.Enemies do
	e.Speed *= S
end
C.Whistle.Range *= S
return C
