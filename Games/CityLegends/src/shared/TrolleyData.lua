--[[
	TrolleyData (1 Jan 2027): "The last shutter", the robbery of the CB Bank branch in The Central (mall bank; owner: "isnt there
	banks in malls like cb bank in central"). You push a trolley through the building and the steel shutters come down one after
	another behind you, like a wave. Every block of money makes the trolley heavier and you slower: how many do you dare?
	Two ways in: FRONT = big trolley, alarm at once, 4 stars. BACK (goods door) = small one, silence until the first block, 3 stars.
	Every number and place of it, read by server/Trolley (decides), client/TrolleyClient + TrolleyRoom (draw), the map tool
	tools/yangon/CentralBank33.luau (builds the room from Solid) and tools/market/money_holes/t18_trolley.lua.
	(1 Jan, second version) the three middle rooms are watched: a camera's red circle goes up and down one corridor, a red line on the
	floor blinks across the other. By the goods door it stays silent as long as nothing red touches you (QuietMost at most): then out
	with the money before anybody knows. After the alarm a touch costs the two blocks on top.
	D.plan(seed) gives everybody the same round: which end closes first, which opening of each wall is free, where the money lies.
	Room numbers: x along the street (+ south), z into the building, y over the floor. Off: Config.Robberies.Trolley.
	Real: the branch and its corner (owner's photo, 20 Nov 2026). Its inside: NO photo exists; the back rooms are our own.
]]

local D = {}

D.Origin = Vector3.new(34999.695, 46, 25095.51)
D.Along = Vector3.new(-0.13904, 0, 0.990287) -- x
D.In = Vector3.new(0.990287, 0, 0.13904) -- z
D.Room = { x0 = -31, x1 = 135, z0 = 9, z1 = 49.5, high = 12.3 }
D.Middle = Vector3.new(52, 0, 29)
D.Pos = D.Origin + D.Along * 52 + D.In * 29 -- for the maps

-- the lines a shutter falls on: 0 = front door, 1..4 = the walls between the five rooms, 5 = goods door
D.Walls = { 10, 41, 72, 103 }
D.Rows = { 17, 41 } -- z of the two openings of every wall: one is free, the other one stays shut
D.Front = { x = -12, z = 9 }
D.Goods = { x = 135, z = 45.5 }
D.Wide, D.GoodsWide, D.High = 9, 7, 9
D.Stand = 3 -- a body's middle over the floor

D.WithCart = 4.4 -- studs a trolley needs...
D.Slide = 1.5 -- ...and a person on his back
D.Fall = 4.5 -- s one shutter takes
-- (1 Jan, owner: "the time to rob those stuffs are too fast": 38 s before, about 90 now: more and smaller blocks, two trips through every room)
D.First, D.Gap, D.Last = 14, 12.5, 5 -- s after the alarm: the first line, from one to the next, the last one waits longer
D.QuietMost = 60 -- s of silence at most
D.SlipStars = 2 -- out with money and nobody saw you: they count the shelves a moment later
D.Lag = 0.6 -- s the server forgives under a shutter

D.Front.cap, D.Front.stars = 42, 4
D.HoldStars = 60 -- seconds the stars have left at least while he is inside
D.Goods.cap, D.Goods.stars = 28, 3
D.PerRoom = 9
D.Pay = { 340, 290, 235, 185, 135 } -- one block, by how soon its room shuts: the best lies where it is most dangerous
D.Red = 1700 -- the red case, in the room that shuts first
D.Spread = 0.05
D.Reach = 4.6 -- studs: walk past it
D.Every = 0.7 -- s from one block to the next
D.Heavy = 0.0135 -- of your speed, each block
D.Light = 0.96 -- the empty trolley
D.Keep = 0.4 -- what you can carry in your hands when you let the trolley go
D.Fastest = 34 -- studs/s: faster is no person
D.Again = 20 -- s shut when nobody took anything

-- what watches the rooms 2, 3 and 4
D.See = 4.2 -- a camera's circle on the floor: half of it
D.Sweep = { 5.2, 6.4 } -- s there and back
D.On, D.Off = 1.5, 1.9 -- s the line on the floor burns, and is dark...
D.Warn = 0.5 -- ...the last bit of it blinks
D.LineHalf, D.LineHigh = 0.7, 1.4 -- without the trolley you can jump over it
D.Cost = 4 -- blocks fall off for a touch after the alarm
D.Calm = 1.8 -- s after a touch nothing touches you
D.Late = { 0.05, 0.22 } -- the server sees you this much later: it only counts if it is a hit at both ends

-- what stands in the rooms: name, x0, x1, z0, z1, how high. The map tool builds them, the test walks round them
D.Solid = {
	{ "Counter", -31, -6, 30, 32.5, 3.6 },
	{ "WriteDesk", -27, -19, 20, 22, 3.3 },
	{ "Files", 18, 33, 24.5, 27, 6.4 },
	{ "Desks", 18, 33, 31, 34, 2.9 },
	{ "Safes", 49, 64, 25, 29, 6.2 },
	{ "CountTable", 49, 64, 32, 34, 3.1 },
	{ "Shelves", 80, 95, 24.5, 27.5, 7 },
	{ "Crates", 82, 93, 30.5, 34, 4.2 },
	{ "Pallets", 111, 118, 25, 33.5, 4.6 },
	{ "Cage", 120, 126, 25, 33.5, 6.6 },
}

-- where a block can lie (nine of eleven to fourteen in every room)
local SPOTS = {
	{ { -26, 14 }, { 1, 12 }, { -22, 26 }, { -1, 31 }, { -26, 47 }, { -14, 47 }, { 2, 47 }, { -18, 37 }, { -10, 25 }, { 3, 22 }, { -7, 41 } },
}
for i = 2, 5 do
	local x = D.Walls[i - 1]
	SPOTS[i] = { { x + 6, 12 }, { x + 16, 12 }, { x + 25, 12 }, { x + 4, 29 }, { x + 26, 29 }, { x + 6, 47 }, { x + 16, 47 }, { x + (if i == 5 then 27 else 25), if i == 5 then 38 else 47 }, { x + 4, 20.5 }, { x + 11, 20.5 }, { x + 21, 20.5 }, { x + 28, 20.5 }, { x + 11, 38.5 }, { x + 21, 38.5 } }
end
D.Spots = SPOTS

function D.world(x: number, y: number, z: number): Vector3
	return D.Origin + D.Along * x + Vector3.new(0, y, 0) + D.In * z
end

function D.own(pos: Vector3): (number, number, number) -- x, z, y
	local dx, dz = pos.X - D.Origin.X, pos.Z - D.Origin.Z
	return dx * D.Along.X + dz * D.Along.Z, dx * D.In.X + dz * D.In.Z, pos.Y - D.Origin.Y
end

function D.inside(x: number, z: number, y: number): boolean
	local r = D.Room
	return x > r.x0 - 1.5 and x < r.x1 + 1.5 and z > r.z0 - 1.5 and z < r.z1 + 1.5 and y > -3 and y < r.high + 2
end

function D.section(x: number): number -- which of the five rooms
	local s = 1
	for _, w in D.Walls do
		if x > w then
			s += 1
		end
	end
	return s
end

---------------------------------------------------------------------
-- one round
---------------------------------------------------------------------
export type Block = { x: number, z: number, room: number, pay: number, red: boolean? }

function D.plan(seed: number): any
	local rng = Random.new(seed)
	local dir = if rng:NextInteger(0, 1) == 0 then -1 else 1 -- 1: the front door shuts first, the way out is the goods door
	local open = {}
	for i = 1, 4 do
		open[i] = D.Rows[rng:NextInteger(1, 2)]
	end
	local blocks: { Block } = {}
	for room = 1, 5 do
		local rank = if dir == 1 then room else 6 - room
		local free = table.clone(SPOTS[room])
		for k = 1, if rank == 1 then D.PerRoom + 1 else D.PerRoom do
			local at = table.remove(free, rng:NextInteger(1, #free)) :: any
			local red = k > D.PerRoom
			local pay = if red then D.Red else D.Pay[rank]
			table.insert(blocks, { x = at[1], z = at[2], room = room, red = red, pay = math.floor(pay * rng:NextNumber(1 - D.Spread, 1 + D.Spread)) })
		end
	end
	-- one corridor of each room has the camera, the other one the line
	local eyes: { Eye } = {}
	for room = 2, 4 do
		local x0, x1 = D.Walls[room - 1], D.Walls[room]
		local camLow = rng:NextInteger(0, 1) == 0
		local z = D.Rows[if camLow then 1 else 2]
		table.insert(eyes, { kind = "cam", room = room, z = z, lo = x0 + 8, hi = x1 - 8, turn = rng:NextNumber(D.Sweep[1], D.Sweep[2]), at = rng:NextNumber(0, 6) })
		table.insert(eyes, { kind = "line", room = room, x = x0 + (if rng:NextInteger(0, 1) == 0 then 11 else 20.5), lo = if camLow then 34.2 else D.Room.z0, hi = if camLow then D.Room.z1 else 24.3, at = rng:NextNumber(0, D.On + D.Off) })
	end
	return { dir = dir, open = open, blocks = blocks, eyes = eyes, close = D.First + 5 * D.Gap + D.Last + D.Fall }
end

export type Eye = { kind: string, room: number, at: number, lo: number, hi: number, x: number?, z: number?, turn: number? }

-- where a camera looks; t = s since the run began
function D.looks(e: any, t: number): number
	local k = ((t + e.at) / e.turn) % 1
	return e.lo + (e.hi - e.lo) * (0.5 - 0.5 * math.cos(k * 2 * math.pi))
end

-- the line on the floor: does it burn, and how long still until it does
function D.burns(e: any, t: number): (boolean, number)
	local k = (t + e.at) % (D.On + D.Off)
	return k < D.On, D.On + D.Off - k
end

-- what touches somebody there: nil, or the eye. feet = how high his feet are over the floor
function D.touch(plan: any, x: number, z: number, feet: number, t: number): any
	for _, e in plan.eyes do
		if e.kind == "cam" then
			if (x - D.looks(e, t)) ^ 2 + (z - e.z) ^ 2 < D.See ^ 2 then
				return e
			end
		elseif math.abs(x - e.x) < D.LineHalf and z > e.lo and z < e.hi and feet < D.LineHigh and D.burns(e, t) then
			return e
		end
	end
	return nil
end

-- when a line begins to fall, s after the alarm
function D.falls(plan: any, line: number): number
	local k = if plan.dir == 1 then line else 5 - line
	return D.First + k * D.Gap + (if k == 5 then D.Last else 0)
end

-- how far it is still open; t = s since the alarm (nil: silence)
function D.gap(plan: any, line: number, t: number?): number
	if not t then
		return D.High
	end
	return D.High * (1 - math.clamp((t - D.falls(plan, line)) / D.Fall, 0, 1))
end

-- the middle of a line's opening, half its width, and whether you go through it along x
function D.gate(plan: any, line: number): (number, number, number, boolean)
	if line == 0 then
		return D.Front.x, D.Front.z, D.Wide / 2, false
	elseif line == 5 then
		return D.Goods.x, D.Goods.z, D.GoodsWide / 2, true
	end
	return D.Walls[line], plan.open[line], D.Wide / 2, true
end

-- the next line between this room and the way out that shuts last
function D.ahead(plan: any, room: number): number
	return if plan.dir == 1 then room else room - 1
end

function D.trapped(plan: any, room: number, t: number?): boolean
	return t ~= nil and D.gap(plan, D.ahead(plan, room), t - D.Lag) < D.Slide
end

-- at a door, from inside: 0 front, 5 goods
function D.atDoor(x: number, z: number): number?
	if z < D.Front.z + 2 and math.abs(x - D.Front.x) < D.Wide / 2 then
		return 0
	elseif x > D.Goods.x - 2.5 and math.abs(z - D.Goods.z) < D.GoodsWide / 2 then
		return 5
	end
	return nil
end

function D.push(n: number): number -- what is left of your speed
	return D.Light - D.Heavy * n
end

return D
