--[[
	PrisonData (27 Dec 2026, owner: "the jail looks so small, it should be like jailbreak ... the prisoners can escape"): the big
	prison behind the City Police station: every number and every clock, for server/Jail.lua (the judge) and client/JailClient.lua
	+ PrisonBits.lua (what you see). Same names as shared/JailData.lua, which it takes the place of while Config.BigPrison is
	true. The plan: tools/prison_kit/plan.py (tools/prison_kit/test_prison.py compares every number with it), design: vault
	"City Legends/2026-12-27 The big prison and the start of the round.md".
	Places are in the station's own frame (JailData.Frame): X along the road (+ = left seen from the road), Y 0 = the forecourt, Z
	into the plot. Everything that moves runs on the server's clock; no computer guards. Four ways out: drain, cable, truck, gate.
	Three things a player does are for everybody, each one server time in a workspace attribute:
	  PrisonDark   the fuses are out: DARK s without lamps and cameras, every gate stands open
	  PrisonGrate  the drain's lid is up, it falls back after Grate.Stay s
	How hard it is: tools/prison_kit/ways_out.py walks all four ways against these clocks. Change a clock, run it again.
]]

local Old = require(script.Parent:WaitForChild("JailData"))

local v = Vector3.new
local ease, gateAt = Old.ease, Old.gateAt

local J = {
	On = Old.On,
	Frame = Old.Frame,
	Name = "City Prison",
	Seconds = 90,
	StartSeconds = 120, -- the first visit: nobody stays longer than this
	BailFrac = Old.BailFrac,
	BailMost = Old.BailMost,
	BreakoutStars = 1, -- (27 Dec) only when police players are on: they look for him for a minute, then he is a civilian again
	DoorAfter = 3.5, -- s in the cell until its door slides open
	StartDoor = 2, -- ...on the first visit
	DoorAgain = 2, -- ...after you were seen
	SeenSeconds = 0.35, -- in the light this long: back to the cell
	DoorSlide = 4.3,
	Zoom = 16,
	Model = "Prison", -- the map's part of it (tools/prison_kit/PrisonPlace.luau)
	Room = "InsideCells",
	Kits = { "PrisonKit", "JailKit" }, -- the moving pieces (the first one that has the name)
	Build = 480, Lit = 320,
	CellGate = "PrisonDoor", GateSound = "PrisonGate", GateEnd = "PrisonGateEnd", SeenSound = "PrisonSpotted", OutSound = "PrisonBreakout",
	CellTone = { 1, 1 }, GateTone = { 1, 1 },
	EyesNear = 130, -- studs from you: further away a camera stands still (phones)
	at = Old.at,
	ease = ease,
	spot = Old.spot,
	Patrol = Old.Patrol, -- (the police start in the station in front of it, as before)
	Arrive = Old.Arrive,
	Center = Old.at(-265, 8, 211),
}

