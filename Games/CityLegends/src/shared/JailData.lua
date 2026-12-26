--[[
	JailData (26 Dec 2026, owner: "all the jobs should have a base, for example if the player is a cop, they will start at
	a jail police station"): the City Police station with the jail in it, on No.1 Industrial Road by Inya Lake. Every number
	and every clock, for server/Jail.lua (the judge) and client/JailClient.lua (what you see). Design and plan: vault
	"City Legends/2026-12-26 Police station, jail and job bases.md". The models: tools/jail_kit.
	Places are in the station's own frame: X along the road (+ = left seen from the road), Y 0 = the forecourt, Z into the plot.
	Everything that moves runs on the server's clock (workspace:GetServerTimeNow()): no messages, no computer guards.
]]

local v = Vector3.new

local J = {
	On = true, -- false: an arrest only clears the stars, police start where everybody starts
	Frame = CFrame.fromMatrix(v(35546.8125, 35.9, 27792.5781), v(0.784428239, 0, 0.620219648), Vector3.yAxis, v(-0.620219648, 0, 0.784428239)),
	Name = "City Police",
	Seconds = 60,
	BailFrac = 0.1, -- of the cash you have
	BailMost = 5000, -- (a tenth of a full wallet took more than a bought cash pack from one arrest)
	BreakoutStars = 2,
	DoorAfter = 3.5, -- s in the cell until its door slides open
	DoorAgain = 2, -- ...after you were seen
	SeenSeconds = 0.35, -- in the light this long: back to the cell
	DoorSlide = 4.3, -- studs a cell door slides
	Zoom = 14, -- the camera's farthest while you are in there
}

function J.at(x: number, y: number, z: number): Vector3
	return J.Frame:PointToWorldSpace(v(x, y, z))
end
-- a spot to stand or park on, facing dir (in the station's frame)
function J.spot(x: number, y: number, z: number, dx: number, dz: number): CFrame
	local p = J.at(x, y, z)
	return CFrame.lookAt(p, p + J.Frame:VectorToWorldSpace(v(dx, 0, dz)))
end

J.Center = J.at(0, 8, 90)

-- the four cells: where you stand, the door's middle
J.Cells = {}
for i, z in { 106.35, 119.05, 131.75, 144.45 } do
	J.Cells[i] = { stand = v(-39, 0.4, z + 0.6), door = v(-32.18, 0.4, z + 1) }
end

-- your car after the jail: the lay-by in front of the wall, then the forecourt
J.Exits = { J.spot(-35, 0, -15, 1, 0), J.spot(-9, 0, -15, 1, 0), J.spot(17, 0, -15, 1, 0), J.spot(43, 0, -15, 1, 0) }
-- patrol cars: the three garage bays, then the three bays by the front wall
J.Patrol = { J.spot(-72, 0, 74, 0, -1), J.spot(-56.6, 0, 74, 0, -1), J.spot(-87.4, 0, 74, 0, -1), J.spot(35, 0, 11.5, -1, 0), J.spot(35, 0, 22.5, -1, 0), J.spot(35, 0, 33.5, -1, 0) }
J.Arrive = J.spot(-72, 0, -15, 1, 0) -- (the map's fast travel)

---------------------------------------------------------------------
-- The clocks
---------------------------------------------------------------------
local function ease(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end
-- 0..1..0 over a round: opens at a..b, shuts at c..d
local function gateAt(t: number, a: number, b: number, c: number, d: number): number
	return ease((t - a) / (b - a)) * (1 - ease((t - c) / (d - c)))
end

-- the two gates inside: one is open while the other is shut
J.Gates = {
	{ id = "Gate1", at = v(-26.5, 0.4, 99.4), slide = v(9.3, 0, 0), every = 8, shift = 0 },
	{ id = "Gate2", at = v(12.5, 0.4, 84.2), slide = v(-9.3, 0, 0), every = 8, shift = 4 },
}
function J.gateOpen(i: number, t: number): number
	local g = J.Gates[i]
	return gateAt((t - g.shift) % g.every, 0, 0.5, 4.2, 4.8)
end

-- the supply truck: stands in the yard with open doors, drives out to the road, stops there, backs in again
J.Truck = {
	Every = 30, X = 74, Yard = 120, Road = -17,
	Leave = 11, -- s of its round until the back doors shut
	Drive = 13, Stop = 20, Out = 20.6, -- drives, stands at the road, doors open there: you are out
	Back = 23, Home = 29,
	Box = { lo = v(-3.3, 1.4, -5.8), hi = v(3.3, 10, 7) }, -- the inside of the box, from the truck's middle
}
export type TruckNow = { z: number, doors: number, gate: number, moving: boolean, riding: boolean, round: number, left: number }
function J.truck(t: number): TruckNow
	local T = J.Truck
	local r = t % T.Every
	local z = if r < T.Drive then T.Yard
		elseif r < T.Stop then T.Yard + (T.Road - T.Yard) * ease((r - T.Drive) / (T.Stop - T.Drive))
		elseif r < T.Back then T.Road
		elseif r < T.Home then T.Road + (T.Yard - T.Road) * ease((r - T.Back) / (T.Home - T.Back))
		else T.Yard
	local doors = if r < T.Leave + 1 then 1 - ease(r - T.Leave)
		elseif r < T.Stop then 0
		elseif r < T.Back then gateAt(r, T.Stop, T.Out, T.Back - 0.8, T.Back)
		elseif r < T.Home then 0
		else ease(r - T.Home)
	return {
		z = z,
		doors = doors,
		gate = gateAt(r, T.Leave, T.Drive, T.Home - 1.6, T.Home),
		moving = (r > T.Drive and r < T.Stop) or (r > T.Back and r < T.Home),
		riding = r > T.Leave + 0.5 and r < T.Out, -- (who is in the box now goes with it)
		round = r,
		left = if r < T.Leave then T.Leave - r else T.Every - r + T.Leave,
	}
end
function J.truckFrame(z: number): CFrame
	return CFrame.new(J.Truck.X, 0, z)
end
-- p in the station's frame; more = studs of kindness on every side
function J.inTruck(p: Vector3, z: number, more: number): boolean
	local q, B = p - v(J.Truck.X, 0, z), J.Truck.Box
	return q.X > B.lo.X - more and q.X < B.hi.X + more and q.Y > B.lo.Y - 1 and q.Y < B.hi.Y + 1 and q.Z > B.lo.Z - more and q.Z < B.hi.Z + more
end

-- the search lamp on the tower: its circle of light walks round the yard, always the same way
J.Lamp = { Head = v(81.7, 27.9, 136.6), Radius = 9, Every = 13 } -- (tools/jail_kit/ways_out.py: somebody who just runs is seen about once on each way)
function J.lampAt(t: number): Vector3
	local a = t / J.Lamp.Every * 2 * math.pi
	return v(43.5 + 40.5 * math.cos(a), 0, 125 + 15 * math.sin(2 * a)) -- (a lying eight from the shade roof to the truck; it stays off the roof and out of the walls)
end

-- cameras: mid = the middle of the turn (0 = +X, 90 = into the plot), swing to each side, wide = the light's half width per
-- stud, room = the floor it can light (the light ends at the walls: x0, x1, z0, z1)
export type Cam = { at: Vector3, floor: number, look: number, mid: number, swing: number, every: number, shift: number, reach: number, wide: number, room: { number } }
local function cam(at: Vector3, floor: number, look: number, mid: number, swing: number, every: number, shift: number, reach: number, wide: number, room: { number }): Cam
	return { at = at, floor = floor, look = math.rad(look), mid = math.rad(mid), swing = math.rad(swing), every = every, shift = shift, reach = reach, wide = wide, room = room }
end
J.Near = 3.5 -- studs under a camera it can't see
local ROOF = { -47, -19, 100, 151 }
J.Cams = {
	cam(v(22.7, 10, 91.8), 0.4, 180, 180, 17, 6, 0, 36, 0.17, { -32.8, 22.8, 84.8, 98.8 }), -- the back hall
	cam(v(22.7, 10.2, 70), 0.4, 180, 163, 38, 7.5, 0.3, 42, 0.15, { -32.8, 22.8, 57.2, 83.6 }), -- the front desk
	cam(v(-20.5, 20.5, 100.1), 13.8, 90, 98, 27, 8, 0, 46, 0.12, ROOF), -- the cells' roof, from the main house
	cam(v(-45.6, 20.5, 100.1), 13.8, 90, 72, 25, 8, 0.5, 46, 0.12, ROOF),
	cam(v(-48.1, 19.5, 78), 13, 180, 180, 40, 8, 0.25, 42, 0.15, { -94.8, -48, 61.2, 94.8 }), -- the garage's roof
}
function J.camAngle(c: Cam, t: number): number
	return c.mid + c.swing * math.clamp(1.25 * math.sin((t / c.every + c.shift) * 2 * math.pi), -1, 1)
end
-- how far its light goes now: to its reach, or to where one of its two edges meets a wall
function J.camReach(c: Cam, a: number): number
	local far = c.reach
	local r = c.room
	for _, side in { -c.wide, c.wide } do
		local dx, dz = math.cos(a) - math.sin(a) * side, math.sin(a) + math.cos(a) * side
		if math.abs(dx) > 1e-3 then
			far = math.min(far, ((if dx > 0 then r[2] else r[1]) - c.at.X) / dx)
		end
		if math.abs(dz) > 1e-3 then
			far = math.min(far, ((if dz > 0 then r[4] else r[3]) - c.at.Z) / dz)
		end
	end
	return math.max(far, J.Near + 1)
end
-- is p (a body's middle, in the station's frame) in the camera's light; less = studs the light counts smaller
function J.camSees(c: Cam, t: number, p: Vector3, less: number): boolean
	local up = p.Y - c.floor
	if up < 0.5 or up > 6.5 then
		return false
	end
	local a = J.camAngle(c, t)
	local dx, dz = p.X - c.at.X, p.Z - c.at.Z
	local far = dx * math.cos(a) + dz * math.sin(a)
	local side = math.abs(dz * math.cos(a) - dx * math.sin(a))
	return far > J.Near + less and side < far * c.wide - less and far < J.camReach(c, a) - less
end
-- the lamp: not under the shade roof, not in the truck's box, not up on the roofs
J.Shade = { lo = v(-18.2, 0, 113), hi = v(-7.2, 9, 127) }
function J.lampSees(t: number, p: Vector3, less: number): boolean
	local s = J.Shade
	if p.Y > 11 or J.zone(p) ~= "yard" or (p.X > s.lo.X and p.X < s.hi.X and p.Z > s.lo.Z and p.Z < s.hi.Z and p.Y < s.hi.Y) or J.inTruck(p, J.truck(t).z, 0) then
		return false
	end
	local l = J.lampAt(t)
	return (v(p.X, 0, p.Z) - l).Magnitude < J.Lamp.Radius - less
end

---------------------------------------------------------------------
-- Where somebody is (in the station's frame)
---------------------------------------------------------------------
local function inside(p: Vector3, x0: number, x1: number, z0: number, z1: number, more: number): boolean
	return p.X > x0 - more and p.X < x1 + more and p.Z > z0 - more and p.Z < z1 + more
end
-- "cell" | "corridor" | "hall" | "desk" | "lockers" | "garage" | "roof" (cells) | "garageroof" | "yard" | "out" | "far"
function J.zone(p: Vector3): string
	if p.Y > 11.5 then
		if inside(p, -48, -18, 100, 152, 0.5) then
			return "roof"
		elseif inside(p, -96, -48, 60, 96, 0.5) then
			return "garageroof"
		end
	end
	if inside(p, -48, -32.6, 100, 152, 0) then
		return "cell"
	elseif inside(p, -32.6, -18, 99.4, 152, 0) then
		return "corridor"
	elseif inside(p, -33.4, 24, 84.2, 99.4, 0) then
		return "hall"
	elseif inside(p, -33.4, 24, 56, 84.2, 0) then
		return "desk"
	elseif inside(p, -48, -33.4, 56, 100, 0) then
		return "lockers"
	elseif inside(p, -96, -48, 60, 96, 1) then
		return "garage"
	elseif inside(p, -18, 98.6, 99.4, 152.6, 1) or inside(p, 24, 98.6, 62.6, 100, 1) then
		return "yard"
	elseif inside(p, -140, 140, -60, 190, 0) then
		return "out"
	end
	return "far"
end

return J
