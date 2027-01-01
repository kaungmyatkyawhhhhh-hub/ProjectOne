-- test_steering.lua: the car's real step (client/Driving/Step.lua), its real input reading and tuning (cut out of Driving/init.lua) and
-- the real tyre model, on a flat road, under plain Lua 5.4. Run by test_steering.py.  arg: modules folder, roblox.lua, "table" or ""
collectgarbage("incremental", 1000, 400) -- (memory is cheap here, tidying up all the time is not)
local DIR, SHOW = arg[1], arg[3]
R = dofile(arg[2])
local tostr = tostring
local loaded = {}
local function read(name) local f = io.open(DIR .. "/" .. name .. ".lua") if not f then return nil end local t = f:read("a") f:close() return t end
local sharedAt = script.Parent
function require(name)
	if loaded[name] ~= nil then return loaded[name] end
	local text = assert(read(name), "no module " .. tostr(name))
	local keep = script
	script = { Parent = sharedAt, Name = name }
	loaded[name] = assert(load(text, "@" .. name))()
	script = keep
	return loaded[name]
end
Config, CarPhysics, Cars, CarStats, CarBuilder, CrimeData = require("Config"), require("CarPhysics"), require("Cars"), require("CarStats"), require("CarBuilder"), require("CrimeData")
FlameRule = require("FlameRule")
flameLook = function() end
local DF = Config.DrivingFeel
loaded.Traffic = { laneAt = function() return nil end, near = function() return {} end }

---------------------------------------------------------------------
-- the world: a flat road at height 0
---------------------------------------------------------------------
local nothing = setmetatable({}, { __index = function() return function() return nil end end })
local now = 100
os.clock = function() return now end
getmetatable(Vector3.zero).Lerp = function(a, b, k) return a + (b - a) * k end
local ROAD = { Name = "Road", CanCollide = true, GetAttribute = function() return true end }
local ASPHALT = Enum.Material.Asphalt
workspace = {
	FindFirstChild = function() return nil end,
	GetPartBoundsInBox = function() return {} end,
	Raycast = function(_, from, way)
		if way.Y >= -0.1 or from.Y + way.Y > 0 then return nil end
		return { Distance = from.Y, Position = Vector3.new(from.X, 0, from.Z), Normal = Vector3.yAxis, Material = ASPHALT, Instance = ROAD }
	end,
}
player = { GetAttribute = function(_, k) return R.attr[k] end, SetAttribute = function(_, k, v) R.attr[k] = v end }
R.attr = {}
Players = { LocalPlayer = player }
RunService = { IsStudio = function() return R.studio == true end }
local keys, pad = {}, nil
UserInputService = {
	GetFocusedTextBox = function() return nil end,
	IsKeyDown = function(_, k) return keys[k.Name] == true end,
	GetGamepadState = function() return { { KeyCode = Enum.KeyCode.Thumbstick1, Position = Vector3.new(pad or 0, 0, 0) } } end,
}
local said = nil
UI = setmetatable({ touch = { throttle = 0, brake = 0, steer = 0, handbrake = false }, isGarageOpen = function() return false end, toast = function(t) said = t end }, { __index = function() return function() end end })
Audio = nothing
nitroHud = function() end
Driving = { inputEnabled = true, assist = 1, tcMode = 2, escMode = 2, abs = true, help = 1, wet = 0, timeK = 1, reset = function() error("the car fell out of the world") end }
gearsNow = function() return curP.gears end
assert(load(read("ReadInput"), "@ReadInput"))()
TyreSound = require("TyreSound")
assert(load(read("Tune"), "@Tune"))()

local function forwardFromYaw(y) return Vector3.new(-math.sin(y), 0, -math.cos(y)) end
local want = { throttle = 0, brake = 0, own = false } -- (own: the pedals come from the keys too)
local E = setmetatable({
	Audio = Audio, CarPhysics = CarPhysics, Config = Config, DashGauges = {}, Driving = Driving, Players = Players, RunService = RunService, UI = UI,
	FlameRule = FlameRule, HARD_SURFACE = { [ASPHALT] = true }, LOOSE_SURFACE = {}, WaterRescue = { Every = 1e9 }, rayParams = {}, roadOverlap = {}, roadRay = {},
	cruisePedals = function(_, t, b) return t, b end,
	evPull = CarPhysics.evPull, torqueCurve = CarPhysics.torqueCurve,
	gearHi = function(g) return CarPhysics.gearHi(curP, g) end, gearMul = function(g) return CarPhysics.gearMul(curP, g) end, gearsNow = gearsNow,
	forwardFromYaw = forwardFromYaw, yawFromLook = function(v) return math.atan(-v.X, -v.Z) end,
	nitroHeld = function() return false end,
	readInput = function()
		local t, b, st, hand, clutch = readInput()
		if want.own then return t, b, st, hand, clutch end
		return want.throttle, want.brake, st, want.hand or hand, clutch
	end,
	get_state = function() return state end, get_curP = function() return curP end,
	get_keyThrottle = function() return want.own and keyThrottle end,
	get_steerFine = function() return steerFine == true end,
}, { __index = function() return function() return nil end end })
script = { Parent = { Parent = sharedAt } }
assert(load(read("Step"), "@Step"))()(E)

