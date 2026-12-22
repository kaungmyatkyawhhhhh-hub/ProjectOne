--!strict
-- ReplicatedStorage.NK.Config: shared numbers for NIGHTKEEPERS. See ROAM.md, then CONTRACT.md.
local Config = {}

-- MAP (ground top is y = 0)
Config.Bounds = { X = 100, Z = 70 } -- half sizes; walls stand at the edge
Config.PathWidth = 12
Config.Path = {
	Vector3.new(-100, 0, -30), Vector3.new(-40, 0, -30), Vector3.new(-40, 0, 30), Vector3.new(5, 0, 30),
	Vector3.new(5, 0, -35), Vector3.new(50, 0, -35), Vector3.new(50, 0, 15), Vector3.new(85, 0, 15),
}
Config.Spawn = Vector3.new(-25, 3, -30) -- beside the road, looking at the gate the monsters use
Config.FirstSpot = Vector3.new(-50, 0, -14) -- where the arrow sends a new player's free Scout
-- the boss hides behind one of these; the names are the stable keys, UI and World draw their own pictures
Config.Trees = { Vector3.new(-70, 0, -58), Vector3.new(-18, 0, -2), Vector3.new(-62, 0, 48), Vector3.new(28, 0, -4), Vector3.new(28, 0, 48) }
Config.TreeLooks = {
	{ Name = "Moon", Color = Color3.fromRGB(168, 104, 236) },
	{ Name = "Leaf", Color = Color3.fromRGB(246, 134, 52) },
	{ Name = "Star", Color = Color3.fromRGB(238, 92, 160) },
	{ Name = "Drop", Color = Color3.fromRGB(64, 156, 240) },
	{ Name = "Mushroom", Color = Color3.fromRGB(232, 62, 70) },
}
-- ordinary monsters sneak into these
Config.Bushes = {
	Vector3.new(-80, 0, -14), Vector3.new(-58, 0, -10), Vector3.new(-24, 0, -40), Vector3.new(-20, 0, 16), Vector3.new(-10, 0, 44),
	Vector3.new(18, 0, 18), Vector3.new(20, 0, -22), Vector3.new(34, 0, -50), Vector3.new(64, 0, -14), Vector3.new(36, 0, 28),
}
-- circles { x, z, r } a Hunter's middle must stay out of. Copied from what BuildMap2 returns: copy again when the map changes.
Config.Blocks = {
	{ -70, -58, 6.5 }, { -61, -52, 4 }, { -18, -2, 6.5 }, { -25, 4, 4 }, { -62, 48, 6.5 }, { -53, 44, 4 },
	{ 28, -4, 6.5 }, { 19, -11, 4 }, { 28, 48, 6.5 }, { 20, 42, 4 }, { -80, -14, 5 }, { -58, -10, 5 },
	{ -24, -40, 5 }, { -20, 16, 5 }, { -10, 44, 5 }, { 18, 18, 5 }, { 20, -22, 5 }, { 34, -50, 5 },
	{ 64, -14, 5 }, { 36, 28, 5 }, { 93, -7, 10.5 }, { 93, 7, 11 }, { 93, 15, 11 }, { 93, 23, 11 },
	{ 93, 30, 10.5 }, { 93, 38, 10.5 }, { 93, 46, 10.5 }, { 93, 53, 10.5 }, { 93, 60, 10.5 }, { 76.6, 43, 7 },
	{ 60, 61, 8 }, { 44, 60, 8 }, { 74.9, -23.2, 2.5 }, { 73.1, -35.1, 2.5 }, { -86, 8, 13 }, { -65, 9, 7.5 },
	{ -81, 31, 7.5 }, { -84, 52, 9 }, { -50, -62, 3.72 }, { -45, -60, 5.16 }, { -39.4, -62, 7.08 }, { -97, -40.6, 3.5 },
	{ -97, -19.4, 3.5 }, { -14, -45.6, 5 }, { -1, -58, 9 }, { 8, -58, 10 }, { 17, -58, 9 }, { 28, -58, 8 },
	{ -11, -58, 6 }, { -18, -58, 5 }, { -26, -58, 5 }, { 50, -65, 5.5 }, { 39, -58, 3 }, { 2, 59, 11 },
	{ -30, 57, 6.5 }, { -20, 39.6, 4.5 }, { 66, -56, 2.5 }, { 88, -50, 2.5 }, { -84, -39.4, 2.5 }, { -30.6, 20.6, 2.5 },
	{ -4.2, 8, 2.5 }, { 14.4, -25.6, 2.5 }, { 59, 5.6, 2.5 }, { -50, -39.5, 2.5 }, { -4, 39.6, 2.5 }, { 59.5, -36, 2.5 },
	{ -62.4, 65, 3 }, { -72.1, 39.1, 3 }, { -94.4, -50.9, 3 }, { -95.5, 46.9, 3 }, { 80.3, -66.2, 3 }, { -92.8, -12.2, 3 },
	{ -85.1, -61.2, 3 }, { 64.2, -63.3, 3 }, { -83.5, -46.6, 3 }, { -55.9, -58, 3 }, { -83.2, 64.4, 3 }, { -95.7, -63.7, 3 },
	{ -47.3, -47.5, 3 }, { -47.7, 64.5, 3 }, { -73.2, 57.8, 3 },
}

