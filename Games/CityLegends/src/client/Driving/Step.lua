--[[
	Driving.step: the car's physics step (client/Driving)
	Moved out of the parent module (2026-11-26: Studio caps a script at 200,000 characters).
	The parent calls this once with its locals; the ones it changes later (state, curP, keyThrottle) are read
	through getters, so this sees their live values exactly as before.
]]

return function(E: any)
	local Audio = E.Audio
	local CarPhysics = E.CarPhysics
	local Config = E.Config
	local DashGauges = E.DashGauges
	local Driving = E.Driving
	local HARD_SURFACE = E.HARD_SURFACE
	local HopData = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("HopData")) :: any
	local LOOSE_SURFACE = E.LOOSE_SURFACE
	local Players = E.Players
	local RunService = E.RunService
	local UI = E.UI
	local WaterRescue = E.WaterRescue
	local buzz = E.buzz
	local cruiseOff = E.cruiseOff
	local cruisePedals = E.cruisePedals
	local detectCuts = E.detectCuts
	local evPull = E.evPull
	local exhaustPop = E.exhaustPop
	local flameShot = E.flameShot
	local FlameRule = E.FlameRule
	local forwardFromYaw = E.forwardFromYaw
	local gearHi = E.gearHi
	local gearMul = E.gearMul
	local gearsNow = E.gearsNow
	local hitMark = E.hitMark
	local indicatorState = E.indicatorState
	local nitroHeld = E.nitroHeld
	local rayParams = E.rayParams
	local readInput = E.readInput
	local reportCrash = E.reportCrash
	local roadOverlap = E.roadOverlap
	local roadRay = E.roadRay
	local setCarPower = E.setCarPower
	local setTails = E.setTails
	local skidMark = E.skidMark
	local sparks = E.sparks
	local torqueCurve = E.torqueCurve
	local waterState = E.waterState
	local wetAt = E.wetAt
	local yawFromLook = E.yawFromLook
	local Traffic = require(script.Parent.Parent:WaitForChild("Traffic"))

	local rayModel: Instance?, rayTraffic: Instance? = nil, nil
	-- (2026-11-26, owner: "when u go fast, the next map chunk takes long to load and u just fall off the map")
	-- safety floor: just off a road, no road collision box within 15 studs at the car's own level, and either nothing
	-- under the car for FLOOR_DROP studs or a traffic lane right here at the road's height, means the road there
	-- hasn't streamed in yet (a real jump or drop has its road close by). An
	-- invisible floor then follows under the car at the last road height until the road arrives (checked 10
	-- times a second), at most FLOOR_MAX s; after that it falls as before. The server's StreamAhead foci make
	-- the road arrive sooner; this only catches what's left.
	local FLOOR_MAX = 3 -- (a gap fills in well under this; nothing by then = a real drop: fall and reset as before)
	-- ground further below than this with no road near = a deck or road that hasn't loaded (a flyover is 17+ studs
	-- up); nearer ground (a hop in a park, a kerb) is a real surface and the car just lands on it
	local FLOOR_DROP = 14
	-- (28 Dec, owner: "when i go fast or when my wifi is slow, the terrains are buggy and i can go through them") the map has ground
	-- everywhere, so nothing at all within NO_GROUND studs under the car = it has not arrived. The floor then holds the car on grass and
	-- terrain too, for as long as a slow line needs, and the car rolls slower until the ground is there (also when it is missing ahead)
	local NO_GROUND = 90
	local FLOOR_WAIT = 30
	local LOAD_SPEED = 26 -- studs/s: how fast it still rolls while it waits
	local floorWaits, floorLong, aheadEmpty, aheadCheck = false, false, false, 0
	local floorPart: BasePart? = nil
	local kNow, kAt = 1, -1e9 -- (25 Dec) the last slow motion and when it changed (the crash check below)
	local floorT, floorCheck, lastGroundY, lastGroundT = 0, 0, 0, -1e9
	local lastGroundPart: Instance? = nil
	-- (the car's own spot: streaming arrives part by part, so the next carriageway or the pavement can be in while the
	-- road under the car is not; thin: the road UNDER a flyover is not the deck the car is on)
	local floorBox = Vector3.new(30, 16, 30)
	local function dropFloor()
		if floorPart then
			floorPart.Parent = nil
		end
	end
	local function mapLoadedNear(at: Vector3): boolean
		-- (the whole Roads folder: the Myanmar Plaza flyover's boxes are in CollideFix_*, not Collide)
		local map = workspace:FindFirstChild("Yangon1to1")
		local roadsF = map and map:FindFirstChild("Roads")
		if not roadsF then
			return true -- (not the Yangon map: never make a floor)
		end
		roadOverlap.FilterDescendantsInstances = { roadsF }
		roadOverlap.MaxParts = 1
		local any = #workspace:GetPartBoundsInBox(CFrame.new(at), floorBox, roadOverlap) > 0
		roadOverlap.MaxParts = 0
		return any
	end
	-- a key or a phone's arrow is all or nothing, so the time it is held says how much: a tap opens the steering a little, held longer
	-- it opens on to full. (28 Dec, a tester: "the turning feels weird, can you make it smooth": it stood still for 0.08 s, then
	-- jumped to full within 0.1 s) now it opens in one soft curve. Let go: the held time runs back Back times as fast
	local function keySteer(s: any, want: number, dt: number): number
		local K = Config.DrivingFeel.SteerKey
		local fast = math.clamp((s.vel.Magnitude - K.FastFrom) / (K.FastTo - K.FastFrom), 0, 1)
		local full = K.Full + (K.FullFast - K.Full) * fast
		local h, dir = s.keyHold, math.sign(want)
		local left = dt
		if h * dir <= 0 and h ~= 0 then
			local back = math.min(left, math.abs(h) / K.Back)
			h -= math.sign(h) * back * K.Back
			left -= back
			if math.abs(h) < 1e-6 then
				h = 0
			end
		end
		h += dir * left
		local mid = math.abs(h) - left / 2 -- (this frame's middle: a tap turns the same at 30 and at 120 frames a second)
		s.keyHold = math.clamp(h, -full, full)
		if h * dir <= 0 then
			return 0
		end
		local x = math.clamp(mid / full, 0, 1)
		return want * x ^ K.Curve
	end
	-- how much higher a slope (its normal n) is, v further on
	local function along(v: Vector3, n: Vector3): number
		return -(n.X * v.X + n.Z * v.Z) / n.Y
	end
	function Driving.step(dt: number)
		local s = E.get_state()
		if not s or not s.root.Parent then
			dropFloor()
			return
		end
		local timeK = Driving.timeK -- (25 Dec: slow motion: the car's own time runs slower, the speeds it asks for with it)
		dt = math.min(dt, 1 / 20) * timeK
		local root = s.root
		local throttleKey, brake, steerIn, handbrake, clutch = readInput()
		local steerKeys = not E.get_steerFine()
		if Driving.guide then
			local asked = steerIn
			throttleKey, brake, steerIn, handbrake = Driving.guide(s, dt, throttleKey, brake, steerIn, handbrake)
			steerKeys = steerKeys and steerIn == asked -- (the first drive steers by itself: already fine)
		end
		-- Studio test hooks (Claude's driving tests): TestGearbox sets the gearbox
		if RunService:IsStudio() then
			local tester = Players.LocalPlayer
			local tp = tester:GetAttribute("TestTeleport")
			if typeof(tp) == "CFrame" then
				tester:SetAttribute("TestTeleport", nil)
				Driving.teleport(tp)
			end
			local gb = tester:GetAttribute("TestGearbox")
			if (gb == "Auto" or gb == "Manual") and (gb == "Manual") ~= s.manual and not s.electric then
				Driving.setGearbox(gb)
			end
			-- (2026-11-08) the driver aids for a test: TestTC / TestESC 0..2, TestABS, TestHelp 0..1
			local tc, esc, ab, hp = tester:GetAttribute("TestTC"), tester:GetAttribute("TestESC"), tester:GetAttribute("TestABS"), tester:GetAttribute("TestHelp")
			if type(tc) == "number" then
				Driving.tcMode = tc
			end
			if type(esc) == "number" then
				Driving.escMode = esc
			end
			if type(ab) == "boolean" then
				Driving.abs = ab
			end
			if type(hp) == "number" then
				Driving.help = hp
			end
		end
		-- steering help on phones (driving assists): a little less lock at speed, so a thumb can't flick
		-- the car round at 200 km/h
		if UI.isTouch and Driving.assist > 0 then
			steerIn *= 1 - Config.DrivingFeel.TouchSteerAssist * Driving.assist * math.clamp(s.vel.Magnitude / s.topSpeed, 0, 1)
		end
		-- (a slide is steered with the whole key at once, as before)
		local shaped = steerKeys and not s.drifting and not handbrake
		if shaped then
			steerIn = keySteer(s, steerIn, dt)
		else
			s.keyHold = if steerKeys then steerIn * Config.DrivingFeel.SteerKey.Full else 0
		end
		-- the engine: the starter turns it over for a moment, then it runs; off, the pedal does nothing
		if s.cranking > 0 then
			s.cranking -= dt
			if s.cranking <= 0 and s.ignition then
				s.engineOn = true
				s.warmT = os.clock()
				s.engine:setRunning(not s.electric)
				setCarPower(s, true)
				UI.setIndicators(indicatorState(s))
			end
		end
		-- (2026-11-07) out of fuel: it sputters, then the engine stops and the car coasts
		local careNow = s.care
		if careNow and careNow.empty and s.engineOn then
			if s.sputter <= 0 then
				s.sputter = 1.4
				UI.toast(if s.electric then "Battery empty" else "Out of fuel", Config.Theme.Warning)
			end
			s.sputter -= dt
			throttleKey = if math.sin(os.clock() * 19) > 0 then throttleKey else 0
			if s.sputter <= 0.02 then
				s.sputter = 0
				s.engineOn = false
				s.ranDry = true
				s.engine:setRunning(false)
				setCarPower(s, false)
				cruiseOff(s, true)
				UI.setIndicators(indicatorState(s))
			end
		elseif s.ranDry and not s.engineOn and s.cranking <= 0 and throttleKey > 0.3 and not (careNow and careNow.empty) then
			-- (24 Dec) fuel in the tank again: the gas pedal starts it (a phone had no other way: GAS did nothing)
			s.ranDry = false
			s.cranking = if s.electric then 0.3 else 0.8
			if not s.electric then
				s.engine:crank()
			end
		elseif careNow and careNow.misfire and s.engineOn and not s.electric then
			-- under 30%: it stumbles now and then, a pop and a puff of smoke
			s.misT -= dt
			if s.misT <= 0.14 then
				throttleKey = 0
			end
			if s.misT <= 0 then
				s.misT = 1.2 + math.random() * 2.5
				Audio.backfire(s.root)
				if Driving.onMisfire then
					Driving.onMisfire()
				end
			end
		end
		throttleKey, brake = cruisePedals(s, throttleKey, brake, dt)
		-- (2026-11-08) a keyboard's on / off throttle eases in (full in about a sixth of a second) and drops quickly
		if E.get_keyThrottle() and s.axle then
			s.thrRamp += math.clamp(throttleKey - s.thrRamp, -dt * 12, dt * Config.DrivingFeel.Axle.KeyThrottleRamp)
			throttleKey = s.thrRamp
		else
			s.thrRamp = throttleKey
		end
		local throttle = if s.engineOn then throttleKey else 0
		-- (the wear the server can't see)
		local rep = s.report
		rep.thr += throttle
		rep.n += 1
		if s.rpm >= 0.97 and throttle > 0.5 and not s.electric then
			s.redHold += dt
			if s.redHold > Config.Wear.Engine.RedlineAfter then
				rep.red += dt
			end
		else
			s.redHold = 0
		end
		if s.drifting then
			rep.drift += dt
		end
		if brake > 0.8 and s.vel.Magnitude > 30 then
			rep.hard += dt
		end
		local braking = s.engineOn and brake > 0.05
		if braking ~= (s.tailBrake == true) then
			s.tailBrake = braking
			setTails(s)
		end
		handbrake = handbrake or s.parkBrake
		s.handHeld = handbrake
		-- clutch (manual gearbox): dropping it at high revs from a standstill launches the car
		local clutchWas = s.clutch
		s.clutch = clutch and s.manual
		local DF = Config.DrivingFeel
		local launchWas = s.launch
		if clutchWas and not s.clutch and s.freeRpm > 0.6 and s.mgear >= 1 and s.engineOn and Config.spsToMph(s.vel.Magnitude) < 20 then
			s.launch = 0.8
		end
		s.launch = math.max(0, s.launch - dt)
		-- launch control (automatic): hold the brake and floor it at a stop, the revs build; let go of
		-- the brake and the car launches
		-- It latches: once set at a stop it holds until the brake is let go (it used to drop out whenever
		-- the car crept, so the revs bounced 1,000-3,000 and the car rolled: owner, 2026-10-24)
		local standing = math.abs(s.vel:Dot(forwardFromYaw(s.yaw))) < 3
		local holding
		-- (owner, 2026-11-03: "when cars use manual mode launch control doesnt work"): the manual and
		-- sequential gearbox get it too, in a forward gear with the clutch up (Shift dropped at high revs
		-- still launches as well)
		if s.launchReady then
			holding = s.engineOn and brake > 0.3 and throttle > 0.3
		else
			holding = s.engineOn and standing and brake > 0.5 and throttle > 0.5 and (not s.manual or (s.mgear >= 1 and not s.clutch))
		end
		-- (owner, 2026-11-10: "to actually bring smoke on tire is when using launch control then release and then press S")
		-- a burnout: after a launch-control start, with the throttle still down, press the brake again: the brakes hold
		-- the car and the driven tyres spin and smoke on the spot. Lift the throttle (or get past BurnArmMph) and it's over
		if s.burnArmed and not s.burnout and (throttle < 0.3 or not s.engineOn or Config.spsToMph(s.vel.Magnitude) > DF.BurnArmMph) then
			s.burnArmed = false
		end
		-- (owner, 2026-11-13: "make it so that AWD cars cant do burnouts": all four wheels drive, the brakes can't hold it)
		s.burnout = s.burnArmed and s.engineOn and throttle > 0.5 and brake > 0.3 and not s.electric and s.drive ~= "AWD" and (not s.manual or (s.mgear >= 1 and not s.clutch))
		if s.burnout then
			holding = false -- (the pedals are the burnout's, not launch control's)
		end
		-- (27 Dec, owner: "the launch control doesnt even launch") it did, but gave nothing you could feel (0.1 s to 60): the brake
		-- faded out over the first third of a second, and traction control cut the extra pull. Now the brake lets go at once, and
		-- the push (below) comes on top of the tyres, more the longer the revs were held (LaunchBuild). Any gas that holds it launches it
		if s.launchReady and not holding and not s.burnout and throttle > 0.3 and brake <= 0.3 then
			s.launch = 0.8
			s.brakeIn = 0
			s.launchPush = math.min(1, s.launchT / DF.LaunchBuild)
			s.pitchVel += math.rad(DF.LaunchSquat) * s.launchPush
			s.report.launch += 1
			-- (owner, 2026-11-10: "when doing launch control there is tire smoke ... remove that") the start itself is clean
			s.launchClean = DF.LaunchClean
			s.burnArmed = true
		end
		if s.launchClean > 0 then
			s.launchClean = if throttle < 0.3 or s.burnout then 0 else math.max(0, s.launchClean - dt)
		end
		if holding and not s.launchReady then
			UI.toast("Launch control: let go of the brake")
		end
		s.launchReady = holding
		s.launchT = if holding then s.launchT + dt else 0
		if s.launch <= 0 then
			s.launchPush = 0
		end
		s.engine:setLaunch(holding)
		-- a launch: the view kicks wide and blurs for a moment, the camera is thrown back
		if s.launch > launchWas + 0.5 then
			s.fovPunch += DF.LaunchKickFov
			s.blurPulse = math.max(s.blurPulse, DF.LaunchBlur)
			s.camLag += 2.5
			s.shake = math.max(s.shake, 0.35)
			-- (2026-11-26) a launch cracks two or three pops out of the pipes (once per launch: no spam)
			flameShot(s, FlameRule.launch(s.flameRule))
			if not s.electric and s.pops == 0 and s.popTune then
				s.pops = math.random(2, 3)
				s.popTimer = 0.06
			end
		end
		s.throttle += (throttle - s.throttle) * math.min(1, dt * 10)
		-- (28 Dec) the flames have their own rule: a hot exhaust, high revs, the right gear, then a pause (shared/FlameRule)
		if s.flameLevel > 0 and not s.electric then
			local real = s.rpm * s.dialRedline
			local load = FlameRule.step(s.flameRule, dt, real, s.dialRedline, throttle, if s.manual then s.mgear else s.agear)
			if load then
				flameShot(s, FlameRule.lift(s.flameRule, s.flameRule.hardRpm, s.flameRule.hardGear, load))
			end
			-- (29 Dec, owner: "when the flame tune is equiped the flames needs to come out while revving too")
			local revving = s.engineOn and (s.launchReady or s.burnout or (s.manual and (s.mgear == 0 or s.clutch)))
			flameShot(s, FlameRule.rev(s.flameRule, dt, real, s.dialRedline, throttle, revving, s.launchReady))
		end
		-- lifting off at high revs: a short crackle of pops
		if s.throttleIn > 0.7 and throttle < 0.2 and not s.electric then
			local map = s.popTune
			if map == "crackle" or map == "antilag" then
				if s.rpm > 0.4 then
					s.pops = math.random(8, 12)
					s.popTimer = 0.04
				end
			elseif map == "pop" then
				if s.rpm > 0.45 then
					s.pops = math.random(4, 6)
					s.popTimer = 0.04
				end
			elseif map == "burble" then
				if s.rpm > 0.18 and s.rpm < 0.7 then
					s.pops = math.random(3, 5)
					s.popTimer = 0.08
				end
			end
		end
		s.throttleIn = throttle

		-- the ride height (TUNE), and air suspension sinking when parked
		do
			local parked = s.airRide and s.vel.Magnitude < 2 and throttle == 0
			s.rideDrop += (s.rideWant + (if parked then 0.35 else 0) - s.rideDrop) * math.min(1, dt * 1.5)
		end
		local hopY, hopV, hopPitch = HopData.step(s, dt) -- (1 Jan 2027) the big Tri-Star's bounce key: 0, 0, 0 on every other car
		s.rideDrop -= hopY - (s.hopY or 0)
		s.hopY = hopY

		-- ground check
		local trafficF = workspace:FindFirstChild("Traffic")
		if s.model ~= rayModel or trafficF ~= rayTraffic then -- (2026-11-26) the filter is set again only when these change
			rayModel, rayTraffic = s.model, trafficF
			rayParams.FilterDescendantsInstances = { s.model, trafficF :: Instance }
		end
		local hit = workspace:Raycast(root.Position, Vector3.new(0, -(s.halfHeight + 1.2), 0), rayParams)
		s.grounded = hit ~= nil
		-- kerbs, ramps and bumps: a sudden change in the ground under the car kicks the body
		if hit then
			local last = s.groundDist
			if last then
				local jump = last - hit.Distance -- up when the ground rises
				-- (owner, 2026-11-02: "the car is jerking and jump and lifting up too much when there is
				-- a stud or a bump"): only a real kerb or ramp kicks the body, and gently; a stud or a
				-- seam in the road is soaked up by the springs. No random sideways roll any more.
				if math.abs(jump) > 0.45 and math.abs(jump) < 4 then
					local k = math.clamp(math.abs(jump) - 0.45, 0, 1.5) * math.sign(jump)
					s.pitchVel += k * DF.BumpKick * 20 * s.weightK ^ -DF.WeightBump * s.bumpK
					s.shake = math.max(s.shake, math.min(math.abs(k) * 0.3 * s.bumpK, 0.35))
					buzz(0.25 + 0.3 * math.abs(k), 0.06)
				end
			end
			s.groundDist = hit.Distance
			lastGroundY, lastGroundT = hit.Position.Y, os.clock()
			if hit.Instance ~= floorPart then
				lastGroundPart = hit.Instance -- (the safety floor is not ground: what the car stood on before it still counts)
			end
		else
			s.groundDist = nil
		end
		-- the safety floor (see FLOOR_MAX above)
		do
			local now = os.clock()
			local up = floorPart ~= nil and floorPart.Parent ~= nil
			if up or (not hit and now >= floorCheck) then
				floorCheck = now + 0.1
				local pos = root.Position
				if up then
					local timedOut = now - floorT > (if floorLong then FLOOR_WAIT else FLOOR_MAX)
					-- the ground has come: under the floor, or over it where the land rises (then the car is put on top)
					local old = rayParams.FilterDescendantsInstances
					rayParams.FilterDescendantsInstances = { s.model, trafficF :: Instance, floorPart :: Instance }
					local g = workspace:Raycast(pos + Vector3.new(0, 14, 0), Vector3.new(0, -(14 + NO_GROUND), 0), rayParams)
					rayParams.FilterDescendantsInstances = old
					local there = if floorWaits then g ~= nil else mapLoadedNear(pos)
					if there and g and g.Position.Y > pos.Y - s.halfHeight then
						root.CFrame += Vector3.new(0, g.Position.Y - (pos.Y - s.halfHeight) + 0.3, 0)
					end
					if timedOut or there then
						dropFloor()
						up = false
						if timedOut then
							floorCheck = now + 5 -- (still nothing there: off the map's edge; fall and reset as before)
						end
					end
				elseif now - lastGroundT < 3
					and lastGroundPart ~= nil
					and ((not workspace:Raycast(pos, Vector3.new(0, -NO_GROUND, 0), rayParams)) or (lastGroundPart :: Instance):GetAttribute("RoadBox") ~= nil -- (left a road, not a park or a ramp prop)
					and not mapLoadedNear(pos)
					and (
						not workspace:Raycast(pos, Vector3.new(0, -(s.halfHeight + FLOOR_DROP), 0), rayParams)
						-- (ground close below but a traffic lane runs here at the road's height: the road itself is
						-- what's missing; landing on the ground would leave the car under it when it arrives)
						or Traffic.laneAt(Vector3.new(pos.X, lastGroundY, pos.Z), 8, 4)
					))
				then
					floorWaits = not workspace:Raycast(pos, Vector3.new(0, -NO_GROUND, 0), rayParams)
					-- (a traffic lane at this height: there IS a road here, however long it takes to arrive)
					floorLong = floorWaits or Traffic.laneAt(Vector3.new(pos.X, lastGroundY, pos.Z), 8, 4)
					local f = floorPart
					if not f then
						local np = Instance.new("Part")
						np.Name = "StreamSafetyFloor"
						np.Anchored = true
						np.Transparency = 1
						np.CastShadow = false
						np.CanTouch = false
						np.Material = Enum.Material.Asphalt
						np.Size = Vector3.new(60, 2, 60)
						floorPart = np
						f = np
					end
					-- (at the last road height; a car already a little below it is lifted back up)
					local top = lastGroundY
					local bottom = pos.Y - s.halfHeight
					if bottom < top and top - bottom < 10 then
						root.CFrame += Vector3.new(0, top - bottom + 0.2, 0)
						pos = root.Position
					end
					;(f :: BasePart).CFrame = CFrame.new(pos.X, top - 1, pos.Z)
					;(f :: BasePart).Parent = workspace
					floorT, up = now, true
					local v = root.AssemblyLinearVelocity
					if v.Y < 0 then
						root.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
					end
				end
			end
			if up and floorPart then
				local pos = root.Position
				floorPart.CFrame = CFrame.new(pos.X, floorPart.Position.Y, pos.Z)
			end
			if now >= aheadCheck then
				aheadCheck = now + 0.1
				local flat = Vector3.new(s.vel.X, 0, s.vel.Z)
				aheadEmpty = flat.Magnitude > LOAD_SPEED
					and not workspace:Raycast(root.Position + flat * 0.7 + Vector3.new(0, 40, 0), Vector3.new(0, -(40 + NO_GROUND), 0), rayParams)
			end
			if (aheadEmpty or (up and floorLong)) and s.vel.Magnitude > LOAD_SPEED then
				s.vel *= math.max(LOAD_SPEED / s.vel.Magnitude, 1 - dt * 1.6)
			end
		end
		-- the suspension: a ray down from each wheel finds the road under it; how far the wheel sits
		-- from where it should be is its spring's travel. The springs together carry the body.
		-- (27 Dec, owner: "when going to like slopes the car doesnt slope down and it just levitates with a straight angle") the
		-- body lies on the road plane through four points, one per wheel (c.y, a height). A point goes up and down with a
		-- slope at once: the part of its change that the road's own slope explains is taken over whole. What is left is a step
		-- (kerb, stud, road joint) and eases in: quickly for both wheels of an axle, slowly for one wheel alone. Before, the
		-- whole plane was eased, a third of a second behind on every ramp, and level as soon as one wheel's ray missed
		local sp = s.susp
		local RD = DF.Road
		local up = root.CFrame.UpVector
		local actual = root.AssemblyLinearVelocity
		local actualFlat = Vector3.new(actual.X, 0, actual.Z)
		local plane = s.groundUp
		-- (the body answers a moment later, half a frame and a little, so the wheels look that moment ahead)
		local rolling = actualFlat / math.max(timeK, 0.05)
		local ahead = rolling * (RD.Ahead + dt / 2)
		ahead += Vector3.new(0, along(ahead, plane), 0)
		local under = root.Position - up * (s.halfHeight - s.rideDrop + 0.025) -- where the road is when the car stands on it
		local bottom = under + ahead
		local nOn, near = 0, sp.droop + 0.6
		for _, c in s.corners do
			local origin = root.CFrame:PointToWorldSpace(c.at) + up + ahead
			local r = workspace:Raycast(origin, -up * (1 + c.rest + near + RD.Reach), rayParams)
			-- a wheel with nothing under it stands on the plane as it is: it has no say
			local hang = origin - up * (1 + c.rest - s.rideDrop)
			hang = Vector3.new(hang.X, bottom.Y + along(hang - bottom, plane), hang.Z)
			local last, n0 = c.last, c.nrm
			c.gap, c.hit, c.mat, c.last, c.nrm, c.step, c.on = sp.droop, nil, nil, nil, nil, 0, false
			c.at3 = hang
			if r and r.Normal.Y > 0.6 then
				local p, n = r.Position, r.Normal
				local gap = (r.Distance - 1) - (c.rest - s.rideDrop) -- above zero: the road is lower than the wheel's rest
				local moved = if last then p - last else Vector3.zero
				local y = c.y or p.Y
				if math.abs(moved.X) + math.abs(moved.Z) > 6 + 2 * rolling.Magnitude * dt then
					y = p.Y -- (put somewhere else)
					c.y = y
				elseif last and n0 then
					if n:Dot(n0) < 0.95 then
						n = n0 -- (the bevel of a kerb or a stud, for a frame; a real slope is still there in the next)
					end
					local a, b = along(moved, n0), along(moved, n)
					y += math.clamp(moved.Y, math.min(a, b), math.max(a, b))
				end
				c.last, c.nrm = p, r.Normal
				-- on the road, or just over it where the road falls away under the car; not where it ends in a drop
				if gap <= near or p.Y - y > -near then
					c.on, c.gap, c.mat, c.partName = true, gap, r.Material, r.Instance.Name
					c.at3 = Vector3.new(p.X, y, p.Z)
					c.step = p.Y - y
					nOn += 1
					if gap <= near then
						local here = p - ahead -- (under the wheel itself)
						c.hit = Vector3.new(here.X, p.Y - along(ahead, r.Normal), here.Z)
					end
				end
			end
		end
		-- The springs act as a vertical speed for the body, which the physics holds every physics step
		-- (a force set once a frame overshot at low frame rates: a dropped car bounced 7 studs high): up or down with the
		-- road plane, plus the way back onto it at the spring's own rate (the damping is its limit)
		if nOn > 0 then
			local fall, middle = 0, Vector3.zero
			local pts: { [string]: Vector3 } = {}
			for _, c in s.corners do
				local y = (c.at3 :: Vector3).Y
				local mate = c -- (the other wheel of its axle)
				for _, o in s.corners do
					if o ~= c and o.front == c.front then
						mate = o
					end
				end
				if c.on then
					local step = c.step :: number
					local other = if mate.on then mate.step :: number else 0
					local both = if step * other > 0 then math.sign(step) * math.min(math.abs(step), math.abs(other)) else 0
					local ease = both * (1 - math.exp(-dt * (if both > 0 then DF.LiftEase else DF.SettleEase))) + (step - both) * (1 - math.exp(-dt * DF.OneEase))
					y += ease
					c.fall, c.edge = 0, c.at3
				else
					-- no road under this wheel: a tyre rolls over a narrow gap. Past that it drops: the whole axle with ground in
					-- reach, or when the car's middle is over the edge
					local past = c.edge == nil or ((c.at3 :: Vector3) - c.edge :: Vector3).Magnitude > 1
					c.fall = if past and (not hit or (c.last ~= nil and not mate.on)) then (c.fall or 0) + RD.Fall * dt else 0
					y -= (c.fall :: number) * dt
					fall += (c.fall :: number) / #s.corners
				end
				c.y = y
				local at = Vector3.new((c.at3 :: Vector3).X, y, (c.at3 :: Vector3).Z)
				pts[(if c.front then "f" else "r") .. (if c.left then "l" else "r")] = at
				middle += at / #s.corners
			end
			local len = (pts.fl + pts.fr) / 2 - (pts.rl + pts.rr) / 2
			local wide = (pts.fr + pts.rr) / 2 - (pts.fl + pts.rl) / 2
			if len.Magnitude > 0.5 and wide.Magnitude > 0.5 then
				local nrm = wide.Unit:Cross(len.Unit)
				if nrm.Y > 0.6 then
					s.groundUp = nrm.Unit
				end
			end
			local off = middle.Y + along(under - middle, s.groundUp) - under.Y -- (over zero: the car sits too low)
			local want = along(rolling, s.groundUp) - fall + math.clamp(off * math.sqrt(sp.spring) * RD.Firm, -sp.damp, sp.damp)
			-- (held down on the road over a crest, but not harder than Hold: over a sharp one at full speed it still flies)
			want += hopV
			s.vyTarget = math.max(want, actual.Y / math.max(timeK, 0.05) - RD.Hold * dt)
		else
			-- in the air the nose follows the way the car flies (up off a ramp, down to land)
			s.vyTarget = nil
			local dir = forwardFromYaw(s.yaw)
			local v = actualFlat:Dot(dir)
			local arc = math.clamp(math.atan2(actual.Y, math.max(math.abs(v), 20)) * RD.AirNose, -0.6, 0.45) * (if v < 0 then -1 else 1)
			local tilt = Vector3.new(0, math.cos(arc), 0) - dir * math.sin(arc)
			s.groundUp = plane:Lerp(tilt, 1 - math.exp(-dt * RD.AirTurn)).Unit
			for _, c in s.corners do
				c.y, c.fall = (c.at3 :: Vector3).Y, 0
			end
		end
		s.grounded = nOn > 0

		-- in the air (a ramp, the viaduct's kinks, a kerb at speed) and the landing: the body
		-- compresses, the nose dips, the camera thumps, a hard one bangs
		if not s.grounded then
			s.airT += dt
			s.airVy = math.min(s.airVy, actual.Y)
		else
			if s.airT > 0.25 then
				local fall = -s.airVy
				if fall > 8 then
					s.pitchVel -= DF.LandKick * fall * s.weightK ^ -DF.WeightBump
					s.headVel += Vector3.new(0, -fall * 0.04, 0)
					s.shake = math.max(s.shake, math.clamp(fall / 60, 0.2, 1))
					if fall > 45 then
						Audio.crash(fall * 0.5)
					end
				end
			end
			s.airT, s.airVy = 0, 0
		end

		-- Crash detection: physics couldn't give us the velocity we asked for
		-- (25 Dec: slow motion coming or going changes the speed asked for faster than the body follows: that is no crash)
		if timeK ~= kNow then
			kNow, kAt = timeK, os.clock()
		end
		if s.grounded and s.lastCommand.Magnitude > 25 and os.clock() - kAt > 0.25 then
			local loss = (s.lastCommand - actualFlat).Magnitude
			if loss > math.max(22, s.lastCommand.Magnitude * 0.35) then
				-- (2026-11-07) where it hit: from the way the speed went, on the side that took it
				local push = s.lastCommand - actualFlat
				local fwdNow = forwardFromYaw(s.yaw)
				local sideNow = fwdNow:Cross(Vector3.yAxis)
				local along, across = push:Dot(fwdNow), push:Dot(sideNow)
				local kind = if loss > 34 then "d" else "t"
				local sizeK = math.clamp(loss / 45, 0.5, 1.6)
				if math.abs(along) >= math.abs(across) then
					hitMark(s, kind, if along > 0 then "F" else "B", 0.5 + math.clamp(across / math.max(math.abs(along), 1), -1, 1) * 0.38, 0.35 + math.random() * 0.15, sizeK, loss)
				else
					hitMark(s, kind, if across > 0 then "R" else "L", 0.5 + (math.random() - 0.5) * 0.7, 0.3 + math.random() * 0.25, sizeK, loss)
				end
				cruiseOff(s, true)
				s.vel = actualFlat
				reportCrash(s, loss, push)
				-- the jolt: the body and the driver's head are thrown
				local k = math.clamp(loss / 40, 0, 2) * DF.CrashJolt * s.weightK ^ -DF.WeightBump
				s.pitchVel -= k * 2
				s.rollVel += k * 3 * (if math.random() < 0.5 then -1 else 1)
				s.headVel += Vector3.new(0, 0, -k * 3)
				s.drifting = false
			end
		end

		local fwd = forwardFromYaw(s.yaw)
		local right = Vector3.new(math.cos(s.yaw), 0, -math.sin(s.yaw))
		local fwdSpeed = s.vel:Dot(fwd)
		local latSpeed = s.vel:Dot(right)
		local handling = s.spec.Handling

		if s.grounded then
			-- longitudinal
			local a = 0
			local speedFrac = fwdSpeed / s.topSpeed
			s.brakeIn += (brake - s.brakeIn) * math.min(1, dt * 7)
			-- the automatic picks its gear by revs and how hard you press: flat out it holds each gear
			-- near the limiter, cruising it shifts early; pressing hard at low revs kicks down
			if not s.manual and s.shiftT <= 0 and not s.electric then
				if fwdSpeed > 1 and s.engineOn then
					local rev = speedFrac / gearHi(s.agear)
					if s.agear < gearsNow() and rev >= 0.5 + (s.cls.upshift - 0.5) * throttle then
						s.nextGear = s.agear + 1
						-- (each car's own gearbox with the two-axle model: dual-clutch quick, old automatics slow)
						local shiftTime = if E.get_curP() then E.get_curP().shift else s.cls.shiftTime
						s.shiftT = (if throttle > 0.5 then shiftTime else shiftTime * 1.6) * s.shiftK
					elseif s.agear > 1 and rev < (if throttle > 0.8 then 0.55 else 0.28) and speedFrac / gearHi(s.agear - 1) < (if E.get_curP() then 0.82 else 0.9) then
						s.nextGear = s.agear - 1
						s.shiftT = 0.12
					end
				elseif fwdSpeed <= 1 then
					s.agear = 1
				end
			end
			local gearNow = if s.manual then s.mgear else s.agear
			local engaged = s.engineOn and not s.clutch and s.shiftT <= 0 and gearNow ~= 0
			-- (2026-11-08) the two-axle model takes the engine's push and the brakes apart (each through its tyres' grip)
			local axleOn = s.axle ~= nil
			local aEng, aBrk = 0, 0
			if engaged and gearNow > 0 and fwdSpeed > -2 then
				local rev = if s.electric then math.max(speedFrac, 0) else math.max(speedFrac, 0) / gearHi(gearNow)
				if throttle > 0 and speedFrac < 1 and not (s.capTop and fwdSpeed >= s.capTop) and not s.stalled then -- at top speed the limiter holds it there
					local pull = if s.electric then evPull(math.max(speedFrac, 0)) else torqueCurve(math.max(rev, 0.3)) * gearMul(gearNow)
					local push = s.accel * s.powerK * throttle * pull * (if s.launch > 0 then s.launchK else 1)
					-- (27 Dec) both pedals down, slow and straight: the brake wins. Gas a moment before the brake and a fast car crept on for
					-- up to two seconds before launch control took hold
					if brake > 0.5 and not s.burnout and math.abs(s.steer) < 0.3 and Config.spsToMph(fwdSpeed) < DF.BurnArmMph then
						push = 0
					end
					a += push
					aEng += push
					if s.launchPush > 0 then
						a += s.accel * (s.launchK - 1) * DF.LaunchPush * s.launchPush * throttle -- (not through the tyres' limit)
					end
				elseif throttle == 0 and fwdSpeed > 2 and not (axleOn and brake > 0.3) then
					-- engine braking (regen on an electric car); not under hard braking (the clutch is out)
					local eb = 3 + 6 * math.min(rev, 1)
					a -= eb
					aEng -= eb
				end
				if rev > 1.02 then
					a -= 30 * (rev - 1) -- shifted down too early: the engine holds the car back
					aEng -= 30 * (rev - 1)
				end
			elseif throttle > 0 and fwdSpeed < -2 and not (s.manual and gearNow < 0) then
				-- braking out of reverse (not in a manual's R gear: there the throttle drives it backwards;
				-- owner, 2026-10-30: manual reverse crawled at ~5 km/h because this braked it)
				a += 140 * throttle
			end
			-- brakes by class; a hard stop at speed pulses the anti-lock (keeps some steering)
			-- (2026-11-03, realistic physics) real stopping power: the class's brake (about g x 28 x
			-- BrakeBoost), a heavier car stops later, a wet road too
			local brakeForce = s.cls.brake * s.brakeK * s.brakeIn * s.weightK ^ -DF.WeightBrake * (1 - DF.WetBrakeLoss * Driving.wet)
			if axleOn then
				-- each car's own brakes, for its real stopping distance (CarPhysics.brakeFor); with ABS off a full pedal
				-- squeezes harder than the tyres can take, and they lock
				brakeForce = s.brakeAxle * s.brakeK * s.brakeIn * (1 - DF.WetBrakeLoss * Driving.wet) * (if Driving.abs then 1 else DF.Axle.AbsOffSqueeze)
			end
			local abs = s.brakeIn > 0.8 and Config.spsToMph(math.abs(fwdSpeed)) > 12 and (Driving.abs or not axleOn)
			if abs then
				s.absT += dt
				brakeForce *= 1 - DF.AbsPulse * (0.5 + 0.5 * math.sin(s.absT * math.pi * 2 * DF.AbsHz))
				s.shake = math.max(s.shake, 0.05)
			end
			-- reverse: 10 km/h at most for every car (owner, 2026-10-31: "make the top speed like 10 kmh";
			-- it was 25 mph), with a gentle pull so it creeps back rather than jumping
			local reverseTop = Config.mphToSps(10 / 1.609)
			local reversePull = 24
			if s.manual then
				if engaged and gearNow < 0 and throttle > 0 and fwdSpeed > -reverseTop then
					a -= if fwdSpeed > 2 then 140 * throttle else reversePull * throttle
				end
				if fwdSpeed > 2 then
					a -= brakeForce
					aBrk += brakeForce
				elseif fwdSpeed < -2 then
					a += brakeForce
					aBrk += brakeForce
				end
			elseif fwdSpeed > 2 then
				a -= brakeForce
				aBrk += brakeForce
			elseif brake > 0 and throttle == 0 and fwdSpeed > -reverseTop and s.engineOn and not s.launchReady and s.stopT > 0.12 then
				-- automatic: hold the brake at a stop to reverse (not with the throttle down too). It waits
				-- a moment after stopping, so a hard stop doesn't bounce straight into reverse
				a -= reversePull * brake
			end
			if brake > 0 and math.abs(fwdSpeed) <= 2 then
				s.stopT += dt
			elseif brake == 0 or fwdSpeed > 2 then
				s.stopT = 0
			end
			if s.launchReady then
				-- launch control: the brakes hold the car dead still while the revs build
				a, fwdSpeed, latSpeed = 0, 0, 0
			end
			-- rolling resistance + aero drag (each car's own, so it tops out at its real top speed)
			local drag = 2 + s.dragC * fwdSpeed * fwdSpeed
			if handbrake and not axleOn then
				drag += 40 -- (the two-axle model locks the rear wheels instead)
			end
			if math.abs(fwdSpeed) > 0.5 then
				a -= math.sign(fwdSpeed) * drag
			elseif throttle == 0 and brake == 0 then
				fwdSpeed = 0
			end
			-- nitro: extra pull, and past the car's own top speed up to NitroTop of it
			s.boosting = nitroHeld() and s.nitro > 0 and engaged and gearNow > 0 and throttle > 0.3 and fwdSpeed > 5 and not s.towTop
			-- (25 Dec) the first drive's launch: the same push and flames, no bottle needed
			local gift = s.guideBoost == true and s.engineOn and throttle > 0.3
			s.boosting = s.boosting or gift
			if s.capTop and fwdSpeed > s.capTop then
				a -= math.min(50, 6 + (fwdSpeed - s.capTop) * 2) -- (downhill, or just hitched at speed)
			end
			if s.stalled then -- (2 Jan 2027: the police were close behind too long, server/Crime: it rolls out)
				s.boosting = false
				if fwdSpeed > 0 then
					a -= math.min(28, 4 + fwdSpeed * 2)
				end
			end
			if s.boosting then
				if speedFrac < 1 then
					a += DF.NitroAccel
				else
					a += drag + DF.NitroAccel * math.clamp((DF.NitroTop - speedFrac) / (DF.NitroTop - 1), 0, 1)
				end
				if not gift then
					s.nitro = math.max(0, s.nitro - s.nitroDrain * dt)
				end
			elseif s.nitroOn then
				s.nitro = math.min(1, s.nitro + DF.NitroFillIdle * dt) -- (a fitted bottle refills slowly)
			end
			-- (the two-axle model moves the speed with its tyres below; the rest of the pull (drag, reverse, a limiter) is
			-- the same)
			local aOther = a - aEng + aBrk * (if fwdSpeed >= 0 then 1 else -1)
			if not axleOn then
				fwdSpeed += a * dt
			end

			-- steering: speed-sensitive wheel angle, capped by lateral grip; the wheel turns slower and
			-- finer at speed
			local speedAbs = math.abs(fwdSpeed)
			local K = DF.SteerKey
			-- the wheels follow softly, without a jerk at the start or the end (a damped spring, solved exactly: the same at any frame rate)
			local w = (if steerIn == 0 then K.SoftBack elseif shaped then K.Soft else DF.SteerRate * 2) / (1 + speedAbs / (DF.SteerSlowdown * 3))
			local off, e = s.steer - steerIn, math.exp(-w * dt)
			local pull = s.steerV + w * off
			s.steer = math.clamp(steerIn + (off + pull * dt) * e, -1, 1)
			s.steerV = (s.steerV - w * pull * dt) * e
			-- (owner, 2026-11-22: "make the car steering lighter ... going fast in a curve the car understeer alot": the lock
			-- fell away with speed from 70 studs/s; now from 96, about a third more lock at 150 mph)
			local maxAngle = math.rad(36) * s.steerK / (1 + (speedAbs / 96) ^ 1.3)
			-- (28 Dec) and full steering is what the tyres can use at this speed, so the whole way from a tap to a held key does something
			-- (they were at their limit after a tenth of it). A slide keeps the whole lock for catching it
			local free = s.drifting or handbrake or not s.bite
			s.biteK += ((if free then 0 else 1) - s.biteK) * (1 - math.exp(-dt * (if free then 20 else 5)))
			if s.bite then
				maxAngle += (math.min(maxAngle, s.bite * K.Bite) - maxAngle) * s.biteK
			end
			local angle = s.steer * maxAngle
			local yawRate = fwdSpeed * math.tan(angle) / s.wheelbase
			local out: any = nil
			if axleOn then
				-- (2026-11-08) the two-axle tyre model (CarPhysics.step): each axle's grip from its own load, surface and the
				-- rain; drive and brakes share it with cornering; the driver aids from Settings
				local AX = DF.Axle
				local P = s.axle :: any
				-- front drive: a gentle pull on a hard launch
				if s.drive == "FWD" and throttle > 0.8 and speedAbs < 40 then
					angle += AX.TorqueSteer * throttle * (1 - speedAbs / 40)
				end
				-- the surface under each axle (kerbs, paint, cobbles a little less; grass, sand, gravel much less)
				local gF, gR, nF, nR = 0, 0, 0, 0
				for _, c in s.corners do
					local g = 1
					if c.mat then
						g = AX.Surface[c.mat.Name] or 1
						local nm = c.partName or ""
						if string.find(nm, "Kerb", 1, true) then
							g = math.min(g, AX.KerbGrip)
						elseif string.find(nm, "Line", 1, true) or string.find(nm, "Dash", 1, true) or string.find(nm, "Paint", 1, true) then
							g = math.min(g, AX.PaintGrip)
						end
						if g < 0.8 then
							g = math.min(1, g * (1 + s.rallyK)) -- rally tyres
						end
					end
					if c.front then
						gF += g
						nF += 1
					else
						gR += g
						nR += 1
					end
				end
				local wetK = (1 - DF.WetGripLoss * Driving.wet) * s.gripK * (1 - math.min(s.driftK, 0.6) * 0.3)
				s.gripF = (if nF > 0 then gF / nF else 1) * wetK
				s.gripR = (if nR > 0 then gR / nR else 1) * wetK
				out = CarPhysics.step(P, {
					vx = fwdSpeed,
					vy = latSpeed,
					r = s.yawRate,
					delta = angle,
					drive = if s.launchReady or s.burnout then 0 elseif aEng > 0 then aEng * CarPhysics.reserve(P, fwdSpeed, s.topSpeed, if s.tc then Driving.tcMode else 0) else aEng,
					brake = aBrk,
					handbrake = handbrake,
					ax = s.axAxle,
					gripF = s.gripF,
					gripR = s.gripR,
					tc = if s.tc then Driving.tcMode else 0,
					esc = Driving.escMode,
					abs = Driving.abs,
					help = Driving.help,
					pedal = s.brakeIn,
					throttle = if engaged and gearNow > 0 then throttle else 0,
					top = s.topSpeed,
					drift = s.driftTyres,
					sliding = s.drifting,
				}, dt)
				-- a burnout: the driven tyres spin flat out on the spot (the wheels, the smoke and the squeal follow `spin`)
				if s.burnout then
					out.spin = 1
				end
				s.axleOut = out
				s.bite = out.bite or (if Driving.help > 0 then s.bite else nil)
				s.axAxle = out.ax
				-- the TC light: flashes while the aids are working (steady when TC is off), HUD and the live cluster
				if s.tc and out.tcCut > 0.12 then
					s.tcFlashT = 0.35
				end
				s.tcFlashT = math.max(0, s.tcFlashT - dt)
				local flick = s.tcFlashT > 0 and (os.clock() % 0.24) < 0.12
				DashGauges.tcOff = (not s.tc) or flick
				UI.setTcWorking(s.tcFlashT > 0)
				-- the speed: what the tyres put down plus the rest, then the car's frame turns with it
				fwdSpeed += (out.ax + aOther) * dt
				if s.launchReady or (s.burnout and math.abs(fwdSpeed) < 2) then
					fwdSpeed = 0
				end
				latSpeed = out.vy
				s.yawRate = out.r
				yawRate = out.r
				fwdSpeed += latSpeed * out.r * dt
				s.yaw -= out.r * dt
				fwd = forwardFromYaw(s.yaw)
				right = Vector3.new(math.cos(s.yaw), 0, -math.sin(s.yaw))
				-- (Studio driving tests: what the tyres and the engine are doing, on the car's root)
				if RunService:IsStudio() and Players.LocalPlayer:GetAttribute("TestDrive") then
					root:SetAttribute("Dbg", string.format("eng %.1f brk %.1f ax %.1f oth %.1f gF %.2f gR %.2f spin %.2f lock %.2f tc %.2f hb %s g %s wet %.2f k %.2f acc %.1f", aEng, aBrk, out.ax, aOther, s.gripF, s.gripR, out.spin, out.lock, out.tcCut, tostring(handbrake), tostring(s.gear), Driving.wet, s.powerK, s.accel))
				end
			end
			-- (2026-11-03, realistic physics) real tyre grip in g (the car's handling, a little help from
			-- GameGrip), lower for a heavy car, lower in the wet; aero downforce grows with speed squared
			-- (a lot on supercars, a little on the others), so a fast car is planted at speed
			local gripG = (DF.GripBase + DF.GripHandling * handling) * DF.GameGrip * s.weightK ^ -DF.WeightGrip * s.gripK
			gripG *= 1 + ((DF.Downforce[s.spec.Class] or 0) + s.downK) * math.clamp(speedAbs / s.topSpeed, 0, 1.1) ^ 2
			gripG *= 1 - DF.WetGripLoss * Driving.wet
			local latA = gripG * DF.G -- the sideways pull the tyres have (studs/s^2)
			-- weight transfer: braking loads the front (it turns in harder), pulling away loads the rear
			local brakeLoad = math.clamp(s.brakeIn, 0, 1) * math.clamp(speedAbs / 60, 0, 1)
			-- power on the rear (traction control off, or a clutch-drop launch) loosens it
			local loss = 0
			if not handbrake and (throttle > 0.5 or s.launch > 0) and s.drive ~= "FWD" then
				loss = (if s.tc then 0.05 else 0.4) * throttle * math.clamp(1 - math.abs(speedFrac) * 1.5, 0, 1)
				-- (the rear squats under power: a rear-drive car puts it down a little better as it digs in)
				loss *= 1 - DF.SquatGrip * math.clamp(s.lonGReal, 0, 1)
				if s.launch > 0 then
					loss += 0.2
				end
				if s.drive == "AWD" then
					loss *= if s.spec.RearBias then DF.AwdRearBias else DF.AwdPowerOversteer -- all four wheels share the power
				end
				loss = math.min(loss, 0.7)
			end
			local cap = latA / math.max(speedAbs, 1)
			cap *= 1 + DF.BrakeTurnIn * brakeLoad
			-- the front tyres give up first on a heavy-nosed car at speed (understeer), more so when a
			-- front-drive car is flooring it through the corner; braking hard keeps most of the steering
			cap *= 1 - s.cls.understeer * math.clamp(speedAbs / s.topSpeed, 0, 1)
			if s.drive == "FWD" then
				cap *= 1 - DF.FwdUndersteer * throttle * math.clamp(speedAbs / (s.topSpeed * 0.5), 0, 1)
			end
			if abs then
				cap *= DF.AbsSteer
			end
			if handbrake then
				cap *= 1.7
			elseif not s.tc then
				cap *= 1 + DF.PowerOversteer * loss / 0.4 -- the rear steps out under power
			end
			if not axleOn then
				yawRate = math.clamp(yawRate, -cap, cap)
				-- the car's turn follows the wheel with its weight: quick when parking, heavier at speed
				local response = (DF.YawResponse + DF.YawResponseHandling * handling) * (1 + 3 * math.max(0, 1 - speedAbs / 40)) / s.cls.inertia
				-- (2026-11-03) momentum: a heavy car's turn builds slower, and every car resists sudden
				-- direction changes at speed (no snapping at 250 km/h)
				response /= s.weightK ^ DF.WeightInertia * (1 + speedAbs / DF.HighSpeedYaw)
				s.yawRate += (yawRate - s.yawRate) * math.min(1, dt * response)
				yawRate = s.yawRate
				s.yaw -= yawRate * dt
			end

			-- drifting: a slide past DriftEnter at speed (or the handbrake thrown into a corner) is a
			-- drift; the nose is eased towards where the car is going (countersteer help), gently while
			-- you steer and firmly past the spin limit, so a drift can be held and linked
			local driftAngle = math.atan2(latSpeed, math.max(math.abs(fwdSpeed), 1))
			s.driftAngle = driftAngle
			local driftMph = Config.spsToMph(speedAbs)
			if not s.drifting then
				if driftMph > DF.DriftMinMph and fwdSpeed > 0 and (math.abs(driftAngle) > DF.DriftEnter or (handbrake and math.abs(s.steer) > 0.25)) then
					s.drifting = true
					s.driftCalm = 0
				end
			else
				s.driftCalm = if math.abs(driftAngle) < DF.DriftExit then s.driftCalm + dt else 0
				if s.driftCalm > DF.DriftHold or driftMph < DF.DriftMinMph * 0.7 or fwdSpeed <= 0 then
					s.drifting = false
				end
			end
			if s.drifting and speedAbs > 1 then
				local velYaw = yawFromLook((fwd * fwdSpeed + right * latSpeed).Unit)
				local d = (velYaw - s.yaw + math.pi) % (2 * math.pi) - math.pi
				if not axleOn then
					s.yaw += d * DF.DriftAssist * (0.4 + 0.6 * Driving.assist) * (1 - 0.6 * math.abs(steerIn)) * dt
					if math.abs(d) > DF.DriftMaxAngle then
						s.yaw += (math.abs(d) - DF.DriftMaxAngle) * math.sign(d) * math.min(1, dt * 12)
					end
				elseif Driving.help > 0 and math.abs(d) > DF.DriftMaxAngle then
					-- (the two-axle model) past the spin limit the countersteer help turns the car back towards where it's
					-- going (off for "Pro"); its speed stays, seen from the new heading
					local wv = fwd * fwdSpeed + right * latSpeed
					s.yaw += (math.abs(d) - DF.DriftMaxAngle) * math.sign(d) * math.min(1, dt * 8)
					s.yawRate *= math.exp(-dt * 4)
					fwd = forwardFromYaw(s.yaw)
					right = Vector3.new(math.cos(s.yaw), 0, -math.sin(s.yaw))
					fwdSpeed, latSpeed = wv:Dot(fwd), wv:Dot(right)
				end
				s.nitro = math.min(1, s.nitro + DF.NitroFillDrift * dt)
			end

			-- the car turns, its momentum doesn't: the velocity stays where it was and the tyres pull
			-- it round as far as their grip allows (below), which is what lets a car slide and drift
			-- (the two-axle model did all of this in CarPhysics.step)
			if not axleOn then
				local nf = forwardFromYaw(s.yaw)
				local nr = Vector3.new(math.cos(s.yaw), 0, -math.sin(s.yaw))
				local wv = fwd * fwdSpeed + right * latSpeed
				fwdSpeed, latSpeed = wv:Dot(nf), wv:Dot(nr)
				fwd, right = nf, nr
			end

			-- lateral grip (low with handbrake -> drift). Past the tyres' peak slip angle the grip falls
			-- away, so a slide keeps going until you catch it
			local grip = if handbrake then 1.4 else 4.5 + 5 * handling
			local slipAngle = math.atan2(math.abs(latSpeed), math.max(math.abs(fwdSpeed), 6))
			if not axleOn then
			grip *= 1 - loss
			grip *= 1 - math.min(s.driftK, 0.6) * 0.4 -- (drift tyres, a drift kit, high pressures)
			if s.surface == "loose" then
				grip *= 1 + s.rallyK
			end
			-- braking hard mid-corner: the rear goes light and can step out
			grip *= 1 - DF.TrailBrakeLoose * brakeLoad * math.abs(s.steer)
			grip *= 1 - DF.WetGripLoss * Driving.wet
			if slipAngle > DF.SlipPeak then
				grip *= 1 - (1 - DF.SlideGrip) * math.clamp((slipAngle - DF.SlipPeak) / DF.SlipPeak, 0, 1)
			end
			if s.drifting and not handbrake then
				-- in a held drift the side grip stays low while you stay on the throttle
				grip = math.min(grip, if throttle > 0.4 then DF.DriftGrip else DF.DriftGrip * 2.2)
			end
			-- the tyres pull the side speed out up to the sideways force they have (the same grip that
			-- caps the turn, a little more so a normal corner holds its line); a drift, the handbrake,
			-- wheelspin or a slide past the peak leaves them less, and the car slides
			do
				local gripK = grip / (4.5 + 5 * handling)
				local remove = latA * 1.15 * gripK * dt
				latSpeed *= math.exp(-grip * 0.5 * dt)
				latSpeed = math.sign(latSpeed) * math.max(0, math.abs(latSpeed) - remove)
			end
			-- driving assist (Settings: Off / Low / Normal): past the tyres' peak, outside a drift or the
			-- handbrake, the slide and the spin are gently caught, so keyboard and touch players don't spin
			if Driving.assist > 0 and not handbrake and not s.drifting and slipAngle > DF.SlipPeak then
				latSpeed *= math.exp(-DF.StabilityAssist * Driving.assist * dt)
				s.yawRate *= math.exp(-DF.StabilityAssist * 0.5 * Driving.assist * dt)
			end
			end -- (the old model)
			s.slip = math.abs(latSpeed) + (if handbrake and math.abs(fwdSpeed) > 20 then 25 else 0)
			if out then
				-- (the two-axle model) tyre noise from the real slip: a soft squeal near the limit, louder in a slide, a
				-- screech when locking or spinning; smoke per axle
				local x = math.max(out.slipF / 1.1, out.slipR)
				s.slip = 40 * math.clamp((x - 0.82) / 1.2, 0, 1) + 38 * out.spin + 38 * out.lock + (if handbrake and math.abs(fwdSpeed) > 20 then 20 else 0)
				if math.abs(fwdSpeed) < 4 and out.spin < 0.1 then
					s.slip = 0
				end
				local frontSpin = if s.drive ~= "RWD" then out.spin else 0
				local rearSpin = if s.drive ~= "FWD" then out.spin else 0
				-- (owner, 2026-11-10: "fix tire smoke coming out for no reason when idle") at a crawl the slip angle is no
				-- measure of a slide (a few cm/s of side creep read as a big angle): it smokes only once the car really moves
				local moving = math.clamp((math.abs(fwdSpeed) - 4) / 8, 0, 1)
				s.smokeF = math.clamp(math.max(frontSpin, (out.slipF - 1.4) / 1.5 * moving, if s.brakeIn > 0.8 and not Driving.abs then out.lock else 0), 0, 1)
				s.smokeR = math.clamp(math.max(rearSpin, (out.slipR - 1.3) / 1.4 * moving, if handbrake then out.lock * 0.6 else 0), 0, 1)
				if s.launchClean > 0 then
					s.smokeF, s.smokeR = 0, 0
				end
			end
			-- (2026-11-13: a donut or any hard wheelspin burns the tyres like a burnout does)
			-- (holding launch control is not a burnout: only tyres that really spin wear)
			if s.burnout or (s.axleOut ~= nil and throttle > 0.6 and s.axleOut.spin >= Config.DrivingFeel.Axle.SpinRedline) then
				s.report.burn += dt
			end
			if s.drifting then
				s.slip += 30 * math.clamp(math.abs(driftAngle) / 0.5, 0, 1)
			end
			-- tyre noise and smoke: a real launch (traction control off, flooring it from a stop, or a
			-- clutch drop) for a moment only, a hard stop at speed, and turning hard when fast
			local sf = math.abs(fwdSpeed) / s.topSpeed
			-- (the two-axle model hears the real slip, above; these are the old model's guesses)
			if not axleOn and not s.tc and throttle > 0.8 and fwdSpeed >= -1 and sf < 0.06 then
				s.slip += 30 * throttle * (1 - sf / 0.06)
			end
			if s.launch > 0 and not axleOn then
				s.slip += 25 * s.launch / 0.8
			end
			if s.brakeIn > 0.85 and fwdSpeed > 70 then
				s.slip += (if axleOn then 8 else 14) * s.brakeIn
			end
			if not axleOn and math.abs(s.steer) > 0.35 and sf > 0.4 then
				s.slip += 60 * math.abs(s.steer) * (sf - 0.4)
			end
			-- a loud tyre cry pulling away hard and on a launch (sound only: no smoke unless they slip)
			local cry = 0
			if engaged and gearNow > 0 and throttle > 0.8 and fwdSpeed >= -1 and sf < 0.12 then
				cry = (1 - sf / 0.12) * (if s.tc then 0.75 else 1)
			end
			if s.launch > 0.35 then
				cry = 1 -- (27 Dec: a chirp, it cried for the whole 0.8 s)
			end
			s.chirp = math.max(0, s.chirp - dt)
			if s.chirp > 0 then
				cry = math.max(cry, 0.8)
			end
			if s.launchReady then
				cry, s.slip = 0, 0 -- (29 Dec, owner: a screech "in the middle of launch control even before i release": the brakes hold it, no tyre turns)
			end
			s.screech = cry

			-- body on its springs: leans out in turns, dives under braking, squats pulling away, and
			-- rocks a little when a shift cuts and returns the drive
			-- (g in real units: the body leans and dives by what the car really does; the camera keeps its
			-- old, gentler scale)
			local latG = math.clamp(fwdSpeed * yawRate / DF.G, -2.5, 2.5)
			local lonG = math.clamp(a / DF.G, -2.5, 2.5)
			s.lonGReal = lonG
			s.latG, s.lonG = latG * DF.CameraG, lonG * DF.CameraG
			-- (and a fine shimmy from the road surface at speed)
			local tex = DF.RoadTexture * math.clamp(speedAbs / s.topSpeed, 0, 1)
			local tnow = os.clock()
			local texP = tex * math.noise(tnow * 9, 0, 7)
			local texR = tex * math.noise(0, tnow * 11, 8)
			s.pitchVel += ((math.rad(DF.BodyPitch) * s.cls.pitch * lonG + texP - s.pitch) * 70 - s.pitchVel * 10) * dt
			s.pitch += s.pitchVel * dt
			s.rollVel += ((math.rad(DF.BodyRoll) * s.cls.roll * latG + texR - s.roll) * 90 - s.rollVel * 12) * dt
			s.roll += s.rollVel * dt

			local newFwd = forwardFromYaw(s.yaw)
			local newRight = Vector3.new(math.cos(s.yaw), 0, -math.sin(s.yaw))
			s.vel = newFwd * fwdSpeed + newRight * latSpeed
			s.lv.MaxForce = root.AssemblyMass * 400
			s.lv.MaxAxesForce = Vector3.new(root.AssemblyMass * 400, root.AssemblyMass * DF.Road.Force, root.AssemblyMass * 400)
		else
			s.lv.MaxForce = root.AssemblyMass * 8
			s.steer += (steerIn - s.steer) * math.min(1, dt * 6)
			s.yawRate *= math.exp(-dt * 2)
			s.boosting = false
			-- (2026-11-04) off the ground for a while, the speed is what the car really does: wedged with
			-- no wheel on anything it kept its old speed, and "Slow down to get out" never went away
			if s.airT > 0.5 then
				s.vel = actualFlat
			end
			s.pitch *= math.exp(-dt * 4) -- (the nose follows the arc: the road plane above)
			s.pitchVel *= math.exp(-dt * 4)
		end

		-- scraping a wall: sparks, speed bleeding off, a buzz in the camera
		if s.grounded and Config.spsToMph(s.vel.Magnitude) > DF.ScrapeMinMph then
			local side = Vector3.new(math.cos(s.yaw), 0, -math.sin(s.yaw))
			for _, sd in { 1, -1 } do
				local w = workspace:Raycast(root.Position, side * sd * (s.width / 2 + 0.4), rayParams)
				if w and w.Instance.CanCollide and math.abs(w.Normal.Y) < 0.5 then
					s.vel *= 1 - DF.ScrapeDrag * dt
					s.shake = math.max(s.shake, 0.15)
					sparks(w.Position, w.Normal, 3 + math.floor(Config.spsToMph(s.vel.Magnitude) / 25))
					-- (2026-11-07) a mark every half second of grinding, moving along the side; a metal grind
					s.scrapeT[sd] += dt
					if s.scrapeT[sd] > 0.5 then
						s.scrapeT[sd] = 0
						s.scrapeU[sd] = (s.scrapeU[sd] + 0.17) % 1
						hitMark(s, "s", if sd > 0 then "R" else "L", 0.12 + s.scrapeU[sd] * 0.76, 0.32 + math.random() * 0.16, 1, 0)
						Audio.scrape(math.clamp(s.vel.Magnitude / 80, 0.3, 1))
					end
				end
			end
		end
		-- a kerb under a wheel at speed: curb rash on that rim (a low ray at each front corner, a few times a second)
		s.rashT -= dt
		if s.rashT <= 0 and s.grounded and Config.spsToMph(s.vel.Magnitude) > 8 then
			s.rashT = 0.2
			for i, sd in { -1, 1 } do
				local at = root.Position + Vector3.new(math.cos(s.yaw), 0, -math.sin(s.yaw)) * sd * (s.width / 2 + 0.2) + forwardFromYaw(s.yaw) * s.wheelbase * 0.5
				local d = workspace:Raycast(at, Vector3.new(0, -8, 0), rayParams)
				if d and string.find(d.Instance.Name, "Kerb", 1, true) then
					s.report.rash = i
				end
			end
		end

		-- nitro fills from driving fast (not while it's being used)
		local mphNow = Config.spsToMph(s.vel.Magnitude)
		if not s.boosting and mphNow > 60 then
			s.nitro = math.min(1, s.nitro + DF.NitroFillSpeed * math.clamp((mphNow - 60) / 80, 0, 1) * dt)
		end

		-- the surface under the car: hard (asphalt, concrete) or loose (grass, sand: dust, no marks)
		if hit then
			s.surface = if HARD_SURFACE[hit.Material] then "hard" elseif LOOSE_SURFACE[hit.Material] then "loose" else "hard"
		end
		-- (2026-11-08, the two-axle model) marks from each tyre's own contact patch, as wide as that tyre, darker the
		-- harder it slides, spins or locks; only on hard ground
		if s.axleOut and s.axle then
			s.skidT += dt
			if s.skidT > 0.05 then
				s.skidT = 0
				local AX = DF.Axle
				local P = s.axle :: any
				for _, c in s.corners do
					local amount = if c.front then s.smokeF else math.max(s.smokeR, if s.drifting then 0.6 else 0)
					-- (2026-11-26) faint marks braking hard (ABS too) and from the driven tyres on a launch
					if s.brakeIn > 0.8 and mphNow > 20 then
						amount = math.max(amount, 0.3)
					end
					if s.launch > 0 and (if c.front then s.drive ~= "RWD" else s.drive ~= "FWD") then
						amount = math.max(amount, 0.4)
					end
					local hard = c.mat ~= nil and (AX.Surface[(c.mat :: Enum.Material).Name] or 1) >= 0.85
					if s.grounded and c.hit and hard and amount > 0.15 and mphNow > (if s.launch > 0 or s.burnout then 1 else 6) then
						local p = root.CFrame:PointToWorldSpace(c.at)
						p = Vector3.new(p.X, (c.hit :: Vector3).Y, p.Z) -- skidMark lifts it off the road
						local w = math.clamp((if c.front then P.tyreF else P.tyreR) / 1000 * 3 * 0.9, 0.5, 1.3)
						if c.skid then
							skidMark(c.skid :: Vector3, p, w, math.clamp(amount, 0.25, 1), c.nrm)
						end
						c.skid = p
					else
						c.skid = nil
					end
				end
			end
		-- skid marks under the rear tyres while they slide (only on a hard road surface)
		elseif s.grounded and hit and s.surface == "hard" and (s.slip > 28 or s.drifting) and mphNow > 8 then
			s.skidT += dt
			if s.skidT > 0.05 then
				s.skidT = 0
				local y = hit.Position.Y
				local cf = CFrame.new(root.Position) * CFrame.Angles(0, s.yaw, 0)
				local back = s.wheelbase * 0.5
				local l = cf:PointToWorldSpace(Vector3.new(-(s.width / 2 - 1.1), 0, back))
				local r = cf:PointToWorldSpace(Vector3.new(s.width / 2 - 1.1, 0, back))
				l = Vector3.new(l.X, y, l.Z)
				r = Vector3.new(r.X, y, r.Z)
				local tyre = math.clamp(s.width * 0.13, 0.6, 1.2)
				local dark = math.clamp((s.slip - 20) / 50, 0, 1)
				if s.skidL then
					skidMark(s.skidL, l, tyre, dark, hit.Normal)
				end
				if s.skidR then
					skidMark(s.skidR, r, tyre, dark, hit.Normal)
				end
				s.skidL, s.skidR = l, r
			end
		else
			s.skidL, s.skidR = nil, nil
		end

		-- out of the world
		if root.Position.Y < -40 then
			Driving.reset()
			return
		end
		-- (2026-11-04) in the sea: off a quay the car skates on the water or sits on the shallow seabed, and
		-- never gets down to the check above. Two seconds of that and it's back on the road (the ray starts
		-- above the car: from under the surface it would miss the water)
		-- (2026-11-21, owner: "make it so that when a car goes in water, they get teleported back to the nearest road
		-- near the water, facing the roads direction") the "Y < 20" gate missed Inya Lake (water at 40) and a sunk
		-- car; now 5 checks a second at any height: water is the first thing under the car (a bridge deck or a road
		-- beside the river is hit first, rain and pools are not Terrain water) or the body's middle is under water.
		-- After WaterRescue.Hold: a quick fade, back onto the nearest dry road to where it went in, no penalty
		s.seaT = (s.seaT or 0) + dt
		if (s.seaT :: number) >= WaterRescue.Every then
			local sea = workspace:Raycast(root.Position + Vector3.new(0, 8, 0), Vector3.new(0, -(s.halfHeight + 9.2), 0), rayParams)
			local wet = (sea ~= nil and sea.Material == Enum.Material.Water) or wetAt(root.Position)
			local from = WaterRescue.step(waterState, wet, root.Position, s.seaT :: number, os.clock())
			-- (2026-11-22, owner: "in Sule, in some parts u can go through the road and get stuck in the ground") a car
			-- that fell through a hole in the road's collision sits in the ground under the road: no road box under it,
			-- a road box's top 4+ studs over it within 12 studs, and hardly moving. 2 s of that: back on the road
			if not from and not wet then
				local stuck = false
				local map = workspace:FindFirstChild("Yangon1to1")
				local roadsF = map and map:FindFirstChild("Roads")
				local collideF = roadsF and roadsF:FindFirstChild("Collide")
				local flat = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
				if collideF and flat < 8 then
					roadRay.FilterDescendantsInstances = { collideF }
					local under = workspace:Raycast(root.Position + Vector3.new(0, 1, 0), Vector3.new(0, -(s.halfHeight + 4), 0), roadRay)
					if not under then
						roadOverlap.FilterDescendantsInstances = { collideF }
						local bottom = root.Position.Y - s.halfHeight
						for _, p in workspace:GetPartBoundsInBox(CFrame.new(root.Position + Vector3.new(0, 10, 0)), Vector3.new(24, 30, 24), roadOverlap) do
							if p:GetAttribute("RoadBox") and p.Position.Y + p.Size.Y / 2 > bottom + 4 then
								stuck = true
								break
							end
						end
					end
				end
				s.holeT = if stuck then (s.holeT or 0) + (s.seaT :: number) else 0
				if (s.holeT :: number) >= 2 then
					s.holeT = 0
					from = root.Position
				end
			end
			s.seaT = 0
			if from then
				task.spawn(function()
					UI.fade(true, 0.25)
					if E.get_state() == s then
						Driving.reset(from)
						UI.toast("Back on the road")
					end
					UI.fade(false, 0.35)
				end)
			end
		end

		if s.vyTarget and s.grounded then
			-- on its wheels: the suspension holds the vertical speed too, following the road's climb
			s.lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
			s.lv.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			s.lv.VectorVelocity = Vector3.new(s.vel.X, s.vyTarget, s.vel.Z) * timeK
		else
			s.lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
			s.lv.ForceLimitMode = Enum.ForceLimitMode.Magnitude
			s.lv.PlaneVelocity = Vector2.new(s.vel.X, s.vel.Z) * timeK
		end
		do
			local look = CFrame.Angles(0, s.yaw, 0).LookVector
			local n = s.groundUp
			local nose = (look - n * look:Dot(n)).Unit
			s.ao.CFrame = CFrame.fromMatrix(Vector3.zero, nose:Cross(n).Unit, n, -nose) * CFrame.Angles(s.pitch + hopPitch, 0, s.roll)
		end
		s.lastCommand = s.vel * timeK

		-- gears / rpm (cosmetic)
		local fs = s.vel:Dot(forwardFromYaw(s.yaw))
		local frac = math.clamp(math.abs(fs) / s.topSpeed, 0, 1)
		local function manualName(): string
			return if s.mgear < 0 then "R" elseif s.mgear == 0 then "N" else tostring(s.mgear)
		end
		-- a shift: the drive comes back with a kick
		if s.shiftT > 0 then
			s.shiftT -= dt
			if s.shiftT <= 0 then
				if not s.manual then
					s.agear = s.nextGear
				end
				s.pitchVel += math.rad(16) * throttle
				s.headVel += Vector3.new(0, 0, 1.6 * throttle)
				if throttle > 0.5 then
					buzz(0.15 + 0.15 * throttle, 0.04) -- a little kick on phones
				end
				-- flat out near the limiter: the view punches wider for a moment
				if throttle > 0.8 and s.rpm > 0.8 then
					s.fovPunch += Config.DrivingFeel.ShiftPunchFov
					s.blurPulse = math.max(s.blurPulse, Config.DrivingFeel.ShiftBlur)
				end
				local g = if s.manual then s.mgear else s.agear
				if throttle > 0.8 and g >= 1 and g <= 3 then
					s.chirp = 0.25 -- the tyres chirp as the drive slams back in
				end
			end
		end
		if not s.engineOn then
			s.gear = if s.manual then manualName() else "N"
			s.rpm = if s.cranking > 0 then 0.12 else 0
			s.freeRpm = s.rpm
		else
			local free = s.manual and (s.mgear == 0 or s.clutch)
			s.freeRpm += (0.12 + 0.86 * throttle - s.freeRpm) * math.min(1, dt * 6)
			local target
			if s.manual then
				s.gear = manualName()
			elseif fs < -1 then
				s.gear = "R"
			elseif math.abs(fs) < 1 and throttle == 0 then
				s.gear = if s.electric then "D" else "N"
			else
				s.gear = if s.electric then "D" else tostring(s.agear)
			end
			if free then
				target = s.freeRpm
			elseif fs < -1 or (s.manual and s.mgear < 0) then
				target = math.clamp(0.12 + 0.8 * -fs / Config.mphToSps(math.min(35, s.spec.TopSpeed * 0.33)), 0.12, 1)
			elseif s.electric then
				target = 0.1 + 0.85 * frac -- the motor's speed: no gears, no limiter
			elseif s.launchReady then
				target = 0.12 + (s.launchRev - 0.12) * math.min(1, s.launchT / DF.LaunchBuild) -- launch control: the revs climb, then hold steady
				s.rpm = target
			elseif s.burnout or (s.axle and throttle > 0.6 and fs > -1 and s.axleOut ~= nil and s.axleOut.spin >= Config.DrivingFeel.Axle.SpinRedline) then
				-- (owner, 2026-11-13: "when doing donuts or burnout it redline") the driven tyres spinning free (a burnout,
				-- a donut, a power slide with the tyres lit): the engine runs up to its limiter and bounces off it, heard
				-- and on the dials
				if throttle > 0.6 then
					if s.rpm >= 0.96 then
						s.limitT += dt
						target = 1 - Config.DrivingFeel.Axle.RevBounce * (0.5 + 0.5 * math.sin(s.limitT * math.pi * 2 * 9))
						s.rpm = target
					else
						target = 1.02 -- (on its way up to the limiter)
					end
				else
					target = 0.6 + 0.4 * throttle -- a burnout on part throttle: the revs high, off the limiter
					s.limitT = 0
				end
			elseif s.gear == "N" then
				target = 0.12
			else
				-- during an automatic shift the revs already fall to the next gear
				local g = if s.manual then s.mgear elseif s.shiftT > 0 then s.nextGear else s.agear
				local rev = frac / gearHi(g)
				target = 0.12 + 0.88 * rev
				if rev < 0.35 and throttle > 0 then
					target = math.max(target, 0.2 + 0.25 * throttle) -- pulling away: the clutch slips
				end
				target = math.clamp(target, 0.12, 1.02)
				-- (2026-11-08) on the limiter the revs bounce off it (the cut and the catch), heard and on the dials
				if s.axle and throttle > 0.6 and rev >= 0.985 then
					s.limitT += dt
					target = 1 - Config.DrivingFeel.Axle.RevBounce * (0.5 + 0.5 * math.sin(s.limitT * math.pi * 2 * 9))
					s.rpm = target
				else
					s.limitT = 0
				end
			end
			s.rpm += (target - s.rpm) * math.min(1, dt * s.cls.revRate)
			if not free then
				s.freeRpm = s.rpm
			end
		end

		-- shift sounds (dip in revs, pops on hard upshifts, the downshift blip): the moment the gearbox
		-- takes the new gear, which is when the revs start to move (owner, 2026-11-03: "the downshift sound
		-- doesn't match the actual downshift"; it used to wait for the gear on the dash, after the shift)
		local effGear: number? = if s.electric then nil elseif s.manual then (if s.mgear > 0 then s.mgear else nil) elseif s.shiftT > 0 then s.nextGear else s.agear
		if effGear and s.soundGear and effGear ~= s.soundGear and math.abs(fs) > 2 and s.engineOn then
			local isUp = effGear > s.soundGear
			s.engine:shift(isUp, math.clamp(0.12 + 0.88 * frac / gearHi(effGear), 0.12, 1.02))
			if isUp and throttle > 0.5 and s.popTune then -- (owner, 1 Jan 2027: no pops without an ECU tune)
				exhaustPop(s, if s.popLoud then 1.4 else 1)
			end
			if isUp and throttle > 0.8 and s.flameLevel > 0 then
				flameShot(s, FlameRule.shift(s.flameRule, s.soundGear))
			end
			-- the crackle map also crackles on the way down the gears
			if not isUp and (s.popTune == "crackle" or s.popTune == "antilag") then
				s.pops = math.max(s.pops, 3)
				s.popTimer = 0.04
			end
		end
		s.soundGear = effGear

		local mph = Config.spsToMph(math.abs(fs))
		detectCuts(s, forwardFromYaw(s.yaw), mph)
	end
end
