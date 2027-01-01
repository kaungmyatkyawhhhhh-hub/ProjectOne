--[[
	SedonaData (30 Dec 2026, owner: "how about like a something to get money from sedona. like jailbreak", then "no free car",
	"as interesting and exciting as jailbreak"): the Sedona Drop, a robbery you do with your whole body, on a rope outside the
	hotel. Numbers and rules, read by server/SedonaDrop.lua, client/SedonaClient.lua and tools/market/money_holes/t13_sedona.lua.
	  up      a motor winch pulls you up the front of the hotel
	  quiet   move along the wall, take what glitters. Rooms go on and off: a lamp flickers first (Warn), then the room is lit;
	          in front of a lit room = seen = alarm. A kick off the wall carries you round outside the light
	  chase   the alarm (you were seen, took the star of the house, or the time was up): the floors light up from the top down,
	          every moment in that light costs a part of the bag
	  down    feet on the ground: the drop is over, drive the bag away
	The wall is the front of tools/yangon/city/sedona_wing30.py: 12 windows wide, 10 floors. Which room is lit comes from the
	seed and the server's clock alone (D.room), so the player sees exactly what the server judges.
	Why and how: vault "City Legends/2026-12-30 The Sedona Drop - the design.md".
]]

local D = {
	-- the wall: from Corner along Along, Out = away from it (studs)
	Corner = Vector3.new(34879.875, 0, 26810.625),
	Along = Vector3.new(-0.0940128, 0, 0.9955710),
	Out = Vector3.new(-0.9955710, 0, -0.0940128),
	Length = 155.564,
	Bays = 12,
	Rows = 10,
	Base = 71, -- y of the lowest room floor
	Floor = 9.9,
	Sill = 4.6, -- floor to the glass
	Pier = 2.5, -- width of the wall between two windows
	Way = { At = 78, Wide = 27, High = 92, Low = 72 }, -- the roof over the walk to the door: its middle along the wall, half its width; between High and Low the rope slides round it
	Top = 163, -- the body's highest y
	Eaves = 189, -- where the rope hangs from

	-- where the rope hangs down (from the corner), and the prompt
	Foot = 30,
	Ground = 46.8,
	Stand = 3, -- the body's middle above the ground

	-- how you move (studs, seconds)
	Near = 3.7, -- the body in front of the wall
	Side = 18,
	Down = 19,
	Up = 14,
	KickOut = 8.5, -- a kick off the wall: this far out...
	KickTime = 0.95,
	KickSide = 29, -- ...with this much speed along the wall
	KickDown = 7,
	KickGap = 0.25,
	Winch = 5.5, -- s up

	-- the rooms: about Busy of them go on and off for ever, each at its own pace
	Busy = 0.5,
	Warn = 1.1, -- s the lamp flickers before the room is lit
	Lit = 2.3,
	Dark = { 2.6, 5.4 },
	See = 6, -- further out than this nobody sees you
	SeeTime = 0.3, -- s in the light until you are seen
	Lag = 0.12, -- s the server sees you later than you are there

	Quiet = 125, -- s until the alarm goes by itself
	ChaseWait = 1.6, -- s from the alarm to the first floor
	ChaseFloor = 1.25, -- s a floor
	ChaseEvery = 0.5, -- each so many s in that light...
	ChaseShare = 0.06, -- ...this share of the bag falls out (never under RobData.Floor)
	Most = 50, -- s after the alarm the winch lets you down by itself

	-- what there is to take
	Small = 17, -- (1 Jan, owner: too fast: 8 bigger ones before)
	SmallPay = { 150, 200 },
	StarPay = 1800, -- the star of the house: on one of the two highest floors
	Reach = 4.6,
	StarHold = 1.3, -- s in front of the star until it is his (it wakes the hotel: never by just passing it)
	Stars = 2,
	Closed = 300, -- s until it can be robbed again
	Again = 15, -- ...for somebody who came down with nothing
	Fastest = 48, -- studs/s: faster than this between two things = not a person

	-- rooms where the light burns all night (lit in the building's own picture): bay + row * 12, from 0
	Always = {},
}
for _, s in { "7,0", "11,0", "5,1", "6,1", "0,2", "11,2", "3,3", "6,3", "0,4", "1,4", "2,4", "8,4", "0,5", "5,6", "10,6", "1,7", "11,7", "2,8", "3,8", "8,8", "0,9", "4,9", "9,9", "11,9" } do
	local b, r = string.match(s, "(%d+),(%d+)")
	D.Always[(tonumber(b) :: number) + (tonumber(r) :: number) * 12] = true
end
D.Bay = D.Length / D.Bays

function D.at(u: number, y: number, d: number): Vector3
	local p = D.Corner + D.Along * u + D.Out * d
	return Vector3.new(p.X, y, p.Z)
end

-- a place in the world -> along the wall, height, distance from it
function D.wall(p: Vector3): (number, number, number)
	local x, z = p.X - D.Corner.X, p.Z - D.Corner.Z
	return x * D.Along.X + z * D.Along.Z, p.Y, x * D.Out.X + z * D.Out.Z
end

-- which room's window the body is in front of (nil: between two, or lower)
function D.before(u: number, y: number): number?
	local bay, row = math.floor(u / D.Bay), math.floor((y - D.Base) / D.Floor)
	if bay < 0 or bay >= D.Bays or row < 0 or row >= D.Rows then
		return nil
	end
	local x, h = u - bay * D.Bay, y - D.Base - row * D.Floor
	if x < D.Pier / 2 or x > D.Bay - D.Pier / 2 or h < D.Sill - 1.6 then
		return nil
	end
	return bay + row * D.Bays
end

-- the evening's plan: when each room goes on, and where the things lie. rng = Random.new(seed)
export type Plan = { rooms: { [number]: { at: number, dark: number } }, things: { { u: number, y: number, room: number, star: boolean? } } }
function D.plan(seed: number): Plan
	local rng = Random.new(seed)
	local plan: Plan = { rooms = {}, things = {} }
	for i = 0, D.Bays * D.Rows - 1 do
		local busy, dark, at = rng:NextNumber() < D.Busy, rng:NextNumber(D.Dark[1], D.Dark[2]), rng:NextNumber(0, 9)
		if busy and not D.Always[i] then
			plan.rooms[i] = { at = at, dark = dark }
		end
	end
	local used: { [number]: boolean } = {} -- (one thing a room, and nothing right beside the star: you would wake the hotel by mistake)
	local function put(row: number, last: number?, star: boolean?): number
		local bay = 0
		for _ = 1, 120 do
			bay = rng:NextInteger(0, D.Bays - 1)
			-- (never in a room that is always lit, never straight below the one before; the star not where the winch stops)
			local i = bay + row * D.Bays
			if not D.Always[i] and not used[i] and (if last then math.abs(bay - last) >= 2 else math.abs(bay - 5.5) > 2) then
				break
			end
		end
		used[bay + row * D.Bays] = true
		if star then
			for k = -1, 1 do
				used[bay + k + row * D.Bays], used[bay + k + (row - 1) * D.Bays] = true, true
			end
		end
		table.insert(plan.things, { u = (bay + 0.5) * D.Bay, y = D.Base + row * D.Floor + 5.2, room = bay + row * D.Bays, star = star })
		return bay
	end
	local last: number? = put(rng:NextInteger(D.Rows - 2, D.Rows - 1), nil, true)
	for k = 1, D.Small do
		last = put(D.Rows - 2 - math.floor((k - 1) * (D.Rows - 2) / D.Small), last)
	end
	return plan
end

-- "dark", "warn" or "lit"; and how long it has been so. t = s since the plan began
function D.room(plan: Plan, i: number, t: number): (string, number)
	if D.Always[i] then
		return "lit", t
	end
	local r = plan.rooms[i]
	if not r or t < 0 then
		return "dark", 0
	end
	local x = (t + r.at) % (r.dark + D.Warn + D.Lit)
	if x < r.dark then
		return "dark", x
	elseif x < r.dark + D.Warn then
		return "warn", x - r.dark
	end
	return "lit", x - r.dark - D.Warn
end

-- the chase: down to which height the hotel is awake, s after the alarm
function D.awake(s: number): number
	return D.Base + D.Rows * D.Floor - math.floor(math.max(0, s - D.ChaseWait) / D.ChaseFloor + (if s >= D.ChaseWait then 1 else 0)) * D.Floor
end

return D
