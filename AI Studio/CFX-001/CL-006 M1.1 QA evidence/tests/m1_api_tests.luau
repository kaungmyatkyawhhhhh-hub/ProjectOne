--!nocheck
-- CFX-001 M1 independent acceptance tests against the §5b public API (CL-006). Spec: assignment sha256 92e30baa... (evidence/spec_snapshot_2).
-- Expected values come from the spec and my own maths, never from the Impl. `Impl` = { Config, K (normalised constants), Crane, Ship, Drop, origin }.
local T = require("./lib/T")
local rbx = require("@lune/roblox")
local CFrame, Vector3 = rbx.CFrame, rbx.Vector3
return function(Impl)
local K = Impl.K
local DT = 1 / 60
local function near(a, b, tol) return math.abs(a - b) <= tol end
local function newCrane() return Impl.Crane.new(Impl.Config) end
local function newShip() return Impl.Ship.new(Impl.Config, Impl.origin) end
local function rollOf(cf) return math.atan2(cf.RightVector.Y, cf.RightVector.X) end
local function stepShip(sh, seconds) for _ = 1, math.floor(seconds / DT + 0.5) do sh:step() end end
-- drive crane to x, then hold `hold` seconds; calls fn(state) after every step
local function drive(cr, to, hold, fn)
	cr:setTarget(to)
	local n = 0
	while n < 3000 do
		cr:step(); n += 1
		if fn then fn(cr:state(), n) end
		local s = cr:state()
		if s.x == to and s.v == 0 then break end
	end
	for _ = 1, math.floor(hold / DT + 0.5) do cr:step(); n += 1; if fn then fn(cr:state(), n) end end
	return n