---------------------------------------------------------------------
-- The cells: the front row on the ground floor of the cell house, their doors slide along the bars
---------------------------------------------------------------------
J.Cells = {}
for i = 1, 8 do
	local x = -405 + 13 * (i - 1) + 7.5 -- (its door is 1 stud beside the cell's middle, so it slides in front of its own bars)
	J.Cells[i] = { stand = v(x, 0.4, 135.5), door = v(x, 0.4, 141.42) }
end
J.CellOrder = { 4, 5, 3, 6, 2, 7, 1, 8 } -- (alone you start in the middle: every way is about as far)
J.DoorTurn, J.DoorWay = 0, v(-1, 0, 0)
function J.standAt(cell: number, n: number): CFrame
	local s = J.Cells[cell].stand
	return J.spot(s.X + (n % 2) * 2.4 * (if n % 4 < 2 then 1 else -1), s.Y + 3.1, s.Z - (n % 3) * 2.4, 0, 1) -- (facing his door)
end

-- your own car waits outside the way you took: the plan's place, then one car length on and back
local function beside(x: number, y: number, z: number, dx: number, dz: number): { CFrame }
	return { J.spot(x, y, z, dx, dz), J.spot(x + 20 * dx, y, z + 20 * dz, dx, dz), J.spot(x + 40 * dx, y, z + 40 * dz, dx, dz) }
end
J.Exits = Old.Exits
J.CarsBy = {
	cable = beside(-476, 0, 176, 0, -1),
	drain = beside(24, -1, 300, 1, 0),
	gate = Old.Exits,
	truck = Old.Exits,
} :: { [string]: { CFrame } }

---------------------------------------------------------------------
-- The blackout and the lid: when somebody did it last
---------------------------------------------------------------------
J.DARK = 15 -- s (somebody who only walks needs 13.5 from the fuses to the road)
local darkAt, lidAt = -1e9, -1e9
local function look()
	darkAt = (workspace:GetAttribute("PrisonDark") :: number?) or -1e9
	lidAt = (workspace:GetAttribute("PrisonGrate") :: number?) or -1e9
end
workspace:GetAttributeChangedSignal("PrisonDark"):Connect(look)
workspace:GetAttributeChangedSignal("PrisonGrate"):Connect(look)
look()

-- the fuse box: three handles beside each other on the power room's wall, knocked down one after the other
J.Fuse = { At = v(-191.4, 4.6, 195), Face = v(-1, 0, 0), Handles = 3, Apart = 1.15, Quickest = 0.12, Reach = 10, Again = 45 }
function J.isDark(t: number): boolean
	return t >= darkAt and t < darkAt + J.DARK
end
function J.darkLeft(t: number): number
	return if t >= darkAt then math.max(0, darkAt + J.DARK - t) else 0
end
-- s until the fuses can be pulled again (their handles are up again then)
function J.fuseLeft(t: number): number
	return math.clamp(darkAt + J.Fuse.Again - t, 0, J.Fuse.Again)
end
local function darkOpen(t: number): number
	return gateAt(t - darkAt, 0.1, 0.7, J.DARK - 0.7, J.DARK)
end

-- the drain's lid: three strong pulls, each while its lamp is green (the last part of every beat of the clock)
J.Grate = { At = v(-126, 0.4, 286), Size = 6, Pulls = 3, Every = 1, Green = 0.5, Quickest = 0.45, Reach = 11, Stay = 14 }
-- how far the beat is, 0..1 (green from 1 - Green on)
function J.beat(t: number): number
	return t % J.Grate.Every / J.Grate.Every
end
function J.pullGood(t: number, slack: number): boolean
	local b = J.beat(t)
	return b >= 1 - J.Grate.Green - slack or b <= slack
end
function J.lidOpen(t: number): number
	return gateAt(t - lidAt, 0, 0.45, J.Grate.Stay, J.Grate.Stay + 0.7)
end

-- the power cable over the west wall: you hang from a handle
J.Cable = {
	From = v(-409, 40.5, 156), To = v(-488, 15, 156), Hang = 5,
	Stand = v(-406, 28.4, 156), Reach = 13,
	Lift = 0.45, -- s until you hang on it
	Seconds = 3.95, -- ...and until you are down
}
-- where the handle is s seconds after you took it
function J.cableAt(s: number): Vector3
	local C = J.Cable
	return C.From:Lerp(C.To, ease((s - C.Lift) / (C.Seconds - C.Lift)))
end

---------------------------------------------------------------------
-- The clocks
---------------------------------------------------------------------
-- the supply truck: stands in the loading yard with open doors, drives out to the road, stops there, backs in again
J.Truck = {
	Every = 22, X = -122, Yard = 168, Road = -17,
	Leave = 9, Drive = 10, Stop = 15.3, Out = 15.8,
	Back = 17.2, Home = 21.4,
	Box = Old.Truck.Box,
	now = {} :: any,
}
function J.truck(t: number): Old.TruckNow
	return Old.truckOf(J.Truck, t)
end
J.truckFrame = function(z: number): CFrame
	return CFrame.new(J.Truck.X, 0, z)
end
function J.inTruck(p: Vector3, z: number, more: number): boolean
	local x, zz, B = p.X - J.Truck.X, p.Z - z, J.Truck.Box
	return x > B.lo.X - more and x < B.hi.X + more and p.Y > B.lo.Y - 1 and p.Y < B.hi.Y + 1 and zz > B.lo.Z - more and zz < B.hi.Z + more
end

-- every gate: on its own clock (every, shift, stay = s it stands open), with the truck (truck = opens a, b, shuts c, d of its
-- round, on the way out and on the way back), and dark = open in the blackout. The water gates go
-- up into their brick housings over the ground
local GATE, SMALL = v(9.2, 9.6, 0.5), 8.6 -- (its box; how far it slides into the wall beside an 8 wide doorway)
J.Gates = {
	{ id = "YardGate", piece = "Gate", at = v(-398.5, 0.4, 171.6), slide = v(-9.3, 0, 0), wall = GATE, every = 7, shift = 0, stay = 3.6, dark = true },
	{ id = "Kitchen1", piece = "Gate", at = v(-214, 0.4, 175), slide = v(0, 0, -SMALL), wall = GATE, turn = 90, every = 8, shift = 0, stay = 4.2, dark = true },
	{ id = "Kitchen2", piece = "Gate", at = v(-182, 0.4, 154), slide = v(0, 0, -SMALL), wall = GATE, turn = 90, every = 8, shift = 2, stay = 4.2, dark = true },
	{ id = "Fence", piece = "FenceGate", at = v(-187.35, 0, 213), slide = v(0, 0, 8.2), wall = v(8, 9, 0.4), turn = 90, dark = true },
	{ id = "MainIn", piece = "MainGate", at = v(-122, 0, 111), slide = v(-22.4, 0, 0), wall = v(22, 13, 0.6), dark = true, truck = { 9, 10.4, 12.4, 13.4, 18.3, 19.3, 20.4, 21.3 } },
	{ id = "MainOut", piece = "MainGate", at = v(-122, 0, 93), slide = v(-22.4, 0, 0), wall = v(22, 13, 0.6), dark = true, truck = { 9.6, 11, 12.8, 13.8, 17.9, 18.9, 20.1, 21 } },
	{ id = "Water1", piece = "WaterGate", at = v(-104, -11, 286), slide = v(0, 7.6, 0), wall = v(9, 8, 0.5), turn = 90, every = 6, shift = 0, stay = 3.2, water = true },
	{ id = "Water2", piece = "WaterGate", at = v(-72, -11, 286), slide = v(0, 7.6, 0), wall = v(9, 8, 0.5), turn = 90, every = 6, shift = 2, stay = 3.2, water = true },
} :: { Old.Gate }
function J.gateOpen(i: number, t: number): number
	local g = J.Gates[i]
	local k = 0
	if g.every then
		k = gateAt((t - g.shift :: number) % g.every, 0, 0.5, g.stay :: number, g.stay :: number + 0.6)
	elseif g.truck then
		local r, w = t % J.Truck.Every, g.truck
		k = math.max(gateAt(r, w[1], w[2], w[3], w[4]), gateAt(r, w[5], w[6], w[7], w[8]))
	end
	return if g.dark then math.max(k, darkOpen(t)) else k
end

-- did somebody go from a to b through a gate (or the lid) that was shut all that time? (the walls are each player's own, so
-- the server looks for itself; half a second of kindness for a slow line)
function J.blocked(a: Vector3, b: Vector3, t: number): boolean
	for i, g in J.Gates do
		local side = g.turn == 90
		local da, db = if side then a.X - g.at.X else a.Z - g.at.Z, if side then b.X - g.at.X else b.Z - g.at.Z
		if (da < 0) ~= (db < 0) then
			local p = a:Lerp(b, da / (da - db))
			local off, up = if side then p.Z - g.at.Z else p.X - g.at.X, p.Y - g.at.Y
			if math.abs(off) < g.wall.X / 2 + 1 and up > 0 and up < g.wall.Y + 1 and math.max(J.gateOpen(i, t - 0.5), J.gateOpen(i, t), J.gateOpen(i, t + 0.4)) < 0.1 then
				return true
			end
		end
	end
	return a.Y > -1 and b.Y <= -1 and J.zone(b) == "tunnel" and math.max(J.lidOpen(t - 0.5), J.lidOpen(t), J.lidOpen(t + 0.4)) < 0.1
end

---------------------------------------------------------------------
-- The search lamps: each circle of light walks a lying eight, always the same way
---------------------------------------------------------------------
local function eight(x: number, z: number, wide: number, deep: number, every: number, shift: number): (number) -> Vector3
	return function(t: number): Vector3
		local a = (t / every + shift) * 2 * math.pi
		return v(x + wide * math.cos(a), 0, z + deep * math.sin(2 * a))
	end
end
-- (heads: at the corner of each tower's cabin that looks at its place)
J.Lamps = {
	{ Head = v(-411.5, 38.5, 303.5), Radius = 11, floor = 0, zone = "yard", at = eight(-346, 236, 52, 30, 17, 0) }, -- the football pitch, from the back left tower
	{ Head = v(-118.5, 38.5, 303.5), Radius = 11, floor = 0, zone = "yard", at = eight(-236, 226, 46, 32, 14, 0.3) }, -- the court, the tree and the washing, from the back right tower
	{ Head = v(-411.5, 38.5, 118.5), Radius = 12, floor = 28.4, zone = "roof", at = eight(-352, 156, 47, 17, 11, 0) }, -- the cell house's roof, from the front left tower
}
-- what hides you in the yard: the rain tree's shade, the five rows of washing (each along Z)
J.Tree = { At = v(-262, 0, 280), Radius = 9 }
J.Rows = { z0 = 250.5, z1 = 299.5, x = { -239.6, -231.8, -224, -216.2, -208.4 }, deep = 2.8 }
local HUT = { -301, -289.2, 127.2, 140 }
local function hidden(p: Vector3): boolean
	local dx, dz = p.X - J.Tree.At.X, p.Z - J.Tree.At.Z
	if dx * dx + dz * dz < J.Tree.Radius * J.Tree.Radius then
		return true
	end
	if p.Z > J.Rows.z0 and p.Z < J.Rows.z1 then
		for _, x in J.Rows.x do
			if math.abs(p.X - x) < J.Rows.deep then
				return true
			end
		end
	end
	return false
end
function J.lampSees(i: number, t: number, p: Vector3, zone: string, less: number): boolean
	local l = J.Lamps[i]
	local up = p.Y - l.floor
	if zone ~= l.zone or up > 11 then
		return false
	end
	local c = l.at(t)
	local dx, dz, r = p.X - c.X, p.Z - c.Z, l.Radius - less
	if dx * dx + dz * dz > r * r then
		return false
	elseif zone == "roof" then
		return not (p.X > HUT[1] and p.X < HUT[2] and p.Z > HUT[3] and p.Z < HUT[4])
	end
	return not hidden(p)
end

---------------------------------------------------------------------
-- The cameras (Old.cam: at, floor, look, mid, swing, every, shift, reach, wide, room)
---------------------------------------------------------------------
local cam = Old.cam
J.CamArm, J.Near = Old.CamArm, Old.Near
J.camAngle, J.camReach, J.camSees = Old.camAngle, Old.camReach, Old.camSees
local HALL = { -413.4, -289, 141.4, 170.6 }
J.Cams = {
	-- (each looks ACROSS the way people walk: its light is a stripe to cross, never a tunnel to walk through)
	cam(v(-306, 10.8, 141.5), 0.4, 90, 90, 36, 8.7, 0, 30, 0.12, HALL), -- the hall between the stair and the canteen
	cam(v(-380, 10.8, 170.5), 0.4, -90, -90, 34, 7.3, 0.4, 30, 0.12, HALL), -- the hall before the yard gate
	cam(v(-289.2, 24.8, 156), 14, 180, 180, 34, 7, 0.2, 32, 0.17, { -331, -289, 141.4, 170.6 }), -- the bridge between the galleries
	cam(v(-240, 11.6, 127.4), 0.4, 90, 90, 38, 9.1, 0.1, 58, 0.12, { -287, -214.8, 126.8, 185.2 }), -- the canteen
	cam(v(-150, 12.4, 231.4), 0, -90, -90, 26, 10.3, 0.25, 84, 0.054, { -181.4, -101.8, 112, 231 }), -- the loading yard, from the laundry's wall
	cam(v(-150, 12.4, 233.4), 0.4, 90, 104, 28, 9.4, 0.6, 62, 0.077, { -185.2, -118.8, 232.8, 295.2 }), -- the laundry (never the corner with the lid)
	cam(v(-206, 10.2, 187.2), 0.4, 90, 84, 30, 6.1, 0.3, 18, 0.3, { -213.2, -190.8, 187, 203.4 }), -- the power room's door (not the fuses)
	cam(v(-146.2, 11.4, 102), 0, 0, 0, 4, 9, 0, 45, 0.36, { -146.4, -100.8, 93, 111 }), -- the gatehouse, from both sides: only the dark gets you past them
	cam(v(-100.8, 11.4, 102), 0, 180, 180, 4, 9, 0.5, 45, 0.36, { -146.4, -100.6, 93, 111 }),
}

-- who sees p at t: "lamp" or "cam" and which one. In the blackout nobody
function J.lit(t: number, p: Vector3, zone: string, less: number): (string?, number)
	if J.isDark(t) then
		return nil, 0
	end
	if zone == "yard" or zone == "roof" then
		for i in J.Lamps do
			if J.lampSees(i, t, p, zone, less) then
				return "lamp", i
			end
		end
		return nil, 0
	elseif zone == "loading" and J.inTruck(p, J.truck(t).z, 0) then
		return nil, 0
	end
	for i, c in J.Cams do
		local r = c.room
		if p.X > r[1] - 1 and p.X < r[2] + 1 and p.Z > r[3] - 1 and p.Z < r[4] + 1 and J.camSees(c, t, p, less) then
			return "cam", i
		end
	end
	return nil, 0
end

---------------------------------------------------------------------
-- Where somebody is (p = a body's middle, in the station's frame)
---------------------------------------------------------------------
local function inside(p: Vector3, x0: number, x1: number, z0: number, z1: number): boolean
	return p.X > x0 and p.X < x1 and p.Z > z0 and p.Z < z1
end
-- "cell" | "hall" | "gallery" (over the hall, the bridge, the upper stair) | "roof" | "passage" (to the yard) | "yard" | "canteen" |
-- "kitchen" | "power" | "laundry" | "loading" | "gatehouse" | "tunnel" | "out" | "far" (nowhere a player should be)
function J.zone(p: Vector3): string
	if p.Y < -18 or p.Y > 70 then
		return "far"
	elseif inside(p, -40, -6, 278, 294) then
		return "out" -- (the open channel behind the wall)
	elseif p.Y < -1 then
		return if inside(p, -132, -39, 280.5, 291.5) then "tunnel" elseif inside(p, -431, -99, 91, 323) then "far" elseif inside(p, -600, 260, -120, 420) and p.Y > -6 then "out" else "far"
	elseif inside(p, -414.6, -287.4, 125.4, 186) then
		if p.Y > 28 then
			return "roof"
		elseif p.Y > 12.5 then
			return "gallery"
		elseif p.Z < 141 then
			return "cell"
		end
		return if p.Z > 171.6 then "passage" else "hall"
	elseif inside(p, -287.4, -214, 125.4, 186) then
		return "canteen"
	elseif inside(p, -214, -182, 125.4, 186) then
		return "kitchen"
	elseif inside(p, -214, -190, 186, 204) then
		return "power"
	elseif inside(p, -186, -118, 232, 296) then
		return "laundry"
	elseif inside(p, -147.4, -99.6, 91.4, 112) then
		return "gatehouse"
	elseif inside(p, -188, -100, 112, 322) then
		return "loading"
	elseif inside(p, -430, -188, 186, 322) then
		return "yard"
	elseif inside(p, -430, -100, 100, 322) then
		return "far" -- (the strips between the houses and the wall: nothing leads out of there)
	elseif inside(p, -600, 260, -120, 420) then
		return "out"
	end
	return "far"
end

-- outside the walls: which way was it (nil: none of ours, so back into the cell)
function J.wayOut(p: Vector3): string?
	if inside(p, -46, 60, 266, 322) then
		return "drain"
	elseif inside(p, -165, -80, 40, 100) then
		return "gate"
	end
	return nil
end
J.WayNames = { drain = "the drain", cable = "the cable", truck = "the truck", gate = "the main gate" }

---------------------------------------------------------------------
-- What helps now, from where you stand
---------------------------------------------------------------------
-- first: the first visit ever, one way is shown (the cable: the shortest, nothing on it but the roof's lamp)
function J.hint(zone: string, t: number, riding: boolean, left: number, first: boolean?): string
	if riding then
		return "Stay inside until the doors open"
	elseif zone == "cell" and left > 0 then
		return string.format("Your door opens in %d", math.ceil(left))
	elseif zone == "tunnel" then
		return "Run when a water gate lifts"
	elseif J.isDark(t) then
		return string.format("LIGHTS OUT: every gate is open for %d", math.ceil(J.darkLeft(t)))
	elseif first and (zone == "cell" or zone == "hall" or zone == "gallery") then
		return "Follow the sign, up to the roof"
	elseif zone == "cell" then
		return "4 ways out: pick one and run"
	elseif zone == "yard" then
		return "Stay out of the lamp's circle"
	elseif zone == "roof" then
		return "Run to the cable, not into the lamp"
	elseif zone == "power" then
		return if J.fuseLeft(t) > 0 then string.format("The fuses are back in %d", math.ceil(J.fuseLeft(t))) else "Knock the fuses out, then run to the main gate"
	elseif zone == "laundry" then
		return "Lift the lid in the corner"
	elseif zone == "loading" then
		return "Hide in the truck before it leaves"
	elseif zone == "passage" then
		return "Go when the gate opens"
	end
	return "Stay out of the camera's light"
end

-- the signs over the ways: only what leads on from here, three at most. show(id, icon, where, word), where = nil: gone
J.Signs = { "drain", "cable", "truck", "gate" }
function J.signs(zone: string, t: number, show: (string, string, Vector3?, string) -> (), first: boolean?)
	local dark = J.isDark(t)
	local drain, cable, truck, gate = nil :: Vector3?, nil :: Vector3?, nil :: Vector3?, nil :: Vector3?
	local truckWord, gateWord = "TRUCK", "FUSES"
	if zone == "cell" or zone == "hall" then
		drain, cable, truck = v(-398.5, 11.5, 171), v(-329, 8, 156), v(-288.6, 11.5, 156)
	elseif zone == "gallery" then
		cable = v(-295, 21, 146)
	elseif zone == "roof" then
		cable = v(-408, 38, 156)
	elseif zone == "passage" then
		drain, gate = v(-398.5, 8, 188), v(-202.5, 11, 205)
	elseif zone == "yard" then
		drain, gate, truck = v(-186.4, 11.5, 262), v(-202.5, 11, 204), v(-251, 11.5, 186)
	elseif zone == "canteen" then
		truck, gate = v(-214.4, 11, 175), v(-251, 11.5, 185.6)
	elseif zone == "kitchen" then
		truck = v(-182.4, 11.5, 154)
	elseif zone == "laundry" then
		drain = v(-126, 4.5, 286)
	elseif zone == "tunnel" then
		drain = v(-40, -4.5, 286)
	elseif zone == "power" then
		gate = v(-192.4, 8.6, 195)
	elseif zone == "loading" then
		local now = J.truck(t)
		truck, truckWord = v(J.Truck.X, 9, (if now.moving then J.Truck.Yard else now.z) + 8), Old.truckWord(J.Truck, now)
	end
	if dark then
		gateWord = string.format("GATES OPEN %d", math.ceil(J.darkLeft(t)))
		if zone == "power" or zone == "yard" then
			gate = v(-188, 11, 213)
		elseif zone == "loading" or zone == "kitchen" or zone == "gatehouse" then
			gate = v(-122, 15, 93)
			truck = nil
		end
	elseif J.fuseLeft(t) > 0 then
		gate = nil
	end
	if first and cable then
		drain, truck, gate = nil, nil, nil
	end
	show("drain", "down", drain, if zone == "tunnel" then "OUT" else "DRAIN")
	show("cable", "up", cable, "CABLE")
	show("truck", "parcel", truck, truckWord)
	show("gate", if dark then "out" else "bolt", gate, gateWord)
end

---------------------------------------------------------------------
-- The blackout's red lamps: where they stand (piece Beacon, its foot)
---------------------------------------------------------------------
J.Beacons = { v(-188, 14.1, 208.4), v(-251, 16, 185), v(-202.5, 13, 203.4), v(-182.6, 16, 148), v(-122, 31.4, 110.6), v(-344, 13.1, 141.6) }

return J
