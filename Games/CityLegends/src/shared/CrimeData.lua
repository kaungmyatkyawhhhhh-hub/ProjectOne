--[[
	CrimeData (24 Dec 2026, owner: cops and robbers in Yangon): every number and place of the robbers' and the police
	side. Used by server/Crime.lua, server/Jobs.lua, client/CrimeClient.lua, client/Police.lua and client/Minimap.lua.
	Design: vault "City Legends/2026-12-24 Yangon cops and robbers - release plan.md".
	The bank's and the gems' own numbers stay in Config.Bank / Config.GemShowcase; the chase's in Config.Police.
]]

local v = Vector3.new

return {
	-- a police player catching a wanted player (server/Crime.lua, CATCH_DT steps; Catch = 0..1 on the wanted player)
	Catch = {
		CarRange = 70, -- studs, the wanted player in a car
		FootRange = 22, -- ...on foot
		Height = 14, -- a flyover above or below doesn't count
		CarSeconds = 10, -- to fill while the wanted car moves
		StopSeconds = 4, -- ...while it (nearly) stands
		FootSeconds = 4,
		DrainSeconds = 5, -- empties when no officer is close
		StopSps = 8,
	},
	-- an arrest pays by stars (x the police rank's pay, x2 with Double Pay) + this share of the bag; the same robber
	-- pays an officer the star part again only after SameRobber seconds
	ArrestPay = { 800, 1200, 2000, 3000, 4500 },
	BagShare = 0.25,
	ArrestXp = 30, -- job XP per star
	SameRobber = 180,
	SirenRange = 450, -- a patrol car's lights and siren go on by themselves this close to a wanted player
	OfficerNear = 600, -- a real officer this close: no computer police cars

	-- the patrol car's top speed (mph) by police rank, and its 0-60
	pursuitMph = function(rank: number): number
		return 170 + 10 * math.clamp(rank, 1, 5)
	end,
	PursuitZeroToSixty = 3.8,

	Lockup = {
		At = CFrame.new(34600, -150, 27660), -- the floor's middle, under Kabar Aye Pagoda Road by Myanmar Plaza
		Leash = 70, -- farther from At than this: put back
		Seconds = 60,
		BailFrac = 0.1, -- of the cash you have (it replaced the automatic fine)
		Picks = 3, -- times the back door's lock is picked
		PickSeconds = 2,
		BreakoutStars = 2,
		Green = { 5, 8 }, -- s the lamp stays green (picking is safe)...
		Warn = 1.2, -- ...then blinks...
		Red = 2.5, -- ...then red: picking now starts over
	},

	-- street ATMs: on the pavement of real roads by real places (Studio survey, 24 Dec); face = toward the road
	Atm = {
		Hold = 5,
		Min = 1000,
		Max = 2000, -- x the level bonus, into the same bag as the bank (Config.Bank.MaxLoot)
		Closed = 240, -- s until it can be robbed again
		StarsMax = 3, -- +1 star each up to here
	},
	Atms = {
		{ id = "atm1", name = "Myanmar Plaza", pos = v(34614.1, 40.40, 27660.7), face = v(-0.991, 0, -0.134) },
		{ id = "atm2", name = "Kabar Aye Pagoda Road", pos = v(34634.4, 41.52, 27506.0), face = v(-0.991, 0, -0.133) },
		{ id = "atm3", name = "The Central", pos = v(34871.4, 44.94, 25178.2), face = v(0.989, 0, 0.147) },
		{ id = "atm4", name = "Hledan Centre", pos = v(26854.4, 44.79, 27881.9), face = v(0.043, 0, -0.999) },
		{ id = "atm5", name = "Times City", pos = v(26326.3, 54.39, 31431.1), face = v(-0.555, 0, 0.832) },
		{ id = "atm6", name = "Junction Square", pos = v(27780.2, 70.13, 30700.4), face = v(0.970, 0, -0.244) },
		{ id = "atm7", name = "Dagon Centre", pos = v(29289.0, 41.55, 35340.0), face = v(-0.002, 0, 1.000) },
		{ id = "atm8", name = "Junction City", pos = v(34600.4, 35.29, 43473.1), face = v(0.032, 0, -0.999) },
		{ id = "atm9", name = "Sule Square", pos = v(35992.7, 27.39, 44114.0), face = v(0.999, 0, 0.044) },
		{ id = "atm10", name = "Taw Win Centre", pos = v(30792.3, 52.17, 41383.3), face = v(0.956, 0, -0.292) },
	},
	-- the big two (the workspace attribute Rob_<id> = the server time it can be robbed again)
	Places = {
		{ id = "bank", name = "CB Bank", pos = v(38843.75, 0, 45133.71) },
		{ id = "gems", name = "Gems Museum", pos = v(35247, 0, 18346) },
	},
}
