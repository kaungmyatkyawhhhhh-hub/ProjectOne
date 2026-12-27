-- test_slopes.lua: the same real Driving step as test_steering.lua, over ground that is not flat: does the car lie along the road?
-- Run by test_steering.py.  The body moves as Roblox moves it: the LinearVelocity's own force limits, gravity 196.2 in the air, the
-- AlignOrientation a sixtieth of a second behind, the raised hull pushed out of the ground. arg[5] = "old": only print, no PASS / FAIL
local DF = Config.DrivingFeel
local OLD = arg[5] == "old"

---------------------------------------------------------------------
-- a real CFrame (the stand-in has none)
---------------------------------------------------------------------
local V = Vector3.new
local CF = {}
local function cf(p, r, u, b) return setmetatable({ Position = p, RightVector = r, UpVector = u, back = b, LookVector = -b }, CF) end
CF.__index = CF
local function rot(c, v) return c.RightVector * v.X + c.UpVector * v.Y + c.back * v.Z end
function CF.PointToWorldSpace(c, v) return c.Position + rot(c, v) end
CF.__mul = function(a, b) return cf(a.Position + rot(a, b.Position), rot(a, b.RightVector), rot(a, b.UpVector), rot(a, b.back)) end
CF.__add = function(a, v) return cf(a.Position + v, a.RightVector, a.UpVector, a.back) end
CFrame = {
	new = function(p) return cf(p or Vector3.zero, V(1, 0, 0), V(0, 1, 0), V(0, 0, 1)) end,
	fromMatrix = function(p, r, u, b) return cf(p, r, u, b) end,
	Angles = function(x, y, z)
		local cx, sx, cy, sy, cz, sz = math.cos(x), math.sin(x), math.cos(y), math.sin(y), math.cos(z), math.sin(z)
		return cf(Vector3.zero, V(cy * cz, cx * sz + sx * sy * cz, sx * sz - cx * sy * cz), V(-cy * sz, cx * cz - sx * sy * sz, sx * cz + cx * sy * sz), V(sy, -sx * cy, cx * cy))
	end,
}

---------------------------------------------------------------------
-- the ground: a height for every place. d = studs ahead of the start, x = to the right
---------------------------------------------------------------------
local ground
local function height(p) return ground(-p.Z, p.X) end
local ROAD = { Name = "Road", CanCollide = true, GetAttribute = function() return true end }
workspace.Raycast = function(_, from, way)
	local wx, wy, wz = way.X, way.Y, way.Z
	if wy >= -0.1 then return nil end
	local fx, fy, fz = from.X, from.Y, from.Z
	local function above(t) return fy + wy * t - ground(-(fz + wz * t), fx + wx * t) end
	if above(0) < 0 then return nil end
	local n = math.max(4, math.ceil((math.abs(wx) + math.abs(wz)) / 0.1))
	for i = 1, n do
		if above(i / n) <= 0 then
			local a, b = (i - 1) / n, i / n
			for _ = 1, 13 do local m = (a + b) / 2 if above(m) > 0 then a = m else b = m end end
			local x, d = fx + wx * b, -(fz + wz * b)
			local y = ground(d, x)
			-- the slope along and across, never up the face of a step
			local function slope(dd, dx)
				local g = (ground(d + dd, x + dx) - y) / 0.02
				if math.abs(g) > 1.5 then g = (y - ground(d - dd, x - dx)) / 0.02 end
				return math.abs(g) > 1.5 and 0 or g
			end
			return { Distance = way.Magnitude * b, Position = V(x, y, -d), Normal = V(-slope(0, 0.02), 1, slope(0.02, 0)).Unit, Material = Enum.Material.Asphalt, Instance = ROAD }
		end
	end
	return nil
