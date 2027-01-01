--!strict
--[[
	WorkData (1 Jan 2027, owner: "it should be like southwest florida jobs ... add EPC, the electrician job, firefighters, janitor
	and car dealer"): the hands-on jobs, kind "work": numbers and places. The server decides (server/Work*.lua), the player's game
	shows (client/Work*.lua). Ranks, paychecks and names stand in Config.Jobs; this has what is done with the hands.
	One job off = its line in Config.Jobs.Live; all five off = On here.
	Studs (3 = 1 m), seconds, dollars at rank 1 before Double Pay and 2x Cash.
]]
local Spots = require(script.Parent:WaitForChild("WorkSpots"))

local function v(x: number, y: number, z: number): Vector3
	return Vector3.new(x, y, z)
end

local D = {
	On = true,
	Hour = 100000, -- all five together: in full up to this in an hour, then a tenth (shared/HourCap)
	Late = 0.6, -- a tap may reach the server this much later than it was made
	Early = 0.12,
}

-- The Central, the round glass corner: a counter at the end of the terrace, the real tables (build/swarm33/jobs/central_spots.json)
D.cafe = {
	Counter = CFrame.lookAt(v(34948.2, 45.35, 25424.2), v(34948.2, 45.35, 25424.2) + v(-0.99, 0, -0.11)), -- (looks to the guests, the street)
	Work = v(34951.6, 45.35, 25424.6), -- behind it
	Guest = v(34944, 45.35, 25423.7),
	Reach = 9, -- studs from `Work`
	Serve = 7.5, -- studs from a table
	Tables = {
		v(34942.9, 45.35, 25434.6), v(34942.4, 45.35, 25439.8), v(34941.8, 45.35, 25444.9), v(34941.3, 45.35, 25450.1), v(34940.7, 45.35, 25455.3),
		v(34940.2, 45.35, 25460.4), v(34963, 45.56, 25493), v(34973, 45.6, 25495), v(34984, 45.48, 25489),
	},
	Parts = { "tea", "coffee", "milk", "ice", "lime", "cake" },
	Menu = { -- in the order of the glass
		{ id = "milktea", parts = { "tea", "milk" } },
		{ id = "icetea", parts = { "tea", "milk", "ice" } },
		{ id = "latte", parts = { "ice", "milk", "coffee" } },
		{ id = "limetea", parts = { "ice", "lime", "tea" } },
		{ id = "coffeecake", parts = { "coffee", "milk", "cake" } },
		{ id = "teacake", parts = { "tea", "milk", "ice", "cake" } },
		{ id = "blackice", parts = { "ice", "coffee" } },
		{ id = "limeade", parts = { "ice", "lime" } },
	},
	Pour = { time = 1.7, faster = 0.1, least = 1.1, best = 0.05, good = 0.13, gap = 0.4 }, -- faster: for every glass in a row
	Pay = { base = 24, part = 9, best = 25, tip = 32, far = 0.45, row = 0.1, rowMost = 5 },
	Rest = 1.5, -- until the next guest
}

-- EPC, Yangon's power company man: grey boxes on the pavement
D.epc = {
	Near = { 220, 900 },
	Reach = 10,
	Fuses = 6,
	Wires = 4,
	BangWait = 3,
	WrongWait = 1.5,
	On = { time = 1.5, half = 0.11 }, -- the needle, from side to side and back
	Pay = { base = 150, far = 0.2, fuse = 110, wires = 130, clean = 80, quick = 90 },
	Quick = 22, -- seconds at the box
	Rest = 2,
}

-- Central Fire Station (its front 35925.3, 44576.9): fires we light ourselves, nobody near them
D.fire = {
	Near = { 220, 950 },
	See = 46, -- on foot this near: the fight begins
	Reach = { 4, 42 }, -- studs the jet carries
	Flames = 6,
	Ring = 5.5,
	Tank = 100, Use = 13, Fill = 45, FillAt = 24, -- a second; studs from your own car
	Out = 0.85, -- of a flame's 1, a second, with the right one
	Feed = 0.55, -- the wrong one makes it grow
	Grow = 0.045,
	Again = 7, -- seconds: a dead one beside a big one comes back
	Burn = 2.6, -- of 100 a second while all burn
	Right = { bin = "water", oil = "powder", cable = "powder" },
	Pay = { base = 200, far = 0.25, saved = 3.6 }, -- saved: for each of 100 not burnt
	Rest = 2,
}

-- the janitor: Myanmar Plaza, ground floor
D.janitor = {
	Name = "MYANMAR PLAZA",
	Base = CFrame.lookAt(v(34800, 46.4, 27290), v(34800, 46.4, 27333)),
	Spots = {
		v(34864.8, 43.41, 27318), v(34851.1, 43.41, 27291.8), v(34827.4, 43.41, 27276.7), v(34800, 43.41, 27276.7), v(34776.3, 43.41, 27291.8), v(34762.6, 43.41, 27318),
		v(34762.6, 43.41, 27348.3), v(34776.3, 43.41, 27374.6), v(34800, 43.41, 27389.7), v(34827.4, 43.41, 27389.7), v(34851.1, 43.41, 27374.6), v(34864.8, 43.41, 27348.3),
	},
	Bins = { 2, 5, 8, 11 }, -- beside these spots
	Each = { spill = 3, litter = 3, gum = 2 },
	Time = 90,
	Reach = 5.5,
	Mop = 26, -- studs of walking in a spill
	Throw = { far = 17, time = 1.5, half = 0.13 },
	Gum = { hits = 3, time = 1.1, half = 0.15 },
	Pay = { each = 48, round = 130, left = 3, clean = 60 }, -- left: for each second left; clean: no throw beside the bin
	Rest = 4,
}

-- the car dealer: TTAS, or any showroom you walk into
D.dealer = {
	Room = "sr_ttas",
	Reach = 14, -- studs from the middle of a car
	Low = 3, -- a weak phone shows this many cars (client/ShowroomCars)
	Wrong = 3, -- wrong cars and he goes
	Patience = { 1, 2, 2, 3, 3, 4, 5 }, -- how often he lets you ask for more (hidden)
	Pay = { base = 110, push = { 40, 50, 60, 80, 105 }, quick = 55, walked = 35 },
	Quick = 14, -- seconds to the right car
	Rest = 1.5,
}

D.Boxes = {} :: { { pos: Vector3, yaw: number } }
for _, s in Spots.Boxes do
	table.insert(D.Boxes, { pos = v(s[1], s[2], s[3]), yaw = s[4] })
end
D.Fires = {} :: { { pos: Vector3, kind: string } }
for _, s in Spots.Fires :: { any } do
	table.insert(D.Fires, { pos = v(s[1], s[2], s[3]), kind = s[4] })
end

return D