local segs, total = {}, 0
for i = 1, #Config.Path - 1 do
	local a, b = Config.Path[i], Config.Path[i + 1]
	local len = (b - a).Magnitude
	table.insert(segs, { a = a, dir = (b - a).Unit, from = total, len = len })
	total += len
end
Config.PathLength = total
-- position and facing direction at a distance along the path
function Config.pointAt(dist: number): (Vector3, Vector3)
	dist = math.clamp(dist, 0, total)
	for _, s in segs do
		if dist <= s.from + s.len then
			return s.a + s.dir * (dist - s.from), s.dir
		end
	end
	local last = segs[#segs]
	return last.a + last.dir * last.len, last.dir
end

-- PLACING: one rule for the server and the client's preview. others = positions of the Hunters already there.
Config.RoadGap = 3 -- from the road's edge to a Hunter's middle
Config.HunterGap = 5.5
Config.EdgeGap = 3
Config.SnapRange = 30 -- how far a tap may be moved to a legal spot
Config.HunterCap = 14 -- shared out between the players
function Config.canPlace(pos: Vector3, others: { Vector3 }): (boolean, string?)
	local x, z = pos.X, pos.Z
	-- written so that nan fails too
	if not (math.abs(x) <= Config.Bounds.X - Config.EdgeGap and math.abs(z) <= Config.Bounds.Z - Config.EdgeGap) then
		return false, "bounds"
	end
	for _, o in others do
		if (o.X - x) ^ 2 + (o.Z - z) ^ 2 < Config.HunterGap ^ 2 then
			return false, "close"
		end
	end
	local road = Config.PathWidth / 2 + Config.RoadGap
	for _, s in segs do
		local along = math.clamp((x - s.a.X) * s.dir.X + (z - s.a.Z) * s.dir.Z, 0, s.len)
		if (s.a.X + s.dir.X * along - x) ^ 2 + (s.a.Z + s.dir.Z * along - z) ^ 2 < road * road then
			return false, "road"
		end
	end
	for _, b in Config.Blocks do
		if (b[1] - x) ^ 2 + (b[2] - z) ^ 2 < b[3] * b[3] then
			return false, "block"
		end
	end
	return true, nil
end
-- the legal spot nearest to a tap (y = 0), or nil when there is none within limit (Config.SnapRange). A legal spot gives itself back.
function Config.nearestSpot(pos: Vector3, others: { Vector3 }, limit: number?): Vector3?
	if not (math.abs(pos.X) < 1e4 and math.abs(pos.Z) < 1e4) then
		return nil
	end
	local bx, bz = Config.Bounds.X - Config.EdgeGap, Config.Bounds.Z - Config.EdgeGap
	local from = Vector3.new(math.clamp(pos.X, -bx, bx), 0, math.clamp(pos.Z, -bz, bz))
	if Config.canPlace(from, others) then
		return from
	end
	for r = 1, limit or Config.SnapRange do
		local n = math.max(8, math.ceil(math.pi * r)) -- a try every 2 studs around the ring
		for i = 0, n - 1 do
			local a = i / n * math.pi * 2
			local dir = Vector3.new(math.cos(a), 0, math.sin(a))
			if Config.canPlace(from + dir * r, others) then
				-- slide back towards the tap, up to the edge of what is legal
				local good, bad = r, r - 1
				for _ = 1, 4 do
					local mid = (good + bad) / 2
					if Config.canPlace(from + dir * mid, others) then
						good = mid
					else
						bad = mid
					end
				end
				return from + dir * good
			end
		end
	end
	return nil
end

-- PLAYER
Config.WalkSpeed = 24
Config.FindRange = 9 -- touch or tap a shaking bush or tree from this near
Config.FindSlack = 5 -- the server adds this: it sees the player a moment late

-- HUNTERS (Night = first night it may be placed; Cost = place; Up = cost of level 2 and level 3; stats per level)
Config.HunterOrder = { "Scout", "Lantern", "Boomer", "Archer" }
Config.Hunters = {
	Scout = { Name = "Scout", Line = "Fast shots", Color = Color3.fromRGB(74, 201, 106), Cost = 50, Up = { 60, 110 },
		Damage = { 10, 18, 32 }, Rate = { 0.55, 0.5, 0.42 }, Range = { 28, 31, 35 } },
	Lantern = { Name = "Lantern", Line = "Slows them", Color = Color3.fromRGB(72, 187, 255), Cost = 75, Up = { 75, 130 },
		Damage = { 4, 8, 14 }, Rate = { 0.9, 0.85, 0.8 }, Range = { 25, 28, 32 }, Slow = { 0.4, 0.5, 0.6 }, SlowTime = 1.6, Splash = { 5, 6, 8 } },
	Boomer = { Name = "Boomer", Line = "Big booms", Color = Color3.fromRGB(255, 138, 61), Cost = 120, Up = { 130, 220 },
		Damage = { 26, 48, 85 }, Rate = { 1.7, 1.6, 1.45 }, Range = { 25, 28, 31 }, Splash = { 8, 9, 11 } },
	Archer = { Name = "Archer", Line = "Hits far away", Color = Color3.fromRGB(232, 62, 84), Cost = 100, Up = { 110, 190 }, Night = 2,
		Damage = { 60, 110, 200 }, Rate = { 2.2, 2.1, 1.9 }, Range = { 48, 53, 59 } },
}
function Config.unlocked(kind: string, night: number): boolean
	local h = Config.Hunters[kind] :: any
	return h ~= nil and (h.Night or 1) <= night
end
Config.SellBack = 0.6

-- ENEMIES (KindOrder index is the byte used in snapshots)
Config.KindOrder = { "Gloop", "Zip", "Chonk", "Boss", "Visit" }
Config.Enemies = {
	Gloop = { HP = 26, Speed = 13, Coins = 3, Leak = 1 },
	Zip = { HP = 18, Speed = 21, Coins = 3, Leak = 1 },
	Chonk = { HP = 145, Speed = 9, Coins = 10, Leak = 3 },
	Boss = { HP = 10000, Speed = 7, Coins = 0, Leak = 99 },
	Visit = { HP = 220, Speed = 13, Coins = 40, Leak = 0 }, -- the boss on a short visit, see Config.Visit
}
Config.MaxAlive = 60 -- monsters on the road at once (plus a visitor); the rest wait at the entrance
-- waves: { kind, count, gap inside a bunch, delay before this group, bunch size, pause between bunches }
Config.Hours = { "8 PM", "9 PM", "10 PM", "11 PM", "12 AM", "1 AM", "2 AM", "3 AM" }
Config.Waves = {
	{ { "Gloop", 12, 0.25, 0, 4, 4.5 } },
	{ { "Gloop", 30, 0.21, 0, 10, 4 } },
	{ { "Gloop", 27, 0.21, 0, 9, 3.5 }, { "Zip", 18, 0.15, 3, 6, 2.5 } },
	{ { "Chonk", 4, 1.2, 0, 2, 4 }, { "Gloop", 40, 0.2, 2, 10, 2.6 } },
	{ { "Zip", 40, 0.14, 0, 10, 3 }, { "Chonk", 6, 1.1, 2, 3, 4 } },
	{ { "Gloop", 52, 0.19, 0, 13, 2.5 }, { "Chonk", 8, 1.1, 1, 4, 3 } },
	{ { "Chonk", 12, 1.1, 0, 4, 4 }, { "Zip", 48, 0.13, 2, 12, 2.2 } },
	{ { "Boss", 1, 1, 0 }, { "Gloop", 32, 0.21, 5, 8, 5 }, { "Zip", 24, 0.14, 4, 8, 4.5 } },
}
-- SNEAKS: an ordinary monster leaves the road and hides in a bush near a player. Found: coins for everybody. Ignored: it walks on.
Config.Sneak = {
	Kinds = { Gloop = true, Zip = true, Chonk = true },
	First = 3, -- seconds after a wave starts
	Gap = 6, -- seconds between the end of one and the next
	Time = 10, -- stays in the bush this long
	LastWait = 3, -- ... but only this long when nobody else is left on the road
	Reach = 34, -- from the road spot to the bush
	Stun = 3,
	Coins = 6,
	CoinsPerWave = 2, -- later catches pay more, like everything else
	Scare = 16, -- BOO! also stuns ordinary monsters this near on the road
	WaitFor = 27, -- a player this near when the time is up gets 2 more seconds, once
}
-- BOSS VISITS: in these waves the boss runs in for a moment: he takes some hits, dives behind a tree, and runs off.
-- Found = coins, missed = nothing lost.
Config.Visit = {
	Waves = { 3, 5 },
	At = 2, -- seconds after the wave starts
	HideShare = 0.5, -- dives at this HP share ...
	HideBy = 165, -- ... or at this path distance
	Stun = 1.4, RunSpeed = 45,
}
Config.HPGrowth = 1.33 -- each wave multiplies non-boss HP by this
Config.WaveBonus = 45

-- NIGHTS: a win opens the next one, a loss repeats it. After the last one, nights 2.. repeat with a bit more HP.
-- HP = share for every enemy, Enemies = changed numbers for this night only
Config.Nights = {
	{ Name = "Slime time!", Enemies = { Boss = { HP = 7000 } }, Waves = Config.Waves },
	{ Name = "Fast ones!", HP = 1.2, Enemies = { Zip = { Speed = 24 }, Boss = { HP = 7800 } }, Waves = {
		{ { "Zip", 15, 0.21, 0, 5, 4.5 } },
		{ { "Zip", 24, 0.17, 0, 8, 3.5 }, { "Gloop", 12, 0.21, 2, 6, 3 } },
		{ { "Zip", 36, 0.14, 0, 9, 3 }, { "Gloop", 14, 0.21, 2, 7, 3 } },
		{ { "Zip", 32, 0.14, 0, 8, 2.6 }, { "Chonk", 4, 1.2, 2, 2, 4 }, { "Gloop", 14, 0.2, 2, 7, 3 } },
		{ { "Zip", 50, 0.14, 0, 10, 3 }, { "Chonk", 6, 1.1, 2, 3, 4 } },
		{ { "Zip", 42, 0.13, 0, 14, 2.4 }, { "Gloop", 32, 0.19, 2, 8, 2.4 }, { "Chonk", 4, 1.1, 1, 4, 3 } },
		{ { "Zip", 70, 0.13, 0, 14, 2.2 }, { "Chonk", 8, 1.1, 2, 4, 3 } },
		{ { "Boss", 1, 1, 0 }, { "Zip", 50, 0.14, 4, 10, 5.5 } },
	} },
	{ Name = "Big ones!", Enemies = { Chonk = { HP = 84, Coins = 7 }, Boss = { HP = 10000 } }, Waves = {
		{ { "Chonk", 6, 1.3, 0, 2, 5 } },
		{ { "Chonk", 6, 1.2, 0, 3, 4 }, { "Gloop", 16, 0.21, 2, 8, 3 } },
		{ { "Chonk", 10, 1.1, 0, 5, 4 }, { "Gloop", 18, 0.21, 2, 9, 3 } },
		{ { "Chonk", 12, 1.1, 0, 4, 3 }, { "Gloop", 24, 0.2, 2, 8, 2.6 } },
		{ { "Chonk", 16, 1.05, 0, 4, 3 }, { "Zip", 20, 0.14, 2, 10, 2.6 } },
		{ { "Chonk", 18, 1, 0, 6, 3 }, { "Gloop", 32, 0.19, 1, 8, 2.4 } },
		{ { "Chonk", 24, 1, 0, 6, 3 }, { "Zip", 24, 0.13, 2, 12, 2.4 } },
		{ { "Boss", 1, 1, 0 }, { "Chonk", 10, 1.1, 4, 2, 6 }, { "Gloop", 16, 0.21, 2, 8, 4 } },
	} },
}
Config.NightGrowth = 0.05 -- extra HP share each time nights 2.. come round again, at most five times
-- quiet help: each loss in a row on the same night takes this HP share off every enemy; a win resets it. Never shown to players.
Config.LossHelp = 0.265
Config.LossHelpMax = 3

function Config.nightName(n: number): string
	local count = #Config.Nights
	return `Night {n}: {Config.Nights[if n <= count then n else (n - 2) % (count - 1) + 2].Name}`
end
-- the Config of one night: the same table with only Waves and Enemies swapped; losses = losses in a row on this night
function Config.forNight(n: number, losses: number?): any
	local count = #Config.Nights
	local night = Config.Nights[if n <= count then n else (n - 2) % (count - 1) + 2] :: any
	local rounds = if n <= count then 0 else math.min((n - 2) // (count - 1), 5)
	local help = 1 - Config.LossHelp * math.min(losses or 0, Config.LossHelpMax)
	local enemies = {}
	for kind, base in Config.Enemies do
		local e = table.clone(base) :: any
		for k, v in (night.Enemies and night.Enemies[kind]) or {} do
			e[k] = v
		end
		e.HP *= (night.HP or 1) * (1 + Config.NightGrowth * rounds) * help
		enemies[kind] = e
	end
	return setmetatable({ Night = n, Waves = night.Waves, Enemies = enemies }, { __index = Config })
end

-- the one line a player reads after a loss; the Sim picks the key
Config.Tips = {
	Tree = "Run to the shaking tree!",
	Boss = "Save your FLARE for the boss!",
	Flare = "Use FLARE on big groups!",
	Few = "Put down more Hunters!",
	Zip = "Fast ones got in! Lanterns slow them.",
	Chonk = "Big ones got in! Upgrade a Hunter.",
	Upgrade = "Upgrade your Hunters early!",
}

-- RUN
Config.StartCoins = 60 -- plus one free Scout
Config.BaseHP = 40
Config.PeekTime = 5
Config.BreakTime = 3
Config.CoopHP = 1.1 -- extra HP share per extra player

-- FLARE: every enemy takes FlareMult damage while it burns
Config.FlareCooldown = 14
Config.FlareTime = 4
Config.FlareMult = 2.5

-- BOSS HIDE: at these HP shares he hides behind a tree; the tree shakes and glows at once, run there and touch it
Config.HideAt = { 0.66, 0.33 }
Config.HideTime = 12
Config.HideStun = 4 -- found: stunned and exposed this long
Config.HideHeal = 0.08 -- not found: heals this share

return Config