end
-- straight pieces: { d, height }...
local function pieces(list)
	return function(d)
		if d <= list[1][1] then return list[1][2] end
		for i = 2, #list do
			local a, b = list[i - 1], list[i]
			if d <= b[1] then return a[2] + (b[2] - a[2]) * (d - a[1]) / math.max(b[1] - a[1], 1e-9) end
		end
		return list[#list][2]
	end
end
local FAR = 4000
PROFILES = {
	{ "foot 15%", pieces({ { 60, 0 }, { 120, 9 }, { FAR, 9 } }), 60, 120 },
	{ "crest 15%", pieces({ { 60, 0 }, { 120, -9 }, { FAR, -9 } }), 60, 115 },
	{ "dip 15%", pieces({ { 0, 0 }, { 60, -9 }, { FAR, -9 } }), 45, 100 },
	{ "garage up 30%", pieces({ { 60, 0 }, { 110, 15 }, { FAR, 15 } }), 60, 110 },
	{ "garage down 30%", pieces({ { 60, 0 }, { 110, -15 }, { FAR, -15 } }), 60, 105 },
	{ "over the top 12%", pieces({ { 0, 0 }, { 80, 9.6 }, { 160, 0 }, { FAR, 0 } }), 70, 150 },
	{ "short hump", pieces({ { 60, 0 }, { 63, 0.5 }, { 65, 0.5 }, { 68, 0 }, { FAR, 0 } }), 55, 110 },
	{ "kerb", pieces({ { 60, 0 }, { 60, 0.6 }, { FAR, 0.6 } }), 55, 110 },
	{ "stud, left wheels", function(d, x) return x < 0 and d > 60 and d < 61.5 and 0.5 or 0 end, 55, 110 },
	-- a 10% slope of road boxes 16 studs long, every second one 0.12 higher, with a crack of 0.15 between them that goes right through
	{ "joints and cracks", function(d) return d < 40 and 0 or (d - 40) * 0.1 + (math.floor(d / 16) % 2) * 0.12 - (d % 16 < 0.15 and 25 or 0) end, 60, 130,
		function(d) return d < 40 and 0 or (d - 40) * 0.1 + 0.06 end },
	{ "side slope 12%", function(d, x) return d < 60 and 0 or math.min(d - 60, 20) / 20 * x * 0.12 end, 55, 130 },
}
EXTRA = {
	{ "wide gap", function(d) return d > 60 and d < 60.9 and -3 or 0 end, 55, 100, function() return 0 end },
	{ "ledge of 3", pieces({ { 60, 0 }, { 60, -3 }, { FAR, -3 } }), 45, 110 },
	{ "quay", function(d) return d > 60 and -30 or 0 end, 45, 62 },
	{ "ramp at an angle", function(d, x) return math.clamp((d + x - 60) * 0.15, 0, 8) end, 40, 100 },
	{ "up in reverse", pieces({ { -160, 15 }, { -60, 0 }, { FAR, 0 } }), -150, -60, back = true },
}
-- two real places, heights along the road, read by raycasts in the map (Edit, 27 Dec 2026)
local function real(at, list, every)
	local pts = {}
	for i, y in ipairs(list) do pts[i] = { at + i * (every or 2), y } end
	return pieces(pts)
end
REAL = {
	{ "real flyover 10%", real(40, { -8.84, -7.85, -6.87, -5.89, -4.9, -3.92, -2.94, -1.96, -0.98, 0, 0.98, 1.97, 2.92, 3.85, 4.69, 5.49, 6.09, 6.61, 6.99 }, 10), 50, 225 }, -- 36982, 43719 (every 10)
	{ "real lip 26%", real(20, { -2.65, -2.54, -2.43, -2.32, -2.21, -2.1, -1.99, -1.87, -1.76, -1.65, -1.54, -1.43, -1.32, -1.21, -1.05, -0.52, 0, 0.52, 0.99, 1, 1, 1, 1, 1, 1.01, 1.01, 1.02, 1.02, 1.03, 1.03, 1.04, 1.04, 1.05, 1.05, 1.06, 1.06, 1.07, 1.08, 1.08, 1.14, 1.23, 1.31, 1.39, 1.48, 1.58, 1.69, 1.8 }), 45, 110 }, -- 35056, 45958
}
local RAMP = pieces({ { 0, 0 }, { 60, 0 }, { 110, 13.4 }, { 110, 0 }, { FAR, 0 } }) -- a jump: 15 degrees up, then 13 studs of nothing

---------------------------------------------------------------------
-- a car on its real wheels, and a frame of Roblox's physics
---------------------------------------------------------------------
local H, L = 0, 0
local function start(id, speed, at)
	at = at or 0
	local to = ground
	ground = function() return 0 end
	local v = R.rolling(id, speed)
	ground = to
	local d = CarBuilder.getDims(s.spec.Class, id)
	H, L = d.H, d.L
	s.halfHeight, s.width = H / 2, d.W
	local rr = d.wheelR
	for _, c in ipairs(s.corners) do
		c.at = V(c.left and -d.W / 2 + d.inset or d.W / 2 - d.inset, rr - H / 2, c.front and -d.wb / 2 or d.wb / 2)
		c.rest, c.radius, c.gap, c.travel, c.y, c.last, c.nrm, c.edge, c.fall = rr + 0.025, rr, 0, 0, nil, nil, nil, nil, 0
	end
	s.lv, s.ao, s.gapSm, s.groundUp, s.groundDist, s.airT, s.airVy, s.pitch, s.pitchVel, s.roll, s.rollVel = {}, {}, nil, Vector3.yAxis, nil, 0, 0, 0, 0, 0, 0
	local f, b = ground(at + d.wb / 2, 0), ground(at - d.wb / 2, 0)
	local lie = math.atan(f - b, d.wb)
	s.groundUp = V(0, math.cos(lie), math.sin(lie))
	s.root.Position = V(0, (f + b) / 2 + H / 2 / math.cos(lie), -at)
	s.root.CFrame = CFrame.new(s.root.Position) * CFrame.Angles(lie, 0, 0)
	s.root.AssemblyLinearVelocity = V(0, v * math.tan(lie), -v)
	s.lastCommand = V(0, 0, -v)
	s.vel = V(0, 0, -v)
	return v
end
local hull = 0
local function frame(dt)
	R.tick(dt)
	Driving.step(dt)
	local root, lv = s.root, s.lv
	local pos, c, v = root.Position, root.CFrame, root.AssemblyLinearVelocity
	local subs = math.floor(dt * 240 + 0.5)
	local h = dt / subs
	local vector = lv.VelocityConstraintMode == Enum.VelocityConstraintMode.Vector
	local want = s.ao.CFrame
	for _ = 1, subs do
		local y = v.Y - 196.2 * h
		if vector then
			local lim = lv.MaxAxesForce.Y / root.AssemblyMass * h
			y = y + math.clamp(lv.VectorVelocity.Y - y, -lim, lim)
		end
		v = V(s.vel.X, y, s.vel.Z)
		pos = pos + v * h
		local k = 1 - math.exp(-60 * h)
		local up = (c.UpVector + (want.UpVector - c.UpVector) * k).Unit
		local back = c.back + (want.back - c.back) * k
		back = (back - up * back:Dot(up)).Unit
		c = cf(pos, up:Cross(back), up, back)
		-- the hull (raised HullLift over the car's bottom) can't be in the ground
		local deep = 0
		for _, z in ipairs({ -L / 2, -L / 4, 0, L / 4, L / 2 }) do
			local p = c:PointToWorldSpace(V(0, -H / 2 + DF.HullLift, z))
			deep = math.max(deep, height(p) - p.Y)
		end
		if deep > 0 then
			hull = math.max(hull, deep)
			pos = pos + V(0, deep, 0)
			v = V(v.X, math.max(v.Y, 0), v.Z)
			c = cf(pos, c.RightVector, c.UpVector, c.back)
		end
	end
	root.Position, root.CFrame, root.AssemblyLinearVelocity = pos, c, v
end
R.wheelsOf = function()
	local air, dig = 0, 0
	local sp = s.susp
	for _, w in ipairs(s.corners) do
		local p = s.root.CFrame:PointToWorldSpace(w.at)
		local gap = p.Y - math.max(height(p), height(p + V(0, 0, 0.3))) - w.rest -- (over zero: the road is lower than the wheel at rest)
		air, dig = math.max(air, gap - sp.droop), math.max(dig, -gap - sp.bump)
	end
	return air, dig
end
local function noseUp() local l = s.root.CFrame.LookVector return math.deg(math.asin(l.Y)) end

-- one drive over a profile. Returns: the biggest angle between body and road (degrees), seconds of it over 3 degrees, the biggest gap under
-- a drooped wheel, the biggest dig (a wheel or the hull into the road), seconds with no wheel on the road, the biggest lean, the biggest change of
-- the nose's angle in a frame's worth of 1/60 s against the road's own (jitter), how far the body jumped over its ride height
function R.over(id, speed, prof, fps, log)
	ground = prof[2]
	local lead = speed <= 10 and 14 or 35 -- (studs of flat road before and after)
	start(id, speed, prof.back and prof[4] + lead or prof[3] - lead)
	hull = 0
	local dt = 1 / fps
	local ideal = prof[5] or prof[2] -- (the road without its cracks)
	local wb = CarBuilder.getDims(s.spec.Class, id).wb
	local out = { ang = 0, late = 0, air = 0, dig = 0, off = 0, lean = 0, jit = 0, high = 0 }
	local last, lastRoad
	local v0 = s.vel.Magnitude
	if prof.back then s.vel = -s.vel s.lastCommand, s.root.AssemblyLinearVelocity = s.vel, s.vel end
	for i = 1, math.ceil((prof[4] - prof[3] + 2 * lead) / v0 / dt) do
		s.vel = s.vel * (v0 / math.max(s.vel.Magnitude, 1))
		R.want.throttle = prof.back and 0 or 0.3
		frame(dt)
		local d = -s.root.Position.Z
		local road = math.deg(math.atan(ideal(d + wb / 2, 0) - ideal(d - wb / 2, 0), wb))
		local nose = noseUp() - math.deg(s.pitch) -- (without the squat and dive of its own springs)
		local air, dig = R.wheelsOf()
		if d > prof[3] - 25 and d < prof[4] + 25 then
			local e = nose - road
			out.ang = math.max(out.ang, math.abs(e))
			if math.abs(e) > 3 then out.late = out.late + dt end
			out.air, out.dig = math.max(out.air, air), math.max(out.dig, dig, hull)
			if not s.grounded then out.off = out.off + dt end
			out.lean = math.max(out.lean, math.abs(math.deg(math.asin(s.root.CFrame.RightVector.Y))))
			local tall = s.root.Position.Y - (ideal(d + wb / 2, 0) + ideal(d - wb / 2, 0)) / 2 - H / 2
			out.high = math.max(out.high, tall)
			if last then out.jit = math.max(out.jit, math.abs((noseUp() - last) - (road - lastRoad))) end
			if log then print(string.format("d %.1f road %.1f nose %.1f pitch %.1f | tall %.2f air %.2f dig %.2f vy %.1f on %s", d, road, nose, math.deg(s.pitch), tall, air, dig, s.root.AssemblyLinearVelocity.Y, tostring(s.grounded))) end
		end
		last, lastRoad = noseUp(), road
	end
	return out
end
-- the jump: seconds in the air, the biggest angle between the nose and the way it flies, how it lies 0.5 s after it is down again
function R.jump(id, speed, fps, log)
	ground = RAMP
	start(id, speed)
	hull = 0
	local dt, air, off, down, after, top = 1 / fps, 0, 0, nil, 0, 0
	local v0 = s.vel.Magnitude
	for i = 1, 6 * fps do
		s.vel = s.vel * (v0 / math.max(s.vel.Magnitude, 1))
		R.want.throttle = 0.3
		frame(dt)
		local d, vy = -s.root.Position.Z, s.root.AssemblyLinearVelocity.Y
		if d > 110 then
			if not s.grounded then
				air = air + dt
				off = math.max(off, math.abs(noseUp() - math.deg(math.atan(vy, v0))))
				top = math.max(top, s.root.Position.Y)
			elseif air > 0 and not down and d > 120 then down = i end
			if log then print(string.format("d %.1f nose %.1f arc %.1f y %.2f vy %.1f on %s", d, noseUp(), math.deg(math.atan(vy, v0)), s.root.Position.Y - H / 2, vy, tostring(s.grounded))) end
		end
		if down and i > down + 0.5 * fps then after = math.max(after, math.abs(noseUp() - math.deg(s.pitch)), math.abs(s.root.Position.Y - H / 2) * 5) end
		if down and i > down + fps then break end
	end
	return air, off, after, hull, top
end
-- standing on a 15% slope with the brake on: studs it creeps in 2 s, degrees off the slope, how much it still moves up and down
function R.stand(id, fps)
	ground = function(d) return d * 0.15 end
	start(id, 1)
	s.vel, s.root.AssemblyLinearVelocity, s.lastCommand = Vector3.zero, Vector3.zero, Vector3.zero
	R.want.throttle, R.want.brake = 0, 0
	local at, lo, hi = nil, 99, -99
	for i = 1, 3 * fps do
		frame(1 / fps)
		if i == fps then at = s.root.Position end
		if i > fps then lo, hi = math.min(lo, s.root.Position.Y), math.max(hi, s.root.Position.Y) end
	end
	return (s.root.Position - at).Magnitude, math.abs(noseUp() - math.deg(s.pitch) - math.deg(math.atan(0.15))), hi - lo
end
if arg[5] == "lab" then dofile(arg[6]) return end
dofile((arg[0]:gsub("test_steering%.lua$", "test_slopes_checks.lua")))
