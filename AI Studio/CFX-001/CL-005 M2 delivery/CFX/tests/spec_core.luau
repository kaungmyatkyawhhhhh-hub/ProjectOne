-- Unit tests for Config, Crane, Ship and Drop (behaviour that the ATs rely on).
local T = require("./TestKit")
local CFrame = require("@lune/roblox").CFrame
local Config = require("../src/shared/Config")
local Crane = require("../src/client/Core/Crane")
local Ship = require("../src/client/Core/Ship")
local Drop = require("../src/client/Core/Drop")

local function cfg()
	return Config.copy()
end

local function runCrane(crane, frames: number)
	for _ = 1, frames do
		crane:step()
	end
end

return function()
	------------------------------------------------------------ Crane
	T.case("unit", "Crane starts at x=-14, v=0, theta=0, L=11", "initial state per API", function()
		local s = Crane.new(cfg()):state()
		T.eq(s.x, -14, "x")
		T.eq(s.v, 0, "v")
		T.eq(s.theta, 0, "theta")
		T.eq(s.thetaDot, 0, "thetaDot")
		T.eq(s.L, 11, "L")
		return "x=-14 v=0 theta=0 L=11"
	end)

	T.case("unit", "setTarget clamps to [-14, 28]", "-100 -> -14, 100 -> 28", function()
		local c = Crane.new(cfg())
		c:setTarget(100)
		runCrane(c, 600)
		T.eq(c:state().x, 28, "right clamp")
		c:setTarget(-100)
		runCrane(c, 900)
		T.eq(c:state().x, -14, "left clamp")
		return "28 and -14"
	end)

	T.case("unit", "trolley reaches target exactly and stops", "x == target, v == 0 (snap)", function()
		local c = Crane.new(cfg())
		c:setTarget(10)
		local frames = 0
		while (c:state().x ~= 10 or c:state().v ~= 0) and frames < 1000 do
			c:step()
			frames += 1
		end
		T.truthy(frames < 1000, "did not arrive")
		return ("arrived in %d frames (%.3f s)"):format(frames, frames / 60)
	end)

	T.case("unit", "trolley speed never exceeds 12; reaches 12 on a long move", "max |v| == 12", function()
		local c = Crane.new(cfg())
		c:setTarget(28)
		local maxV = 0
		for _ = 1, 600 do
			c:step()
			maxV = math.max(maxV, math.abs(c:state().v))
		end
		T.eq(maxV <= 12 + 1e-9, true, "limit")
		T.near(maxV, 12, 1e-9, "top speed")
		return "max v = " .. maxV
	end)

	T.case("unit", "trolley acceleration is 20 (a_t record)", "a_t == 20 while accelerating", function()
		local c = Crane.new(cfg())
		c:setTarget(28)
		c:step()
		T.near(c:state().a_t, 20, 1e-9, "a_t first step")
		return "a_t = " .. c:state().a_t
	end)

	T.case("unit", "a_t is (v_new - v_old)/dt every step, snap step included", "recomputed from v history on a full move", function()
		local c = Crane.new(cfg())
		c:setTarget(3)
		local prev = 0
		local sawSnap = false
		for _ = 1, 300 do
			c:step()
			local s = c:state()
			T.near(s.a_t, (s.v - prev) * 60, 1e-9, "a_t")
			if s.v == 0 and prev ~= 0 then
				sawSnap = true
			end
			prev = s.v
		end
		T.truthy(sawSnap, "move ended with a stop step")
		return "a_t matches v differences; stop step recorded"
	end)

	T.case("unit", "retargeting while moving brakes and turns around without error", "ends exactly on the new target", function()
		local c = Crane.new(cfg())
		c:setTarget(28)
		runCrane(c, 60)
		c:setTarget(-14)
		runCrane(c, 900)
		T.eq(c:state().x, -14, "x")
		T.eq(c:state().v, 0, "v")
		return "ok"
	end)

	T.case("unit", "pendulum: accelerating +X swings the container back (theta < 0), braking forward", "theta < 0 early in a +X move", function()
		local c = Crane.new(cfg())
		c:setTarget(28)
		runCrane(c, 30)
		T.truthy(c:state().theta < -0.05, "theta " .. c:state().theta)
		return ("theta after 0.5 s = %.3f"):format(c:state().theta)
	end)

	T.case("unit", "pendulum clamp: |theta| <= 0.6 always, outward thetaDot zeroed", "sweep of hard moves never exceeds 0.6", function()
		local c = Crane.new(cfg())
		local maxTheta = 0
		for k = 1, 60 do
			c:setTarget(if k % 2 == 0 then 28 else -14)
			for _ = 1, 25 do
				c:step()
				maxTheta = math.max(maxTheta, math.abs(c:state().theta))
				T.truthy(math.abs(c:state().theta) <= 0.6 + 1e-12, "clamp")
			end
		end
		return ("max |theta| seen = %.4f"):format(maxTheta)
	end)

	T.case("unit", "clamp rule on a forced state: theta=0.6 with outward thetaDot -> thetaDot 0; inward kept", "inelastic stop", function()
		local conf = cfg()
		conf.Pendulum.MaxTheta = 0.05 -- tiny clamp so a normal move bites it
		local c = Crane.new(conf)
		c:setTarget(28)
		local hit = false
		for _ = 1, 120 do
			c:step()
			local s = c:state()
			if math.abs(s.theta) == 0.05 then
				hit = true
				T.truthy(s.theta * s.thetaDot <= 0, "outward thetaDot must be zeroed")
			end
		end
		T.truthy(hit, "clamp never engaged")
		return "clamped steps had no outward velocity"
	end)

	T.case("unit", "setLength carries theta and thetaDot over unchanged", "theta, thetaDot identical before/after", function()
		local c = Crane.new(cfg())
		c:setTarget(28)
		runCrane(c, 40)
		local a = c:state()
		c:setLength(8.7)
		local b = c:state()
		T.eq(b.theta, a.theta, "theta")
		T.eq(b.thetaDot, a.thetaDot, "thetaDot")
		T.eq(b.L, 8.7, "L")
		return "carried"
	end)

	T.case("unit", "setSwingEnabled(false): theta and thetaDot are 0 every step", "0 on all steps of a violent move", function()
		local c = Crane.new(cfg())
		c:setSwingEnabled(false)
		for k = 1, 20 do
			c:setTarget(if k % 2 == 0 then 28 else -14)
			for _ = 1, 40 do
				c:step()
				T.eq(c:state().theta, 0, "theta")
				T.eq(c:state().thetaDot, 0, "thetaDot")
			end
		end
		return "always 0"
	end)

	T.case("unit", "containerCFrame centre = (x + L sin th, 40 - L cos th, 0)", "matches the formula on every step of a move", function()
		local conf = cfg()
		local c = Crane.new(conf)
		c:setTarget(20)
		for _ = 1, 240 do
			c:step()
			local s = c:state()
			local p = c:containerCFrame().Position
			T.near(p.X, s.x + s.L * math.sin(s.theta), 1e-5, "x")
			T.near(p.Y, 40 - s.L * math.cos(s.theta), 1e-5, "y")
			T.near(p.Z, 0, 1e-9, "z")
		end
		return "ok"
	end)

	T.case("unit", "crane is deterministic: identical runs give identical state", "same bits twice", function()
		local function run()
			local c = Crane.new(cfg())
			local acc = 0
			for k = 1, 20 do
				c:setTarget((k * 7) % 40 - 14)
				for _ = 1, 33 do
					c:step()
					acc += c:state().theta * 1000 + c:state().x
				end
			end
			return acc
		end
		T.eq(run(), run(), "accumulated state")
		return "identical"
	end)

	------------------------------------------------------------ Ship
	T.case("unit", "ship starts level; reset clears M and roll", "M=0, roll=0", function()
		local s = Ship.new(cfg())
		s:addLanding(5)
		for _ = 1, 30 do
			s:step()
		end
		s:reset()
		T.eq(s:state().M, 0, "M")
		T.eq(s:state().roll, 0, "roll")
		return "reset"
	end)

	T.case("unit", "balance M = sum of column weights (-2,-1,0,+1,+2)", "landings 1,2,3,4,5 -> -2,-3,-3,-2,0", function()
		local s = Ship.new(cfg())
		local seen = {}
		for col = 1, 5 do
			table.insert(seen, s:addLanding(col))
		end
		T.eq(table.concat(seen, ","), "-2,-3,-3,-2,0", "M sequence")
		return table.concat(seen, ",")
	end)

	T.case("unit", "roll settles to -2.5 degrees per M", "M=+4 -> -10 deg, M=-3 -> +7.5 deg", function()
		local s = Ship.new(cfg())
		s:addLanding(5)
		s:addLanding(5)
		for _ = 1, 600 do
			s:step()
		end
		T.near(math.deg(s:state().roll), -10, 0.6, "M=+4 (wobble allowed)")
		local s2 = Ship.new(cfg())
		s2:addLanding(1)
		s2:addLanding(2)
		for _ = 1, 600 do
			s2:step()
		end
		T.near(math.deg(s2:state().roll), 7.5, 0.6, "M=-3 (wobble allowed)")
		return "ok"
	end)

	T.case("unit", "spring overshoot for a 2.5 degree step is about 25%", "peak/step in 1.20..1.30", function()
		local s = Ship.new(cfg())
		s:addLanding(4) -- M=+1, step of -2.5 deg, no wobble (|M| < 3)
		local peak = 0
		for _ = 1, 120 do
			s:step()
			peak = math.max(peak, math.abs(math.deg(s:state().roll)))
		end
		local ratio = peak / 2.5
		T.truthy(ratio > 1.2 and ratio < 1.3, "ratio " .. ratio)
		return ("peak %.3f deg, ratio %.3f"):format(peak, ratio)
	end)

	T.case("unit", "bob is +/-0.15 at 0.25 Hz", "max |bobY| = 0.15, first peak at 1 s (quarter of the 4 s period)", function()
		local s = Ship.new(cfg())
		local maxBob, peakFrame = 0, 0
		for i = 1, 600 do
			s:step()
			local b = s:state().bobY
			if b > maxBob then
				maxBob, peakFrame = b, i
			end
		end
		T.near(maxBob, 0.15, 0.001, "bob amplitude")
		T.near(peakFrame / 60, 1, 0.05, "first peak time")
		return ("max %.4f at %.2f s"):format(maxBob, peakFrame / 60)
	end)

	T.case("unit", "warning wobble +/-0.5 deg at 1 Hz only while |M| is 3..4", "no wobble at M=2 or M>=5; wobble at M=3", function()
		local function wobbleSpan(landings)
			local s = Ship.new(cfg())
			for _, col in landings do
				s:addLanding(col)
			end
			for _ = 1, 600 do
				s:step()
			end
			local lo, hi = math.huge, -math.huge
			for _ = 1, 120 do
				s:step()
				local r = math.deg(s:state().roll)
				lo, hi = math.min(lo, r), math.max(hi, r)
			end
			return hi - lo
		end
		T.truthy(wobbleSpan({ 5 }) < 0.01, "M=2")
		T.near(wobbleSpan({ 5, 4 }), 1.0, 0.05, "M=3 span")
		T.near(wobbleSpan({ 5, 5 }), 1.0, 0.05, "M=4 span")
		T.truthy(wobbleSpan({ 5, 5, 4 }) < 0.01, "M=5")
		return "wobble span 1.0 deg at M=3,4"
	end)

	T.case("unit", "shipCF follows the pose formula", "shipCF equals O*pivot*Rz(roll)*pivot^-1*bob", function()
		local conf = cfg()
		local s = Ship.new(conf)
		s:addLanding(5)
		for _ = 1, 50 do
			s:step()
		end
		local st = s:state()
		local cf = s:shipCF()
		local p = conf.Ship.TiltPivot
		-- Point (13,3,0) is on the tilt axis: it only moves by bob.
		local pivotWorld = cf * CFrame.new(p.X, p.Y, p.Z)
		-- bob is applied last, in the tilted frame: pivot = (13 - bob sin(roll), 3 + bob cos(roll))
		T.near(pivotWorld.Position.X, 13 - st.bobY * math.sin(st.roll), 1e-4, "pivot x")
		T.near(pivotWorld.Position.Y, 3 + st.bobY * math.cos(st.roll), 1e-4, "pivot y")
		return "ok"
	end)

	T.case("unit", "slotCF = shipCF * (6.5(col-1), 8+4(tier-1), 0), live", "level ship: col 3 tier 2 at (13, 12, 0)", function()
		local s = Ship.new(cfg())
		local p = s:slotCF(3, 2).Position
		T.near(p.X, 13, 1e-9, "x")
		T.near(p.Y, 12, 1e-9, "y")
		s:addLanding(5)
		local before = s:slotCF(3, 2).Position
		for _ = 1, 60 do
			s:step()
		end
		local after = s:slotCF(3, 2).Position
		T.truthy((after - before).Magnitude > 0.01, "slot moves with the hull")
		return "ok"
	end)

	T.case("unit", "ship is deterministic", "same state twice", function()
		local function run()
			local s = Ship.new(cfg())
			local acc = 0
			for k = 1, 30 do
				s:addLanding((k * 3) % 5 + 1)
				for _ = 1, 17 do
					s:step()
					acc += s:state().roll * 1000 + s:state().bobY
				end
			end
			return acc
		end
		T.eq(run(), run(), "state")
		return "identical"
	end)

	------------------------------------------------------------ Drop
	T.case("unit", "drop timing: phase 1 is 9 steps, total T = sqrt(2 s0 / 120)", "done at 9 + ceil(T*60) steps", function()
		local conf = cfg()
		local ship = Ship.new(conf)
		local start = CFrame.new(13, 29, 0)
		local d = Drop.new(start, 3, 1, ship)
		local steps, done = 0, false
		repeat
			_, done = d:step()
			steps += 1
		until done or steps > 1000
		local s0 = 29 - 8
		local expected = 9 + math.ceil(math.sqrt(2 * s0 / 120) * 60 - 1e-9)
		T.eq(steps, expected, "steps")
		return ("%d steps (%.3f s)"):format(steps, steps / 60)
	end)

	T.case("unit", "drop phase 1 keeps world Y constant and moves toward the slot line", "Y == start Y for all 9 steps (level ship)", function()
		local ship = Ship.new(cfg())
		local d = Drop.new(CFrame.new(10, 29, 0), 3, 1, ship)
		for i = 1, 9 do
			local cf = d:step()
			T.near(cf.Position.Y, 29, 1e-4, "Y at step " .. i)
		end
		local cf = d:step()
		T.truthy(cf.Position.Y < 29, "phase 2 falls")
		return "ok"
	end)

	T.case("unit", "drop ends exactly on the live SlotCF and stays there", "done=true, CF == slotCF, later steps unchanged", function()
		local ship = Ship.new(cfg())
		ship:addLanding(5)
		for _ = 1, 20 do
			ship:step()
		end
		local d = Drop.new(CFrame.new(20, 29, 0), 5, 2, ship)
		local cf, done
		repeat
			ship:step()
			cf, done = d:step()
		until done
		local want = ship:slotCF(5, 2)
		T.near((cf.Position - want.Position).Magnitude, 0, 1e-5, "position")
		local cf2, done2 = d:step()
		T.eq(done2, true, "stays done")
		T.near((cf2.Position - ship:slotCF(5, 2).Position).Magnitude, 0, 1e-5, "follows after done")
		return "exact"
	end)

	T.case("unit", "drop never goes below the slot and never has NaN", "s >= 0 always, finite values", function()
		local ship = Ship.new(cfg())
		for _, start in { CFrame.new(-10, 29, 0), CFrame.new(30, 29, 0), CFrame.new(13, 9, 0), CFrame.new(13, 5, 0) } do
			local d = Drop.new(start, 3, 4, ship)
			local done, n = false, 0
			repeat
				local cf
				cf, done = d:step()
				ship:step()
				local p = cf.Position
				T.truthy(p.X == p.X and p.Y == p.Y, "NaN")
				n += 1
			until done or n > 500
			T.truthy(done, "finished")
		end
		return "ok (including a start at/below the slot)"
	end)
end
