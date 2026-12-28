"""make_flame_rule.py: writes src/shared/FlameRule.lua from flame_table.lua (run it from Games/CityLegends after changing a row)."""
import re
t=open('tools/exhaust/flame_table.lua',encoding='utf-8').read()
rows=re.findall(r'^\t(\w+) = \{ (.*?) \},( --.*|)$',t,re.M)
out=['''--!strict
-- FlameRule: when a tuned car's exhaust spits a flame, how big, how many (28 Dec 2026). Owner: "installing a flame tune doesnt always mean it
-- comes with pop and bangs, most of the time there is only one big pop for the flame", "the cars are coming out flames too quick".
-- Real life, sources and what is only an estimate: City Legends/2026-12-28 Flame tunes - what real cars do.md. The rows come from
-- tools/exhaust/flame_table.lua. A flame needs: the parts (CarStats.flameLevel), a hot exhaust (`heat` seconds of hard driving), high revs
-- (`lift` / `shift`, real rpm), a gear in `gears`, half a second or more of full throttle before it, and `wait` seconds since the last one.
-- Pure numbers, no Instances: tested by tools/exhaust/flame_test.py.

export type Row = { can: boolean, kind: string, lift: number, shift: number?, gears: { number }, heat: number, wait: number, size: number, blue: number }

local FlameRule = {}

FlameRule.CARS = {''']
for i,b,c in rows:
    b=re.sub(r', how = "\w+"','',b); b=re.sub(r', src = "\w+"','',b)
    b=re.sub(r'shift = nil, ','',b)
    out.append('\t%s = { %s },'%(i,b))
out.append('''} :: { [string]: Row }

FlameRule.WARM = 0.85 -- of 1: how hot the exhaust must be
FlameRule.LOAD = 0.5 -- seconds at full throttle before a flame can come (fuel in the pipe)
FlameRule.COOL = 40 -- seconds of quiet driving that cool a hot exhaust down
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

export type State = { row: Row, level: number, antilag: boolean, hot: number, load: number, since: number, held: number, off: number, rpm: number }

-- level: CarStats.flameLevel (0 none, 1 a catless pipe or pop map, 2 the Flame Tune); antilag: the Anti-Lag Map is in
function FlameRule.new(row: Row, level: number, antilag: boolean): State
	return { row = row, level = level, antilag = antilag, hot = 0, load = 0, since = 1e9, held = 0, off = 1e9, rpm = 0 }
end

-- every frame: rpm in real revs, redline too, throttle 0..1. When the foot has just come off it answers how many seconds it was
-- hard on the throttle before (ask FlameRule.lift then), else nil
function FlameRule.step(st: State, dt: number, rpm: number, redline: number, throttle: number): number?
	st.since += dt
	st.rpm = rpm
	local hard = throttle > 0.7
	if hard and rpm > redline * 0.5 then
		st.hot = math.min(1, st.hot + dt / st.row.heat)
	elseif not hard then
		st.hot = math.max(0, st.hot - dt / FlameRule.COOL)
	end
	if hard then
		st.load += dt
		st.held, st.off = st.load, 0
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
		need, wait = math.min(need, r.lift) * 0.85, math.min(wait, 3)
	elseif not tuned then
		need += FlameRule.PLAIN
	end
	if st.level <= 0 or st.hot < FlameRule.WARM or load < FlameRule.LOAD or st.since < wait or rpm < need then
		return 0, 0
	end
	if not st.antilag and (gear < r.gears[1] or gear > r.gears[2]) then
		return 0, 0
	end
	st.since = 0
	local count = if st.antilag or r.kind == "chain" then math.random(3, 5) elseif r.kind == "few" and tuned then math.random(2, 3) else 1
	return count, r.size * (if tuned then 1 elseif st.antilag then 0.85 else 0.55)
end

-- the foot comes off: how many flames (0 = none) and how big. `load` = seconds at full throttle just before it
function FlameRule.lift(st: State, rpm: number, gear: number, load: number): (number, number)
	return fire(st, rpm, st.row.lift, gear, load)
end

-- a full-throttle upshift from `gear`: one flame, no chain (at the revs just before it)
function FlameRule.shift(st: State, gear: number): (number, number)
	local need = st.row.shift
	if not need then
		return 0, 0
	end
	local count, size = fire(st, st.rpm, need, gear, st.load)
	return math.min(count, 1), size * 0.85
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
''')
open('src/shared/FlameRule.lua','w',encoding='utf-8',newline='\n').write('\n'.join(out)); print(len(rows))
