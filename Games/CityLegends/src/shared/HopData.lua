--!strict
--[[
	HopData (1 Jan 2027): the big Tri-Star's bounce, as the real one frees itself from sand: the air suspension lifts and drops
	the body, the wheels stay on the ground. Measured on film (build/swarm33/cabins/THINK.md): 1.5 a second, nose 43 mm up and
	down, tail 33 mm and 0.07 s ahead. 3 studs = 1 m. The server says when (attribute Hop on the car), the driver's game moves it.
]]
local HopData = {}

HopData.Rate = 1.5 -- a second
HopData.Nose, HopData.Tail, HopData.Lead = 0.129, 0.1, 0.07 -- studs, studs, seconds
HopData.Long = 10.2 -- studs between the axles
HopData.Seconds = 9 -- it stops by itself
HopData.Still = 3 -- studs a second: faster than this, no bounce
HopData.Gap = 0.6 -- seconds between two presses
HopData.Key = Enum.KeyCode.Zero -- (every letter is taken; J = the leaderboard)

-- the key in the cabin: at = studs from the middle of the steering wheel, face = the way it looks
HopData.Cars = {
	bentz_s680 = { at = Vector3.new(1.94, 0.02, -0.66), face = Vector3.new(0, 0.919, 0.394) },
	bentz_gls = { at = Vector3.new(1.84, -0.11, -0.39), face = Vector3.new(0, 0.824, 0.566) },
} :: { [string]: { at: Vector3, face: Vector3 } }

-- t = seconds since it began: the body's lift (studs), how fast it moves (studs a second), nose up (radians)
function HopData.wave(t: number): (number, number, number)
	local w = HopData.Rate * 2 * math.pi
	local nose, tail = HopData.Nose * math.sin(w * t), HopData.Tail * math.sin(w * (t + HopData.Lead))
	local speed = w * (HopData.Nose * math.cos(w * t) + HopData.Tail * math.cos(w * (t + HopData.Lead))) / 2
	return (nose + tail) / 2, speed, (nose - tail) / HopData.Long
end

-- the driver's own car, once a frame (client/Driving/Step). s keeps hopK (how much of it, 0..1) and hopT
function HopData.step(s: any, dt: number): (number, number, number)
	local t0 = s.model:GetAttribute("Hop")
	local on = type(t0) == "number" and s.vel.Magnitude < HopData.Still
	local k = s.hopK or 0
	if not on and k < 0.01 then
		s.hopK, s.hopT = 0, nil
		return 0, 0, 0
	end
	k += ((if on then 1 else 0) - k) * (1 - math.exp(-dt * 5))
	s.hopT = (s.hopT or 0) + dt -- (its own clock: it begins at zero, never with a jump)
	s.hopK = k
	local y, v, p = HopData.wave(s.hopT)
	return y * k, v * k, p * k
end

return HopData
