--[[
	RobData (26 Dec 2026): the numbers of the robberies (the hand games: shared/HandData): the shutter, what a crash and a slow
	getaway cost, the streak, the cash truck. Used by server/Rob.lua, server/CashTruck.lua, Crime, Bank, GemShowcase,
	client/RobClient.lua and tools/market/money_holes/t11_robberies.lua. On / off: Config.Robberies.
	Why and how: vault "City Legends/2026-12-26 Guns and robberies - the design.md".
]]

local CarJobData = require(script.Parent:WaitForChild("CarJobData"))

local D = {
	Narrower = 0.94, -- each case you empty makes the next one's line this much narrower and wilder...
	Narrowest = 0.6, -- ...down to this

	LoudPay = 0.75, -- an ATM broken open with noise pays this much of it
	AtmShots = 8, -- power it takes to break one (GunData: the Kite 8 shots, the Monsoon 2)
	CaseShots = 2,

	-- the shutter: s until it is down, quiet and loud. Still inside = the bag is gone
	Shutter = {
		bank = { quiet = 75, loud = 50, miss = 3 },
		gems = { loud = 45, miss = 3 },
	},
	LockMost = 90, -- s for one step, however busy he looks
	LockTime = 20, -- s without a movement: the hand game is let go (it stays shut for everybody else meanwhile)
	Quiet = 25, -- s after the last noise a place that nobody opened is quiet again
	Shut = 60, -- s the vault stays shut when somebody made a noise there and gave up
	CameraShots = 1,
	CameraTime = 5, -- each camera shot in the bank: this many s more
	ShutterOpen = 8, -- s it stays down

	-- the way back
	Hit = 0.05, -- a crash: this share of the whole bag falls out...
	HitGap = 2, -- ...once in this many s
	HitDrop = CarJobData.HitDrop,
	Floor = 0.4, -- the bag never goes under this share of what was in it
	Sps = 105, -- a loud robbery: time to drive to the nearest drop-off at this speed (studs/s)...
	Grace = 14, -- ...and this many s, then the bag loses...
	Melt = 0.01, -- ...this share a second

	-- one after the other without being caught
	Streak = { 1, 1.1, 1.2, 1.3, 1.4, 1.5 },
	StreakTime = 360, -- s to bring in the next bag
	Hour = 180000, -- robbed money paid out in full in an hour, then a tenth (no honest hour gets there: t11_robberies)

	-- (Config.Robberies.Jump) NEXT on the pay card: where the car comes out, a lane 144 studs before the door, and the way it
	-- looks. Only robberies with a drop-off under half a minute away: the way back is the only drive
	JumpTime = 20, -- s after the pay
	JumpFar = 1500, -- studs: nearer than this you drive there yourself
	JumpCop = 1500, -- a police player this close to you or to the place: you drive too
	Jump = {
		bank = { Vector3.new(38976.46, 17.32, 45225.34), Vector3.new(-0.999, 0, -0.038) },
		atm1 = { Vector3.new(34585.5, 39.71, 27798.08), Vector3.new(0.132, 0, -0.991) },
		atm2 = { Vector3.new(34594.39, 39.91, 27653.99), Vector3.new(0.13, 0, -0.991) },
		atm3 = { Vector3.new(34901.8, 45.17, 25037.24), Vector3.new(-0.142, 0, 0.99) },
	},

	Truck = {
		First = 150, -- s after the server starts
		Every = 480, -- s from one start to the next
		Warn = 30, -- s it stands still before it goes, so that you can get there
		-- (1 Jan 2027, owner: "literally impossible to rob": it drove 98 km/h all the time) studs/s: on its way 65 km/h, with a cable on
		-- it 85, with its doors open 50. Every car of the game does that; set with build/swarm35/crimefix/test/sim_truck.py
		Sps = 52,
		Run = 68,
		Open = 40,
		Turn = 12, -- studs/s it changes its speed by in a second
		Stay = 45, -- s it stands at the end of its way while a robber is at it
		-- on Kabar Aye Pagoda Road, past Myanmar Plaza: lane (counted from the middle of the road) and points of it
		Road = "Kabar Aye Pagoda Road",
		Routes = {
			{ way = -1, lane = 2, from = 190, to = 580 },
			{ way = 1, lane = 2, from = 250, to = 640 },
		},
		Shots = 40, -- power until the back doors open
		-- its lock slides along the doors: line your car up behind it and every shot counts three times
		Spots = { -1, 1, 0, 1, -1, 0, -1, 0, 1 }, -- left, right, middle...
		SpotTime = 4, -- s in each place
		SpotOff = 3, -- studs from the middle of the van
		SpotHalf = 3, -- your car's middle may be this far beside it
		SpotPower = 3,
		Range = 100, -- shots count from this close, behind it
		-- (1 Jan 2027) without a gun: a cable from your car to its back doors. Behind the truck it pulls them open in Seconds, in the lane of
		-- light Light times as fast: skill is time, not yes or no. Beside it (more than Side) or too far back it only hangs
		-- studs: to throw it, close enough to pull, too long: after Slack s of that it tears
		Hook = { Near = 46, Close = 62, Hold = 80, Slack = 1.5, Side = 7, Seconds = 38, Light = 2 },
		Mend = 60, -- s without a hit: the doors get their strength back
		Bags = 14, -- (1 Jan: were 8 bigger ones in 14 s)
		BagEvery = 2, -- s between two bags on the road
		BagLife = 30,
		BagR = 11,
		Near = 420, -- bags fall only while somebody who shot is this close
		Min = 460,
		Max = 740,
		Stars = 3,
		Id = "hiace",
	},
}

return D
