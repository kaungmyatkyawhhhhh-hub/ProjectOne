--[[
	GunData (26 Dec 2026, owner: "we need to add guns into this game"; 27 Dec: "police have handcuffs, pistol, electrocuters as
	default and they can buy ak47 and more better guns later, same for criminals too"): every number of the made-up guns and the
	police's tools. Used by server/Guns.lua (decides every shot), client/GunsClient, GunShop, ToolFx.lua and the tests
	tools/market/money_holes/t11_robberies.lua and t12_ladder.lua (python tools/market/money_holes/run.py t12_ladder). On / off: Config.Guns.On.
	Why and how: vault "City Legends/2026-12-26 Guns and robberies - the design.md".
	Nobody is hurt: a hit fills a bar or shakes cash out of a bag, the stun gun makes slow. No falling, no blood (the age label
	stays Mild).
]]

local JailData = require(script.Parent:WaitForChild("JailData"))

local G = {
	-- the ladder: sold for game cash (never Robux) in the gun store (both sides) and in the station's locker room (police). One list
	-- of owned guns for both sides: you pay once; after an arrest, a rejoin or a change of sides you TAKE it there again for nothing
	Order = { "kite", "monsoon", "cicada", "padauk" },
	Police = { "cuffs", "kite" }, -- (1 Jan, owner) every police player has these from his first second and nothing else
	PoliceShop = { "kite", "stungun", "monsoon", "cicada", "padauk" }, -- (the stun gun: only the police buy, take and carry it)
	Hand = { "cuffs", "kite", "stungun", "monsoon", "cicada", "padauk" }, -- the order in Roblox's item bar

	-- one picture per tool (Roblox's item bar and the shop). "" = not made yet: its name stands there
	Icons = {
		cuffs = "rbxassetid://116539580650692",
		stungun = "rbxassetid://131311020153002",
		kite = "rbxassetid://79615918582344",
		monsoon = "rbxassetid://99610315466436", -- (the pump gun, model Shotgun; the first Monsoon was 83839369400180)
		cicada = "rbxassetid://95040903749103",
		padauk = "rbxassetid://92558602007521",
	} :: { [string]: string },

	Guns = {
		-- model = its Tool in ServerStorage.GunKit, stand = the one that stands in while that isn't there
		-- line = its words in the shop; price in game cash; mag = shots; gap = s between two; reload in s; range in studs
		-- power = what a hit takes off a lock, a glass case, the cash truck's doors
		-- stop = what a hit does to a player, counted in hits of the Kite (Shield, Catch, Shake below); near / far = full up to
		-- `near` studs, then less, `far` at the end of its range
		-- spread = degrees: sure to hit a player until he looks smaller than that, then only some shots do (G.chance)
		-- draw = s until its first shot: the pistol is out at once, that is its chance against the big ones
		-- moves = the piece of its Tool that slides back and forward (tools/guns/ladder/LadderPoints): its name, studs, s
		-- shot, hit, load = its sounds (Config.Sounds). SoundBank only: away = the shot from far off, shell = the case on the ground,
		-- drawn = it comes out, tail = the street after a burst, steps = the reload after `load`: { s, sound }
		kite = { name = "Kite", model = "Kite", line = "Quick, 8 shots", price = 0, mag = 8, gap = 0.3, reload = 1.4, range = 170, power = 1, stop = 1, spread = 1.3, draw = 0, kick = 0.5, volume = 0.5, shot = "GunLight", hit = "GunHitLight", load = "GunReload",
			away = "GunLightAway", shell = "GunShell", steps = { { 0.55, "GunMagIn" }, { 0.95, "GunSlide" } } },
		monsoon = { name = "Monsoon", model = "Shotgun", line = "NEAR: 2 hits up close", price = 30000, mag = 4, gap = 0.75, reload = 2.2, range = 60, power = 4, stop = 2.5, near = 22, far = 1, spread = 3, draw = 0.35, kick = 1.1, volume = 0.75, pellets = 4, pump = 0.35, moves = { "ShotgunPump", 0.22, 0.28 }, shot = "GunHeavy", hit = "GunHitHeavy", load = "GunReloadHeavy",
			away = "GunHeavyAway", shell = "GunShellHeavy", drawn = "GunDrawLong", steps = { { 0.45, "GunReloadHeavy" }, { 0.9, "GunReloadHeavy" }, { 1.35, "GunReloadHeavy" }, { 1.8, "GunPump" } } },
		cicada = { name = "Cicada", model = "Smg", stand = "monsoon", line = "FAST: hold and it keeps firing", price = 80000, mag = 24, gap = 0.1, reload = 1.9, range = 110, power = 0.7, stop = 0.5, spread = 2.2, draw = 0.3, kick = 0.22, volume = 0.42, moves = { "SmgBolt", 0.133, 0.07 }, shot = "GunFast", hit = "GunHitFast", load = "GunReloadFast",
			away = "GunFastAway", shell = "GunShell", drawn = "GunDrawLong", tail = "GunFastTail", steps = { { 0.8, "GunMagInFast" }, { 1.4, "GunBoltFast" } } },
		padauk = { name = "Padauk", model = "Rifle", stand = "monsoon", line = "FAR: from one end of the street to the other", price = 220000, mag = 20, gap = 0.2, reload = 2.4, range = 300, power = 1.5, stop = 1, spread = 0.7, draw = 0.5, kick = 0.6, volume = 0.65, moves = { "RifleBolt", 0.227, 0.12 }, shot = "GunFar", hit = "GunHitFar", load = "GunReloadFar",
			away = "GunFarAway", shell = "GunShell", drawn = "GunDrawLong", steps = { { 1, "GunMagInFar" }, { 1.75, "GunBoltFar" } } },

		-- the police's own two (a robber who owns the stun gun from his police days can't take it)
		-- stun gun: two darts on wires. Only somebody on foot: slow x his speed for hold s, then safe from the next one for safe s
		stungun = { name = "Stun gun", model = "StunGun", stand = "kite", line = "POLICE ONLY: stops a runner", price = 5000, police = true, stun = true, mag = 1, gap = 0.5, reload = 6, range = 28, power = 0, stop = 0, draw = 0.2, kick = 0.3, volume = 0.6, slow = 0.2, hold = 2, safe = 6, shot = "StunShot", hit = "StunHit", load = "StunLoad" },
		-- handcuffs (2 Jan 2027, owner: "like jailbreak where u have to hold e on the criminal"): `hold` s of E within `range` of
		-- somebody wanted on foot, then they shut in `time` s. He can run while E is held. keep = the officer stays this close
		cuffs = { name = "Handcuffs", model = "Handcuffs", police = true, cuffs = true, mag = 1, gap = 0.6, reload = 0, range = 10, power = 0, stop = 0, draw = 0, kick = 0, volume = 0.6, hold = 1, time = 0.5, keep = 16,
			-- (1 Jan) a wanted driver whose car stands: pulled out of it first. This close to the car's middle, its speed, s; then the cuffs
			pull = 15, pullUnder = 10, pullTime = 0.2, pullWait = 2.5 },
	} :: { [string]: { [string]: any } },

	-- the aim help: a target this many degrees off the middle still counts (a phone's thumb gets more)
	Cone = { touch = 16, pad = 11, mouse = 4 },
	Slack = 10, -- degrees more on the server (the player's camera is where it was a moment ago)
	Early = 0.18, -- s a shot may be late or early (the network bunches them up): it may catch up that much, no more

	-- players: only a police player and a wanted player can hit each other
	Catch = 0.1, -- a police hit (of the Kite) fills the catch bar by this
	Shake = 0.03, -- ...and this share of the bag falls out
	Shield = 5, -- hits a police player takes...
	Dazed = 6, -- ...then can't catch anybody for this many seconds

	-- somebody who was made slow walks on for a moment (his game hears it late): studs he may still go at his old speed
	Late = 10,
	Walk = 16, -- studs/s (StarterPlayer.CharacterWalkSpeed)

	-- the gun store's counter, in the yard of the criminal base, door to the street (1 Jan 2027; built by tools/guns/GunStore.luau; server/Guns uses the counter's
	-- real place, and puts the old crate here while the store isn't built)
	Store = Vector3.new(38693.5, 37.6, 29693),
	StoreR = 11,
	Locker = JailData.at(-43.5, 4, 88.5), -- the police's: between the lockers and the bench, next to the patrol cars' garage
	LockerR = 9,
	Scare = 110, -- people on the street this close duck and run
}

-- what one hit does to a player that far away, in hits of the Kite
function G.stopAt(gun: { [string]: any }, dist: number): number
	if not gun.near or dist <= gun.near then
		return gun.stop
	end
	return gun.stop + (gun.far - gun.stop) * math.clamp((dist - gun.near) / (gun.range - gun.near), 0, 1)
end

-- how often a shot at a player hits (wide = half his width, dist away): 1 as long as he looks bigger than the gun's spread
function G.chance(gun: { [string]: any }, dist: number, wide: number): number
	local looks = math.deg(math.atan2(wide, math.max(dist, 1)))
	return if gun.spread then math.min(1, (looks / gun.spread) ^ 2) else 1
end

-- the three bars in the shop, 1 to 10
function G.stats(id: string): (number, number, number)
	local g = G.Guns[id]
	local function ten(share: number): number
		return math.clamp(math.floor(10 * math.sqrt(share) + 0.5), 1, 10)
	end
	return ten(g.power / 4), ten(0.1 / g.gap), ten(g.range / 300)
end

-- the store's rack: the police see their stun gun too
function G.shop(police: boolean): { string }
	return if police then G.PoliceShop else G.Order
end

return G
