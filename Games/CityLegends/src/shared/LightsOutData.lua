--[[
	LightsOutData (31 Dec 2026, owner: "the robberies are all so bad and lame too", "in pickpockets ... its not just holding the
	proximityprompt"): the bank robbery you do with your legs. Numbers and rules, read by server/LightsOut.lua, client/LightsOutClient,
	client/LightsOutRoom and the test t15_lightsout.
	  dark    the main switch is off: beams, cameras and the grille sleep. Run and take
	  cough   the generator tries to start (Cough s). Sometimes it dies again: dark goes on
	  light   beams and cameras are awake, the grille over the front door closes. Only now the vault door and the lift move
	Everything comes from the seed and the server's clock, so the player sees exactly what the server judges.
	Places: the bank's own frame (server/Bank.buildInside): x to the right, z to the back, front door at z = -49.
]]

local D = {
	FloorY = 0.8, -- the hall's floor over the frame's origin
	Stand = 3, -- the body's middle over the floor
	Hall = { x = 34, z0 = -49, z1 = 49 }, -- inside
	Switch = { x = 33.4, z = -42 },

	First = 8, -- s of the first dark
	Dark = { 4.5, 6.4 }, -- s, the cough comes on top
	Cough = 1.6,
	Light = { 4.8, 6.6 },
	False = 0.28, -- the chance that the generator dies again (never before the third time)
	FalseDark = { 1.6, 2.6 },
	Last = 150, -- the first light after this stays
	Close = 26, -- s later the bank is shut: still inside = the bag is gone

	-- the grille over the front door: two leaves, only the light moves them
	Door = 7.75, -- half the opening
	Shut = 50, -- s of light until it is closed
	Gap = 1.9, -- half the smallest gap a person gets through
	HitLight = 2.5, -- each mistake: this many s of light more on the grille

	Lift = { x = 29.8, z = 12, rx = 4, rz = 4 },
	LiftTime = 1.4, -- s in front of it, in the light

	-- the two locks in the vault wall: the second one within KeyTime of the first
	Keys = { { x = -31, z = 22.5 }, { x = 31, z = 22.5 } },
	KeyR = 3.2,
	KeyTime = 7,
	BoltTime = 1.5, -- s a bolt needs (two friends, one at each lock, do not open it in one moment)
	Bolts = 3, -- (1 Jan) so many times from one lock to the other until the vault opens: a bolt that is out stays out
	Swing = 4, -- s the vault door needs, and its motor needs the light (Light is never shorter)

	TrayR = 4,
	TrayPay = { 160, 220 }, -- (1 Jan, owner: too fast: 10 bigger ones before) in the hall
	VaultPay = { 330, 430 }, -- ...and behind the round door (the first HallTrays are in the hall)
	HallTrays = 20,
	VaultTrays = 11,
	-- (everything in there = nearly one full bag, the same for every level: what a beam costs is really gone)
	Carts = { { x = -30, z = 38 }, { x = -4, z = 38 }, { x = 11, z = 38 }, { x = 30, z = 38 } },
	CartR = 6.5,
	CartHands = 4,
	HandPay = { 320, 420 },
	HandTime = 0.9, -- s between two handfuls

	See = 5.5, -- a camera's circle on the floor
	SeeTime = 0.28,
	BeamHalf = 0.7, -- half as thick as it counts
	BeamHigh = 1.3, -- feet higher than this = over it
	Calm = 1.6, -- s after a mistake in which nothing more happens
	Cost = 0.12, -- of the bag, never under RobData.Floor
	Lag = { 0.05, 0.22 }, -- the server sees you this much later: it only counts if it is a hit at both ends

	Fastest = 34, -- studs/s between two things: more is not a person (sprint 25.6)
	Again = 60, -- s, nobody took anything
}

-- where a tray of money can stand: one of each row
local SPOTS = {
	{ { x = -27, z = -42 }, { x = -17, z = -44 }, { x = -22, z = -37 } }, -- the ATM lobby: a dead end
	{ { x = 0, z = -30 }, { x = 3, z = -6 }, { x = 0, z = -17 } },
	{ { x = -28, z = -20 }, { x = -22, z = -24 } },
	{ { x = -27, z = 2 }, { x = -24, z = 10 } },
	{ { x = 27, z = -28 }, { x = 22, z = -22 } },
	{ { x = 25, z = -8 }, { x = 22, z = 2 } },
	{ { x = 8, z = -38 }, { x = -5, z = -36 }, { x = 12, z = -30 } },
	{ { x = 20, z = 15 }, { x = 27, z = 5 } },
	{ { x = -20, z = 15 }, { x = -18, z = -4 } },
	{ { x = -30, z = -10 }, { x = -20, z = -13 } },
}

-- a second one of these rows lies there too; VAULT = behind the round door, along the two long walls (the open door stands at -10, the
-- carts at z = 38)
local VAULT = { { -31, 45 }, { -21, 45.5 }, { -11, 45 }, { -1, 45.5 }, { 9, 45 }, { 19, 45.5 }, { 30, 45 }, { -29, 32.5 }, { -20, 32.5 }, { 14, 32.5 }, { 22, 33 }, { 30, 32.5 }, { 7, 33 }, { 25, 45.5 }, { -25, 38.5 } }

export type Mover = { kind: string, along: string, from: number, to: number, mid: number, amp: number, speed: number, phase: number }
export type Plan = { power: { { t: number, s: string } }, trays: { { x: number, z: number } }, movers: { Mover }, close: number, back: number }

-- rng = Random.new(seed)
function D.plan(seed: number): Plan
	local rng = Random.new(seed)
	local power, t, n = { { t = 0, s = "dark" } }, D.First, 0
	while true do
		n += 1
		table.insert(power, { t = t - D.Cough, s = "cough" })
		if n > 2 and t < D.Last and rng:NextNumber() < D.False then
			table.insert(power, { t = t, s = "dark" })
			t += rng:NextNumber(D.FalseDark[1], D.FalseDark[2]) + D.Cough
			table.insert(power, { t = t - D.Cough, s = "cough" })
		end
		table.insert(power, { t = t, s = "light" })
		if t >= D.Last then
			break
		end
		t += rng:NextNumber(D.Light[1], D.Light[2])
		table.insert(power, { t = t, s = "dark" })
		t += rng:NextNumber(D.Dark[1], D.Dark[2]) + D.Cough
	end
	local trays = {}
	for _, row in SPOTS do
		table.insert(trays, row[rng:NextInteger(1, #row)])
	end
	for i, row in SPOTS do
		local first = trays[i]
		local k = rng:NextInteger(1, #row)
		table.insert(trays, if row[k] == first then row[k % #row + 1] else row[k])
	end
	local left = table.clone(VAULT)
	for _ = 1, D.VaultTrays do
		local at = table.remove(left, rng:NextInteger(1, #left)) :: any
		table.insert(trays, { x = at[1], z = at[2] })
	end
	local movers: { Mover } = {}
	-- along = the way it moves; a beam lies across from..to; a camera's circle stays at from
	local function add(kind: string, along: string, from: number, to: number, mid: number, amp: number, slow: number, fast: number)
		table.insert(movers, { kind = kind, along = along, from = from, to = to, mid = mid, amp = amp, speed = rng:NextNumber(slow, fast), phase = rng:NextNumber(0, 4) })
	end
	local side = if rng:NextNumber() < 0.5 then -1 else 1 -- which side has the beam and which the camera
	add("beam", "x", -49, -36, -22, 6, 2.5, 4)
	add("beam", "z", if side < 0 then -33 else 17, if side < 0 then -17 else 33, -10, 12, 3, 5)
	add("cam", "z", -side * 25, 0, -9, 15, 5, 7)
	add("cam", "x", -34, 0, 0, 9, 4, 6)
	add("cam", "x", 20.5, 0, 0, 17, 6, 8)
	add("beam", "x", 29.5, 49, -17, 8, 3, 5)
	add("beam", "x", 29.5, 49, 21, 6, 3, 5)
	return { power = power, trays = trays, movers = movers, close = power[#power].t + D.Close, back = power[#power].t }
end

-- "dark", "cough" or "light", how long it has been so, how long it stays (the last light: until the bank is shut)
function D.power(plan: Plan, t: number): (string, number, number)
	local s, from, to = "dark", 0, plan.close
	for i, p in plan.power do
		if p.t > t then
			break
		end
		local after = plan.power[i + 1]
		s, from, to = p.s, p.t, if after then after.t else plan.close
	end
	return s, t - from, to - t
end

-- s of light there have been until t
function D.lit(plan: Plan, t: number): number
	local sum = 0
	for i, p in plan.power do
		if p.s == "light" and p.t < t then
			local after = plan.power[i + 1]
			sum += math.min(t, if after then after.t else t) - p.t
		end
	end
	return sum
end

-- both locks are open at t: when the motor swings the vault door, the first moment with Swing s of light left
function D.swing(plan: Plan, t: number): number
	for i, p in plan.power do
		local after = plan.power[i + 1]
		local ends = if after then after.t else math.huge
		if p.s == "light" and ends - math.max(p.t, t) >= D.Swing then
			return math.max(p.t, t)
		end
	end
	return t
end

-- half the opening of the front door; extra = s of light added by mistakes
function D.gap(plan: Plan, t: number, extra: number): number
	return D.Door * math.clamp(1 - (D.lit(plan, t) + extra) / D.Shut, 0, 1)
end

-- where a mover is: to and fro at an even speed
function D.at(m: Mover, t: number): number
	local x = (t * m.speed / (4 * m.amp) + m.phase / 4) % 1
	return m.mid + m.amp * (1 - 4 * math.abs(x - 0.5))
end

-- does a mover have the body? feet = height over the floor
function D.touch(m: Mover, t: number, x: number, z: number, feet: number): boolean
	local p = D.at(m, t)
	local own, across = if m.along == "x" then x else z, if m.along == "x" then z else x
	if m.kind == "cam" then
		return (own - p) ^ 2 + (across - m.from) ^ 2 < D.See ^ 2 and feet < 9
	end
	return math.abs(own - p) < D.BeamHalf and across > m.from and across < m.to and feet < D.BeamHigh
end

function D.near(p: { x: number, z: number }, x: number, z: number, r: number): boolean
	return (p.x - x) ^ 2 + (p.z - z) ^ 2 < r * r
end

function D.inside(x: number, z: number): boolean
	return math.abs(x) < D.Hall.x and z > D.Hall.z0 and z < D.Hall.z1
end

function D.atLift(x: number, z: number): boolean
	return math.abs(x - D.Lift.x) < D.Lift.rx and math.abs(z - D.Lift.z) < D.Lift.rz
end

-- a place in the world -> x, z, height of the middle over the floor. o = the frame's origin, look = out of the front door
function D.own(o: Vector3, look: Vector3, p: Vector3): (number, number, number)
	local a, b = p.X - o.X, p.Z - o.Z
	return -a * look.Z + b * look.X, -(a * look.X + b * look.Z), p.Y - o.Y - D.FloorY
end

function D.world(o: Vector3, look: Vector3, x: number, y: number, z: number): Vector3
	return Vector3.new(o.X - look.Z * x - look.X * z, o.Y + D.FloorY + y, o.Z + look.X * x - look.Z * z)
end

return D
