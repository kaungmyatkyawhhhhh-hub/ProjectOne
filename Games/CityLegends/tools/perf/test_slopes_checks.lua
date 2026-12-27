-- test_slopes_checks.lua: what the car must do on ground that is not flat (run by test_slopes.lua)
-- arg[5] = the part to run: 1a 1b 1c to 4c = that car on a third of the slopes, more = edges, gaps, standing still, jumps
local PART = arg[5]
local ONE, THIRD = { CARS[tonumber(PART:sub(1, 1)) or 0] }, PART:sub(2)
local SLOPES = {
	a = { "foot 15%", "crest 15%", "dip 15%", "over the top 12%" },
	b = { "garage up 30%", "garage down 30%", "ramp at an angle", "real flyover 10%", "real lip 26%" },
	c = {},
}
local bad = 0
local function check(ok, ...)
	if not ok then bad = bad + 1 end
	print((ok and "PASS  " or "FAIL  ") .. string.format(...))
end
local SPEEDS = { 10, 40, 100 }
-- the worst of every speed, at 60 and at 30 frames a second
-- (every drive three times, the road 0.7 studs further on each time: where the frames fall on an edge changes the result)
local function worst(id, prof, fpss, speeds)
	local w = { ang = 0, late = 0, air = 0, dig = 0, off = 0, lean = 0, jit = 0, high = 0 }
	for _, fps in ipairs(fpss or { 60, 30 }) do
		for _, v in ipairs(speeds or SPEEDS) do for k = 0, (v == 10 and 0 or 2) do
			local function on(f) return f and function(d, x) return f(d - k * 0.7, x) end end
			local o = R.over(id, v, { prof[1], on(prof[2]), prof[3], prof[4], on(prof[5]), back = prof.back }, fps)
			for q, x in pairs(o) do if x > w[q] then w[q] = x if q == "ang" then w.at = v .. " mph, " .. fps .. " fps" end end end
		end end
	end
	return w
end
local by = {}
for _, l in ipairs({ PROFILES, EXTRA, REAL }) do for _, p in ipairs(l) do by[p[1]] = p end end

if PART == "1a" then
print("\nslopes at 10, 40 and 100 mph, 60 and 30 frames a second: how far the body is off the road's angle, for how long over 3 degrees,")
print("the biggest gap under a wheel at the end of its spring, how deep in the road, time with no wheel on it")
end
for _, c in ipairs(ONE) do
	for _, n in ipairs(SLOPES[THIRD]) do
		local w = worst(c[1], by[n])
		check(w.ang <= 5 and w.late <= 0.12 and w.air <= 0.35 and w.dig <= 0.35 and w.off == 0, "%s, %s: %.1f degrees at most (%s), %.2f s over 3; gap %.2f, dig %.2f, off the ground %.2f s", c[2], n, w.ang, w.at or "-", w.late, w.air, w.dig, w.off)
	end
	if THIRD ~= "c" then break end
	local k = worst(c[1], by.kerb)
	check(k.late <= 0.12 and k.high < 0.12 and k.off == 0 and k.dig < 0.6, "%s, kerb of 0.6: %.2f s until the nose is up, never higher than %.2f over it", c[2], k.late, k.high)
	local t = worst(c[1], by["stud, left wheels"])
	check(t.lean < 1.5 and t.ang < 1 and t.high < 0.1, "%s, one side over a stud of 0.5: leans %.1f degrees, nose %.1f, lifts %.2f", c[2], t.lean, t.ang, t.high)
	local j = worst(c[1], by["joints and cracks"])
	check(j.ang < 2.2 and j.jit < 2.2 and j.high < 0.15, "%s, road joints of 0.12 with cracks: nose moves %.1f degrees at most, lifts %.2f", c[2], j.ang, j.high)
	local h, f = worst(c[1], by["short hump"], { 60, 30 }, { 10, 40 }), worst(c[1], by["short hump"], { 60 }, { 100 })
	-- (at 100 mph it may stand 0.4 over the road for a moment: the hump's far side falls 0.5 in 0.02 s, a body that fell with it would be a jolt)
	check(math.max(h.ang, f.ang) < 3 and h.high < 0.3 and f.high < 0.4 and h.off + f.off == 0, "%s, a short hump of 0.5: %.1f degrees off, lifts %.2f over it", c[2], math.max(h.ang, f.ang), math.max(h.high, f.high))
	-- (its own limit: at 100 mph and 30 frames a second the whole hump, 8 studs, is over in less than two pictures)
	local two = worst(c[1], by["short hump"], { 30 }, { 100 })
	check(two.ang < 7.5 and two.late <= 0.11 and two.high < 0.5 and two.off == 0, "%s, the same hump at 100 mph and 30 fps, over in two pictures: %.1f degrees off for %.2f s (limit 7.5, 0.11), lifts %.2f", c[2], two.ang, two.late, two.high)
end
if PART == "more" then
local id = CARS[1][1]
local side = worst(id, by["side slope 12%"])
check(math.abs(side.lean - math.deg(math.atan(0.12))) < 0.5, "a road tilted sideways 12%%: the car leans %.1f degrees with it (%.1f)", side.lean, math.deg(math.atan(0.12)))
local back = R.over(id, 10, by["up in reverse"], 60)
check(back.ang < 3 and back.off == 0, "backwards up a slope: %.1f degrees off", back.ang)
local gap = worst(id, by["wide gap"])
check(gap.ang < 2 and gap.high < 0.1, "a gap in the road of 0.9 studs: %.1f degrees, the wheels roll over it", gap.ang)
for _, v in ipairs({ 5, 10, 40 }) do
	local l = R.over(id, v, by["ledge of 3"], 30)
	check(l.high < 2.4 and l.dig < 0.5, "over a ledge of 3 at %d mph: the nose tips down, the car's middle is %.1f over the ground at most (3.0 = it hangs level in the air)", v, l.high)
end
for _, fps in ipairs({ 60, 30 }) do
	local creep, off, bob = R.stand(id, fps)
	check(creep < 0.05 and off < 0.3 and bob < 0.02, "standing on a 15%% slope at %d fps: creeps %.2f studs in 2 s, %.1f degrees off, moves up and down %.3f", fps, creep, off, bob)
	for _, v in ipairs({ 40, 100 }) do
		local air, _, after, hull, top = R.jump(id, v, fps)
		check(air > 0.3 and after < 3 and hull < 0.5, "a jump off a 15 degree ramp at %d mph, %d fps: flies %.2f s, lies flat again half a second after landing (%.1f)", v, fps, air, after)
	end
end
end
os.exit(bad == 0 and 0 or 1)
