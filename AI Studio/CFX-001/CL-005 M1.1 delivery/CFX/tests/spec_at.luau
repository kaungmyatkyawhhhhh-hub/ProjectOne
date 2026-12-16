-- M1 acceptance tests: AT1, AT9, AT17 (maths), AT18, AT28, AT29, AT31, AT37.
-- All run in Lune against the real Core modules. Nothing here is a Studio test.
local T = require("./TestKit")
local CFrame = require("@lune/roblox").CFrame
local Config = require("../src/shared/Config")
local Crane = require("../src/client/Core/Crane")
local Ship = require("../src/client/Core/Ship")
local Drop = require("../src/client/Core/Drop")
local Harness = require("./Harness")

local function cfg()
	return Config.copy()
end

-- Periods from a free decay: trolley moves, stops, then theta is recorded.
-- Returns peak-to-peak period and upward-zero-crossing period (seconds).
local function freePeriods(L: number, moveTo: number)
	local c = Crane.new(cfg())
	c:setLength(L)
	c:setTarget(moveTo)
	local stopped = false
	for _ = 1, 3000 do
		c:step()
		local s = c:state()
		if s.x == moveTo and s.v == 0 then
			stopped = true
			break
		end
	end
	assert(stopped, "trolley never stopped")
	local th = {}
	for i = 1, 60 * 14 do
		c:step()
		th[i] = c:state().theta
	end
	-- positive local maxima, parabolic refinement
	local peaks = {}
	for i = 2, #th - 1 do
		if th[i] > 0.002 and th[i] > th[i - 1] and th[i] >= th[i + 1] then
			local a, b, d = th[i - 1], th[i], th[i + 1]
			local off = 0.5 * (a - d) / (a - 2 * b + d)
			table.insert(peaks, (i + off) / 60)
		end
	end
	local ups = {}
	for i = 2, #th do
		if th[i - 1] < 0 and th[i] >= 0 then
			table.insert(ups, (i - 1 + (-th[i - 1]) / (th[i] - th[i - 1])) / 60)
		end
	end
	assert(#peaks >= 3 and #ups >= 3, ("too few oscillations: %d peaks, %d crossings"):format(#peaks, #ups))
	return peaks[3] - peaks[2], ups[3] - ups[2], #peaks
end

local function lowestCarriedCorner(conf, L: number, theta: number): number
	local c = conf.Container
	local phi = theta / 2
	local cy = conf.Gantry.TrolleyPivotY - L * math.cos(theta)
	return cy - (c.X / 2) * math.abs(math.sin(phi)) - (c.Y / 2) * math.cos(phi)
end

return function()
	------------------------------------------------------------ AT1
	T.case("AT1", "same scripted input log twice -> identical drop columns (and landings)", "two runs equal field by field; a different log differs", function()
		local conf = cfg()
		local frames = 60 * 150
		local log = Harness.makeLog(20261217, frames, conf)
		local a = Harness.run(cfg(), log, frames)
		local b = Harness.run(cfg(), log, frames)
		T.truthy(#a.drops >= 20, "too few drops to be meaningful: " .. #a.drops)
		T.eq(#a.drops, #b.drops, "drop count")
		local cols = {}
		for i, d in a.drops do
			local e = b.drops[i]
			T.eq(d.col, e.col, "col " .. i)
			T.eq(d.tier, e.tier, "tier " .. i)
			T.eq(d.frame, e.frame, "frame " .. i)
			T.eq(d.px, e.px, "landed x " .. i)
			T.eq(d.py, e.py, "landed y " .. i)
			T.eq(d.shifted, e.shifted, "shifted " .. i)
			table.insert(cols, d.col)
		end
		T.eq(a.refused, b.refused, "refused")
		local other = Harness.run(cfg(), Harness.makeLog(777, frames, conf), frames)
		local same = #other.drops == #a.drops
		if same then
			for i, d in a.drops do
				if d.col ~= other.drops[i].col then
					same = false
					break
				end
			end
		end
		T.truthy(not same, "a different log produced the same columns (test is blind)")
		return ("%d drops, %d refused, columns %s"):format(#a.drops, a.refused, table.concat(cols, ""))
	end)

	------------------------------------------------------------ AT9 / AT18
	local gxCases = {
		{ -3.26, nil },
		{ 3.2499, 1 },
		{ 3.25, 2 },
		{ 16.5, 4 },
		{ 29.25, nil },
	}
	for _, M in { -4, 0, 4 } do
		T.case("AT9/18", ("targeting boundaries at M = %+d"):format(M), "gx -3.26/3.2499/3.25/16.5/29.25 -> off/1/2/4/off, unchanged by tilt", function()
			local conf = cfg()
			local ship = Ship.new(conf)
			local cols = if M == 4 then { 5, 5 } elseif M == -4 then { 1, 1 } else {}
			for _, col in cols do
				ship:addLanding(col)
			end
			for _ = 1, 600 do
				ship:step()
			end
			T.eq(ship:state().M, M, "M")
			local seen = {}
			for _, case in gxCases do
				local got = Ship.targetColumn(case[1], conf)
				T.eq(got, case[2], "gx " .. case[1])
				T.eq(Ship.targetColumn(case[1]), case[2], "gx " .. case[1] .. " (default config)")
				table.insert(seen, tostring(got))
			end
			return table.concat(seen, "/")
		end)
	end

	T.case("AT9/18", "targeting is exact at every column edge (-3.25 + 6.5k)", "no gaps, no overlaps over 1,000 samples", function()
		local conf = cfg()
		for k = 0, 5 do
			local edge = -3.25 + 6.5 * k
			local right = Ship.targetColumn(edge, conf)
			local left = Ship.targetColumn(edge - 1e-9, conf)
			T.eq(right, if k <= 4 then k + 1 else nil, "right of edge " .. k)
			T.eq(left, if k >= 1 then k else nil, "left of edge " .. k)
		end
		return "edges ok"
	end)

	T.case("AT9/18", "theta 0.25 -> col 3, theta 0.35 -> col 4 over x = 13 (formula with the Crane's L)", "13 + L sin(theta) mapped through targetColumn", function()
		local conf = cfg()
		local L = Crane.new(conf):state().L
		T.eq(Ship.targetColumn(13 + L * math.sin(0.25) - conf.Ship.Origin.X, conf), 3, "theta 0.25")
		T.eq(Ship.targetColumn(13 + L * math.sin(0.35) - conf.Ship.Origin.X, conf), 4, "theta 0.35")
		return "3 and 4 (state not forced: the API has no theta setter)"
	end)

	T.case("AT9/18", "while the real crane swings, the container column equals the formula on every frame", "targetColumn(container X) == floor((gx+3.25)/6.5)+1", function()
		local conf = cfg()
		local c = Crane.new(conf)
		local differsFromTrolley = 0
		for k = 1, 30 do
			c:setTarget((k * 11) % 40 - 12)
			for _ = 1, 50 do
				c:step()
				local gx = c:containerCFrame().Position.X
				local want = math.floor((gx + 3.25) / 6.5) + 1
				if want < 1 or want > 5 then
					want = nil
				end
				T.eq(Ship.targetColumn(gx, conf), want, "column")
				if Ship.targetColumn(c:state().x, conf) ~= want then
					differsFromTrolley += 1
				end
			end
		end
		T.truthy(differsFromTrolley > 0, "swing never moved the container to another column (test is blind)")
		return ("%d frames where the container's column differed from the trolley's"):format(differsFromTrolley)
	end)

	T.case("AT9/18", "landed CFrame = live SlotCF within 0.01 (moving, tilted, bobbing hull)", "distance <= 0.01 for 200 random drops", function()
		local conf = cfg()
		local worst = 0
		for k = 1, 200 do
			local c2 = cfg()
			c2.Ship.BobPhase = k * 0.37
			c2.Ship.WobblePhase = k * 0.91
			local ship = Ship.new(c2)
			local m = (k % 9) - 4
			local landings = {}
			if m > 0 then
				for _ = 1, m do
					table.insert(landings, 4)
				end
			elseif m < 0 then
				for _ = 1, -m do
					table.insert(landings, 2)
				end
			end
			for _, col in landings do
				ship:addLanding(col)
			end
			for _ = 1, (k * 7) % 40 do
				ship:step()
			end
			local col = (k % 5) + 1
			local tier = (k % 4) + 1
			local d = Drop.new(CFrame.new(ship:slotCF(col, 1).Position.X + 1, 29, 0), col, tier, ship)
			local cf, done
			repeat
				ship:step()
				cf, done = d:step()
			until done
			local err = (cf.Position - ship:slotCF(col, tier).Position).Magnitude
			worst = math.max(worst, err)
			T.truthy(err <= 0.01, ("drop %d error %.6f"):format(k, err))
		end
		return ("worst landing error %.2e studs"):format(worst)
	end)

	------------------------------------------------------------ AT17 (maths)
	T.case("AT17", "M = +2: col 5 tier 1 slot is lower than col 1", "slotCF(5,1).Y < slotCF(1,1).Y", function()
		local ship = Ship.new(cfg())
		T.eq(ship:addLanding(5), 2, "M")
		for _ = 1, 300 do
			ship:step()
		end
		local y5, y1 = ship:slotCF(5, 1).Position.Y, ship:slotCF(1, 1).Position.Y
		T.truthy(y5 < y1, ("col5 %.3f vs col1 %.3f"):format(y5, y1))
		T.truthy(ship:state().roll < 0, "negative roll = clockwise on screen")
		return ("col 5 y=%.3f, col 1 y=%.3f"):format(y5, y1)
	end)

	T.case("AT17", "M = +5 topple: rolls clockwise to exactly -18 deg at 0.6 s and holds; M = -5 counter-clockwise to +18", "roll(0.6 s) = -sign(M) * 18 deg, low side on the +X side for M>0", function()
		local function runTopple(landings, expectSign)
			local ship = Ship.new(cfg())
			for _, col in landings do
				ship:addLanding(col)
			end
			for _ = 1, 300 do
				ship:step() -- settled at the M = +-5 tilt first
			end
			local r0 = ship:state().roll
			ship:topple()
			for _ = 1, 36 do -- 0.6 s
				ship:step()
			end
			local r = ship:state().roll
			T.near(math.deg(r), expectSign * 18, 1e-6, "roll at 0.6 s")
			for _ = 1, 120 do
				ship:step()
			end
			T.near(math.deg(ship:state().roll), expectSign * 18, 1e-6, "roll holds")
			return ship, r0
		end
		local ship, r0 = runTopple({ 5, 5, 4 }, -1)
		T.eq(ship:state().M, 5, "M")
		T.truthy(ship:slotCF(5, 1).Position.Y < ship:slotCF(1, 1).Position.Y, "right side low (clockwise on screen)")
		T.truthy(math.deg(r0) < -11, "pre-topple tilt " .. math.deg(r0))
		local other = runTopple({ 1, 1, 2 }, 1)
		T.eq(other:state().M, -5, "M")
		T.truthy(other:slotCF(1, 1).Position.Y < other:slotCF(5, 1).Position.Y, "left side low (counter-clockwise)")
		return "-18 deg for M=+5, +18 deg for M=-5, exact at 0.6 s and held"
	end)

	------------------------------------------------------------ AT28
	for _, case in { { "loaded", 11, 3.12 }, { "empty", 8.7, 2.74 } } do
		T.case("AT28", ("swing period, rope %s"):format(case[1]), ("%.2f s +/- 3%% (peak-to-peak and zero-crossing)"):format(case[3]), function()
			local pp, zc, n = freePeriods(case[2], 6)
			T.near(pp, case[3], case[3] * 0.03, "peak-to-peak period")
			T.near(zc, case[3], case[3] * 0.03, "zero-crossing period")
			return ("peak-to-peak %.4f s, zero-crossing %.4f s (%d peaks); free decay after a trolley move"):format(pp, zc, n)
		end)
	end

	------------------------------------------------------------ AT29
	T.case("AT29", "SwingEnabled = false: theta stays 0, shifted drops = 0, trolley timing identical", "theta 0 on every frame; 0 shifted; same trolley path as swing on", function()
		local conf = cfg()
		local frames = 60 * 150
		local log = Harness.makeLog(4242, frames, conf)
		local on = Harness.run(cfg(), log, frames)
		local offCfg = cfg()
		-- the harness builds its own crane, so switch swing off through a wrapper run
		local Off = require("./HarnessNoSwing")
		local off = Off.run(offCfg, log, frames)
		local maxTheta, drift = 0, 0
		for i = 1, frames do
			maxTheta = math.max(maxTheta, math.abs(off.theta[i]))
			drift = math.max(drift, math.abs(on.trolleyX[i] - off.trolleyX[i]))
		end
		T.eq(maxTheta, 0, "theta when off")
		T.eq(drift, 0, "trolley x difference on vs off (frames)")
		local shiftedOff, shiftedOn = 0, 0
		for _, d in off.drops do
			if d.shifted then
				shiftedOff += 1
			end
		end
		for _, d in on.drops do
			if d.shifted then
				shiftedOn += 1
			end
		end
		T.truthy(#off.drops >= 15, "too few drops: " .. #off.drops)
		T.eq(shiftedOff, 0, "shifted drops with swing off")
		T.truthy(shiftedOn > 0, "swing on produced no shifted drops (test is blind)")
		return ("off: %d drops, 0 shifted, max |theta| 0, trolley path identical over %d frames; on: %d drops, %d shifted"):format(#off.drops, frames, #on.drops, shiftedOn)
	end)

	------------------------------------------------------------ AT31
	T.case("AT31", "envelope sweep: carried-container clearance over the worst stack >= 2.0", "clearance >= 2.0 over |theta| <= 0.6, |M| <= 4, spring overshoot + 0.5 deg wobble + bob", function()
		local conf = cfg()
		local L = conf.Rope.LLoaded
		-- lowest carried corner over the full swing range (real crane geometry formula)
		local lowest, atTheta = math.huge, 0
		for i = -600, 600 do
			local th = i / 1000
			local y = lowestCarriedCorner(conf, L, th)
			if y < lowest then
				lowest, atTheta = y, th
			end
		end
		-- real Crane agrees with the formula on a real run (guards the formula copy)
		local c = Crane.new(conf)
		c:setTarget(28)
		for _ = 1, 200 do
			c:step()
			local s = c:state()
			local cy = c:containerCFrame().Position.Y
			T.near(cy, conf.Gantry.TrolleyPivotY - s.L * math.cos(s.theta), 1e-5, "container Y")
		end
		-- (1) Real Ship dynamics. Every |M| 1..4, both tilt signs, tier-4 containers in
		-- every column (worst stack height). Bob phase is scanned over 16 values and,
		-- when the wobble is active (|M| >= 3), the wobble phase over 16 values too.
		local worstTop, worstDesc = -math.huge, ""
		local hs = conf.Container
		local runs = 0
		for _, sideCol in { 2, 4 } do -- col 2 weight -1 (tilts +, right side up); col 4 weight +1
			for target = 1, 4 do
				local wobblePhases = if target >= 3 then 16 else 1
				for bp = 0, 15 do
					for wp = 0, wobblePhases - 1 do
						runs += 1
						local c2 = cfg()
						c2.Ship.BobPhase = bp * (2 * math.pi / 16)
						c2.Ship.WobblePhase = wp * (2 * math.pi / 16)
						local ship = Ship.new(c2)
						for m = 1, target do
							ship:addLanding(sideCol)
							if m < target then
								for _ = 1, 360 do
									ship:step()
								end
							end
						end
						for _ = 1, 240 do
							ship:step()
							for col = 1, 5 do
								local slot = ship:slotCF(col, 4)
								for _, dx in { -1, 1 } do
									local y = (slot * CFrame.new(dx * hs.X / 2, hs.Y / 2, 0)).Position.Y
									if y > worstTop then
										worstTop = y
										worstDesc = ("M=%d col %d, bob phase %d, wobble phase %d"):format(ship:state().M, col, bp, wp)
									end
								end
							end
						end
					end
				end
			end
		end
		-- (2) The specification's analytic envelope (assignment AT31 wording): tilt
		-- 2.5 deg x 4 + 25% of a 2.5 deg step + 0.5 deg wobble, bob +0.15, tier-4
		-- container at the high-side outer column (CL-004's review computed 2.02).
		local sp = conf.Ship
		local phi = math.rad(sp.TiltDegPerM * 4 + 0.25 * sp.TiltDegPerM + sp.WobbleDeg)
		local p = sp.TiltPivot
		local shipCF = CFrame.new(p.X, p.Y, p.Z) * CFrame.Angles(0, 0, phi) * CFrame.new(-p.X, -p.Y, -p.Z) * CFrame.new(0, sp.BobAmplitude, 0)
		local outer = conf.Grid.ColumnSpacing * 4
		local specTop = (shipCF * CFrame.new(outer + hs.X / 2, conf.Grid.TierBaseY + conf.Grid.TierStep * 3 + hs.Y / 2, 0)).Position.Y
		local specClearance = lowest - specTop
		T.truthy(specClearance >= 2.0, ("spec envelope clearance %.4f < 2.0"):format(specClearance))
		local clearance = lowest - worstTop
		T.truthy(clearance >= 2.0, ("clearance %.4f < 2.0 (lowest carried corner %.3f at theta %.3f, stack top %.3f, %s)"):format(clearance, lowest, atTheta, worstTop, worstDesc))
		return ("real-dynamics clearance %.4f = lowest carried corner %.3f (theta %.3f) - stack top %.3f (%s; %d runs); spec analytic envelope clearance %.4f (stack top %.3f). Margin over 2.0: %.4f / %.4f"):format(clearance, lowest, atTheta, worstTop, worstDesc, runs, specClearance, specTop, clearance - 2.0, specClearance - 2.0)
	end)

	------------------------------------------------------------ AT37
	T.case("AT37", "container roll leans toward the rope (theta > 0 -> up-vector X < 0)", "sign(upVector.X) == -sign(theta) on every frame with |theta| > 0.01", function()
		local c = Crane.new(cfg())
		local pos, neg = 0, 0
		for k = 1, 40 do
			c:setTarget(if k % 2 == 0 then 28 else -14)
			for _ = 1, 45 do
				c:step()
				local th = c:state().theta
				local up = c:containerCFrame().UpVector
				if th > 0.01 then
					T.truthy(up.X < 0, "theta>0 but up.X=" .. up.X)
					pos += 1
				elseif th < -0.01 then
					T.truthy(up.X > 0, "theta<0 but up.X=" .. up.X)
					neg += 1
				end
			end
		end
		T.truthy(pos > 20 and neg > 20, "both signs must occur")
		T.near(c:containerCFrame().UpVector.X, -math.sin(c:state().theta / 2), 1e-6, "roll is theta/2")
		return ("%d frames theta>0, %d frames theta<0, all correct"):format(pos, neg)
	end)
end
