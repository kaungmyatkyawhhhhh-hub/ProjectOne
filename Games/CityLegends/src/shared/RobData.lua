--[[
	RobData (26 Dec 2026): the numbers of the robberies: taps at the right moment, the shutter, what a crash and a slow
	getaway cost, the streak, the cash truck. Used by server/Rob.lua, server/CashTruck.lua, Crime, Bank, GemShowcase,
	client/RobClient.lua and tools/market/money_holes/t11_robberies.lua. On / off: Config.Robberies.
	Why and how: vault "City Legends/2026-12-26 Guns and robberies - the design.md".
]]

local CarJobData = require(script.Parent:WaitForChild("CarJobData"))

local D = {
	mark = CarJobData.mark, -- (where the marker is on the bar: the same as the car jobs')
	Slack = CarJobData.Slack,

	-- the taps: sweep = s from one end of the bar to the other, half = half the green part, one per tap
	Locks = {
		atm = { sweep = { 1.25, 1.1, 0.95 }, half = { 0.125, 0.105, 0.09 }, leash = 12 },
		vault = { sweep = { 1.2, 1.1, 1.0, 0.9 }, half = { 0.12, 0.105, 0.095, 0.085 }, leash = 16 },
		cart = { sweep = { 1.0, 0.9, 0.8 }, half = { 0.13, 0.12, 0.11 }, leash = 12 }, -- (every good tap is a handful)
		case = { sweep = { 1.1, 0.95 }, half = { 0.12, 0.1 }, leash = 11 },
		dome = { sweep = { 1.1, 1.0, 0.9, 0.8 }, half = { 0.11, 0.1, 0.09, 0.08 }, leash = 13 },
	},
	Narrower = 0.94, -- each case you empty makes the next one's green part this much smaller...
	Narrowest = 0.6, -- ...down to this

	LoudPay = 0.75, -- an ATM broken open with noise pays this much of it
	AtmShots = 8, -- power it takes to break one (GunData: the Kite 8 shots, the Monsoon 2)
	CaseShots = 2,

	-- the shutter: s until it is down, quiet and loud. Still inside = the bag is gone
	Shutter = {
		bank = { quiet = 75, loud = 50, miss = 3 },
		gems = { loud = 45, miss = 3 },
	},
	LockTime = 20, -- s without a tap: the lock is let go (it stays shut for everybody else meanwhile)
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

	Truck = {
		First = 150, -- s after the server starts
		Every = 480, -- s from one start to the next
		Warn = 20, -- s it stands still before it goes, so that you can get there
		Sps = 78, -- studs/s (95 km/h)
		-- on Kabar Aye Pagoda Road, past Myanmar Plaza: lane (counted from the middle of the road) and points of it
		Road = "Kabar Aye Pagoda Road",
		Routes = {
			{ way = -1, lane = 2, from = 190, to = 580 },
			{ way = 1, lane = 2, from = 250, to = 640 },
		},
		Shots = 20, -- power until the back doors open
		Range = 100, -- shots count from this close, behind it
		Mend = 12, -- s without a hit: the doors get their strength back
		Bags = 8,
		BagEvery = 1.8, -- s between two bags on the road
		BagLife = 30,
		BagR = 11,
		Near = 420, -- bags fall only while somebody who shot is this close
		Min = 800,
		Max = 1300,
		Stars = 3,
		Id = "hiace",
	},
}

return D
