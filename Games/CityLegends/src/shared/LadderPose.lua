--!strict
--[[
	LadderPose (shared, 2 Jan 2027): the ladder truck's moving parts (fire_ladder): where each one stands while the ladder goes up at a fire.
	Pure sums, no instances: server/Work.lua picks the aim and looks for free sky, client/FireLadder.lua moves the parts, the Studio script shows
	it. Metres on the model (x right, y up, nose to -Z, ground 0); the game is SCALE studs to a metre. Points: fire_ladder_joints.json.
	aim = Vector3(turn to the left in degrees, lift in degrees, how far out 0 .. 1). progress: 0 = packed for the road, 1 = all the way up.
]]
local LadderPose = {}

local V = Vector3.new
LadderPose.CAR = "fire_ladder"
LadderPose.SCALE = 3
LadderPose.HALF = 3.8 -- studs from the ground to the car's root (half of DIM_OVERRIDES.fire_ladder.H)
LadderPose.RISE, LadderPose.FOLD, LadderPose.HURRY = 18, 12, 4 -- seconds up; down; down when he drives off with it
LadderPose.MOST = 75 -- degrees

local TURN, PIVOT = V(0, 1.3, 2.35), V(-0.18, 3.05, 3.05) -- the turntable's axis, the boom's pin
local OUT = 4.45 -- each piece slides this far out of the one before
local JIB, CAGE = V(-0.18, 3.05, -2.33), V(-0.18, 2.76, -3.28) -- the arm's pin at the tip, the cage's pin
local REST, LEVEL = -16.98, 35 -- degrees of the arm against the ground, packed and raised
local FOOT, EYE = V(-0.18, 1.4, 1.72), V(-0.18, 2.78, 2.09) -- the lifting ram's two pins
local BEAM, JACK = 0.85, 0.395 -- outriggers: sideways, then down
local MIDDLE = V(0, 3.2, -3.85) -- the cage's middle, packed
LadderPose.PIVOT = PIVOT

-- every part that moves (the exhaust pipes are measured without them: Driving)
LadderPose.RIG = {} :: { [string]: boolean }
for _, n in { "Turntable", "Ladder_1", "Ladder_2", "Ladder_3", "Ladder_4", "Jib", "Basket", "Ram_Body", "Ram_Rod" } do
	LadderPose.RIG[n] = true
end
for _, n in { "FL", "FR", "RL", "RR" } do
	LadderPose.RIG["Outrigger_" .. n] = true
	LadderPose.RIG["Jack_" .. n] = true
end

-- 0 .. 1 between a and b, soft at both ends
local function soft(p: number, a: number, b: number): number
	local k = math.clamp((p - a) / (b - a), 0, 1)
	return k * k * (3 - 2 * k)
end
local function tip(at: Vector3, degrees: number): CFrame
	return CFrame.new(at) * CFrame.Angles(math.rad(degrees), 0, 0) * CFrame.new(-at)
end
local function slope(a: Vector3, b: Vector3): number
	return math.deg(math.atan2(b.Y - a.Y, a.Z - b.Z))
end

-- how far it is. go: 1 up, -1 down, -2 down in a hurry; at = when that began
function LadderPose.progress(go: any, at: any, now: number): number
	if type(go) ~= "number" or type(at) ~= "number" then
		return 0
	end
	if go > 0 then
		return math.clamp((now - at) / LadderPose.RISE, 0, 1)
	end
	return 1 - math.clamp((now - at) / (if go < -1 then LadderPose.HURRY else LadderPose.FOLD), 0, 1)
end
-- the `at` that lets it go on from where it is
function LadderPose.since(go: number, p: number, now: number): number
	return now - (if go > 0 then p * LadderPose.RISE else (1 - p) * (if go < -1 then LadderPose.HURRY else LadderPose.FOLD))
end

-- the move of every part from its place on the road. The order on the way up: legs out, legs down, lift, turn (clear of the cab), out
function LadderPose.moves(p: number, aim: Vector3): { [string]: CFrame }
	local lift, turn = aim.Y * soft(p, 0.22, 0.66), aim.X * soft(p, 0.42, 0.74)
	local out = OUT * aim.Z * soft(p, 0.56, 1)
	local beam, jack = BEAM * soft(p, 0, 0.14), JACK * soft(p, 0.13, 0.23)
	local m: { [string]: CFrame } = {}
	for _, n in { "FL", "FR", "RL", "RR" } do
		local x = if n:sub(2) == "L" then -beam else beam
		m["Outrigger_" .. n] = CFrame.new(x, 0, 0)
		m["Jack_" .. n] = CFrame.new(x, -jack, 0)
	end
	local base = CFrame.new(TURN) * CFrame.Angles(0, math.rad(turn), 0) * CFrame.new(-TURN)
	m.Turntable = base
	local pin = tip(PIVOT, lift)
	local boom = base * pin
	for i = 1, 4 do
		m["Ladder_" .. i] = boom * CFrame.new(0, 0, -out * (i - 1))
	end
	local arm = (LEVEL - REST) * math.clamp(lift / 40, 0, 1)
	m.Jib = m.Ladder_4 * tip(JIB, arm - lift)
	m.Basket = m.Jib * tip(CAGE, -arm) -- (always level)
	-- the ram: its foot stays on the turntable, its rod follows the boom
	local eye = pin * EYE
	local ram = base * tip(FOOT, slope(FOOT, eye) - slope(FOOT, EYE))
	m.Ram_Body = ram
	m.Ram_Rod = ram * CFrame.new((EYE - FOOT).Unit * ((eye - FOOT).Magnitude - (EYE - FOOT).Magnitude))
	return m
end

-- the cage's middle when it is there
function LadderPose.cage(p: number, aim: Vector3): Vector3
	return LadderPose.moves(p, aim).Basket * MIDDLE
end

-- where it goes: over the street, 3 m short of the fire. frame = the car on the ground, pos = the fire (studs); free(from, to) = nothing in
-- the way. nil: no free sky (a bridge, a tree, a wall), or the truck stands askew: then it stays down
function LadderPose.aim(frame: CFrame, pos: Vector3, free: (Vector3, Vector3) -> boolean): Vector3?
	local to = frame:PointToObjectSpace(pos) / LadderPose.SCALE - TURN
	local far = math.sqrt(to.X * to.X + to.Z * to.Z)
	if far < 0.7 or far > 40 or frame.UpVector.Y < 0.97 then
		return nil
	end
	local turn = math.deg(math.atan2(-to.X, -to.Z))
	local lift = math.clamp(math.deg(math.acos(math.clamp((far - 3 - 0.68) / (5.38 + 3 * OUT), 0, 1))), 62, LadderPose.MOST)
	local function world(v: Vector3): Vector3
		return frame * (v * LadderPose.SCALE)
	end
	for _, try in { V(turn, lift, 1), V(turn, LadderPose.MOST, 1), V(turn + 35, LadderPose.MOST, 1), V(turn - 35, LadderPose.MOST, 1), V(turn, LadderPose.MOST, 0.5) } do
		local m = LadderPose.moves(1, try)
		local pin = m.Turntable * PIVOT
		-- the whole boom as it stands, and the short boom as it comes round
		if free(world(pin), world(m.Basket * MIDDLE)) and free(world(pin), world(LadderPose.moves(1, V(try.X, 35, 0)).Basket * MIDDLE)) then
			return try
		end
	end
	return nil
end

return LadderPose
