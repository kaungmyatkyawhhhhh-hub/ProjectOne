--!strict
-- Hut: Baba Yaga's hut on hen's legs. The feet are put on the ground and the knees follow. Feet at 0, front = -Z, 24 studs tall at size 1.
local Rig = require(script.Parent:WaitForChild("Rig")) :: any
local Cfg = require(script.Parent:WaitForChild("Config")) :: any
local Hut = { High = 22, Stride = 1.53, Heavy = true }
local V3, CF, rad, sin, cos = Vector3.new, CFrame.new, math.rad, math.sin, math.cos
local HIP, KNEE, ANKLE, TOES, MID, NECK = V3(2.3, 9.4, 0), V3(2.7, 6.9, -2.1), V3(2.7, 4.3, 1.5), V3(2.7, 0, -0.1), V3(0, 9, 0), V3(0, 12.3, -4.6)
local L1, L2 = math.sqrt(2.5 ^ 2 + 2.1 ^ 2), math.sqrt(2.6 ^ 2 + 3.6 ^ 2)
local THIGH, SHIN = math.atan2(-2.1, -2.5), math.atan2(3.6, -2.6) -- rest directions, as angles round X
local function turn(at: Vector3, x: number, y: number?, z: number?): CFrame
	return CF(at) * CFrame.Angles(rad(x), rad(y or 0), rad(z or 0)) * CF(-at)
end
function Hut.make(size: number): any
	return Rig.new((script.Parent :: any).Models.Yaga, size)
end
-- lift = body up or down, bow (forward), sway, yaw, footL/footR = { z, y, pitch }, door 0..1, out 0..1 (she leans out), nod, look, tilt
function Hut.pose(r: any, root: CFrame, p: any)
	local s = r.s
	local body = CF(0, p.lift or 0, p.slide or 0) * turn(MID, -(p.bow or 0), p.yaw or 0, p.sway or 0)
	local out = p.out or 1
	local her = body * CF(0, -1.2 * (1 - out), 3.4 * (1 - out)) * turn(V3(0, 9.7, -4), -(p.lean or 0))
	local head = her * turn(NECK, -(p.nod or 0), p.look or 0, p.tilt or 0)
	local at = {
		House = body, Roof = body, Glow = body, Skirt = body, Yaga = her, Head = head, Eyes = head, Pupil = head,
		DoorL = body * turn(V3(-1.75, 0, -4.95), 0, 115 * (p.door or 1)), DoorR = body * turn(V3(1.75, 0, -4.95), 0, -115 * (p.door or 1)),
	} :: any
	for _, n in { "L", "R" } do
		local side = if n == "L" then V3(-1, 1, 1) else V3(1, 1, 1)
		local f = (p :: any)["foot" .. n] or { 0, 0, 0 }
		local foot = CF(0, f[2], f[1]) * turn(TOES * side, f[3], f[4] or 0)
		local hip, ankle = body * (HIP * side), foot * (ANKLE * side)
		local dy, dz = ankle.Y - hip.Y, ankle.Z - hip.Z
		local d = math.clamp(math.sqrt(dy * dy + dz * dz), 1.4, L1 + L2 - 0.05)
		local way = math.atan2(dz, dy)
		local a = way + math.acos(math.clamp((L1 * L1 + d * d - L2 * L2) / (2 * L1 * d), -1, 1)) -- the knee goes to the front
		local knee = V3(hip.X + side.X * 0.4, hip.Y + L1 * cos(a), hip.Z + L1 * sin(a))
		local b = math.atan2(ankle.Z - knee.Z, ankle.Y - knee.Y)
		at["Thigh" .. n] = CF(hip) * CFrame.Angles(a - THIGH, 0, 0) * CF(-HIP * side)
		at["Shin" .. n] = CF(knee) * CFrame.Angles(b - SHIN, 0, 0) * CF(-KNEE * side)
		at["Foot" .. n] = foot
	end
	for name, part in r.parts do
		local c = at[name]
		part.CFrame = root * (c.Rotation + c.Position * s) * r.rest[name]
	end
end
local function step(phase: number, far: number, high: number): any -- one foot of the walk
	local up = math.max(0, sin(phase))
	return { far * cos(phase), high * up, -24 * up }
end
Hut.step = step
-- e.phase = steps, e.hop = seconds since a jump began
function Hut.walk(e: any, at: CFrame)
	local f, s = e.phase, sin(e.phase)
	local p = { lift = -1 + 0.5 * math.abs(s), sway = 3.5 * s, bow = 3, footL = step(f, 2.4, 2.2), footR = step(f + math.pi, 2.4, 2.2), nod = 5 * s, look = 14 * sin(f * 0.37), tilt = 6 * s } :: any
	local hop = Cfg.Hop
	if e.hop and hop then
		local t, high = e.hop, 0
		if t < hop.Crouch then
			local a = sin(math.min(1, t / hop.Crouch) * math.pi / 2)
			p = { lift = -4.6 * a, bow = 9 * a, nod = -12 * a }
		elseif t < hop.Crouch + hop.Air then
			local a = (t - hop.Crouch) / hop.Air
			high = 13 * 4 * a * (1 - a)
			local hang = { 1.2 * (1 - 2 * a), -1.6 * sin(a * math.pi), -34 * sin(a * math.pi) }
			p = { lift = -4.6 * (1 - math.min(1, a * 4)) - 2.4 * math.max(0, a * 4 - 3), bow = 14 - 26 * a, footL = hang, footR = hang, tilt = 10, lean = 8 }
		else
			local a = math.min(1, (t - hop.Crouch - hop.Air) / 0.4)
			p = { lift = -4.8 * (1 - a) ^ 2, bow = 7 * (1 - a), nod = 16 * (1 - a) }
			if a >= 1 then
				e.hop = nil
			end
		end
		at *= CF(0, high * e.rig.s, 0)
	end
	Hut.pose(e.rig, at, p)
end
function Hut.fall(e: any, t: number) -- the legs give way, the doors shut
	local a = math.min(1, t / 0.7) ^ 2
	local w = math.exp(-math.max(0, t - 0.7) * 5) * sin(math.max(0, t - 0.7) * 26)
	Hut.pose(e.rig, e.at, { lift = -7.4 * a + 0.5 * math.abs(w), sway = 7 * a + 5 * w, bow = -6 * a, door = 1 - a, out = 1 - a, nod = -20 * a })
end
function Hut.unit(r: any, at: CFrame, s: number, hit: number)
	Hut.pose(r, at, { lift = -0.9 + 0.35 * s - 1.4 * hit, sway = 1.6 * s, bow = 2 + 12 * hit, nod = 3 * s + 22 * hit, look = 10 * s, lean = 16 * hit, tilt = 5 * s })
end
return Hut
