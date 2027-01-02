--!strict
-- The small engine model behind every dial and dash screen of the player's OWN car (27 Dec 2026, moved out of R34Mfd.step).
-- The game has no engine under the bonnet, so the readings are made from what it does have: the revs, the throttle, the
-- speed and the time since the start. Warm-up (sped up: about a minute, not five), load, cooling air, turbo lag.
-- Driving/Render.lua calls EngineSim.frame once a frame, before the dials and the screens. Pure numbers: no parts, no
-- instances, nothing runs when nobody drives.
--
-- FOR OTHER MODULES (dials, middle screens, gauge pods): read EngineSim.now fresh each time (each car has its own table,
-- so don't keep it in a variable) and never write to it. It is always there and never holds a nil, also before the first drive:
--   water   deg C, coolant          (32 cold, 86-92 warm, up to ~100 after hard driving)
--   oil     deg C, engine oil       (follows the water slowly; 90-100 cruising, up to ~120 flat out)
--   oilp    bar, oil pressure       (0 with the engine off, 1-2 idling warm, 4-6 at speed; higher while cold)
--   boost   bar over the outside air (below 0 = vacuum off the throttle; always 0 when turbo == false)
--   volt    V                       (12.4 off, dips while cranking, 13.8-14.3 running)
--   fuel    0..1, the real tank
--   load    0..1, how hard the engine works right now
--   on      engine running
-- and beside them:
--   turbo   true when the real car has one (no turbo: hide the boost gauge)      boostMax   bar, its full boost
--   peak    bar, the boost peak, held 4 s         rpm   the engine speed as the dials show it (0 when off)
--   redline rpm                   throttle 0..1, eased      intake, exhaust  deg C      run   seconds since the start
--   id      the car               mph                       km    kilometres since you sat down
--   charge  0..1, a hybrid's battery (0.7 and still in every other car)
-- EngineSim.lamps: what the warning lamps show: left, right (in time with the outside lamps), high, low, hand, tc (it is
-- working right now), tcoff, fuel (nearly empty), check (check engine), cruise.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CarStats = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CarStats"))

local EngineSim = {}

EngineSim.IDLE = 900 -- rpm on the dials at idle (the game's revs run 0.12 idle .. 1 limiter)
EngineSim.AMBIENT = 32 -- deg C: Yangon

-- per car: b = full boost in bar (none = no turbo), s / f = rpm where the turbo wakes up / is at full boost,
-- p = oil pressure at speed in bar, o = oil temperature flat out, w = the thermostat's water temperature,
-- j = how unsteady the idle is in rpm (carburettors and race cams more)
export type Spec = { b: number?, s: number?, f: number?, p: number, o: number, w: number, j: number }
local function na(p: number, o: number, w: number, j: number): Spec
	return { p = p, o = o, w = w, j = j }
end
local function tb(b: number, s: number, f: number, p: number, o: number, w: number, j: number): Spec
	return { b = b, s = s, f = f, p = p, o = o, w = w, j = j }
end
EngineSim.CARS = {
	-- Japan
	ronin_ct9a = tb(1.35, 2400, 3500, 5.0, 114, 86, 22),
	ronin_cz4a = tb(1.5, 2200, 3500, 5.0, 112, 88, 16),
	ronin_cp9a = tb(1.25, 2300, 3200, 5.0, 114, 86, 24),
	ronin_cp9a_champ = tb(1.35, 2300, 3200, 5.0, 114, 86, 28),
	pleiad_gdb = tb(1.2, 2600, 4000, 5.0, 114, 87, 24),
	pleiad_zc6 = na(4.8, 116, 88, 14),
	pleiad_gc8 = tb(1.1, 2700, 4000, 5.0, 114, 86, 30),
	toyoka_ae86 = na(4.5, 110, 84, 34),
	toyoka_chaser = tb(0.75, 1900, 2600, 4.8, 110, 86, 14),
	toyoka_supra_mk4 = tb(0.8, 2200, 4000, 5.0, 112, 86, 14),
	nisun_350z = na(5.0, 112, 86, 14),
	nisun_r34 = tb(1.0, 2600, 4600, 5.2, 112, 86, 18),
	nisun_gtr = tb(1.0, 2000, 3300, 5.5, 112, 88, 14),
	lexis_lfa = na(6.0, 112, 90, 16),
	lexis_lfa_circuit = na(6.0, 114, 90, 18),
	lexis_lx570 = na(4.5, 108, 88, 8),
	-- Germany and the Focus
	bnw_330i_g20 = tb(1.2, 1350, 1800, 4.8, 110, 96, 8),
	bnw_m3_e92 = na(5.5, 118, 88, 18),
	bnw_m3_f80 = tb(1.3, 1600, 2400, 5.5, 116, 90, 14),
	bnw_m4_f82 = tb(1.3, 1600, 2400, 5.5, 116, 90, 14),
	bnw_m5_e60 = na(5.5, 118, 88, 22),
	bnw_m5_f90 = tb(1.6, 1500, 2300, 5.5, 114, 92, 10),
	dearb_focus_rs = tb(1.5, 1800, 2800, 4.4, 112, 90, 14),
	bentz_sl65bs = tb(1.4, 1700, 2600, 5.0, 112, 90, 8),
	bentz_sls = na(5.5, 116, 90, 22),
	bentz_cls63s = tb(1.0, 1700, 2250, 5.0, 112, 92, 10),
	bentz_cla45 = tb(1.7, 1700, 2400, 5.0, 112, 90, 14),
	bentz_g63 = tb(0.9, 1700, 2200, 5.0, 110, 92, 10),
	fire_pumper = tb(0.9, 1300, 1900, 4.2, 104, 84, 26), -- (diesels: a rough idle)
	fire_rescue = tb(1.2, 1400, 2000, 4.5, 106, 86, 20),
	fire_ladder = tb(0.8, 1200, 1800, 4.0, 102, 82, 28),
	police_hilux = na(5.0, 108, 86, 20),
	police_mark2 = na(5.5, 112, 90, 10),
	police_crown = na(5.5, 112, 90, 8),
	bentz_gls = tb(0.9, 1500, 2300, 4.8, 106, 92, 6),
	bentz_s680 = tb(1.0, 1500, 2100, 4.8, 104, 92, 5),
	audy_r8 = na(5.5, 114, 90, 14), -- the 4.2 V8 (28 Dec)
	audy_r8_lw = na(6.0, 116, 90, 18),
	audy_r8_4s = na(6.0, 114, 90, 14),
	porsha_gt3 = na(5.0, 116, 90, 18),
	-- Britain
	mclaran_12c = tb(1.2, 1900, 3000, 5.5, 114, 92, 14),
	bentlee_contgt = tb(0.8, 1500, 2100, 5.0, 108, 92, 6),
	bentlee_bentayga = tb(1.1, 1500, 2100, 5.0, 108, 92, 7),
	astin_dbx = tb(1.2, 1700, 2400, 5.0, 110, 92, 14),
	-- the Lamborghinis
	lambrini_countach = na(6.0, 112, 84, 45),
	lambrini_lp560 = na(6.0, 114, 90, 16),
	lambrini_lp570 = na(6.0, 116, 90, 18),
	lambrini_lp640 = na(6.0, 114, 88, 22),
	lambrini_lp670 = na(6.0, 116, 88, 24),
	lambrini_lp700 = na(6.2, 114, 90, 18),
	lambrini_lp750 = na(6.2, 118, 90, 20),
	lambrini_svj = na(6.2, 118, 90, 22),
	lambrini_svj63 = na(6.2, 118, 90, 22),
	lambrini_revuelto = na(6.2, 114, 90, 16),
	lambrini_urusp = tb(1.4, 1800, 2400, 5.2, 112, 92, 14),
	lambrini_huracan = na(6.0, 114, 90, 16),
	lambrini_performante = na(6.0, 116, 90, 18),
	lambrini_sto = na(6.0, 118, 90, 20),
	lambrini_sterrato = na(6.0, 114, 90, 16),
	-- the Ferraris
	ferrara_599 = na(6.0, 114, 90, 14),
	ferrara_458spider = na(6.0, 114, 90, 18),
	ferrara_458speciale = na(6.0, 116, 90, 20),
	ferrara_california = na(5.8, 112, 90, 14),
	-- the Bugattis (four turbos)
	bugotti_veyron = tb(1.25, 1600, 2300, 5.5, 114, 92, 8),
	bugotti_veyron_sport = tb(1.5, 1700, 2500, 5.5, 116, 92, 9),
	bugotti_veyron_top = tb(1.5, 1700, 2500, 5.5, 116, 92, 9),
	bugotti_chiron = tb(1.85, 1700, 2100, 6.0, 114, 92, 8),
	bugotti_chiron_pursport = tb(1.85, 1700, 2100, 6.0, 116, 92, 9),
	bugotti_chiron_supersport = tb(1.85, 1700, 2100, 6.0, 116, 92, 9),
} :: { [string]: Spec }
EngineSim.DEFAULT = na(5.0, 110, 88, 14)
EngineSim.HYBRID = { lambrini_revuelto = true, lambrini_urusp = true } :: { [string]: boolean } -- (its battery empties flat out, fills off the throttle)

export type Now = {
	id: string,
	on: boolean,
	turbo: boolean,
	boostMax: number,
	water: number,
	oil: number,
	oilp: number,
	boost: number,
	peak: number,
	volt: number,
	fuel: number,
	load: number,
	throttle: number,
	rpm: number,
	redline: number,
	intake: number,
	exhaust: number,
	run: number,
	mph: number,
	km: number,
	charge: number,
}

-- a cold engine, everything at rest
function EngineSim.new(id: string): Now
	local spec = EngineSim.CARS[id] or EngineSim.DEFAULT
	local amb = EngineSim.AMBIENT
	return {
		id = id,
		on = false,
		turbo = spec.b ~= nil,
		boostMax = spec.b or 0,
		water = amb,
		oil = amb,
		oilp = 0,
		boost = 0,
		peak = 0,
		volt = 12.4,
		fuel = 0.8,
		load = 0,
		throttle = 0,
		rpm = 0,
		redline = CarStats.redline(id) * 1000,
		intake = amb,
		exhaust = amb,
		run = 0,
		mph = 0,
		km = 0,
		charge = 0.7,
	}
end

EngineSim.now = EngineSim.new("") -- see the top of this file
EngineSim.lamps = {
	left = false,
	right = false,
	high = false,
	low = false,
	hand = false,
	tc = false,
	tcoff = false,
	fuel = false,
	check = false,
	cruise = false,
}

local function ease(v: number, target: number, rate: number, dt: number): number
	return v + (target - v) * (1 - math.exp(-rate * dt))
end

local peakT = 0 -- (how long the boost peak has been held)

-- one step. share = the revs, 0 at idle .. 1 at the limiter; cranking = the starter is turning
function EngineSim.step(s: Now, dt: number, share: number, throttle: number, on: boolean, mph: number, fuel: number, cranking: boolean?)
	dt = math.clamp(dt, 0, 0.5)
	local spec = EngineSim.CARS[s.id] or EngineSim.DEFAULT
	local amb = EngineSim.AMBIENT
	s.fuel = math.clamp(fuel, 0, 1)
	s.mph = mph
	s.km += mph * 1.609 * dt / 3600
	local air = math.clamp(mph / 70, 0, 1) -- air through the radiators
	if not on then
		s.on, s.run, s.load = false, 0, 0
		s.throttle = ease(s.throttle, 0, 10, dt)
		s.rpm = ease(s.rpm, if cranking then 220 else 0, if cranking then 9 else 3.5, dt)
		if s.rpm < 1 then
			s.rpm = 0
		end
		s.boost = ease(s.boost, 0, 3, dt)
		s.peak = ease(s.peak, 0, 3, dt)
		s.oilp = ease(s.oilp, if cranking then 0.6 else 0, 1.6, dt)
		s.volt = ease(s.volt, if cranking then 10.4 else 12.4, if cranking then 14 else 2.5, dt)
		s.water = ease(s.water, amb, 0.004, dt)
		s.oil = ease(s.oil, amb, 0.003, dt)
		s.intake = ease(s.intake, amb, 0.05, dt)
		s.exhaust = ease(s.exhaust, amb, 0.05, dt)
		return
	end
	if not s.on then
		s.on, s.run, s.peak, peakT = true, 0, 0, 0
	end
	s.run += dt
	share = math.clamp(share, 0, 1.03)
	s.throttle = ease(s.throttle, math.clamp(throttle, 0, 1), 12, dt)
	-- the revs: a cold engine idles a few hundred higher; at idle the needle is never quite still
	local cold = math.clamp((70 - s.water) / 38, 0, 1)
	local idling = math.clamp(1 - share / 0.06, 0, 1) * (1 - s.throttle)
	local t = s.run
	local flutter = math.sin(t * 9.1) * 0.5 + math.sin(t * 5.3 + 1.7) * 0.35 + math.sin(t * 2.1 + 0.6) * 0.4
	local want = EngineSim.IDLE + share * (s.redline - EngineSim.IDLE) + idling * (spec.j * flutter * (1 + cold) + 260 * cold)
	s.rpm = if s.run < 0.7 then ease(s.rpm, want + 350 * (0.7 - s.run), 16, dt) else want -- (it flares up as it catches)
	local part = math.clamp(s.rpm / s.redline, 0, 1)
	s.load = s.throttle * (0.4 + 0.6 * part)
	-- boost: vacuum off the throttle; the turbo wakes up at `s` and is full at `f`; slow up, quick down
	if spec.b then
		local spool = math.clamp((s.rpm - (spec.s :: number)) / ((spec.f :: number) - (spec.s :: number)), 0, 1)
		local target = -0.65 * (1 - 0.25 * part) * (1 - s.throttle) ^ 1.5 + s.throttle * spec.b * spool
		s.boost = ease(s.boost, target, if target > s.boost then 1.1 + 3.4 * spool else 7, dt)
		if s.boost >= s.peak then
			s.peak, peakT = s.boost, 0
		else
			peakT += dt
			if peakT > 4 then
				s.peak = ease(s.peak, math.max(s.boost, 0), 1.5, dt)
			end
		end
	else
		s.boost, s.peak = 0, 0
	end
	if EngineSim.HYBRID[s.id] then
		s.charge = math.clamp(s.charge + (if s.throttle > 0.6 then -0.012 * s.throttle elseif s.throttle < 0.05 and mph > 5 then 0.03 else 0.004) * dt, 0.08, 1)
	end
	-- temperatures: quicker the harder it works
	s.water = ease(s.water, spec.w + 9 * s.load - 2.5 * air * (1 - s.load), 0.028 + 0.05 * s.load, dt)
	s.oil = ease(s.oil, math.max(s.water, amb) + 4 + (spec.o - spec.w - 8) * s.load, 0.018 + 0.03 * s.load, dt)
	s.oilp = ease(s.oilp, spec.p * math.min(1, 0.3 + 1.35 * math.max(part - 0.1, 0)) * (1 + 0.22 * math.clamp((70 - s.oil) / 40, 0, 1)), 3, dt)
	s.volt = ease(s.volt, 14.2 - 0.35 * math.clamp(1 - (s.rpm - 700) / 900, 0, 1) + 0.03 * flutter, 2, dt)
	s.intake = ease(s.intake, amb + 3 + 24 * math.max(s.boost, 0) + 6 * (1 - air), 0.4, dt)
	s.exhaust = ease(s.exhaust, 330 + 420 * s.load + 130 * part, 0.6, dt)
end

-- a car you come back to has cooled down, not gone back to stone cold
local kept: { [string]: { s: Now, at: number } } = {}

-- the car that is driven now: its own engine, warm or cold
function EngineSim.use(id: string)
	local now = EngineSim.now
	if now.id == id then
		return
	end
	if now.id ~= "" then
		kept[now.id] = { s = now, at = os.clock() }
	end
	local old = kept[id]
	local s = if old then old.s else EngineSim.new(id)
	if old then
		local k = math.exp(-0.004 * (os.clock() - old.at))
		s.water = EngineSim.AMBIENT + (s.water - EngineSim.AMBIENT) * k
		s.oil = EngineSim.AMBIENT + (s.oil - EngineSim.AMBIENT) * k
		s.on, s.rpm, s.oilp, s.boost, s.km, s.run = false, 0, 0, 0, 0, 0
	end
	EngineSim.now = s
end

-- Driving/Render.lua, once a frame, before the dials: `d` is Driving's own state of the car
function EngineSim.frame(d: any, dt: number, mph: number, fuel: number, check: number, cruise: boolean)
	EngineSim.use(d.spec.Id)
	if d.dialRedline then
		EngineSim.now.redline = d.dialRedline -- (a tuned or swapped engine revs further, like the speedo on the screen says)
	end
	local cranking = (d.cranking or 0) > 0
	EngineSim.step(EngineSim.now, dt, ((d.rpm or 0) - 0.12) / 0.88, d.throttle or 0, d.engineOn == true, mph, fuel, cranking)
	local l = EngineSim.lamps
	local lit = d.blinker ~= "" and d.blinker ~= nil and ((d.blinkT or 0) % 0.8) < 0.4 -- (the same clock as the outside lamps)
	l.left = lit and d.blinker ~= "R"
	l.right = lit and d.blinker ~= "L"
	l.high = d.beam == "high"
	l.low = d.lightsOn == true or d.beam == "low" or l.high
	l.hand = d.parkBrake == true or d.handHeld == true
	l.tcoff = d.tc == false
	l.tc = (d.tcFlashT or 0) > 0 and (os.clock() % 0.24) < 0.12
	l.fuel = fuel < 0.12
	l.check = check == 1 or (check == 2 and os.clock() % 0.7 < 0.35)
	l.cruise = cruise
end

-- how far a plain C .. H water needle stands (0..1): like the real ones it climbs while warming up, then rests in the
-- middle over the whole normal range and only leaves it when the engine really gets hot
local WATER = { 45, 0, 70, 0.36, 82, 0.47, 100, 0.53, 112, 0.75, 125, 1 }
function EngineSim.waterShare(water: number): number
	return EngineSim.at(WATER, water)
end

-- a scale: { reading, angle, reading, angle ... } -> the angle (or share) at v, stopping at both ends
function EngineSim.at(pts: { number }, v: number): number
	local n = #pts
	if v <= pts[1] then
		return pts[2]
	end
	for i = 1, n - 3, 2 do
		local b = pts[i + 2]
		if v <= b then
			local a = pts[i]
			return pts[i + 1] + (pts[i + 3] - pts[i + 1]) * (if b > a then (v - a) / (b - a) else 1)
		end
	end
	return pts[n]
end

-- needle inertia: a needle is a weight on a spring. It lags, runs a hair past the reading and settles.
-- `hz` = how quick (a rev counter 5, a speedometer 2.5, oil and water 0.6), `damp` = 1 no overshoot, 0.7 a visible one
export type Needle = { x: number, v: number }
function EngineSim.needle(x: number?): Needle
	return { x = x or 0, v = 0 }
end
function EngineSim.swing(n: Needle, target: number, dt: number, hz: number, damp: number): number
	local w = hz * 2 * math.pi
	local left = math.clamp(dt, 0, 0.25)
	while left > 0 do
		local h = math.min(left, 1 / 90) -- (small steps: a slow phone's long frame must not shake the needle)
		n.v += (w * w * (target - n.x) - 2 * damp * w * n.v) * h
		n.x += n.v * h
		left -= h
	end
	return n.x
end

return EngineSim
