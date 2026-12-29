--!strict
-- FlameRule: when a tuned car's exhaust spits a flame, how big, how many (28 Dec 2026). Owner: "installing a flame tune doesnt always mean it
-- comes with pop and bangs, most of the time there is only one big pop for the flame", "the cars are coming out flames too quick".
-- Real life, sources and what is only an estimate: City Legends/2026-12-28 Flame tunes - what real cars do.md. The rows come from
-- tools/exhaust/flame_table.lua. A flame needs: the parts (CarStats.flameLevel), a hot exhaust (`heat` seconds of hard driving), high revs
-- (`lift` / `shift`, real rpm), a gear in `gears`, half a second or more of full throttle before it, and `wait` seconds since the last one.
-- Pure numbers, no Instances: tested by tools/exhaust/flame_test.py.

export type Row = { can: boolean, kind: string, lift: number, shift: number?, gears: { number }, heat: number, wait: number, size: number, blue: number }

local FlameRule = {}

FlameRule.CARS = {
	nisun_350z = { can = true, kind = "one", lift = 5200, shift = 6500, gears = { 2, 4 }, heat = 14, wait = 6, size = 0.8, blue = 0.25 },
	toyoka_supra_mk4 = { can = true, kind = "one", lift = 4600, shift = 6000, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.4, blue = 0.3 },
	nisun_r34 = { can = true, kind = "one", lift = 5200, shift = 7000, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.4, blue = 0.35 },
	nisun_gtr = { can = true, kind = "one", lift = 4600, shift = 6200, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.4, blue = 0.35 },
	nisun_gtr_nismo = { can = true, kind = "one", lift = 4600, shift = 6200, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.5, blue = 0.4 },
	toyoka_chaser = { can = true, kind = "one", lift = 4600, shift = 6200, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.3, blue = 0.3 },
	toyoka_ae86 = { can = true, kind = "one", lift = 5800, gears = { 2, 3 }, heat = 16, wait = 8, size = 0.6, blue = 0.15 },
	lexis_lfa = { can = true, kind = "one", lift = 6500, shift = 8300, gears = { 2, 4 }, heat = 14, wait = 6, size = 0.9, blue = 0.5 },
	lexis_lfa_circuit = { can = true, kind = "one", lift = 6500, shift = 8300, gears = { 2, 4 }, heat = 14, wait = 6, size = 1.0, blue = 0.5 },
	lexis_lx570 = { can = true, kind = "one", lift = 4300, gears = { 2, 3 }, heat = 20, wait = 9, size = 0.7, blue = 0.1 },
	ronin_cp9a = { can = true, kind = "one", lift = 4600, shift = 6300, gears = { 2, 4 }, heat = 7, wait = 5, size = 1.2, blue = 0.25 },
	ronin_cp9a_champ = { can = true, kind = "chain", lift = 3500, shift = 5800, gears = { 1, 5 }, heat = 6, wait = 3, size = 1.2, blue = 0.2 },
	ronin_ct9a = { can = true, kind = "one", lift = 4500, shift = 6000, gears = { 2, 4 }, heat = 7, wait = 5, size = 1.2, blue = 0.25 },
	ronin_cz4a = { can = true, kind = "one", lift = 4500, shift = 6000, gears = { 2, 4 }, heat = 7, wait = 5, size = 1.2, blue = 0.25 },
	pleiad_gc8 = { can = true, kind = "few", lift = 4600, shift = 6500, gears = { 2, 4 }, heat = 7, wait = 5, size = 1.2, blue = 0.2 },
	pleiad_gdb = { can = true, kind = "one", lift = 4300, shift = 5900, gears = { 2, 4 }, heat = 7, wait = 5, size = 1.2, blue = 0.2 },
	pleiad_zc6 = { can = true, kind = "one", lift = 5500, shift = 6800, gears = { 2, 3 }, heat = 15, wait = 7, size = 0.7, blue = 0.2 },
	bnw_330i_g20 = { can = true, kind = "one", lift = 4000, shift = 5700, gears = { 2, 4 }, heat = 9, wait = 5, size = 0.9, blue = 0.2 },
	bnw_m3_e92 = { can = true, kind = "one", lift = 6000, shift = 7600, gears = { 2, 4 }, heat = 14, wait = 6, size = 0.8, blue = 0.4 },
	bnw_m3_f80 = { can = true, kind = "few", lift = 4300, shift = 6300, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.2, blue = 0.3 },
	bnw_m4_f82 = { can = true, kind = "few", lift = 4300, shift = 6400, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.2, blue = 0.3 },
	bnw_m5_e60 = { can = true, kind = "one", lift = 6000, shift = 7500, gears = { 2, 4 }, heat = 14, wait = 6, size = 0.9, blue = 0.4 },
	bnw_m5_f90 = { can = true, kind = "few", lift = 4200, shift = 6200, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.3, blue = 0.3 },
	bentz_cls63s = { can = true, kind = "few", lift = 3900, shift = 5600, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.3, blue = 0.2 },
	bentz_cla45 = { can = true, kind = "few", lift = 4100, shift = 5800, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.0, blue = 0.2 },
	bentz_a45s = { can = true, kind = "few", lift = 4300, shift = 6200, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.0, blue = 0.25 },
	bentz_g63 = { can = true, kind = "one", lift = 3900, shift = 5500, gears = { 2, 3 }, heat = 10, wait = 6, size = 1.2, blue = 0.15 },
	bentz_sl65bs = { can = true, kind = "one", lift = 3700, shift = 5300, gears = { 2, 3 }, heat = 9, wait = 6, size = 1.4, blue = 0.2 },
	bentz_sls = { can = true, kind = "one", lift = 5600, shift = 7200, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.0, blue = 0.35 },
	bentz_gls = { can = false, kind = "one", lift = 4200, gears = { 2, 3 }, heat = 14, wait = 9, size = 0.7, blue = 0.1 },
	bentz_s680 = { can = false, kind = "one", lift = 4000, gears = { 2, 3 }, heat = 14, wait = 9, size = 0.7, blue = 0.1 },
	audy_r8 = { can = true, kind = "one", lift = 6000, shift = 7800, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.0, blue = 0.4 },
	audy_r8_lw = { can = true, kind = "one", lift = 6000, shift = 7800, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.0, blue = 0.4 },
	audy_r8_4s = { can = true, kind = "one", lift = 6000, shift = 7800, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.0, blue = 0.4 },
	porsha_gt3 = { can = true, kind = "one", lift = 6500, shift = 8200, gears = { 2, 4 }, heat = 13, wait = 6, size = 0.9, blue = 0.5 },
	mclaran_12c = { can = true, kind = "one", lift = 5200, shift = 7200, gears = { 2, 5 }, heat = 8, wait = 5, size = 1.6, blue = 0.4 },
	bentlee_contgt = { can = true, kind = "one", lift = 4000, shift = 5700, gears = { 2, 3 }, heat = 11, wait = 7, size = 1.0, blue = 0.15 },
	bentlee_bentayga = { can = false, kind = "one", lift = 3900, gears = { 2, 3 }, heat = 14, wait = 9, size = 0.7, blue = 0.1 },
	astin_dbx = { can = true, kind = "one", lift = 4100, shift = 5700, gears = { 2, 3 }, heat = 10, wait = 6, size = 1.0, blue = 0.2 },
	dearb_focus_rs = { can = true, kind = "few", lift = 4000, shift = 5800, gears = { 2, 4 }, heat = 7, wait = 5, size = 1.0, blue = 0.2 },
	ferrara_458spider = { can = true, kind = "one", lift = 6300, shift = 7800, gears = { 2, 5 }, heat = 12, wait = 5, size = 1.1, blue = 0.5 },
	ferrara_458speciale = { can = true, kind = "one", lift = 6300, shift = 7800, gears = { 2, 5 }, heat = 12, wait = 5, size = 1.2, blue = 0.5 },
	ferrara_599 = { can = true, kind = "one", lift = 6000, shift = 7400, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.1, blue = 0.5 },
	ferrara_california = { can = true, kind = "one", lift = 5800, shift = 7200, gears = { 2, 4 }, heat = 14, wait = 6, size = 0.8, blue = 0.4 },
	lambrini_countach = { can = true, kind = "one", lift = 5000, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.0, blue = 0.1 },
	lambrini_lp640 = { can = true, kind = "one", lift = 5500, shift = 7100, gears = { 2, 4 }, heat = 12, wait = 5, size = 1.2, blue = 0.15 },
	lambrini_lp670 = { can = true, kind = "one", lift = 5500, shift = 7100, gears = { 2, 4 }, heat = 12, wait = 5, size = 1.3, blue = 0.15 },
	lambrini_lp560 = { can = true, kind = "one", lift = 6000, shift = 7500, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.0, blue = 0.6 },
	lambrini_lp570 = { can = true, kind = "one", lift = 6000, shift = 7500, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.1, blue = 0.6 },
	lambrini_huracan = { can = true, kind = "one", lift = 6000, shift = 7600, gears = { 2, 4 }, heat = 12, wait = 5, size = 1.1, blue = 0.45 },
	lambrini_performante = { can = true, kind = "one", lift = 6000, shift = 7600, gears = { 2, 4 }, heat = 12, wait = 5, size = 1.2, blue = 0.45 },
	lambrini_sto = { can = true, kind = "one", lift = 6000, shift = 7600, gears = { 2, 4 }, heat = 12, wait = 5, size = 1.2, blue = 0.45 },
	lambrini_sterrato = { can = true, kind = "one", lift = 6000, shift = 7600, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.0, blue = 0.4 },
	lambrini_lp700 = { can = true, kind = "one", lift = 5800, shift = 7500, gears = { 1, 5 }, heat = 10, wait = 5, size = 1.5, blue = 0.4 },
	lambrini_lp750 = { can = true, kind = "one", lift = 5800, shift = 7500, gears = { 1, 5 }, heat = 10, wait = 5, size = 1.5, blue = 0.4 },
	lambrini_svj = { can = true, kind = "one", lift = 5800, shift = 7600, gears = { 1, 5 }, heat = 9, wait = 5, size = 1.6, blue = 0.45 },
	lambrini_svj63 = { can = true, kind = "one", lift = 5800, shift = 7600, gears = { 1, 5 }, heat = 9, wait = 5, size = 1.6, blue = 0.45 },
	lambrini_revuelto = { can = true, kind = "one", lift = 6500, shift = 8500, gears = { 2, 5 }, heat = 11, wait = 5, size = 1.4, blue = 0.45 },
	lambrini_urusp = { can = true, kind = "few", lift = 4200, shift = 5900, gears = { 2, 4 }, heat = 9, wait = 5, size = 1.2, blue = 0.25 },
	bugotti_veyron = { can = false, kind = "one", lift = 4300, shift = 5700, gears = { 2, 4 }, heat = 11, wait = 7, size = 1.1, blue = 0.6 },
	bugotti_veyron_sport = { can = false, kind = "one", lift = 4300, shift = 5700, gears = { 2, 4 }, heat = 11, wait = 7, size = 1.1, blue = 0.6 },
	bugotti_veyron_top = { can = false, kind = "one", lift = 4300, shift = 5700, gears = { 2, 4 }, heat = 11, wait = 7, size = 1.1, blue = 0.6 },
	bugotti_chiron = { can = true, kind = "one", lift = 4500, shift = 6000, gears = { 2, 4 }, heat = 10, wait = 6, size = 1.2, blue = 0.9 },
	bugotti_chiron_pursport = { can = true, kind = "one", lift = 4500, shift = 6100, gears = { 2, 4 }, heat = 9, wait = 5, size = 1.3, blue = 0.9 },
	bugotti_chiron_supersport = { can = true, kind = "one", lift = 4500, shift = 6100, gears = { 2, 4 }, heat = 10, wait = 6, size = 1.3, blue = 0.9 },
} :: { [string]: Row }

