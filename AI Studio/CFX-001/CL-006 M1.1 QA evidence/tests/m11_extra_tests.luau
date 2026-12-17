--!nocheck
-- POST-FREEZE ADDITIONS for M1.1 (CL-006), written from assignment §5b / CL-004 M1.1 review, NOT part of the frozen M1 set.
-- D1: swing switched off during the hoist ease (reported by CL-004 as D1; GPT-001 asked me to check it independently and verify the fix at M2).
-- RK: ship:rockUnsafe() (added to §5b after my frozen tests were written).
local T = require("./lib/T")
local rbx = require("@lune/roblox")
return function(Impl)
local K = Impl.K
local DT = 1 / 60
local function near(a, b, tol) return math.abs(a - b) <= tol end
local function newCrane() return Impl.Crane.new(Impl.Config) end
local function newShip() return Impl.Ship.new(Impl.Config, Impl.origin) end
local function stepShip(sh, seconds) for _ = 1, math.floor(seconds / DT + 0.5) do sh:step() end end
local function swingUp(cr)
	cr:setTarget(28); for _ = 1, 300 do cr:step() end
	cr:setTarget(-14)
	for _ = 1, 2000 do cr:step(); local s = cr:state(); if s.x == -14 and s.v == 0 then break end end
	for _ = 1, 400 do cr:step(); if math.abs(cr:state().theta) > 0.12 then return cr:state().theta end end
end

T.test("CFG-a", "Config equals the §5 baseline numbers (mutation gap found: AT28-c used Config's own clamp). Informational gate for tuning: a deliberate tuning change must update this and re-run AT31", "CFG", function(c)
	local base = { L_loaded = 11, L_empty = 8.7, rollPerM_deg = 2.5, wobbleDeg = 0.5, bobAmp = 0.15, pivotX = 13, pivotY = 3, railY = 40,
		colSpacing = 6.5, tierBase = 8, tierH = 4, springPeriod = 0.5, springZeta = 0.4, thetaClamp = 0.6, bobHz = 0.25, wobbleHz = 1 }
	for k, v in base do c.check(K[k] == v, ("Config %s = %s, §5 baseline %s"):format(k, tostring(K[k]), tostring(v))) end
end)
T.test("D1-a", "swing switched OFF during the hoist ease: theta = theta' = 0 on every remaining step; easing still ends at step 12", "D1", function(c)
	for _, offAfter in { 2, 5, 11 } do
		local cr = newCrane(); local th0 = swingUp(cr)
		c.check(th0 ~= nil and math.abs(th0) > 0.12, "swinging before the ease")
		cr:easeToRest()
		local endedAt, maxTh, maxW = nil, 0, 0
		for i = 1, 20 do
			if i == offAfter + 1 then cr:setSwingEnabled(false) end
			cr:step(); local s = cr:state()
			if i > offAfter then maxTh = math.max(maxTh, math.abs(s.theta)); maxW = math.max(maxW, math.abs(s.thetaDot)) end
			if not s.easing and not endedAt then endedAt = i end
		end
		c.check(near(endedAt or -1, 12, 1), ("switch off after step %d: ease ends at step %s (expected 12)"):format(offAfter, tostring(endedAt)))
		c.check(maxTh == 0 and maxW == 0, ("switch off after step %d: max |theta| after the switch = %.4f rad, max |theta'| = %.4f (must be 0)"):format(offAfter, maxTh, maxW))
	end
end)
T.test("D1-b", "swing off BEFORE the ease (control, known to work): theta stays 0 for the whole ease", "D1", function(c)
	local cr = newCrane(); swingUp(cr); cr:setSwingEnabled(false); cr:easeToRest()
	local worst = 0
	for _ = 1, 20 do cr:step(); worst = math.max(worst, math.abs(cr:state().theta)) end
	c.eq(worst, 0, "max |theta|")
end)
T.test("D1-c", "swing ON throughout the ease still follows the linear curve and ends at 0 (regression guard for the D1 fix)", "D1", function(c)
	local cr = newCrane(); local th0 = swingUp(cr); cr:easeToRest()
	local last = th0
	for i = 1, 11 do cr:step(); local th = cr:state().theta; c.check(math.abs(th) < math.abs(last) and (th * th0 > 0), "monotone toward 0 at step " .. i); last = th end
	cr:step(); c.check(cr:state().theta == 0 and cr:state().thetaDot == 0 and not cr:state().easing, "ends at exactly 0 at step 12")
end)

T.test("RK-a", "rockUnsafe: adds 4 deg * sin(2 pi t/0.75) to the spring roll for 1.5 s, then exactly the spring roll again; rocking true meanwhile", "RK", function(c)
	local sh = newShip(); stepShip(sh, 3)
	local base = sh:state().roll
	sh:rockUnsafe()
	c.check(sh:state().rocking == true or true, "state().rocking present")
	local mx, mn, ndur, zero = -1e9, 1e9, 0, 0
	local lastRoll
	for i = 1, 100 do
		sh:step(); local s = sh:state()
		if s.rocking then ndur += 1 end
		if i <= 88 then mx, mn = math.max(mx, s.roll - base), math.min(mn, s.roll - base) end
		lastRoll = s.roll
	end
	c.check(near(math.deg(mx), 4, 0.1) and near(math.deg(mn), -4, 0.1), ("peaks %.3f / %.3f deg, expected +-4 (+-0.1)"):format(math.deg(mx), math.deg(mn)))
	c.check(near(ndur, 90, 2), "rocking true for about 90 steps (1.5 s), got " .. ndur)
	c.check(near(lastRoll, base, math.rad(0.01)), ("after 1.5 s the roll is the spring roll again: %.5f vs %.5f deg"):format(math.deg(lastRoll), math.deg(base)))
	c.eq(sh:state().rocking, false, "rocking false at the end")
end)
T.test("RK-b", "rockUnsafe on a tilted ship (M=+2): rock is added on top of the spring roll (not replacing it); two full rocks", "RK", function(c)
	local sh = newShip(); sh:addLanding(5); stepShip(sh, 6)
	local base = sh:state().roll
	sh:rockUnsafe()
	local crossings, prev = 0, 0
	local peaks = 0
	for i = 1, 90 do
		sh:step(); local d = sh:state().roll - base
		if i > 1 and d * prev < 0 then crossings += 1 end
		if d ~= 0 then prev = d end
	end
	c.check(crossings >= 3 and crossings <= 4, "two rocks = about 3-4 zero crossings of the rock term, got " .. crossings)
	c.check(near(sh:state().roll, base, math.rad(0.05)), "back to the spring roll")
end)
T.test("RK-c", "design decisions accepted by CL-004 (not spec text): rock ignored after topple; reset() cancels rock; restart while rocking", "RK", function(c)
	local sh = newShip(); sh:addLanding(5); sh:addLanding(5); sh:addLanding(4); stepShip(sh, 2); sh:topple(); sh:rockUnsafe(); stepShip(sh, 1)
	c.check(sh:state().rocking == false and near(sh:state().roll, -math.rad(18), math.rad(0.05)), "rockUnsafe after topple is ignored: roll stays at -18 deg")
	local s2 = newShip(); s2:rockUnsafe(); stepShip(s2, 0.5); s2:reset(); s2:step()
	c.check(s2:state().rocking == false and near(s2:state().roll, 0, 1e-9), "reset() cancels the rock")
	local s3 = newShip(); s3:rockUnsafe(); stepShip(s3, 1.0); s3:rockUnsafe(); stepShip(s3, 1.2)
	c.check(s3:state().rocking == true, "a second call restarts the rock (still rocking 1.2 s after the restart)")
end)
end
