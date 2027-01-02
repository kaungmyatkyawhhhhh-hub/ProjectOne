--[[
	CrimeData (24 Dec 2026, owner: cops and robbers in Yangon): every number and place of the robbers' and the police
	side. Used by server/Crime.lua, server/Jobs.lua, client/CrimeClient.lua, client/Police.lua and client/Minimap.lua.
	Design: vault "City Legends/2026-12-24 Yangon cops and robbers - release plan.md".
	The bank's and the gems' own numbers stay in Config.Bank / Config.GemShowcase; the chase's in Config.Police.
]]

local Config = require(script.Parent:WaitForChild("Config"))

local v = Vector3.new

local D = {
	-- (2 Jan 2027, owner: "dont make it arrest when u go near, make it like jailbreak where u have to hold e on the criminal"):
	-- the arrest itself is the handcuffs (server/Guns). Close behind a wanted car the bar fills (Catch = 0..1 on the wanted
	-- player): full = his engine dies for Stall seconds, time to get out and hold E
	Catch = {
		CarRange = 70, -- studs, the wanted player in a car
		FootRange = 22, -- ...on foot: who shares an arrest
		Height = 14, -- a flyover above or below doesn't count
		CarSeconds = 10, -- to fill
		Stall = 7, -- seconds
		DrainSeconds = 5, -- empties when no officer is close
	},
	-- an arrest pays by stars (x the police rank's pay, x2 with Double Pay) + this share of the bag; the same robber
	-- pays an officer the star part again only after SameRobber seconds
	ArrestPay = { 800, 1200, 2000, 3000, 4500 },
	BagShare = 0.25,
	ArrestXp = 30, -- job XP per star
	SameRobber = 180,
	SirenRange = 450, -- a patrol car's lights and siren go on by themselves this close to a wanted player

	-- the patrol car's top speed (mph) by police rank, and its 0-60
	pursuitMph = function(rank: number): number
		return 170 + 10 * math.clamp(rank, 1, 5)
	end,
	PursuitZeroToSixty = 3.8,

	-- street ATMs: on the pavement of real roads by real places (Studio survey, 24 Dec); face = toward the road; kind = its look (server/Crime)
	Atm = {
		Hold = 5,
		Min = 1000,
		Max = 2000, -- x the level bonus, straight into his cash (1 Jan 2027: no bag, no drop-off), within the robbers' hour (RobData.Hour)
		Xp = 200,
		Closed = 240, -- s until it can be robbed again
		StarsMax = 3, -- +1 star each up to here
	},
	Atms = {
		{ id = "atm1", name = "Myanmar Plaza", kind = "K", pos = v(34614.1, 40.40, 27660.7), face = v(-0.991, 0, -0.134) },
		{ id = "atm2", name = "Kabar Aye Pagoda Road", kind = "B", pos = v(34634.4, 41.52, 27506.0), face = v(-0.991, 0, -0.133) },
		{ id = "atm3", name = "The Central", kind = "C", pos = v(34871.4, 44.94, 25178.2), face = v(0.989, 0, 0.147) },
		{ id = "atm4", name = "Hledan Centre", kind = "K", pos = v(26854.4, 44.79, 27881.9), face = v(0.043, 0, -0.999) },
		{ id = "atm5", name = "Times City", kind = "B", pos = v(26342, 54.39, 31409), face = v(-0.555, 0, 0.832) },
		{ id = "atm6", name = "Junction Square", kind = "C", pos = v(27780.2, 70.13, 30700.4), face = v(0.970, 0, -0.244) },
		{ id = "atm7", name = "Dagon Centre", kind = "K", pos = v(29289.0, 41.55, 35340.0), face = v(-0.002, 0, 1.000) },
		{ id = "atm8", name = "Junction City", kind = "K", pos = v(34600.4, 35.29, 43473.1), face = v(0.032, 0, -0.999) },
		{ id = "atm9", name = "Sule Square", kind = "C", pos = v(35992.7, 27.39, 44114.0), face = v(0.999, 0, 0.044) },
		{ id = "atm10", name = "Taw Win Centre", kind = "B", pos = v(30792.3, 52.17, 41383.3), face = v(0.956, 0, -0.292) },
	},
	-- the big two (the workspace attribute Rob_<id> = the server time it can be robbed again)
	Places = {
		{ id = "bank", name = "CB Bank", pos = v(38843.75, 0, 45133.71) },
		{ id = "gems", name = "Gems Museum", pos = v(35247, 0, 18346) },
		{ id = "sedona", name = "Sedona Hotel", pos = v(34873.4, 0, 26840.1) },
	},
}
-- (1 Jan 2027) "The last shutter" (server/Trolley): only where it is on
if Config.Robberies and Config.Robberies.Trolley then
	table.insert(D.Places, { id = "central", name = "CB Bank, The Central", pos = v(35021, 0, 25151) })
end

return D