FlameRule.WARM = 0.85 -- of 1: how hot the exhaust must be
FlameRule.LOAD = 0.5 -- seconds at full throttle before a flame can come (fuel in the pipe)
FlameRule.COOL = 40 -- seconds of quiet driving that cool a hot exhaust down
FlameRule.SPRINT = 2.2 -- (28 Dec, owner: "on some cars the flames are not coming out") the exhaust is hot after this many of the car's own 0-60 times
-- (`heat` seconds at most): a quick car is at 60 in 3 s, so 12 s of full throttle never came together in town and it never lit
FlameRule.CHANGE = 0.85 -- of the redline: an upshift flame never asks for more (the automatic of an SUV changes at 87%)
FlameRule.TIRED = 0.82 -- of the redline: a lift-off flame without a flame map never asks for more
FlameRule.PLAIN = 700 -- rpm: without a flame map (only a catless pipe or a pop map) it comes this much later, smaller and half as often

-- a car with no row (an old model): by its redline
local function guess(redline: number): Row
	return { can = true, kind = "one", lift = redline * 0.7, shift = redline * 0.92, gears = { 2, 4 }, heat = 10, wait = 6, size = 1, blue = 0.25 }
end

function FlameRule.row(id: string, baseId: string?, redline: number): Row
	return FlameRule.CARS[id] or (baseId and FlameRule.CARS[baseId]) or guess(redline)
