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

-- a shift: so many tasks, then the pay slip (server/Work.lua). Bonus = share of what the shift paid; Clean: none went wrong
D.Shift = { cafe = 5, epc = 3, fire = 3, janitor = 2, dealer = 4, valet = 4 } :: { [string]: number }
D.Bonus = { all = 0.06, clean = 0.12 }
D.SlipWait = 9 -- seconds the pay slip is there: then the next shift begins by itself (2 Jan 2027, owner: no START button)
-- the fires and power cuts of the city (server/WorkCalls); no choice to make, they are on the map of the crew (owner, 2 Jan 2027)
D.Call = {
	many = { fire = 5, epc = 4 } :: { [string]: number }, -- going on in the whole city at once
	apart = { fire = 700, epc = 1200 } :: { [string]: number }, -- studs between two of them
	life = 300, -- seconds: nobody comes, it goes out, another one starts
	past = 260, -- driving by this near another one: the line leads there
}

-- the clothes on the worker (server/WorkWear): our own pictures (tools/jobs/work_wear.py), 0 = not uploaded, then plain colours;
-- hat = a thing of ReplicatedStorage.WorkKit, at = its middle over the top of the head
local rgb = Color3.fromRGB
D.Wear = {
	cafe = { shirt = 80702952387235, pants = 98726620764587, top = rgb(34, 92, 66), legs = rgb(44, 44, 50), hat = "Cap", at = v(0, -0.14, -0.19) },
	epc = { shirt = 139737383746338, pants = 93604828902104, top = rgb(238, 104, 34), legs = rgb(52, 62, 82), hat = "HardHat", at = v(0, -0.12, 0) },
	fire = { shirt = 88444501610534, pants = 126141260966530, top = rgb(62, 58, 52), legs = rgb(58, 54, 48), hat = "FireHelmet", at = v(0, -0.16, 0),
		-- (2 Jan 2027) from this rank on: these clothes. 0 = not uploaded yet: the ones of the rank below, at last the line above
		ranks = { [1] = { shirt = 119259398600086, pants = 81298200930213 }, [3] = { shirt = 86139541001746, pants = 93260137901167 }, [5] = { shirt = 125648065063551, pants = 112132703042664 } } },
	-- (2 Jan 2027, after the owner's clip of the Burmese roleplayers) gear = hat, vest, belt and more by rank: server/Outfits
	police = { shirt = 116504710247369, pants = 127445366849472, top = rgb(132, 152, 178), legs = rgb(30, 42, 88), hat = "-", at = v(0, 0, 0), gear = true,
		ranks = { [1] = { shirt = 116504710247369, pants = 127445366849472 }, [3] = { shirt = 119086952891361, pants = 127445366849472 }, [5] = { shirt = 130971948665518, pants = 127445366849472 } } },
	janitor = { shirt = 101670913437667, pants = 136430617353433, top = rgb(92, 168, 172), legs = rgb(40, 78, 90) },
	dealer = { shirt = 117770198151232, pants = 73719933147612, top = rgb(34, 42, 66), legs = rgb(34, 42, 66) },
	valet = { shirt = 77878166351565, pants = 102841225470614, top = rgb(126, 24, 34), legs = rgb(34, 32, 38), hat = "BellCap", at = v(0, 0.16, 0) },
} :: { [string]: any }

-- the shirt and trousers of this rank; W = a row of D.Wear
function D.clothes(W: any, rank: any): any
	if W.ranks and type(rank) == "number" then
		for r = rank, 1, -1 do
			local look = W.ranks[r]
			if look and look.shirt ~= 0 and look.pants ~= 0 then
				return look
			end
		end
	end
	return W
end

-- the cafe of The Central: its places come from WorkSpots.Cafe (tools/jobs/make_spots.py takes them from the room's builder)
local C = Spots.Cafe :: any
local function spot(t: any): Vector3
	return v(t[1], t[2], t[3])
end
D.cafe = {
	Work = spot(C.work), -- behind the counter
	Face = spot(C.look), -- looked at from there
	Bench = spot(C.bench), -- the middle of the free piece of worktop, its upper side
	Guest = spot(C.guest), Door = spot(C.door), Out = spot(C.out), -- before the counter; the door; where he comes from
	Ice = spot(C.ice), -- the sack of ice
	Gate = spot(C.gate), Mid = spot(C.mid), -- the bar is a ring: the way in, and its middle
	Close = 3.7, Reach = 5, -- studs from `Work`: for his hands, and for the server
	Serve = 5, -- studs from a table
	Tables = {} :: { Vector3 },
	Seats = {} :: { Vector3 }, -- where the guest of this table sits (or stands), and how high the seat is
	SeatHigh = {} :: { number },
	Trouble = { mind = 5, ice = 6 }, -- one in so many: he changes his mind; the ice is empty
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
for i, s in C.tables :: { any } do
	D.cafe.Tables[i] = spot(s)
	D.cafe.Seats[i] = v(s[4] or s[1] + 2.6, s[5] or s[2], s[6] or s[3])
	D.cafe.SeatHigh[i] = s[7] or 0
end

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
	Dark = 170, -- studs round the box: no lamp there is lit until the switch is on
	Kick = { one = 3, lo = 14, hi = 130, reach = 8, time = 40, pay = 75 }, -- one in three: a lamp post stays dark, hit it
}

-- Central Fire Station (its front 35925.3, 44576.9): fires we light ourselves, nobody near them
D.fire = {
	Near = { 220, 950 },
	See = 46, -- on foot this near: the fight begins
	Reach = { 4, 42 }, -- studs the jet carries
	Flames = 6,
	Ring = 5.5,
	Tank = 100, Use = 13, Fill = 45, FillAt = 24, -- a second; studs from your own car
	-- (2 Jan 2027, owner: "make it in their itembar with the items and u can use the items when u hold / click them")
	Tools = { -- in Roblox's item bar, in this order
		{ id = "water", name = "Water hose", icon = "rbxassetid://80786839236602" },
		{ id = "powder", name = "Powder extinguisher", icon = "rbxassetid://131740128242883" },
	},
	Out = 0.85, -- of a flame's 1, a second, with the right one
	Feed = 0.55, -- the wrong one makes it grow
	Grow = 0.045,
	Again = 7, -- seconds: a dead one beside a big one comes back
	Burn = 2.6, -- of 100 a second while all burn
	Right = { bin = "water", oil = "powder", cable = "powder" },
	Pay = { base = 200, far = 0.25, saved = 3.6 }, -- saved: for each of 100 not burnt
	Helped = 2.5, -- seconds on the flames for the whole pay (two at one fire)
	Rest = 2,
	Gas = { inTen = 4, heat = 0.035, cool = 0.5, grow = 0.4, burnt = 14 }, -- a gas bottle beside it: hot = a bang, the flames grow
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
	Mop = 26, -- studs of walking in a spill...
	MopStill = 9, -- ...and a second of standing in it counts as this many
	Throw = { far = 17, time = 1.5, half = 0.13 },
	Gum = { hits = 4, gap = 0.28 }, -- taps on the gum itself
	Fresh = { at = 0.45, more = 8 }, -- at this share of the time somebody drops something: a new spill, and seconds for it
	Pay = { each = 42, round = 110, left = 3, clean = 45 }, -- left: for each second left; clean: no throw beside the bin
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
	Drive = { inTen = 5, time = 110, fast = 62, slow = 6, brake = 2.6, home = 34, bump = 16, pay = 170, clean = 60, far = 1500 }, -- "I want to drive it first": studs/s, seconds
}

-- the hotels (owner, 1 Jan: "there could be a job in melia hotel and sedona hotel too"): valet and porter. The real car park of the
-- Melia is under the house and not built: its bays here are beside its own drive (measured: build/swarm33/jobs/hotel). y = ground
D.valet = {
	Hotels = {
		{
			id = "melia", name = "MELIÁ YANGON", porch = CFrame.lookAt(v(34733, 42.7, 27769.5), v(34751, 42.7, 27760.9)), guest = v(34739.5, 43.4, 27778.6), door = v(34749.3, 43.4, 27788.4),
			bays = { { v(34743, 40.1, 27995), 6 }, { v(34760, 40.1, 27996), 174 }, { v(34777, 40.1, 27995), 162 }, { v(34794, 40.1, 27992), 162 } },
		},
		{
			id = "sedona", name = "SEDONA YANGON", porch = CFrame.lookAt(v(34825, 47, 26887), v(34825, 47, 26847)), guest = v(34836, 46.6, 26896), door = v(34870, 50, 26887),
			bays = { { v(34773.1, 50.4, 26541.3), 7 }, { v(34770.3, 50.2, 26564.4), 7 }, { v(34769.3, 50.2, 26572.1), 7 }, { v(34767.4, 50.1, 26587.5), 7 } },
		},
	} :: { any },
	Order = { "in", "bag", "out", "bag" }, -- round and round: park one, bags, bring one back, bags (the next car then comes out of his sight)
	Far = 430, -- studs from the porch: the car is gone and the shift is over
	Time = 150, -- seconds for a car, then the guest takes it back
	In = 5.5, Straight = 0.9, -- how well it stands in the bay
	Speed = 24, -- studs/s a careful driver makes here (the clock he is measured by)
	Bump = 16, -- studs/s lost in a fifth of a second
	Run = 21, -- behind the trolley: faster than this and the bags fall
	Pay = { base = 110, quick = 95, clean = 90, bump = 50, dear = 50, bag = 110, dry = 60 }, -- dear: for every ten times the price over 20,000; dry: no bag fell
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
