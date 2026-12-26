--[[
	GunData (26 Dec 2026, owner: "we need to add guns into this game"): every number of the two made-up guns. Used by
	server/Guns.lua (decides every shot), client/GunsClient.lua and tools/market/money_holes/t11_robberies.lua.
	On / off: Config.Guns.On. Why and how: vault "City Legends/2026-12-26 Guns and robberies - the design.md".
	Nobody is hurt: a hit fills a bar or shakes cash out of a bag. No falling, no blood (the age label stays Mild).
]]

local G = {
	Order = { "kite", "monsoon" },
	Guns = {
		-- line = its words on the gun crate's card, icon = its picture (rendered from our own model)
		-- gap = s between two shots, power = what a hit takes off a lock, a glass case, a camera; range in studs
		kite = { name = "Kite", icon = "rbxassetid://78884807702938", line = "Quick, 8 shots", price = 0, mag = 8, gap = 0.3, reload = 1.4, range = 170, power = 1, kick = 0.5, speed = 1.35, volume = 0.5 },
		monsoon = { name = "Monsoon", icon = "rbxassetid://83839369400180", line = "Slow, opens an ATM in 2 shots", price = 30000, mag = 4, gap = 0.9, reload = 2.2, range = 60, power = 4, kick = 1.1, speed = 0.8, volume = 0.75 },
	},

	-- the aim help: a target this many degrees off the middle still counts (a phone's thumb gets more)
	Cone = { touch = 16, pad = 11, mouse = 4 },
	Slack = 10, -- degrees more on the server (the player's camera is where it was a moment ago)
	Early = 0.18, -- s a shot may be late or early (the network bunches them up): it may catch up that much, no more

	-- players: only a police player and a wanted player can hit each other
	Catch = 0.1, -- a police hit fills the catch bar by this
	Shake = 0.03, -- ...and this share of the bag falls out
	Shield = 5, -- hits a police player takes...
	Dazed = 6, -- ...then can't catch anybody for this many seconds

	Yard = Vector3.new(35650, 36.84, 27498), -- the gun crate, beside the drop-off by Myanmar Plaza (server/Guns finds the ground)
	YardR = 14,
	Scare = 110, -- people on the street this close duck and run
}

return G