end

-- (a car that has a row and can't: no Flame Tune in the shop)
function FlameRule.can(id: string, baseId: string?): boolean
	local r = FlameRule.CARS[id] or (baseId and FlameRule.CARS[baseId])
	return r ~= nil and r.can
end

export type State = { row: Row, level: number, antilag: boolean, hot: number, load: number, since: number, held: number, off: number, rpm: number, red: number, k: number, heat: number, top: number, hardRpm: number, hardGear: number }
-- the car as it is tuned: redline now and from the factory (an engine swap or a limiter part moves the row's revs with it), 0-60 time, gears
export type Car = { red: number, stock: number, sprint: number, gears: number }

-- level: CarStats.flameLevel (0 none, 1 a catless pipe or pop map, 2 the Flame Tune); antilag: the Anti-Lag Map is in
function FlameRule.new(row: Row, level: number, antilag: boolean, car: Car?): State
	return {
		row = row, level = level, antilag = antilag, hot = 0, load = 0, since = 1e9, held = 0, off = 1e9, rpm = 0,
		red = if car then car.red else math.huge,
		k = if car then car.red / car.stock else 1,
		heat = if car then math.min(row.heat, car.sprint * FlameRule.SPRINT) else row.heat,
		top = row.gears[2] + (if car then math.max(0, car.gears - 6) else 0), -- (the rows think of 6 gears; 7 to 9 closer ones reach the same speeds later)
		hardRpm = 0, hardGear = 0,
	}
end

-- every frame: rpm in real revs, redline too, throttle 0..1. When the foot has just come off it answers how many seconds it was
-- hard on the throttle before (ask FlameRule.lift then, with hardRpm and hardGear: the revs and gear the foot came off at. A tenth of a
-- second later an automatic is already changing up and the revs are 1,000 lower), else nil
function FlameRule.step(st: State, dt: number, rpm: number, redline: number, throttle: number, gear: number?): number?
	st.since += dt
	st.rpm = rpm
	local hard = throttle > 0.7
	if hard and rpm > redline * 0.5 then
		st.hot = math.min(1, st.hot + dt / st.heat)
	elseif not hard then
		st.hot = math.max(0, st.hot - dt / FlameRule.COOL)
	end
	if hard then
		st.load += dt
		st.held, st.off = st.load, 0
		st.hardRpm, st.hardGear = rpm, gear or 0
		return nil
	end
	st.load = 0
	st.off += dt
	if throttle < 0.2 and st.held > 0 then
		-- (a slow lift is no lift-off: the fuel is gone by then)
		local held = if st.off < 0.3 then st.held else nil
		st.held = 0
		return held
	end
	return nil
end

local function fire(st: State, rpm: number, need: number, gear: number, load: number): (number, number)
	local r = st.row
	local tuned = st.level >= 2
	local wait = if tuned then r.wait else r.wait * 2
	if st.antilag then
		need, wait = math.min(need, r.lift * st.k) * 0.85, math.min(wait, 3)
	elseif not tuned then
		need = math.min(need + FlameRule.PLAIN * st.k, math.max(need, st.red * FlameRule.TIRED))
	end
	if st.level <= 0 or st.hot < FlameRule.WARM or load < FlameRule.LOAD or st.since < wait or rpm < need then
		return 0, 0
	end
	if not st.antilag and (gear < r.gears[1] or gear > st.top) then
		return 0, 0
	end
	st.since = 0
	local count = if st.antilag or r.kind == "chain" then math.random(3, 5) elseif r.kind == "few" and tuned then math.random(2, 3) else 1
	return count, r.size * (if tuned then 1 elseif st.antilag then 0.85 else 0.55)
end

-- the foot comes off: how many flames (0 = none) and how big. `load` = seconds at full throttle just before it
function FlameRule.lift(st: State, rpm: number, gear: number, load: number): (number, number)
	return fire(st, rpm, st.row.lift * st.k, gear, load)
end

-- a full-throttle upshift from `gear`: one flame, no chain (at the revs just before it)
function FlameRule.shift(st: State, gear: number): (number, number)
	local need = st.row.shift
	if not need then
		return 0, 0
	end
	local count, size = fire(st, st.rpm, math.min(need * st.k, st.red * FlameRule.CHANGE), gear, st.load)
	return math.min(count, 1), size * 0.85
end

-- revving on the spot (29 Dec): out of gear or with the clutch down, letting the gas go after high revs; holding launch control or
-- sitting on the limiter, one after the other (the spark is cut there and the fuel burns in the pipe). Only the Flame Tune and anti-lag.
-- It has its own pause, so it never takes the flame of the start itself. `held` = launch control holds the revs
FlameRule.REV = { from = 0.6, limit = 0.93, hold = 0.5, wait = 0.55, more = 0.5 }
function FlameRule.rev(st: State, dt: number, rpm: number, redline: number, throttle: number, revving: boolean, held: boolean): (number, number)
	local v, s = FlameRule.REV, st :: any
	s.revWait = math.max(0, (s.revWait or 0) - dt)
	if not revving or (st.level < 2 and not st.antilag) then
		s.peak = 0
		return 0, 0
	end
	s.peak = math.max(s.peak or 0, rpm)
	local go = false
	if throttle < 0.3 then
		go = s.peak >= redline * v.from
		s.peak = 0
	elseif throttle > 0.7 then
		go = rpm >= redline * (if held then v.hold else v.limit)
	end
	if not go or s.revWait > 0 then
		return 0, 0
	end
	s.revWait = v.wait + math.random() * v.more
	return 1, st.row.size * (0.65 + math.random() * 0.25)
end

-- a launch: one flame off the line when the exhaust is hot already, only on the Flame Tune or anti-lag
function FlameRule.launch(st: State): (number, number)
	if st.level < 2 and not st.antilag or st.hot < FlameRule.WARM or st.since < st.row.wait then
		return 0, 0
	end
	st.since = 0
	return 1, st.row.size * 0.7
end

return FlameRule
