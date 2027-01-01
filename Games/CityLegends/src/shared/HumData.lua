--[[
	HumData (1 Jan 2027): "The hum", the robbery of the Gems Museum (before: cut along a line, twenty times, no clock while you are
	quiet). The cases are wired to the floor: run and it begins to sing. At the top the alarm goes off and the shutter comes down
	(server/GemShowcase, as before). A cleaning machine drives its round through the hall: beside it nobody hears you. Every open
	case makes the floor sing by itself a little, so the last ones are always the dangerous ones; the dome sings the loudest.
	Numbers and places for server/Hum (decides), client/HumClient (draws) and money_holes/t20_hum.lua. Places: x across the hall, z from
	the front door in, as in tools/yangon/GemsMuseumInside.luau. Off: Config.Robberies.Hum.
]]

local D = {}

D.At = Vector3.new(35247.03, 70.12, 18346.35)
D.Look = Vector3.new(0.9772, 0, -0.2125) -- out of the front door
D.Side = Vector3.new(0.2125, 0, 0.9772)
D.Hall = { x0 = -42.4, x1 = 42.4, z0 = -40, z1 = 62 }

D.Walk = 18 -- studs/s: faster is running
D.Run = 0.2 -- of the hum, each second
D.Cut = 0.065 -- ...while you cut a case
D.Dome = 0.09 -- ...while the dome lifts
D.Calm = 0.06 -- it falls so much a second when nobody runs or cuts
D.Open = 0.05 -- a case is open: at once
D.Base = 0.0045 -- every open case: so much less calm a second
D.CutTime, D.DomeTime = 2.4, 6
D.DomeAfter = 4 -- (1 Jan, owner: too fast) the dome's lock hangs on the same line as the cases: so many must be open first
D.Stay = 8 -- studs: further away the cutter stops
D.Cover = 17 -- this close to the machine nobody hears you
D.MachineSpeed = 9

-- the machine's rounds: between the glass stalls, and the wide one along the walls
D.Rounds = {
	{ { -12, -6 }, { 12, -6 }, { 12, 42 }, { -12, 42 } },
	{ { -12, -6 }, { -28.5, -6 }, { -28.5, 42 }, { -12, 42 } },
	{ { -12, -6 }, { 28.5, -6 }, { 28.5, 42 }, { 12, 42 }, { 12, -6 } },
}

function D.own(pos: Vector3): (number, number, number) -- x, z, y
	local dx, dz = pos.X - D.At.X, pos.Z - D.At.Z
	return dx * D.Side.X + dz * D.Side.Z, -(dx * D.Look.X + dz * D.Look.Z), pos.Y - D.At.Y
end
function D.world(x: number, y: number, z: number): Vector3
	return D.At + D.Side * x - D.Look * z + Vector3.new(0, y, 0)
end
function D.inside(x: number, z: number, y: number): boolean
	local h = D.Hall
	return x > h.x0 and x < h.x1 and z > h.z0 and z < h.z1 and y > -4 and y < 16
end

-- where the machine is at the server's time t, and which way it looks. Each lap by chance another round, the same for everybody
local function length(r: any): number
	local sum = 0
	for i, a in r do
		local b = r[i % #r + 1]
		sum += math.abs(a[1] - b[1]) + math.abs(a[2] - b[2])
	end
	return sum
end
local LAP = 0
for _, r in D.Rounds do
	LAP = math.max(LAP, length(r) / D.MachineSpeed)
end
D.Lap = LAP
function D.machine(t: number): (number, number, number, number)
	local lap = math.floor(t / LAP)
	local h = math.sin(lap * 12.9898) * 43758.5453
	h -= math.floor(h)
	local r = D.Rounds[1 + math.floor(h * #D.Rounds) % #D.Rounds]
	local gone = (t / LAP - lap) * length(r)
	for i, a in r do
		local b = r[i % #r + 1]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local n = math.abs(dx) + math.abs(dz)
		if gone <= n then
			return a[1] + dx * gone / n, a[2] + dz * gone / n, dx / n, dz / n
		end
		gone -= n
	end
	return r[1][1], r[1][2], 1, 0
end

return D