end
local function posPeaks(y)
	local out = {}
	for i = 2, #y - 1 do
		if y[i] > y[i - 1] and y[i] >= y[i + 1] and y[i] > 0 then
			local a, b, c = y[i - 1], y[i], y[i + 1]
			local d = a - 2 * b + c
			out[#out + 1] = { t = (i - 1 + (d ~= 0 and 0.5 * (a - c) / d or 0)) * DT, v = b }
		end
	end
	return out
end

------------------------------------------------------------------ API shape
T.test("API-a", "M1 public API exists with the §5b signatures and state fields", "API", function(c)
	local cr = newCrane()
	for _, f in { "setTarget", "setLength", "setSwingEnabled", "step", "state", "containerCFrame" } do c.check(type(cr[f]) == "function", "Crane:" .. f) end
	local sh = newShip()
	for _, f in { "addLanding", "reset", "step", "state", "shipCF", "slotCF" } do c.check(type(sh[f]) == "function", "Ship:" .. f) end
	c.check(type(Impl.Ship.targetColumn) == "function", "Ship.targetColumn")
	local d = Impl.Drop.new(CFrame.new(0, 29, 0), 1, 1, sh)
	c.check(type(d.step) == "function", "Drop:step")
	local s = cr:state()
	for _, k in { "x", "v", "a_t", "theta", "thetaDot", "L" } do c.check(s[k] ~= nil, "crane state field " .. k) end
	local ss = sh:state()
	for _, k in { "M", "roll", "rollVel", "bobY", "t" } do c.check(ss[k] ~= nil, "ship state field " .. k) end
	c.eq(s.x, -14, "initial x"); c.eq(s.v, 0, "initial v"); c.eq(s.theta, 0, "initial theta"); c.eq(s.thetaDot, 0, "initial thetaDot"); c.eq(s.L, K.L_loaded, "initial L = loaded")
	c.eq(ss.M, 0, "initial M"); c.check(near(ss.roll, 0, 1e-12), "initial roll 0")
end)

------------------------------------------------------------------ AT28
local function periodTest(L, expected, id, title)
	T.test(id, title, "AT28", function(c)
		local cr = newCrane(); cr:setLength(L)
		-- the M1 API has no theta setter: excite by a short trolley move, then let it ring with the trolley still
		cr:setTarget(-8)
		local arrived
		for i = 1, 600 do cr:step(); local s = cr:state(); if s.x == -8 and s.v == 0 then arrived = i break end end
		c.check(arrived ~= nil, "trolley arrived at -8")
		local y = {}
		for _ = 1, math.floor(16 / DT) do cr:step(); y[#y + 1] = cr:state().theta end
		local pk = posPeaks(y)
		c.check(#pk >= 4, "at least 4 positive peaks, got " .. #pk)
		local amp = pk[1] and pk[1].v or 0
		c.note(("free ring amplitude after the move = %.4f rad (linear regime needs a small amplitude)"):format(amp))
		c.check(amp > 0.01 and amp < 0.35, "usable ring amplitude " .. amp)
		for k = 1, math.min(3, #pk - 1) do
			local per = pk[k + 1].t - pk[k].t
			c.check(near(per, expected, expected * 0.03), ("period %d = %.4f s, expected %.2f +-3%%"):format(k, per, expected))
			c.note(("period %d = %.4f s (error %+.2f%%)"):format(k, per, (per / expected - 1) * 100))
		end
		local prev = 1e9
		for _, p in pk do c.check(p.v < prev, "peaks decay"); prev = p.v end
		c.eq(cr:state().x, -8, "trolley still"); c.eq(cr:state().v, 0, "trolley still (v)")
	end)
end
periodTest(11, 3.12, "AT28-a", "ring-down with the trolley still, loaded L=11: peak-to-peak period 3.12 s +-3%")
periodTest(8.7, 2.74, "AT28-b", "ring-down with the trolley still, empty L=8.7: peak-to-peak period 2.74 s +-3%")

T.test("AT28-c", "clamp: |theta| never exceeds 0.6 under hard reversals; at the clamp theta' is not outward (inelastic stop)", "AT28", function(c)
	local cr = newCrane()
	local worst, pinned, outwardAtClamp = 0, 0, 0
	local function watch(s)
		worst = math.max(worst, math.abs(s.theta))
		if math.abs(s.theta) >= 0.6 - 1e-12 then
			pinned += 1
			if s.theta * s.thetaDot > 1e-12 then outwardAtClamp += 1 end
		end
	end
	for _ = 1, 6 do drive(cr, 28, 0, watch); drive(cr, -14, 0, watch) end
	-- pump with alternating end targets at several half-periods (found by search on the oracle: |theta| reaches 0.6 for these)
	for _, half in { 0.7, 1.0, 1.3, 1.6, 2.0, 2.3 } do
		local cp = newCrane()
		for k = 1, 30 do
			cp:setTarget(k % 2 == 0 and 28 or -14)
			for _ = 1, math.floor(half * 60) do cp:step(); watch(cp:state()) end
		end
	end
	c.check(worst <= 0.6 + 1e-12, "max |theta| = " .. worst .. " (spec clamp 0.6; Config says " .. K.thetaClamp .. ")")
	c.note(("max |theta| reached %.4f; steps pinned at the clamp: %d"):format(worst, pinned))
	c.check(pinned > 0, "the run actually reached the clamp (so the stop rule was exercised)")
	c.eq(outwardAtClamp, 0, "steps at the clamp with theta' pointing outward")
end)
T.test("AT28-d", "damping: ring-down amplitude decays to ~0 (c = 1.4: amplitude factor exp(-14) after 20 s)", "AT28", function(c)
	local cr = newCrane(); drive(cr, 0, 0)
	local mx0 = 0; for _ = 1, 120 do cr:step(); mx0 = math.max(mx0, math.abs(cr:state().theta)) end
	for _ = 1, 60 * 20 do cr:step() end
	local mx1 = 0; for _ = 1, 120 do cr:step(); mx1 = math.max(mx1, math.abs(cr:state().theta)) end
	c.check(mx0 > 0.05, "swing excited: " .. mx0)
	c.check(mx1 < mx0 * 1e-4, ("amplitude after 20 s: %.2e (was %.3f)"):format(mx1, mx0))
end)

------------------------------------------------------------------ AT37
T.test("AT37-a", "container roll leans toward the rope: theta>0 -> up-vector X<0; theta<0 -> X>0; theta=0 upright", "AT37", function(c)
	local cr = newCrane(); local sawPos, sawNeg = false, false
	local function chk(s)
		local up = cr:containerCFrame().UpVector
		local th = s.theta
		if th > 0.02 then sawPos = true; c.check(up.X < 0, ("theta=%.3f up.X=%.4f must be < 0"):format(th, up.X)) end
		if th < -0.02 then sawNeg = true; c.check(up.X > 0, ("theta=%.3f up.X=%.4f must be > 0"):format(th, up.X)) end
		c.check(near(up.X, -math.sin(th / 2), 1e-6), ("up.X = -sin(theta/2): got %.6f vs %.6f"):format(up.X, -math.sin(th / 2)))
		c.check(near(up.Y, math.cos(th / 2), 1e-6), "up.Y = cos(theta/2)")
	end
	drive(cr, 28, 0, chk); drive(cr, -14, 0, chk)
	c.check(sawPos and sawNeg, "both swing directions exercised")
	local u0 = newCrane():containerCFrame().UpVector
	c.check(near(u0.X, 0, 1e-6) and near(u0.Y, 1, 1e-6), "theta=0 upright")
end)
T.test("AT37-b", "container centre = (x + L sin th, 40 - L cos th, 0) with L loaded and empty", "AT37", function(c)
	for _, L in { K.L_loaded, K.L_empty } do
		local cr = newCrane(); cr:setLength(L)
		local bad = 0
		local function chk(s)
			local p = cr:containerCFrame().Position
			local ex, ey = s.x + L * math.sin(s.theta), K.railY - L * math.cos(s.theta)
			if not (near(p.X, ex, 1e-4) and near(p.Y, ey, 1e-4) and near(p.Z, 0, 1e-4)) then bad += 1 end
			c.check(near(s.L, L, 1e-12), "state L")
		end
		drive(cr, 28, 0, chk); drive(cr, 3, 0, chk)
		c.eq(bad, 0, ("L=%g: steps with container centre off the formula"):format(L))
	end
	local p = newCrane():containerCFrame().Position
	c.check(near(p.X, -14, 1e-4) and near(p.Y, 29, 1e-4), "rest: (-14, 29) loaded")
end)
T.test("AT37-c", "swing direction: accelerating toward +X pushes theta negative (container lags); toward -X positive", "AT37", function(c)
	local cr = newCrane(); cr:setTarget(28)
	for _ = 1, 30 do cr:step() end
	local s = cr:state()
	c.check(s.a_t > 19 and s.theta < -0.01, ("moving to +X at t=0.5 s: a_t=%.2f theta=%.4f must be < -0.01"):format(s.a_t, s.theta))
	local cr2 = newCrane(); drive(cr2, 28, 3); cr2:setTarget(-14)
	for _ = 1, 30 do cr2:step() end
	c.check(cr2:state().theta > 0.01, "moving to -X: theta positive, got " .. cr2:state().theta)
end)

------------------------------------------------------------------ AT29
T.test("AT29-a", "SwingEnabled=false: theta = theta' = 0 every step; container X == trolley X; a_t still recorded", "AT29", function(c)
	local cr = newCrane(); cr:setSwingEnabled(false)
	local bad, n, sawA = 0, 0, false
	local function chk(s)
		n += 1
		if s.theta ~= 0 or s.thetaDot ~= 0 then bad += 1 end
		if math.abs(cr:containerCFrame().Position.X - s.x) > 1e-4 then bad += 1 end
		if math.abs(s.a_t) > 1 then sawA = true end
	end
	for _, to in { 28, 5, 20, -14, 13 } do drive(cr, to, 0.2, chk) end
	c.check(n > 500, "steps exercised: " .. n)
	c.eq(bad, 0, "violations")
	c.check(sawA, "a_t is still recorded with swing off")
end)
T.test("AT29-b", "trolley timings identical with swing on and off (spec: within 1 frame; tested: exact), peak speed 12", "AT29", function(c)
	local a, b = newCrane(), newCrane(); b:setSwingEnabled(false)
	local diff, mv = 0, 0
	for _, to in { 28, 0, 20 } do
		a:setTarget(to); b:setTarget(to)
		local n = 0
		while n < 2000 do
			a:step(); b:step(); n += 1
			local sa, sb = a:state(), b:state()
			if sa.x ~= sb.x or sa.v ~= sb.v then diff += 1 end
			mv = math.max(mv, math.abs(sa.v))
			if sa.x == to and sa.v == 0 and sb.x == to and sb.v == 0 then break end
		end
		if to == 28 then c.check(near(n * DT, 4.1, 0.2), ("-14 -> 28 took %.3f s, expected about 4.1 s (v 12, a 20)"):format(n * DT)) end
	end
	c.eq(diff, 0, "steps where x or v differ")
	c.check(near(mv, 12, 1e-9), "peak speed = v_max, got " .. mv)
end)
T.test("AT29-c", "swing off clears theta and theta'; re-enabling starts from rest; setLength carries theta/theta' over", "AT29", function(c)
	local cr = newCrane(); drive(cr, 28, 0)
	local s = cr:state(); c.check(math.abs(s.theta) > 0.05, "swinging before the test: " .. s.theta)
	cr:setSwingEnabled(false); cr:step()
	s = cr:state(); c.check(s.theta == 0 and s.thetaDot == 0, "off: both zero")
	cr:setSwingEnabled(true); for _ = 1, 600 do cr:step() end
	c.check(math.abs(cr:state().theta) < 1e-9, "re-enabled with the trolley still: stays at rest")
	local c2 = newCrane(); drive(c2, 20, 0)
	local before = c2:state()
	c2:setLength(K.L_empty)
	local after = c2:state()
	c.eq(after.theta, before.theta, "setLength keeps theta"); c.eq(after.thetaDot, before.thetaDot, "setLength keeps theta'"); c.eq(after.L, K.L_empty, "L changed")
end)
T.test("AT29-f", "hoist ease: easeToRest() drives theta linearly to 0 in 0.2 s with theta' = -theta0/0.2, easing true until both are exactly 0", "AT29", function(c)
	for _, dir in { 1, -1 } do
		local cr = newCrane(); drive(cr, dir > 0 and 28 or -14, 0)
		drive(cr, dir > 0 and -14 or 28, 0.0)
		-- trolley now at rest; let the swing ring, then catch it mid-swing at a clearly nonzero angle
		local th0
		for _ = 1, 200 do cr:step(); local s = cr:state(); if math.abs(s.theta) > 0.12 then th0 = s.theta break end end
		c.check(th0 ~= nil, "found a swing angle > 0.12 to ease from")
		if th0 then
			c.eq(cr:state().easing, false, "easing is false before easeToRest")
			cr:easeToRest()
			local series, dots, n, endedAt = {}, {}, 0, nil
			for i = 1, 20 do
				cr:step(); local s = cr:state(); n += 1
				series[i] = s.theta; dots[i] = s.thetaDot
				if not s.easing and not endedAt then endedAt = i end
			end
			c.check(endedAt ~= nil and near(endedAt, 12, 1), "ease lasts 0.2 s = 12 steps (+-1), ended at step " .. tostring(endedAt))
			local e = endedAt or 12
			c.check(series[e] == 0 and dots[e] == 0, "theta = theta' = 0 exactly at the end")
			local step = series[1] - series[2]
			local linear = true
			for i = 1, e - 2 do if math.abs((series[i] - series[i + 1]) - step) > 1e-6 then linear = false end end
			c.check(linear, "theta decreases by equal increments (linear, not integrated)")
			local exp = -th0 / 0.2
			c.check(math.abs(dots[2] - exp) <= math.abs(exp) * 0.1, ("theta' during the ease %.4f vs -theta0/0.2 = %.4f"):format(dots[2], exp))
			c.check(math.abs(series[1]) < math.abs(th0) and math.abs(series[e - 1]) < math.abs(series[1]), "magnitude falls monotonically")
			for i = e, 20 do c.check(series[i] == 0 and dots[i] == 0, "stays at rest after the ease (step " .. i .. ")") end
		end
	end
end)
T.test("AT29-d", "setTarget clamps to [-14, 28]", "AT29", function(c)
	local cr = newCrane(); cr:setTarget(500)
	for _ = 1, 1200 do cr:step() end
	c.check(near(cr:state().x, 28, 1e-9), "high clamp, x = " .. cr:state().x)
	cr:setTarget(-500)
	for _ = 1, 1200 do cr:step() end
	c.check(near(cr:state().x, -14, 1e-9), "low clamp, x = " .. cr:state().x)
end)
T.test("AT29-e", "a_t = (v_new - v_old)/dt each step incl. the snap step; theta update is the specified semi-implicit Euler", "AT29", function(c)
	local cr = newCrane(); cr:setTarget(10)
	local prevV, prev = 0, cr:state()
	local bad, sawSnap, badTh = 0, false, 0
	for _ = 1, 800 do
		cr:step(); local s = cr:state()
		if math.abs(s.a_t - (s.v - prevV) / DT) > 1e-6 then bad += 1 end
		if s.v == 0 and prevV ~= 0 then sawSnap = true end
		if math.abs(prev.theta) < 0.5 and math.abs(s.theta) < 0.5 then
			local acc = -(50 / s.L) * math.sin(prev.theta) - (s.a_t / s.L) * math.cos(prev.theta) - 1.4 * prev.thetaDot
			if math.abs(s.thetaDot - (prev.thetaDot + acc * DT)) > 1e-9 then badTh += 1 end
			if math.abs(s.theta - (prev.theta + s.thetaDot * DT)) > 1e-9 then badTh += 1 end
		end
		prevV, prev = s.v, s
	end
	c.eq(bad, 0, "steps where a_t != dv/dt"); c.check(sawSnap, "a snap step occurred")
	c.eq(badTh, 0, "steps that deviate from the specified update")
end)

------------------------------------------------------------------ AT9 / AT18 targeting
T.test("AT9-a", "targeting table: -3.26 off, 3.2499 col 1, 3.25 col 2, 16.5 col 4, 29.25 off; unchanged after the ship rolled", "AT9", function(c)
	local cases = { { -3.26, nil }, { 3.2499, 1 }, { 3.25, 2 }, { 16.5, 4 }, { 29.25, nil } }
	for _, cs in cases do c.eq(Impl.Ship.targetColumn(cs[1]), cs[2], "gx=" .. tostring(cs[1])) end
	local sh = newShip(); sh:addLanding(5); sh:addLanding(5); stepShip(sh, 3)
	for _, cs in cases do c.eq(Impl.Ship.targetColumn(cs[1]), cs[2], "gx=" .. tostring(cs[1]) .. " after the ship rolled") end
end)
T.test("AT9-b", "every column edge +-1e-6 and centre; far values", "AT9", function(c)
	for col = 1, 5 do
		local cx = 6.5 * (col - 1)
		c.eq(Impl.Ship.targetColumn(cx), col, "centre " .. col)
		c.eq(Impl.Ship.targetColumn(cx - 3.25 + 1e-6), col, "just inside left edge " .. col)
		c.eq(Impl.Ship.targetColumn(cx + 3.25 - 1e-6), col, "just inside right edge " .. col)
	end
	c.eq(Impl.Ship.targetColumn(-3.25 - 1e-6), nil, "just left of the grid")
	c.eq(Impl.Ship.targetColumn(29.25 - 1e-6), 5, "just inside the right edge of col 5")
	c.eq(Impl.Ship.targetColumn(-1e6), nil, "far left"); c.eq(Impl.Ship.targetColumn(1e6), nil, "far right")
end)
T.test("AT18-a", "swing shifts the target: trolley at x=13, theta 0.25 -> col 3, theta 0.35 -> col 4; the real crane changes columns vs a rigid one", "AT18", function(c)
	local x1 = 13 + 11 * math.sin(0.25)
	local x2 = 13 + 11 * math.sin(0.35)
	c.eq(Impl.Ship.targetColumn(x1), 3, "theta 0.25"); c.eq(Impl.Ship.targetColumn(x2), 4, "theta 0.35"); c.eq(Impl.Ship.targetColumn(13), 3, "theta 0")
	local cr, rg = newCrane(), newCrane(); rg:setSwingEnabled(false)
	local shifted, steps = 0, 0
	for i = 1, 60 do
		local tgt = ({ 13, 0, 26, 6.5, 19.5 })[i % 5 + 1]
		cr:setTarget(tgt); rg:setTarget(tgt)
		for _ = 1, 45 do
			cr:step(); rg:step(); steps += 1
			local cs, rs = Impl.Ship.targetColumn(cr:containerCFrame().Position.X), Impl.Ship.targetColumn(rg:containerCFrame().Position.X)
			if cs ~= rs then shifted += 1 end
		end
	end
	c.check(shifted > 100, "swing changes the target column in many frames of a scripted run: " .. shifted .. " of " .. steps)
end)
local function slotRef(ss, col, tier)
	local r = ss.roll
	local lx, ly = 6.5 * (col - 1), 8 + 4 * (tier - 1)
	local rx, ry = lx - 13, ly - 3
	return Vector3.new(13 + rx * math.cos(r) - ry * math.sin(r) - ss.bobY * math.sin(r), 3 + rx * math.sin(r) + ry * math.cos(r) + ss.bobY * math.cos(r), 0), r
end
T.test("AT18-b", "shipCF/slotCF follow the spec formula for every col/tier, level and rolled, bobbing", "AT18", function(c)
	local sh = newShip()
	local worst = 0
	for _, M in { 0, 1, 2 } do
		if M > 0 then sh:addLanding(5) end
		stepShip(sh, 2.37)
		local ss = sh:state()
		for col = 1, 5 do for tier = 1, 4 do
			local p, r = slotRef(ss, col, tier)
			local cf = sh:slotCF(col, tier)
			local err = (cf.Position - p).Magnitude
			worst = math.max(worst, err)
			c.check(err < 1e-4, ("M=%d col %d tier %d: slotCF %s vs spec formula %s"):format(ss.M, col, tier, tostring(cf.Position), tostring(p)))
			c.check(near(rollOf(cf), r, 1e-4), "slot orientation = ship roll")
		end end
	end
	c.note("worst slotCF deviation from the spec formula: " .. worst)
end)
T.test("AT18-c", "a drop lands on the LIVE slot (within 0.01) for every col/tier, with the ship level, tilted and bobbing", "AT18", function(c)
	local worst, drops = 0, 0
	for _, setup in { { "level", 0 }, { "M=+2", 1 }, { "M=-4", 2 } } do
		for col = 1, 5 do for tier = 1, 4 do
			local sh = newShip()
			if setup[2] == 1 then sh:addLanding(5) elseif setup[2] == 2 then sh:addLanding(1); sh:addLanding(1) end
			stepShip(sh, 1.7)
			local d = Impl.Drop.new(CFrame.new(6.5 * (col - 1), 29, 0), col, tier, sh)
			local n, doneCF = 0, nil
			while n < 600 do
				sh:step()
				local cf, done = d:step(); n += 1
				if done then doneCF = cf break end
			end
			c.check(doneCF ~= nil, ("%s col %d tier %d: drop completes"):format(setup[1], col, tier))
			if doneCF then
				drops += 1
				local live = sh:slotCF(col, tier)
				local err = (doneCF.Position - live.Position).Magnitude
				worst = math.max(worst, err)
				c.check(err <= 0.01, ("%s col %d tier %d: landed %s, live slot %s"):format(setup[1], col, tier, tostring(doneCF.Position), tostring(live.Position)))
				c.check(near(rollOf(doneCF), rollOf(live), 0.01), "landed orientation = live slot orientation")
			end
		end end
	end
	c.note(("worst landing error over %d drops: %.3e"):format(drops, worst))
end)
T.test("AT18-d", "drop timing and path (ship frozen): phase 1 = 0.15 s at constant world Y, phase 2 T = sqrt(2*s0/120), s(t) = s0(1-(t/T)^2)", "AT18", function(c)
	for _, setup in { { "level", 0 }, { "tilted M=+2", 1 }, { "tilted M=-2", -1 } } do
		local sh = newShip()
		if setup[2] == 1 then sh:addLanding(5) elseif setup[2] == -1 then sh:addLanding(1) end
		stepShip(sh, 6.0)
		local col, tier = 3, 2
		local slot = sh:slotCF(col, tier)
		local r = rollOf(slot)
		local s0 = (29 - slot.Position.Y) / math.cos(r)
		local T_ = math.sqrt(2 * s0 / 120)
		local d = Impl.Drop.new(CFrame.new(13, 29, 0), col, tier, sh)
		local frames, doneAt = 0, nil
		local ok1, ok2, mono = true, true, true
		local lastS = s0
		while frames < 600 do
			local cf, done = d:step(); frames += 1
			local t = frames * DT
			if t <= 0.15 + 1e-9 then
				if math.abs(cf.Position.Y - 29) > 0.02 then ok1 = false end
			elseif not done then
				local tt = t - 0.15
				local s = math.max(s0 * (1 - (tt / T_) ^ 2), 0)
				local rel = slot:PointToObjectSpace(cf.Position)
				if math.abs(rel.Y - s) > 0.05 or math.abs(rel.X) > 0.05 then ok2 = false end
				if rel.Y > lastS + 1e-6 then mono = false end
				lastS = rel.Y
			end
			if done then doneAt = frames break end
		end
		c.check(doneAt ~= nil, setup[1] .. ": done")
		c.check(doneAt and near(doneAt * DT, 0.15 + T_, 2 * DT), ("%s: total %.4f s vs 0.15 + T = %.4f"):format(setup[1], (doneAt or 0) * DT, 0.15 + T_))
		c.check(ok1, setup[1] .. ": phase 1 holds the world Y")
		c.check(ok2, setup[1] .. ": phase 2 follows s0*(1-(t/T)^2) along the slot axis (within 0.05)")
		c.check(mono, setup[1] .. ": phase 2 monotone toward the slot")
	end
end)
T.test("AT18-e", "drop is not done early", "AT18", function(c)
	local sh = newShip(); stepShip(sh, 1)
	local d = Impl.Drop.new(CFrame.new(0, 29, 0), 1, 1, sh)
	local early = 0
	for _ = 1, 20 do local _, done = d:step(); if done then early += 1 end end
	c.eq(early, 0, "not done in the first 20 frames")
end)

------------------------------------------------------------------ AT17
T.test("AT17-a", "balance and tilt: M = sum of weights; M=+2 settles to roll -5 deg (clockwise); M=-2 to +5; M=0 to 0; M=+4 to -10 (mean)", "AT17", function(c)
	local w = { -2, -1, 0, 1, 2 }
	for col = 1, 5 do local sh = newShip(); c.eq(sh:addLanding(col), w[col], "addLanding(" .. col .. ") returns d") end
	local sh = newShip()
	c.eq(sh:addLanding(5), 2, "M after one col-5 landing")
	stepShip(sh, 6)
	local ss = sh:state()
	c.check(near(ss.roll, -math.rad(5), math.rad(0.05)), ("M=+2 roll %.4f deg, expected -5"):format(math.deg(ss.roll)))
	local sn = newShip(); sn:addLanding(1); stepShip(sn, 6)
	c.check(near(sn:state().roll, math.rad(5), math.rad(0.05)), "M=-2 roll +5 deg")
	local s0 = newShip(); stepShip(s0, 3)
	c.check(near(s0:state().roll, 0, 1e-6), "M=0 roll 0")
	local s4 = newShip(); s4:addLanding(5); s4:addLanding(5); stepShip(s4, 6)
	local rmean = 0
	for _ = 1, 60 do s4:step(); rmean += s4:state().roll / 60 end
	c.check(near(rmean, -math.rad(10), math.rad(0.15)), ("M=+4 mean roll %.4f deg, expected -10"):format(math.deg(rmean)))
	sh:reset(); stepShip(sh, 0.01)
	c.eq(sh:state().M, 0, "reset: M = 0")
end)
T.test("AT17-b", "M=+2: col 5 tier 1 slot is LOWER than col 1 by about 2.27 (right side down)", "AT17", function(c)
	local sh = newShip(); sh:addLanding(5); stepShip(sh, 6)
	local y5 = sh:slotCF(5, 1).Position.Y; local y1 = sh:slotCF(1, 1).Position.Y
	c.check(y5 < y1, ("col5 Y %.4f must be < col1 Y %.4f"):format(y5, y1))
	c.check(near(y1 - y5, 2.266, 0.05), ("difference %.4f, expected about 2.27 (hand-computed from roll -5 deg)"):format(y1 - y5))
	local lvl = newShip(); stepShip(lvl, 1)
	local bob = lvl:state().bobY
	for col = 1, 5 do c.check(near(lvl:slotCF(col, 1).Position.Y, 8 + bob, 1e-6), "level ship tier-1 slot Y = 8 + bob at col " .. col) end
end)
T.test("AT17-c", "topple (Ship owns it): M=+5 -> topple() rolls linearly to -18 deg (clockwise) in 0.6 s and holds; M=-5 mirrors; reset() restores", "AT17", function(c)
	local function run(landings, sign)
		local sh = newShip()
		for _, col in landings do sh:addLanding(col) end
		c.eq(sh:state().M, 5 * sign, "M")
		stepShip(sh, 4)
		local r0 = sh:state().roll
		c.check(near(r0, -sign * math.rad(12.5), math.rad(0.1)), ("before topple: |M|=5 balance tilt %.3f deg, expected %.1f"):format(math.deg(r0), -sign * 12.5))
		sh:topple()
		local prev, mono, series = r0, true, {}
		for i = 1, 36 do
			sh:step(); local r = sh:state().roll; series[i] = r
			if (r - prev) * (-sign) < -1e-9 then mono = false end
			prev = r
		end
		c.check(near(series[36], -sign * math.rad(18), math.rad(0.05)), ("roll at 0.6 s = %.4f deg, expected %d"):format(math.deg(series[36]), -sign * 18))
		c.check(mono, "roll moves monotonically toward the topple angle")
		local mid = r0 + (-sign * math.rad(18) - r0) / 2
		c.check(near(series[18], mid, math.rad(0.15)), ("linear: half way at 0.3 s, got %.3f deg, expected %.3f"):format(math.deg(series[18]), math.deg(mid)))
		local worst = 0
		for _ = 1, 60 * 3 do sh:step(); worst = math.max(worst, math.abs(sh:state().roll)) end
		c.check(worst <= math.rad(18) + math.rad(0.01) and near(sh:state().roll, -sign * math.rad(18), math.rad(0.05)), ("holds at 18 deg with no overshoot or spring: max |roll| %.4f deg"):format(math.deg(worst)))
		sh:reset(); stepShip(sh, 4)
		c.check(near(sh:state().roll, 0, math.rad(0.05)) and sh:state().M == 0, "reset() restores M = 0 and the spring settles the roll to 0")
	end
	run({ 5, 5, 4 }, 1)
	run({ 1, 1, 2 }, -1)
	-- topple called straight after the landing, while the roll is still moving: ramps from the current roll
	local sh = newShip(); sh:addLanding(5); sh:addLanding(5); sh:addLanding(4)
	stepShip(sh, 0.2); local rr = sh:state().roll; sh:topple(); stepShip(sh, 0.6)
	c.check(near(sh:state().roll, -math.rad(18), math.rad(0.05)), ("topple from mid-motion (start %.2f deg) still ends at -18, got %.3f"):format(math.deg(rr), math.deg(sh:state().roll)))
end)
T.test("AT17-d", "tilt dynamics: step response overshoot ~25.4% and first peak ~0.273 s (natural period 0.5 s, damping ratio 0.4)", "AT17", function(c)
	local sh = newShip(); sh:addLanding(5)
	local target = -math.rad(5)
	local over, tPeak = 0, 0
	for i = 1, 120 do
		sh:step()
		local o = (target - sh:state().roll) / math.abs(target)
		if o > over then over = o; tPeak = i * DT end
	end
	local expect = math.exp(-math.pi * 0.4 / math.sqrt(1 - 0.16))
	local tp = math.pi / (2 * math.pi / 0.5 * math.sqrt(1 - 0.16))
	c.note(("overshoot %.4f (analytic %.4f), peak time %.3f s (analytic %.3f s)"):format(over, expect, tPeak, tp))
	c.check(near(over, expect, 0.03), ("overshoot %.4f vs analytic %.4f"):format(over, expect))
	c.check(near(tPeak, tp, 0.06), ("time of first peak %.3f s vs analytic %.3f s"):format(tPeak, tp))
end)
T.test("AT17-e", "bob +-0.15 at 0.25 Hz; warning wobble +-0.5 deg at 1 Hz only when |M| is 3-4", "AT17", function(c)
	local sh = newShip()
	local mn, mx = 1e9, -1e9
	local series = {}
	for _ = 1, 60 * 12 do sh:step(); local b = sh:state().bobY; mn, mx = math.min(mn, b), math.max(mx, b); series[#series + 1] = b end
	c.check(near(mx, K.bobAmp, 0.003) and near(mn, -K.bobAmp, 0.003), ("bob range %.4f .. %.4f, expected +-0.15"):format(mn, mx))
	local pk = posPeaks(series)
	c.check(#pk >= 2 and near(pk[2].t - pk[1].t, 4.0, 0.1), "bob period 4 s (0.25 Hz)")
	local function ripple(landings)
		local s = newShip()
		for _, col in landings do s:addLanding(col) end
		stepShip(s, 8)
		local lo, hi = 1e9, -1e9
		for _ = 1, 120 do s:step(); local r = s:state().roll; lo, hi = math.min(lo, r), math.max(hi, r) end
		return math.deg((hi - lo) / 2)
	end
	local r2, r3, r4 = ripple({ 5 }), ripple({ 5, 4 }), ripple({ 5, 5 })
	c.check(r2 < 0.05, ("|M|=2: no wobble, ripple %.4f deg"):format(r2))
	c.check(r3 > 0.3 and r3 < 0.7, ("|M|=3: wobble amplitude %.4f deg, expected about 0.5"):format(r3))
	c.check(r4 > 0.3 and r4 < 0.7, ("|M|=4: wobble amplitude %.4f deg, expected about 0.5"):format(r4))
end)

------------------------------------------------------------------ AT31 envelope
local function corners(cf, hx, hy)
	local out = {}
	for _, sx in { -hx, hx } do for _, sy in { -hy, hy } do out[#out + 1] = (cf * CFrame.new(sx, sy, 0)).Position end end
	return out
end
T.test("AT31", "clearance (lowest carried corner minus highest placed corner) >= 2.0 across the envelope, measured on the real Ship and Crane", "AT31", function(c)
	local cr = newCrane(); local lowestReal = 1e9
	local function watch() for _, p in corners(cr:containerCFrame(), 3, 2) do lowestReal = math.min(lowestReal, p.Y) end end
	for _ = 1, 4 do drive(cr, 28, 0.3, watch); drive(cr, -14, 0.3, watch) end
	local lowestSweep = 1e9
	for i = -60, 60 do
		local th = i / 100
		local cf = CFrame.new(0, K.railY - K.L_loaded * math.cos(th), 0) * CFrame.Angles(0, 0, th / 2)
		for _, p in corners(cf, 3, 2) do lowestSweep = math.min(lowestSweep, p.Y) end
	end
	c.note(("lowest carried corner: analytic sweep over |theta|<=0.6 = %.3f; real Crane run = %.3f (CL-004 review: 26.90)"):format(lowestSweep, lowestReal))
	c.check(lowestReal >= lowestSweep - 1e-6, "real crane never carries lower than the analytic sweep")
	local function highest(landings)
		local sh = newShip(); local hi, hiSteady = -1e9, -1e9
		for _, col in landings do sh:addLanding(col) end
		for i = 1, 60 * 24 do
			sh:step()
			for col = 1, 5 do for tier = 1, 4 do
				for _, p in corners(sh:slotCF(col, tier), 3, 2) do
					hi = math.max(hi, p.Y); if i > 60 * 6 then hiSteady = math.max(hiSteady, p.Y) end
				end
			end end
		end
		return hi, hiSteady
	end
	local worstAll, worstSteady = -1e9, -1e9
	for _, set in { { 5, 5 }, { 1, 1 }, { 5, 4, 4 }, { 1, 2, 2 } } do
		local a, b = highest(set); worstAll = math.max(worstAll, a); worstSteady = math.max(worstSteady, b)
	end
	local clrSteady, clrAll = lowestSweep - worstSteady, lowestSweep - worstAll
	c.note(("highest placed corner: steady (wobble+bob) = %.3f -> clearance %.3f; including the landing transient = %.3f -> clearance %.3f"):format(worstSteady, clrSteady, worstAll, clrAll))
	c.note(("MARGIN over the 2.0 floor: steady %.3f; with transient %.3f (the transient happens while the crane is empty, so it is informational)"):format(clrSteady - 2, clrAll - 2))
	c.check(clrSteady >= 2.0, ("steady clearance %.3f must be >= 2.0"):format(clrSteady))
	local lit = -1e9
	for M = 0, 4 do
		local deg = K.rollPerM_deg * M + 0.25 * K.rollPerM_deg + (M >= 3 and K.wobbleDeg or 0)
		local base = CFrame.new(Impl.origin) * CFrame.new(K.pivotX, K.pivotY, 0) * CFrame.Angles(0, 0, math.rad(deg)) * CFrame.new(-K.pivotX, -K.pivotY, 0) * CFrame.new(0, K.bobAmp, 0)
		for col = 1, 5 do for tier = 1, 4 do
			for _, p in corners(base * CFrame.new(K.colSpacing * (col - 1), K.tierBase + K.tierH * (tier - 1), 0), 3, 2) do lit = math.max(lit, p.Y) end
		end end
	end
	c.note(("AT31 literal parameters from Config: clearance %.3f"):format(lowestSweep - lit))
	c.check(lowestSweep - lit >= 2.0, ("AT31 literal clearance %.3f must be >= 2.0"):format(lowestSweep - lit))
end)

------------------------------------------------------------------ AT1 determinism
local function session(log, swing)
	local cr = newCrane(); cr:setSwingEnabled(swing)
	local cols, th = {}, {}
	for _, leg in log do
		drive(cr, leg.to, leg.hold, function(s) th[#th + 1] = s.theta end)
		cols[#cols + 1] = Impl.Ship.targetColumn(cr:containerCFrame().Position.X) or 0
	end
	return table.concat(cols, ","), th
end
local function same(a, b) if #a ~= #b then return false end for i = 1, #a do if a[i] ~= b[i] then return false end end return true end
T.test("AT1", "same scripted input log twice -> identical drop columns and bit-identical theta series; a different log differs; swing changes landings", "AT1", function(c)
	local log = { { to = 13, hold = 0.3 }, { to = 26, hold = 0.9 }, { to = 0, hold = 0.2 }, { to = 19.5, hold = 1.7 }, { to = 6.5, hold = 0 } }
	local a1, t1 = session(log, true)
	local a2, t2 = session(log, true)
	c.eq(a1, a2, "drop columns, run 1 vs 2"); c.check(same(t1, t2), "theta series bit-identical (" .. #t1 .. " steps)")
	local function pipeline()
		local cr, sh = newCrane(), newShip()
		local out = {}
		for _, leg in log do
			drive(cr, leg.to, leg.hold)
			local col = Impl.Ship.targetColumn(cr:containerCFrame().Position.X)
			if col then
				local d = Impl.Drop.new(cr:containerCFrame(), col, 1, sh)
				local done, cf = false, nil
				for _ = 1, 600 do sh:step(); cf, done = d:step(); if done then break end end
				sh:addLanding(col)
				out[#out + 1] = ("%d:%.9f:%.9f"):format(col, cf.Position.X, cf.Position.Y)
			end
		end
		return table.concat(out, "|")
	end
	c.eq(pipeline(), pipeline(), "crane + ship + drop pipeline, run 1 vs 2")
	local log2 = { { to = 13, hold = 0.3 }, { to = 26, hold = 0.1 }, { to = 0, hold = 0.2 }, { to = 19.5, hold = 1.7 }, { to = 6.5, hold = 0 } }
	local _, tb = session(log2, true)
	c.check(not same(t1, tb), "a different log changes the trajectory")
	local s_on = session(log, true); local s_off = session(log, false)
	c.note("swing-on columns " .. s_on .. " | swing-off columns " .. s_off)
	c.check(s_on ~= s_off, "swing changes at least one landing column in this log")
end)
end
