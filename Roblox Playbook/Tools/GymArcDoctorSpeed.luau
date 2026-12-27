--[[ GymArcDoctorSpeed (GYM ARC, 26 Dec 2026, gym-arc-speed). Client add-on of GymArcDoctor: what a phone has to draw, spot by spot.
  Owner, 26 Dec: "I tested the game with a low end phone and it was laggy like 15 fps only"
  SPEED  triangles and draw calls per spot and script time per frame stay under the limits below, in phone mode at graphics level 2.
  Before Play, in Edit: workspace TestLowEnd = true, TestMobile = true, TestLodTier = 1 and settings().Rendering.QualityLevel =
  Enum.QualityLevel.Level02 (all back afterwards: nil, and the level it had). Then in Play, past the title, from the Client:
    return require(game.ReplicatedStorage.Tools.GymArcDoctorSpeed).Run()                 about 45 s
    return require(game.ReplicatedStorage.Tools.GymArcDoctorSpeed).Run({ off = true })   the repairs switched off: must FAIL
  WALK   (28 Dec, owner: "i see lotss of people walking in 5 fps. with like the high option too") nobody on the screen glides on still
  legs: while a person moves, the legs move too. The camera also turns away and back, as a player does. Any graphics level, no phone mode:
    return require(game.ReplicatedStorage.Tools.GymArcDoctorSpeed).Walk({ seconds = 45 })   { from = Vector3, to = Vector3 } = other camera
  A PC's numbers say nothing about a phone's fps: they only guard against drawing more again. The phone itself: ADMIN > Speed test. ]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local D = {}
-- { name, you stand here, the camera is here, and looks here, thousand triangles, draw calls }  (measured 26 Dec + about 15%)
D.Spots = {
	{ "street", Vector3.new(0, 3.5, 60), Vector3.new(0, 9, 60), Vector3.new(120, 6, 60), 450, 380 },
	{ "window", Vector3.new(0, 3.5, -30), Vector3.new(0, 7.5, -41), Vector3.new(0, 2.5, -24), 600, 690 },
	{ "hall long", Vector3.new(-60, 3.5, -20), Vector3.new(-60, 9, -20), Vector3.new(60, 4, -60), 1400, 720 },
	{ "benches", Vector3.new(-60, 3.5, 0), Vector3.new(-20, 8, -45), Vector3.new(0, 3, -80), 1250, 460 },
}
D.ScriptMs = 5
local SWITCHES = { "PhoneOff_Cull", "PhoneOff_Plates", "PhoneOff_Boards" }

function D.Run(opts: any?): string
	opts = opts or {}
	local player = Players.LocalPlayer
	if player:GetAttribute("PhoneWorld") ~= true then return "FAIL  SPEED  phone mode is not on (PhoneWorldClient is not running; see the top of this file)" end
	if player:GetAttribute("OnMachine") == true then return "FAIL  SPEED  get off the machine first" end
	local camera, character = workspace.CurrentCamera, player.Character
	local back, kind, lines, fails = character:GetPivot(), camera.CameraType, {}, 0
	local function out(ok: boolean, text: string)
		if not ok then fails += 1 end
		table.insert(lines, (if ok then "PASS" else "FAIL") .. "  SPEED  " .. text)
	end
	if opts.off then for _, name in SWITCHES do ReplicatedStorage:SetAttribute(name, true) end end
	local view: CFrame? = nil
	local ok, err = pcall(function()
		camera.CameraType = Enum.CameraType.Scriptable
		local beats = {}
		-- (other scripts turn the camera now and then: that alone read as 500k triangles more)
		RunService:BindToRenderStep("SpeedDoctor", Enum.RenderPriority.Last.Value + 10, function() if view then camera.CFrame = view end end)
		for _, s in D.Spots do
			character:PivotTo(CFrame.new(s[2]))
			view = CFrame.lookAt(s[3], s[4])
			task.wait(6) -- (the map streams in, far things go)
			local tris, draws, n = 0, 0, 60
			for _ = 1, n do
				RunService.Heartbeat:Wait()
				tris += Stats.SceneTriangleCount
				draws += Stats.SceneDrawcallCount
				table.insert(beats, Stats.HeartbeatTime * 1000)
			end
			tris, draws = tris / n / 1000, draws / n
			out(tris > 20 and tris <= s[5] and draws <= s[6], string.format("%s: %dk triangles, %d draw calls | want at most %dk and %d", s[1], tris, draws, s[5], s[6]))
		end
		table.sort(beats)
		local ms = beats[math.ceil(#beats / 2)]
		out(ms <= D.ScriptMs, string.format("scripts and physics: %.1f ms a frame on this PC | want at most %.1f", ms, D.ScriptMs))
	end)
	pcall(function() RunService:UnbindFromRenderStep("SpeedDoctor") end)
	if opts.off then for _, name in SWITCHES do ReplicatedStorage:SetAttribute(name, nil) end end
	camera.CameraType = if kind == Enum.CameraType.Scriptable then Enum.CameraType.Custom else kind
	if character.Parent then character:PivotTo(back) end
	if not ok then out(false, "broke off: " .. tostring(err)) end
	table.insert(lines, string.format("GymArcDoctorSpeed: %d PASS, %d FAIL", #lines - fails, fails))
	return table.concat(lines, "\n")
end

-- WALK: every person drawn within 130 studs and on the screen. Position and legs, frame by frame, only while they really move.
D.WalkSpots = { { Vector3.new(-60, 9, -20), Vector3.new(60, 4, -60) }, { Vector3.new(0, 9, 60), Vector3.new(120, 6, 60) } }
D.StillLegs = 0.2 -- seconds on still legs while moving: more is seen as gliding
D.LegShare = 0.6  -- share of the moving frames in which the legs must have moved
D.PlaceShare = 0.8 -- and the body itself (other players' trainers jumped 15 times a second past 40 studs)
function D.Walk(opts: any?): string
	opts = opts or {}
	local camera, me = workspace.CurrentCamera, Players.LocalPlayer
	local kind, seen, view, away = camera.CameraType, {}, nil, false
	local spots = if opts.from then { { opts.from, opts.to } } else D.WalkSpots
	local seconds = opts.seconds or 45
	local function people()
		local list = {}
		for _, holder in { workspace:FindFirstChild("NPCs"), workspace:FindFirstChild("LocalTrainers") } do
			for _, m in holder:GetChildren() do table.insert(list, m) end
		end
		for _, p in Players:GetPlayers() do if p ~= me and p.Character then table.insert(list, p.Character) end end
		return list
	end
	local list, listAt, frames, t0 = people(), os.clock(), 0, os.clock()
	camera.CameraType = Enum.CameraType.Scriptable
	RunService:BindToRenderStep("WalkDoctor", Enum.RenderPriority.Last.Value + 10, function() if view then camera.CFrame = view end end)
	local ok, err = pcall(function()
		while os.clock() - t0 < seconds do
			local t = os.clock() - t0
			local spot = spots[math.min(#spots, 1 + math.floor(t / seconds * #spots))]
			away = opts.turn ~= false and t % 9 > 6 -- (6 s looking, 3 s away: the way back is where people used to glide)
			view = CFrame.lookAt(spot[1], if away then spot[1] * 2 - spot[2] else spot[2])
			local dt = RunService.PreRender:Wait()
			frames += 1
			if os.clock() - listAt > 1 then list, listAt = people(), os.clock() end
			for _, m in list do
				local root, leg = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChild("LeftUpperLeg")
				local head = m:FindFirstChild("Head")
				if not (root and leg and head) then continue end
				local r = seen[m]
				if not r then r = { name = m.Name, n = 0, legs = 0, moved = 0, gap = 0, worst = 0, far = 0, time = 0, throttled = 0 } seen[m] = r end
				local rel = root.CFrame:ToObjectSpace(leg.CFrame)
				local d = (root.Position - camera.CFrame.Position).Magnitude
				local p, on = camera:WorldToViewportPoint(root.Position)
				local shown = on and p.Z > 0 and d < 130 and leg.LocalTransparencyModifier < 1 and leg.Transparency < 1
				if r.at and shown then
					local step = ((root.Position - r.at) * Vector3.new(1, 0, 1)).Magnitude
					-- (a server walker's place comes in small jumps: moving = more than 2 studs a second over the last fifth of a second)
					r.speed = (r.speed or 0) + (step / math.max(dt, 1e-3) - (r.speed or 0)) * math.min(1, dt * 5)
					if r.speed > 2 and r.speed < 60 then
						local _, turn = (r.rel:Inverse() * rel):ToAxisAngle()
						r.n += 1 r.time += dt r.far += d
						if step > 0.002 then r.moved += 1 end
						if turn > 0.003 then r.legs += 1 r.gap = 0 else r.gap += dt end
						if r.gap > r.worst then r.worst, r.worstAt = r.gap, d end
						local h = m:FindFirstChildOfClass("Humanoid")
						local a = h and h:FindFirstChildOfClass("Animator")
						if a and a.EvaluationThrottled then r.throttled += 1 end
					else r.gap = 0 end
				else r.gap, r.speed = 0, 0 end
				r.at, r.rel = root.Position, rel
			end
		end
	end)
	pcall(function() RunService:UnbindFromRenderStep("WalkDoctor") end)
	camera.CameraType = if kind == Enum.CameraType.Scriptable then Enum.CameraType.Custom else kind
	local rows, bad = {}, 0
	for _, r in seen do if r.n >= 15 then table.insert(rows, r) end end
	table.sort(rows, function(a, b) return a.worst > b.worst end)
	local fps = frames / math.max(os.clock() - t0, 0.01)
	local lines = {}
	for i, r in rows do
		local fine = r.worst <= D.StillLegs and r.legs / r.n >= D.LegShare and r.moved / r.n >= D.PlaceShare
		if not fine then bad += 1 end
		if i <= 14 or not fine then
			table.insert(lines, string.format("%s  WALK  %s: walked %.1f s at %d studs, legs %d and place %d times a second, longest on still legs %.2f s (at %d studs), saved by Roblox %d%%",
				if fine then "PASS" else "FAIL", r.name, r.time, r.far / r.n, r.legs / r.time, r.moved / r.time, r.worst, r.worstAt or 0, 100 * r.throttled / r.n))
		end
	end
	if not ok then bad += 1 table.insert(lines, "FAIL  WALK  broke off: " .. tostring(err)) end
	if #rows == 0 then bad += 1 table.insert(lines, "FAIL  WALK  nobody walked on the screen: nothing was measured") end
	table.insert(lines, string.format("WALK: %d people walked, %d not smooth, game at %d fps | want 0: legs never still over %.1f s, a new place on 8 of 10 frames", #rows, bad, fps, D.StillLegs))
	return table.concat(lines, "\n")
end
return D