---------------------------------------------------------------------
-- a car
---------------------------------------------------------------------
local function car(id, opt)
	opt = opt or {}
	spec = assert(Cars.get(id), id)
	local dims = CarBuilder.getDims(spec.Class, id)
	keys, pad, said, R.attr, R.studio = {}, nil, nil, {}, false
	want.throttle, want.brake, want.own, want.hand = 0, 0, false, false
	Driving.wet, Driving.tcMode, Driving.escMode, Driving.help, UI.isTouch = opt.wet or 0, opt.tc or 2, 2, 1, false
	local root = { Position = Vector3.new(0, 2, 0), AssemblyLinearVelocity = Vector3.zero, AssemblyMass = 100, Parent = true, SetAttribute = function() end }
	local corners = {}
	for _, f in ipairs({ true, false }) do
		for _, l in ipairs({ true, false }) do
			corners[#corners + 1] = { at = Vector3.new(l and -2.4 or 2.4, 0, f and -dims.wb / 2 or dims.wb / 2), rest = 2, front = f, left = l, travel = 0 }
		end
	end
	local engine = setmetatable({}, { __index = function() return function() end end })
	local V0 = Vector3.zero
	s = {
		brakeAxle = 0, axAxle = 0, gripF = 1, gripR = 1, thrRamp = 0, limitT = 0, smokeF = 0, smokeR = 0, tcFlashT = 0, model = { GetAttribute = function() return nil end }, root = root, spec = spec, lv = {}, ao = {},
		corners = corners, susp = DF.Suspension[spec.Class], stopT = 0, topSpeed = 1, accel = 1, wheelbase = dims.wb, halfHeight = 2, width = 5.5, yaw = 0, vel = V0, steer = 0,
		lastCommand = V0, lastCrash = 0, grounded = true, roll = 0, pitch = 0, camLag = 0, gripK = 1, sputter = 0, misT = 2,
		report = { red = 0, launch = 0, drift = 0, burn = 0, hard = 0, thr = 0, n = 0, hits = {} }, redHold = 0, scrapeT = { [1] = 0, [-1] = 0 }, scrapeU = { [1] = 0, [-1] = 0 }, rashT = 0,
		shake = 0, gear = "N", rpm = 0, engine = engine, throttle = 0, slip = 0, flames = {}, throttleIn = 0, pops = 0, popTimer = 0, ignition = true, engineOn = true, cranking = 0,
		manual = opt.manual == true and not spec.Electric, mgear = opt.manual and 1 or 0, clutch = false, freeRpm = 0, launch = 0, parkBrake = false, tc = opt.tc ~= 0, agear = 1, shiftT = 0, nextGear = 1,
		electric = spec.Electric == true, powerK = 1, dragC = 0, brakeIn = 0, pitchVel = 0, rollVel = 0, lonG = 0, latG = 0, headVel = V0, screech = 0, chirp = 0, launchReady = false,
		launchClean = 0, burnArmed = false, burnout = false, driftTyres = false, weightK = 1, brakeK = 1, shiftK = 1, steerK = 1, driftK = 0, launchK = 1.15, launchRev = 0.62, bumpK = 1, downK = 0,
		rallyK = 0, rideDrop = 0, rideWant = 0, popLoud = false, flameLevel = 0, nitroDrain = 1, lonGReal = 0, yawRate = 0, groundUp = Vector3.yAxis, fovPunch = 0, blurPulse = 0, keyHold = 0, launchT = 0, launchPush = 0,
		cls = DF.ClassFeel[spec.Class] or DF.ClassFeel.Sedan, drive = DF.AllDrive[id] and "AWD" or DF.FrontDrive[id] and "FWD" or "RWD", drifting = false, driftAngle = 0, driftCalm = 0,
		flameRule = FlameRule.new(FlameRule.row(spec.Id, spec.BaseId, 7000), 0, false), steerV = 0, biteK = 1,
		absT = 0, airT = 0, airVy = 0, nitro = 0.5, boosting = false, skidT = 0,
	}
	state, curP = s, nil
	model = { GetAttribute = function(_, k) return k == "CarId" and id or nil end }
	applyTune()
	if opt.tc == 0 and opt.drift then s.driftTyres = true end
	root.CFrame = { UpVector = Vector3.yAxis, PointToWorldSpace = function(_, v)
		local f = forwardFromYaw(s.yaw)
		local p = root.Position
		return Vector3.new(p.X - f.Z * v.X - f.X * v.Z, p.Y + v.Y, p.Z + f.X * v.X - f.Z * v.Z)
	end }
	return s
end
-- one frame of dt seconds: the step, then the body goes where it was told to
local function frame(dt)
	now = now + dt
	Driving.step(dt)
	local v = s.vel
	s.root.AssemblyLinearVelocity = v
	s.root.Position = s.root.Position + v * dt
	assert(v.X == v.X and s.yaw == s.yaw, "not a number")
end
local function mph(x) return x * 0.783 end
local function fwdOf() return s.vel:Dot(forwardFromYaw(s.yaw)) end
local function slide() local f, r = forwardFromYaw(s.yaw), Vector3.new(math.cos(s.yaw), 0, -math.sin(s.yaw)) return math.deg(math.atan(s.vel:Dot(r), math.max(s.vel:Dot(f), 1))) end
-- rolling straight ahead at a speed (mph), settled in its gear
local FPS = 60
local function rolling(id, speed, opt)
	car(id, opt)
	local v = math.min(speed / 0.783, s.topSpeed * 0.96)
	s.vel = forwardFromYaw(0) * v
	s.root.AssemblyLinearVelocity, s.lastCommand = s.vel, s.vel
	for g = 1, curP.gears do if v / s.topSpeed < CarPhysics.gearHi(curP, g) * 0.8 then s.agear = g break end s.agear = g end
	for i = 1, 15 do s.keep = v want.throttle = math.clamp(0.35 + (v - fwdOf()) * 0.25, 0, 1) frame(1 / 60) end
	s.root.Position, s.yaw, s.yawRate, s.steer, s.keyHold, s.steerV = Vector3.new(0, 2, 0), 0, 0, 0, 0, 0
	s.vel = forwardFromYaw(0) * v
	s.root.AssemblyLinearVelocity, s.lastCommand = s.vel, s.vel
	return v
end
local function press(k) keys.A, keys.D = k == -1, k == 1 end
-- plan(t) -> -1 / 0 / 1; the speed is held with the gas. each(t) after every frame
local function drive(seconds, plan, each, fps)
	local dt = 1 / (fps or FPS)
	for i = 0, math.floor(seconds / dt + 0.5) - 1 do
		local t = i * dt
		press(plan(t + 1e-6))
		if s.keep then want.throttle = math.clamp(0.35 + (s.keep - fwdOf()) * 0.25, 0, 1) end
		frame(dt)
		if each then each(t + dt) end
	end
end
local function heading() return -math.deg(s.yaw) end -- (right +)

---------------------------------------------------------------------
-- the measurements
---------------------------------------------------------------------
local M = {}
-- taps: { from, to, key }...: degrees of heading `after` seconds later
function M.taps(id, speed, list, opt, fps)
	rolling(id, speed, opt)
	drive(1.6, function(t) for _, p in ipairs(list) do if t >= p[1] and t < p[2] then return p[3] end end return 0 end, nil, fps)
	return heading()
end
function M.tap(id, speed, len, opt, fps) return M.taps(id, speed, { { 0, len or 0.08, 1 } }, opt, fps) end
-- a held key. The turning rate is the way the car really goes (its path), not where the nose points. Returns: s to 90% of the turning rate, that rate
-- (degrees/s, 0.8 to 1.2 s), the biggest slide, the biggest jump of the front wheels in a frame, studs to the side after 1 s, the nose's rate,
-- the biggest step of the steering wheel in a frame (share of its turn), s to opt.reach degrees/s
function M.hold(id, speed, opt, seconds, fps)
	rolling(id, speed, opt)
	local rate, n, log, big, jump, last, nose, was, side, hand, st = 0, 0, {}, 0, 0, 0, 0, 0, 0, 0, 0
	drive(seconds or 1.2, function() return 1 end, function(t)
		local dir = math.deg(math.atan(s.vel.X, -s.vel.Z))
		local r = ((dir - was + 180) % 360 - 180) * (fps or FPS)
		was = dir
		if t <= 1.001 then side = s.root.Position.X end
		log[#log + 1] = { t, r }
		if t >= 0.8 and t <= 1.2 then rate, n, nose = rate + r, n + 1, nose + math.deg(s.yawRate) end
		big = math.max(big, math.abs(slide()))
		local d = s.axleOut and s.axleOut.delta or 0
		hand, st = math.max(hand, math.abs(s.steer - st)), s.steer
		jump, last = math.max(jump, math.abs(math.deg(d - last))), d
	end, fps)
	rate, nose = rate / n, nose / n
	local reach = 9
	for i = #log, 1, -1 do if opt and opt.reach and log[i][2] >= opt.reach then reach = log[i][1] end end
	for _, p in ipairs(log) do if p[2] >= rate * 0.9 then return p[1], rate, big, jump, side, nose, hand, reach end end
	return 9, rate, big, jump, side, nose, hand, reach
end
-- how smooth the car turns: the biggest jerk of the sideways pull (g per second, over 1/20 s: what a player feels as a kick) when a key is
-- pressed, let go, and changed for the other one; and how even the way in is: the share of the turning that comes in its fastest 0.05 s
function M.smooth(id, speed, opt)
	rolling(id, speed, opt)
	local g, most, lump = {}, { 0, 0, 0 }, 0
	drive(3, function(t) return t < 1 and 1 or t < 1.8 and 0 or t < 2.4 and 1 or -1 end, function(t)
		g[#g + 1] = s.yawRate * s.vel.Magnitude / DF.G
		local n = #g
		if n > 3 then
			local d = math.abs(g[n] - g[n - 3])
			local k = t < 1.02 and 1 or t < 1.8 and 2 or t > 2.42 and 3
			if k then most[k] = math.max(most[k], d * 20) end
			if t < 1.02 then lump = math.max(lump, d) end
		end
	end)
	return most[1], most[2], most[3], lump / math.max(math.abs(g[60]), 0.01)
end
-- a quick left-right, then hands off: the turning rate and slide left, the biggest slide
function M.flick(id, speed, opt)
	rolling(id, speed, opt)
	local big = 0
	drive(2.4, function(t) return t < 0.35 and -1 or t < 0.8 and 1 or t < 1 and -1 or 0 end, function() big = math.max(big, math.abs(slide())) end)
	return math.abs(math.deg(s.yawRate)), math.abs(slide()), big
end
-- a lane change of 12 studs by a practised driver: D for a while, nothing, A until the car runs straight again, then taps of 0.08 s for what is
-- left (0.2 s of reaction, one look every 0.4 s); the best of a few lengths. Returns the seconds until the car stays within 1.5 studs of
-- the new line (4 = never) and how far it ran over it: the mean of 11, 12 and 13 studs (one distance alone hangs on a single frame)
local function lane(id, speed, opt, WIDE)
	local best = { 99, 0 }
	local function go(a, w, b, long, each, tidy)
		rolling(id, speed, opt)
		local seen, look, tap = {}, a + w + b + 0.15, 0
		drive(long, function(t)
			if t < a then return 1 elseif t < a + w then return 0 elseif t < a + w + b then return -1 end
			if tidy and t >= look then
				local old = seen[#seen - 11]
				local e = WIDE - old[1] - old[2] * 0.7
				tap, look = math.abs(e) > 1 and (e > 0 and 1 or -1) or 0, t + 0.4
			end
			return look - t > 0.32 and tap or 0
		end, function(t) seen[#seen + 1] = { s.root.Position.X, s.vel.X } if each then each(t) end end)
		return s.root.Position.X, s.vel.X
	end
	for _, a in ipairs({ 0.1, 0.15, 0.2, 0.25, 0.3, 0.4 }) do
		local lo, hi, x, v = 0, 0.7, 0, 0
		for _ = 1, 6 do
			local b = (lo + hi) / 2
			x, v = go(a, 0, b, a + b + 0.6)
			if v > 0 then lo = b else hi = b end
		end
		local b, mid = (lo + hi) / 2, 0
		go(a, 0.4, 0, a + 0.4, function() mid = s.vel.X end)
		if x < WIDE and mid > 1 then
			local last, far = 0, 0
			go(a, (WIDE - x) / mid, b, 4, function(t)
				local off = s.root.Position.X - WIDE
				far = math.max(far, off)
				if math.abs(off) > 1.5 then last = t end
			end, true)
			if last < best[1] then best = { last, far } end
		end
	end
	return best[1], best[2]
end
function M.lane(id, speed, opt)
	local time, over = 0, 0
	for wide = 11, 13 do
		local t, o = lane(id, speed, opt, wide)
		time, over = time + t / 3, over + o / 3
	end
	return time, over
end
-- a U-turn from 15 mph: seconds to 170 degrees and its width
function M.uturn(id)
	rolling(id, 15)
	local t1, wide = 9, 0
	drive(8, function() return 1 end, function(t) if t1 == 9 then wide = math.max(wide, s.root.Position.X) if heading() >= 170 then t1 = t end end end)
	return t1, wide
end
-- a drift: turn in, handbrake, then hold it on the gas and countersteer (the same hands both times): the angle over time
function M.drift(id, speed)
	rolling(id, speed, { tc = 0, drift = true })
	s.keep = nil
	want.throttle = 0.8
	local most, sum, n, held = 0, 0, 0, 0
	drive(4, function(t)
		want.hand = t > 0.25 and t < 0.75
		if t < 0.75 then return 1 end
		local a = -slide()
		return a > 28 and -1 or a < 18 and 1 or 0
	end, function(t)
		local a = math.abs(slide())
		most = math.max(most, a)
		if t > 0.75 then sum, n = sum + a, n + 1 end
		if s.drifting then held = held + 1 / FPS end
	end)
	return most, sum / n, held, mph(fwdOf())
end
-- 0-60 mph from the gas / the let-go. how: "gas" = just floored; "launch" = brake and gas held 1.2 s, then the brake let go. The others get there
-- differently: "brakeFirst" (the brake 1 s before the gas: the car begins to reverse), "gasFirst" (rolling off, then the brake), "stick" (half-pressed
-- triggers of a controller), "button" (a phone's LAUNCH, the thumb on GAS half a second after letting go). Returns seconds, notes
function M.zero60(id, how, opt)
	opt = opt or {}
	car(id, opt)
	want.own = how ~= "stick"
	local dt, touch = 1 / FPS, UI.touch
	touch.brake, touch.throttle, touch.launch, touch.launchGo = 0, 0, false, nil
	local note = { ready = false, rpmLo = 9, rpmHi = 0, squat = 0, cryT = 0, launched = false }
	local function pedals(gas, brake) keys.W, keys.S, want.throttle, want.brake = gas > 0, brake > 0, gas, brake end
	for i = 1, 20 do frame(dt) end
	if how ~= "gas" then
		if how == "brakeFirst" then pedals(0, 1) for i = 1, FPS do frame(dt) end end
		if how == "gasFirst" then pedals(1, 0) for i = 1, FPS // 2 do frame(dt) end end
		if how == "button" then touch.launch = true elseif how == "stick" then pedals(0.7, 0.7) else pedals(1, 1) end
		for i = 1, math.floor((opt.held or 1.2) * FPS) do
			frame(dt)
			if i > 40 then note.rpmLo, note.rpmHi = math.min(note.rpmLo, s.rpm), math.max(note.rpmHi, s.rpm) end
		end
		note.ready, note.still = s.launchReady, math.abs(fwdOf()) < 0.01
	end
	if how == "button" then touch.launch, touch.launchGo = false, os.clock() + 1.2 elseif how == "stick" then pedals(0.4, 0.2) else pedals(1, 0) end
	local out, at = 40, s.root.Position
	for i = 1, 25 * FPS do
		frame(dt)
		if how == "stick" and i == 3 then pedals(1, 0) end
		if how == "button" and i == 30 then touch.throttle = 1 end
		if s.manual and s.rpm > 0.93 and s.mgear < curP.gears and s.shiftT <= 0 then s.mgear = s.mgear + 1 s.shiftT, s.nextGear = 0.1 * s.shiftK, s.mgear end
		if i <= 2 then note.launched = note.launched or s.launch > 0 end
		if i <= 40 then note.squat = math.max(note.squat, math.deg(s.pitch)) end
		if s.screech >= 1 then note.cryT = i * dt end
		if i == FPS then note.v1, note.x1 = mph(fwdOf()), (s.root.Position - at).Magnitude end
		if mph(fwdOf()) >= 60 then out = i * dt break end
	end
	touch.brake, touch.throttle, touch.launchGo = 0, 0, nil
	return out, note
end
R.M, R.car, R.rolling, R.frame, R.keys, R.drive, R.heading, R.slide = M, car, rolling, frame, function(k, v) keys[k] = v end, drive, heading, slide
R.setPad = function(x) pad = x UserInputService.GamepadEnabled = x ~= nil end
R.tick = function(dt) now = now + dt end
R.want, R.said = want, function() return said end
CARS = { { "toyoka_ae86", "starter" }, { "bnw_330i_g20", "sedan" }, { "nisun_350z", "coupe" }, { "bugotti_chiron", "hypercar" } }
dofile(arg[4])
