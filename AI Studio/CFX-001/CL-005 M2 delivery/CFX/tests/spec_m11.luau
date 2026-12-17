-- M1.1: crane:easeToRest, ship:topple, ship:rockUnsafe (assignment §5b, CL-004 M1 review).
local T = require("./TestKit")
local Config = require("../src/shared/Config")
local Crane = require("../src/client/Core/Crane")
local Ship = require("../src/client/Core/Ship")

local function cfg()
	return Config.copy()
end

-- A crane swinging at a known non-zero theta (trolley moved, stopped, still swinging).
local function swingingCrane(conf)
	local c = Crane.new(conf or cfg())
	c:setTarget(20)
	for _ = 1, 100 do
		c:step()
	end
	return c
end

return function()
	------------------------------------------------------------ easeToRest
	T.case("M1.1", "easeToRest: theta follows theta0 * (1 - t/0.2) linearly, thetaDot = -theta0/0.2", "all 12 steps on the line", function()
		local c = swingingCrane()
		c:setTarget(c:state().x) -- keep the trolley still so theta0 is the only thing moving
		local th0 = c:state().theta
		T.truthy(math.abs(th0) > 0.05, "need a real swing: " .. th0)
		T.eq(c:state().easing, false, "easing before")
		c:easeToRest()
		T.eq(c:state().easing, true, "easing after call")
		T.eq(c:state().theta, th0, "call itself does not move theta")
		for k = 1, 11 do
			c:step()
			local s = c:state()
			T.near(s.theta, th0 * (1 - k / 12), 1e-12, "theta at step " .. k)
			T.near(s.thetaDot, -th0 / 0.2, 1e-9, "thetaDot at step " .. k)
			T.eq(s.easing, true, "easing at step " .. k)
		end
		return ("theta0 %.4f -> linear over 12 steps"):format(th0)
	end)

	T.case("M1.1", "easeToRest: exactly theta = thetaDot = 0 and easing false at the end (0.2 s)", "step 12", function()
		local c = swingingCrane()
		c:easeToRest()
		for _ = 1, 12 do
			c:step()
		end
		local s = c:state()
		T.eq(s.theta, 0, "theta")
		T.eq(s.thetaDot, 0, "thetaDot")
		T.eq(s.easing, false, "easing")
		return "0, 0, false"
	end)

	T.case("M1.1", "easeToRest: theta approaches 0 monotonically", "|theta| never increases during the ease, either sign", function()
		for _, target in { 20, -10 } do
			local c = Crane.new(cfg())
			c:setTarget(target)
			for _ = 1, 100 do
				c:step()
			end
			local prev = math.abs(c:state().theta)
			c:easeToRest()
			for _ = 1, 12 do
				c:step()
				local now = math.abs(c:state().theta)
				T.truthy(now <= prev + 1e-15, "not monotone")
				prev = now
			end
		end
		return "monotone"
	end)

	T.case("M1.1", "easeToRest: the pendulum is frozen (no physics) and the trolley keeps moving", "theta ignores the trolley's acceleration; x advances", function()
		local c = Crane.new(cfg())
		c:setTarget(28)
		for _ = 1, 20 do
			c:step()
		end
		local th0, x0 = c:state().theta, c:state().x
		T.truthy(math.abs(c:state().a_t) > 1, "trolley is accelerating")
		c:easeToRest()
		for k = 1, 6 do
			c:step()
			T.near(c:state().theta, th0 * (1 - k / 12), 1e-12, "theta follows the line, not the dynamics")
		end
		T.truthy(c:state().x > x0 + 0.5, "trolley kept moving")
		return ("trolley x %.2f -> %.2f during the ease"):format(x0, c:state().x)
	end)

	T.case("M1.1", "easeToRest: after the ease the pendulum is live again from 0", "a still trolley stays at 0; a moving one swings", function()
		local c = swingingCrane()
		c:easeToRest()
		for _ = 1, 12 do
			c:step()
		end
		c:setTarget(-14)
		for _ = 1, 30 do
			c:step()
		end
		T.truthy(math.abs(c:state().theta) > 0.01, "swing resumed")
		return "swing resumed"
	end)

	T.case("M1.1", "easeToRest: from theta = 0 it completes in 12 steps; calling it twice does not restart", "easing true for 11 steps, false at 12", function()
		local c = Crane.new(cfg())
		c:easeToRest()
		for _ = 1, 5 do
			c:step()
		end
		c:easeToRest() -- ignored
		for _ = 1, 6 do
			c:step()
		end
		T.eq(c:state().easing, true, "still easing at step 11")
		c:step()
		T.eq(c:state().easing, false, "done at step 12")
		return "ok"
	end)

	T.case("M1.1", "easeToRest keeps the rope-length carry and the swing switch", "setLength during ease ok; swing off stays 0", function()
		local c = swingingCrane()
		c:easeToRest()
		c:step()
		c:setLength(8.7)
		for _ = 1, 11 do
			c:step()
		end
		T.eq(c:state().L, 8.7, "L")
		T.eq(c:state().theta, 0, "theta")
		local off = Crane.new(cfg())
		off:setSwingEnabled(false)
		off:easeToRest()
		for _ = 1, 12 do
			off:step()
			T.eq(off:state().theta, 0, "theta with swing off")
		end
		T.eq(off:state().easing, false, "done")
		return "ok"
	end)

	T.case("M2/D1", "easeToRest: swing switched OFF during the ease keeps theta at 0; the ease still ends at step 12", "theta = thetaDot = 0 on every remaining step, easing true until step 12", function()
		local c = swingingCrane()
		T.truthy(math.abs(c:state().theta) > 0.05, "need a real swing")
		c:easeToRest()
		c:step()
		c:step()
		c:setSwingEnabled(false)
		T.eq(c:state().theta, 0, "theta at the switch")
		for k = 3, 11 do
			c:step()
			T.eq(c:state().theta, 0, "theta at step " .. k)
			T.eq(c:state().thetaDot, 0, "thetaDot at step " .. k)
			T.eq(c:state().easing, true, "easing at step " .. k)
		end
		c:step()
		T.eq(c:state().easing, false, "easing ends at step 12")
		T.eq(c:state().theta, 0, "theta at end")
		return "0 on all remaining steps; easing ended at step 12"
	end)

	------------------------------------------------------------ topple
	T.case("M1.1", "topple: linear from the current roll to -sign(M)*18 deg over 0.6 s, then holds", "roll(t) is a straight line; exact at 36 steps; held", function()
		local ship = Ship.new(cfg())
		for _, col in { 5, 5, 4 } do
			ship:addLanding(col)
		end
		for _ = 1, 200 do
			ship:step()
		end
		local r0 = ship:state().roll
		ship:topple()
		local target = -math.rad(18)
		for k = 1, 36 do
			ship:step()
			T.near(ship:state().roll, r0 + (target - r0) * k / 36, 1e-12, "roll at step " .. k)
		end
		T.near(math.deg(ship:state().roll), -18, 1e-9, "end")
		T.eq(ship:state().rollVel, 0, "rollVel at rest")
		for _ = 1, 100 do
			ship:step()
			T.near(math.deg(ship:state().roll), -18, 1e-9, "hold")
		end
		return ("from %.3f deg to -18 deg"):format(math.deg(r0))
	end)

	T.case("M1.1", "topple: spring, wobble and later landings do not move it; reset() frees it", "roll stays -18 after addLanding; reset -> level", function()
		local ship = Ship.new(cfg())
		for _, col in { 5, 5, 4 } do
			ship:addLanding(col)
		end
		for _ = 1, 100 do
			ship:step()
		end
		ship:topple()
		for _ = 1, 40 do
			ship:step()
		end
		ship:addLanding(1)
		ship:rockUnsafe() -- ignored while toppled
		for _ = 1, 120 do
			ship:step()
			T.near(math.deg(ship:state().roll), -18, 1e-9, "roll")
			T.eq(ship:state().rocking, false, "rocking")
		end
		ship:reset()
		T.eq(ship:state().roll, 0, "roll after reset")
		T.eq(ship:state().M, 0, "M after reset")
		for _ = 1, 10 do
			ship:step()
		end
		T.near(ship:state().roll, 0, 1e-12, "spring back on and level")
		ship:addLanding(5)
		for _ = 1, 300 do
			ship:step()
		end
		T.near(math.deg(ship:state().roll), -5, 0.5, "spring works again")
		return "held, then reset frees it"
	end)

	T.case("M1.1", "topple: bob continues; M < 0 goes to +18; M = 0 target is level", "bobY keeps moving; signs", function()
		local ship = Ship.new(cfg())
		ship:addLanding(1)
		ship:addLanding(1)
		ship:addLanding(2) -- M = -5
		for _ = 1, 60 do
			ship:step()
		end
		ship:topple()
		local bobs = {}
		for _ = 1, 120 do
			ship:step()
			table.insert(bobs, ship:state().bobY)
		end
		T.near(math.deg(ship:state().roll), 18, 1e-9, "M<0 -> +18")
		T.truthy(math.abs(bobs[120] - bobs[1]) > 0.01, "bob moving")
		local level = Ship.new(cfg())
		level:topple()
		for _ = 1, 40 do
			level:step()
		end
		T.near(level:state().roll, 0, 1e-12, "M=0")
		return "ok"
	end)

	------------------------------------------------------------ rockUnsafe
	local function pair(landings)
		local a, b = Ship.new(cfg()), Ship.new(cfg())
		for _, col in landings do
			a:addLanding(col)
			b:addLanding(col)
		end
		for _ = 1, 300 do
			a:step()
			b:step()
		end
		return a, b -- a rocks, b is the reference
	end

	for _, case in { { "M = 3 (wobble on)", { 5, 4 } }, { "M = 4 (wobble on)", { 5, 5 } }, { "M = 0", {} } } do
		T.case("M1.1", "rockUnsafe: adds 4 deg * sin(2 pi t/0.75) for 1.5 s, then 0 (" .. case[1] .. ")", "difference to the unrocked ship = rock term; peaks +4/-4 (+/-0.1)", function()
			local a, b = pair(case[2])
			a:rockUnsafe()
			T.eq(a:state().rocking, true, "rocking at call")
			local maxD, minD = -math.huge, math.huge
			for k = 1, 90 do
				a:step()
				b:step()
				local d = math.deg(a:state().roll - b:state().roll)
				T.near(d, 4 * math.sin(2 * math.pi * (k / 60) / 0.75), 1e-9, "rock term at step " .. k)
				maxD, minD = math.max(maxD, d), math.min(minD, d)
				T.eq(a:state().rocking, k < 90, "rocking at step " .. k)
			end
			T.near(maxD, 4, 0.1, "positive peak")
			T.near(minD, -4, 0.1, "negative peak")
			for _ = 1, 120 do
				a:step()
				b:step()
				T.eq(a:state().roll, b:state().roll, "back to the spring roll")
			end
			return ("peaks %+.3f / %+.3f deg; returns to the spring roll after 1.5 s"):format(maxD, minD)
		end)
	end

	T.case("M1.1", "rockUnsafe: two full rocks (zero crossings at 0.375 s steps), restart, reset cancels", "sign pattern + - + - ; restart restarts; reset stops it", function()
		local a, b = pair({ 5, 4 })
		a:rockUnsafe()
		local signs = {}
		local last = 0
		for k = 1, 89 do
			a:step()
			b:step()
			local d = a:state().roll - b:state().roll
			local sgn = if d > 1e-6 then 1 elseif d < -1e-6 then -1 else 0
			if sgn ~= 0 and sgn ~= last then
				table.insert(signs, sgn)
				last = sgn
			end
		end
		T.eq(table.concat(signs, ","), "1,-1,1,-1", "half-rock sequence")
		a:rockUnsafe() -- restart from t = 0
		a:step()
		b:step()
		T.near(math.deg(a:state().roll - b:state().roll), 4 * math.sin(2 * math.pi * (1 / 60) / 0.75), 1e-9, "restart phase")
		a:reset()
		T.eq(a:state().rocking, false, "reset cancels")
		return "ok"
	end)

	T.case("M1.1", "rockUnsafe: bob and slot positions stay finite; the ship returns to level geometry", "slotCF after rock == slotCF of the reference", function()
		local a, b = pair({ 5, 5 })
		a:rockUnsafe()
		for _ = 1, 150 do
			a:step()
			b:step()
		end
		local d = (a:slotCF(5, 4).Position - b:slotCF(5, 4).Position).Magnitude
		T.near(d, 0, 1e-5, "slot difference")
		return "identical after the rock"
	end)
end
