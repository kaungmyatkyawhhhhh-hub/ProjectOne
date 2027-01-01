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
-- (owner, 1 Jan: "i want the bounce to keep going even when im still driving": it goes on, at any speed, until the button is pressed again)
HopData.Gap = 0.6 -- seconds between two presses
-- (owner, 1 Jan: "i want them to physically press them inside the car": no key on the keyboard, only the button itself)
HopData.Touch = 0.16 -- seconds until the driver's finger is on the button

-- the driver's right hand on its way to the button: where (the car's space) and since when
HopData.hand = nil :: { at: Vector3, t0: number }?
-- 0 = on the wheel, 1 = on the button
function HopData.reach(): (number, Vector3)
	local h = HopData.hand
	if not h then
		return 0, Vector3.zero
	end
	local t = os.clock() - h.t0
	local k = if t < HopData.Touch then t / HopData.Touch elseif t < 0.3 then 1 else 1 - (t - 0.3) / 0.28
	if k <= 0 then
		HopData.hand = nil
		return 0, Vector3.zero
	end
	return k * k * (3 - 2 * k), h.at
end

-- the key in the cabin: at = studs from the middle of the steering wheel to the top of the button's frame, face = the way it looks
-- (its shape: client/HopKey, made for exactly these places by build/swarm35/hopbutton/spec.py)
HopData.Cars = {
	bentz_s680 = { at = Vector3.new(0.7851, 0.0664, -0.6872), face = Vector3.new(0, 0.877, 0.48) },
	bentz_gls = { at = Vector3.new(0.9945, -0.0252, -0.4482), face = Vector3.new(0, 0.5, 0.866) },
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
	local on = type(t0) == "number"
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
