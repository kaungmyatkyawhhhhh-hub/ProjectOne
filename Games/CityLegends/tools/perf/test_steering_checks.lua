-- test_steering_checks.lua: the points the steering and the launch must hold (run by test_steering.py, on test_steering.lua's car)
-- arg[5] = the part to run, so they can all run at once: 1 to 4 = that car's steering, lane1 80 to lane4 130 = its lane changes, ways = frame rates, stick, arrows, launch1 to launch6
local PART = arg[5]
local ONE = tonumber(PART) and { CARS[tonumber(PART)] } or {}
local M, bad = R.M, 0
local function check(ok, ...)
	local what = string.format(...)
	if not ok then bad = bad + 1 end
	print((ok and "PASS  " or "FAIL  ") .. what)
end
local function p(...) io.write(string.format(...)) end
-- the same measurements on the two versions before this one: live = up to 25 Dec (what the owner was driving), dec26 = "cars turn faster".
-- taps at 20 / 40 / 60 / 100 / 150 mph (degrees), a held key at 80 / 130 / 180 mph (s to 90%, degrees/s), the U-turn (s, studs), a drift (degrees: most, mean)
local BEFORE = {
	starter = { live = { tap = { 6.5, 9.8, 10.3, 8.1, 7.3 }, hold = { { .28, 21 }, { .32, 14 }, { .32, 14 } } }, dec26 = { tap = { 6.4, 9.5, 10.5, 8.6, 7.8 }, hold = { { .20, 28 }, { .22, 19 }, { .22, 19 } } }, u = { 2.03, 27 }, drift = { 56, 18 } },
	sedan = { live = { tap = { 5.6, 8.6, 9.2, 7.7, 5.3 }, hold = { { .27, 23 }, { .33, 14 }, { .35, 12 } } }, dec26 = { tap = { 5.5, 8.4, 9.2, 8.1, 5.9 }, hold = { { .18, 30 }, { .23, 18 }, { .25, 16 } } }, u = { 2.38, 31 }, drift = { 44, 17 } },
	coupe = { live = { tap = { 6.0, 9.3, 9.9, 8.2, 5.4 }, hold = { { .25, 23 }, { .32, 14 }, { .33, 12 } } }, dec26 = { tap = { 5.9, 9.0, 9.9, 9.0, 6.1 }, hold = { { .17, 30 }, { .22, 18 }, { .23, 16 } } }, u = { 2.23, 29 }, drift = { 53, 36 } },
	hypercar = { live = { tap = { 5.9, 8.8, 9.7, 8.4, 6.3 }, hold = { { .22, 28 }, { .23, 19 }, { .23, 16 } } }, dec26 = { tap = { 5.9, 8.6, 9.7, 9.0, 7.2 }, hold = { { .17, 38 }, { .15, 26 }, { .17, 21 } } }, u = { 2.25, 29 }, drift = { 10, 3 } },
}
local TAP, HOLD = { 20, 40, 60, 100, 150 }, { 80, 130, 180 }

local new = {}
if ONE[1] then
p("\n%-9s %-7s  a tap of 0.08 s, degrees after a second        a held key: s to 90%% of the turning rate, degrees/s\n%-18s", "", "", "")
for _, v in ipairs(TAP) do p("%7d", v) end for _, v in ipairs(HOLD) do p("%16d mph", v) end p("\n")
for _, c in ipairs(ONE) do
	local n = { tap = {}, hold = {} }
	for i, v in ipairs(TAP) do n.tap[i] = M.tap(c[1], v) end
	for i, v in ipairs(HOLD) do n.hold[i] = { M.hold(c[1], v) } end
	new[c[2]] = n
	for _, w in ipairs({ "live", "dec26", "new" }) do
		local r = w == "new" and n or BEFORE[c[2]][w]
		p("%-9s %-7s ", w == "live" and c[2] or "", w)
		for _, x in ipairs(r.tap) do p("%7.1f", x) end for _, x in ipairs(r.hold) do p("%12.2f s %3.0f/s", x[1], x[2]) end p("\n")
	end
end
p("\n")
end

for _, c in ipairs(ONE) do
	local id, name = c[1], c[2]
	local n, b = new[name], BEFORE[name]
	-- 1. taps
	check(math.min(n.tap[1], n.tap[2], n.tap[3]) >= 0.8 and math.max(table.unpack(n.tap)) <= 2.45, "%s: a tap turns the nose about 1 to 2 degrees (%.1f %.1f %.1f, at 100 and 150 mph %.1f %.1f)", name, table.unpack(n.tap))
	local two = M.taps(id, 40, { { 0, 0.08, 1 }, { 0.25, 0.33, 1 } }) / n.tap[2]
	local back = M.taps(id, 60, { { 0, 0.08, -1 }, { 0.25, 0.33, 1 } })
	check(two > 1.7 and two < 2.3 and math.abs(back) < 0.3, "%s: two taps = %.1f x one; left then right = %.2f degrees off", name, two, back)
	-- 2. slow
	R.rolling(id, 15)
	R.drive(0.36, function() return 1 end)
	local st = s.steer
	local t, w = M.uturn(id)
	check(st > 0.95 and t <= b.u[1] + 0.1 and w <= b.u[2] + 0.5, "%s: full steering after 0.36 s (%.2f), U-turn %.2f s and %.0f studs wide (live %.2f s, %.0f)", name, st, t, w, b.u[1], b.u[2])
	-- 3. fast: the car goes round clearly quicker, and answers sooner than the version the owner was driving
	for i, v in ipairs(HOLD) do
		local h, l, d = n.hold[i], b.live.hold[i], b.dec26.hold[i]
		-- (28 Dec: it turns further than those did, so what counts is when it turns as fast as they ever did)
		local reach = select(8, M.hold(id, v, { reach = l[2] * 0.9 }))
		check(h[2] >= d[2] * 1.2 and h[2] >= l[2] * 1.5 and reach <= l[1] + 0.034 and h[1] <= 0.42, "%s at %d mph: %.0f degrees/s after %.2f s, as fast as the live one after %.2f s (live %.0f after %.2f; 26 Dec %.0f after %.2f)", name, v, h[2], h[1], reach, l[2], l[1], d[2], d[1])
	end
	-- 4. never a spin: a key held for 3 s, a quick left-right-left, dry and in the rain
	local big, left, at = 0, 0, ""
	for _, wet in ipairs({ 0, 1 }) do
		for _, v in ipairs({ 20, 40, 60, 80, 130, 180 }) do
			local _, _, slid = M.hold(id, v, { wet = wet }, 3)
			if slid > big then big, at = slid, v .. " mph" end
			if v >= 40 and v ~= 60 then local r, a, m = M.flick(id, v, { wet = wet }) left, big = math.max(left, r, a), math.max(big, m) end
		end
	end
	check(big < 14 and left < 1, "%s: no spin, dry or rain: %.0f degrees of slide at most (%s), straight again after a quick left-right (%.1f)", name, big, at, left)
	-- 5. drifts as before
	local most, mean = M.drift(id, 50)
	check(math.abs(most - b.drift[1]) <= 7.5 and math.abs(mean - b.drift[2]) <= 3, "%s: a drift as before: %.0f degrees at most, %.0f on average (was %.0f, %.0f)", name, most, mean, b.drift[1], b.drift[2])
	-- 6. nothing jumps on screen
	local wheels, hands = 0, 0
	for _, v in ipairs({ 15, 40, 80, 130, 180 }) do local _, _, _, j, _, _, h = M.hold(id, v) wheels, hands = math.max(wheels, j), math.max(hands, h) end
	check(wheels < 3.5 and hands < 0.17, "%s: smooth on screen: front wheels at most %.1f degrees a frame, steering wheel %.0f%% of its turn (26 Dec: 4.5, 14%%)", name, wheels, hands * 100)
end
-- 6b. (28 Dec, a tester: "the turning feels weird, can you make it smooth")
if PART:match("^smooth") then
	local c = CARS[tonumber(PART:match("%d"))]
	for _, v in ipairs({ 30, 60, 100, 150 }) do
		local a, b, d, l = M.smooth(c[1], v)
		-- (measured the day before: 9 to 10, 20 to 25, 36 to 49, 41 to 75 on press, 18 to 105 the other way, up to 89% in one lump)
		check(a <= 20 and b <= 16 and d <= 36 and l <= 0.28, "%s at %d mph turns smoothly: kick on press %.1f, let go %.1f, other way %.1f g/s; %.0f%% of the turning in its fastest 0.05 s", c[2], v, a, b, d, l * 100)
	end
end
-- 7. traffic
do
	local c, v = CARS[tonumber(PART:match("^lane(%d)")) or 0], tonumber(PART:match(" (%d+)$"))
	if c then
		local t, o = M.lane(c[1], v)
		check(t < (v == 80 and 3 or 3.8) and o < 2.5, "%s: a lane change of 12 studs at %d mph is over in %.1f s, %.1f studs too far at most (before: still swinging after 4 s, 4 to 18 studs)", c[2], v, t, o)
	end
end

-- 8. the same at 30, 60 and 120 frames a second
if PART == "ways" then
	for _, v in ipairs({ 40, 130 }) do
		local a, b, c = M.tap("nisun_350z", v, 0.1, nil, 30), M.tap("nisun_350z", v, 0.1, nil, 60), M.tap("nisun_350z", v, 0.1, nil, 120)
		local _, r30, _, _, s30 = M.hold("nisun_350z", v, nil, nil, 30)
		local _, r60, _, _, s60 = M.hold("nisun_350z", v, nil, nil, 60)
		check(math.max(a, b, c) - math.min(a, b, c) < 0.45 and math.abs(r30 / r60 - 1) < 0.04 and math.abs(s30 / s60 - 1) < 0.1, "the same at 30, 60 and 120 frames a second, %d mph: tap %.1f %.1f %.1f degrees; held %.0f and %.0f degrees/s, %.0f and %.0f studs aside in 1 s", v, a, b, c, r30, r60, s30, s60)
	end
end

-- 9. the other ways to steer
if PART == "ways" then
	local function after(seconds, set)
		R.rolling("nisun_350z", 40)
		set()
		R.drive(seconds, function() return 0 end)
		local st = s.steer
		R.setPad(nil) UI.touch.steer, R.studio, R.attr = 0, false, {}
		return st
	end
	local stick, small, edge = after(0.6, function() R.setPad(0.5) end), after(0.6, function() R.setPad(0.2) end), after(0.6, function() R.setPad(-1) end)
	check(stick > 0.25 and stick < 0.5 and small > 0.01 and small < 0.12 and edge < -0.97, "a stick keeps its fine control: 20%% -> %.2f, half -> %.2f, full -> %.2f", small, stick, edge)
	local key = M.tap("nisun_350z", 40)
	local function arrow(seconds) return after(seconds, function() UI.touch.steer = 1 end) end
	local a1, a2 = arrow(0.08), arrow(0.6)
	check(a1 < 0.1 and a2 > 0.97, "a phone's arrows are keys: %.2f after 0.08 s, %.2f held", a1, a2)
	local function hook(keysToo) return after(0.08, function() R.studio = true R.attr = { TestDrive = true, TestSteer = 1, TestSteerKeys = keysToo, TestThrottle = 0.3 } end) end
	local raw, shaped = hook(nil), hook(true)
	check(raw > 0.4 and shaped < 0.1, "Studio's TestSteer is unshaped (%.2f after 0.08 s); with TestSteerKeys it is a key (%.2f)", raw, shaped)
end

-- 10. launch control
local L = { CARS[1], CARS[2], CARS[3], CARS[4], { "suzaki_swift", "front drive" }, { "xiaomo_su7", "electric" } }
for _, c in ipairs({ L[tonumber((PART:match("^launch(%d)$"))) or 0] }) do
	p("\n0 to 60 mph            just gas   launch   quicker   mph after 1 s\n")
	local fails, worst, best, squat, steady, cry, line = {}, 9, 0, 9, true, 0, ""
	for _, manual in ipairs({ false, true }) do
		if not (manual and c[2] == "electric") then
			local opt = { manual = manual }
			local gas, g = M.zero60(c[1], "gas", opt)
			for _, how in ipairs({ "launch", "brakeFirst", "gasFirst", "stick", "button" }) do
				local t, n = M.zero60(c[1], how, opt)
				if not (n.ready and n.still and n.launched) then fails[#fails + 1] = how .. (manual and " manual" or "") end
				worst, best = math.min(worst, gas - t), math.max(best, gas - t)
				if how == "launch" then
					p("%-12s %-7s %8.2f %8.2f %8.2f %10.0f -> %.0f\n", c[2], manual and "manual" or "auto", gas, t, gas - t, g.v1, n.v1)
					squat, steady, cry = math.min(squat, n.squat - g.squat), steady and n.rpmHi - n.rpmLo < 0.02, math.max(cry, n.cryT)
				end
			end
		end
	end
	check(#fails == 0, "%s: letting go always launches (brake or gas first, half-pressed triggers, the phone's LAUNCH button) %s", c[2], table.concat(fails, ", "))
	check(worst >= 0.27 and best <= 0.65, "%s: a launch is %.2f to %.2f s quicker to 60", c[2], worst, best)
	check(squat > 1 and steady and cry > 0.2 and cry < 0.6, "%s: revs steady while it waits, the tail drops %.1f degrees more, the tyres cry for %.2f s", c[2], squat, cry)
end
os.exit(bad == 0 and 0 or 1)
