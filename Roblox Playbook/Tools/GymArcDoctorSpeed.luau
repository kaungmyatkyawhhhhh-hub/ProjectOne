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
  NEAR   (28 Dec, owner: the choppy people were "Close to me") the camera goes along with walking people at 5, 15 and 30 studs. Per person and
  distance: how often a second place, leg, arm and body mesh change while he walks, and how even his steps are (0% = like glass):
    return require(game.ReplicatedStorage.Tools.GymArcDoctorSpeed).Near({ seconds = 45 })   { walk = { Vector3, Vector3 } } = you walk to and fro
    meanwhile (your trainer walks along); { only = "name" } = that person only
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

-- NEAR: see the top. Limits: a new pose on 9 of 10 frames; steps no more uneven than 20%. Calculated for a walk of 16 studs
-- a second at 60 fps: 15 jumps a second = 100%, the 15 a second eased path of 4 Dec = 35 to 41%, 30 a second eased = 16%, an even glide = 0%.
D.NearStuds = { 5, 15, 30 }
D.NearShare = 0.9
D.NearUneven = 0.2
local BODY = { HumanoidRootPart = true, LowerTorso = true, UpperTorso = true, Head = true }
local function people()
	local list, me = {}, Players.LocalPlayer
	for kind, holder in { ["gym person"] = workspace:FindFirstChild("NPCs"), trainer = workspace:FindFirstChild("LocalTrainers") } do
		for _, m in holder:GetChildren() do if m:IsA("Model") then list[m] = kind end end
	end
	for _, p in Players:GetPlayers() do if p.Character then list[p.Character] = if p == me then "you" else "player" end end
	return list
end
-- a drawn piece that is no body part of its own (a muscle mesh, a shell, a belt): does it come along every frame?
local function worn(m: Model): BasePart?
	for _, o in m:GetDescendants() do
		if o:IsA("MeshPart") and o.Transparency < 1 and not BODY[o.Name] and o.Parent ~= m and o.Name ~= "Handle" then return o end
	end
	return nil
end
function D.Near(opts: any?): string
	opts = opts or {}
	local camera, me = workspace.CurrentCamera, Players.LocalPlayer
	local kind, seconds, rows, view = camera.CameraType, opts.seconds or 45, {}, nil
	local state, list, listAt, frames, t0 = {}, people(), os.clock(), 0, os.clock()
	local done, target, targetAt = false, nil, 0
	if opts.walk then
		task.spawn(function()
			local i = 0
			while not done do
				local h = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
				local r = h and h.RootPart
				if not r then break end
				local to = opts.walk[i % #opts.walk + 1]
				h:MoveTo(to)
				task.wait(0.1)
				if ((r.Position - to) * Vector3.new(1, 0, 1)).Magnitude < 3 then i += 1 end
			end
		end)
	end
	camera.CameraType = Enum.CameraType.Scriptable
	RunService:BindToRenderStep("NearDoctor", Enum.RenderPriority.Last.Value + 10, function() if view then camera.CFrame = view end end)
	local ok, err = pcall(function()
		while os.clock() - t0 < seconds do
			local dt = RunService.PreRender:Wait()
			frames += 1
			local now = os.clock()
			local want = D.NearStuds[math.min(#D.NearStuds, 1 + math.floor((now - t0) / seconds * #D.NearStuds))]
			if now - listAt > 1 then list, listAt = people(), now end
			for m, what in list do
				local root, leg, arm, torso = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChild("LeftUpperLeg"), m:FindFirstChild("LeftUpperArm"), m:FindFirstChild("UpperTorso")
				if not (root and leg and arm and torso) then continue end
				local st = state[m]
				if not st then st = { fast = 0, worn = worn(m) } state[m] = st end
				-- (his own place is read off the upper body: that is what you see)
				local at = root.Position
				local legNow, armNow = root.CFrame:ToObjectSpace(leg.CFrame), root.CFrame:ToObjectSpace(arm.CFrame)
				local cover = st.worn and st.worn.Parent and st.worn.CFrame or nil
				if st.at and dt > 0 then
					local speed = ((at - st.at) * Vector3.new(1, 0, 1)).Magnitude / dt
					st.fast += (speed - st.fast) * math.min(1, dt * 5)
					st.walks = if st.fast > 3 and st.fast < 60 then (st.walks or 0) + dt else 0
					local d = (at - camera.CFrame.Position).Magnitude
					local p, on = camera:WorldToViewportPoint(at)
					if st.walks > 0.4 and on and p.Z > 0 and d < 40 and torso.LocalTransparencyModifier < 1 then
						local zone = if d < 9 then 5 elseif d < 22 then 15 else 30
						local key = m.Name .. "|" .. zone
						local r = rows[key]
						if not r then r = { name = m.Name, what = what, zone = zone, n = 0, time = 0, place = 0, leg = 0, arm = 0, cover = 0, covers = 0, saved = 0, steps = {} } rows[key] = r end
						r.n += 1 r.time += dt
						if speed * dt > 0.002 then r.place += 1 end
						local _, a = (st.leg:Inverse() * legNow):ToAxisAngle()
						local _, b = (st.arm:Inverse() * armNow):ToAxisAngle()
						if a > 0.002 then r.leg += 1 end
						if b > 0.002 then r.arm += 1 end
						if cover and st.cover then r.covers += 1 if cover ~= st.cover then r.cover += 1 end end
						-- (against his own mean of the last fifth of a second, so speeding up isn't stuttering)
						table.insert(r.steps, math.abs(speed - st.fast) / math.max(st.fast, 1))
						local h = m:FindFirstChildOfClass("Humanoid") or m:FindFirstChildOfClass("AnimationController")
						local an = h and h:FindFirstChildOfClass("Animator")
						if an and an.EvaluationThrottled then r.saved += 1 end
					end
				end
				st.at, st.leg, st.arm, st.cover = at, legNow, armNow, cover
			end
			-- whom to go along with: somebody who walks now, for up to 5 s, never you
			local cur = target and state[target]
			if not cur or not target.Parent or (cur.walks or 0) <= 0 or now - targetAt > 5 then
				local best, bestAt = nil, math.huge
				for m, what in list do
					local st = state[m]
					if what ~= "you" and st and (st.walks or 0) > 0 and (not opts.only or m.Name == opts.only) and m ~= target then
						if (st.last or 0) < bestAt then best, bestAt = m, st.last or 0 end
					end
				end
				if best then target, targetAt = best, now state[best].last = now end
			end
			if target and target.Parent then
				local r = target:FindFirstChild("HumanoidRootPart")
				if r then
					local eye = r.Position + Vector3.new(0.75, 0.3, 0.6).Unit * want
					view = CFrame.lookAt(eye, r.Position)
				end
			end
		end
	end)
	done = true
	pcall(function() RunService:UnbindFromRenderStep("NearDoctor") end)
	camera.CameraType = if kind == Enum.CameraType.Scriptable then Enum.CameraType.Custom else kind
	local fps, sorted, bad, lines, zones = frames / math.max(os.clock() - t0, 0.01), {}, 0, {}, {}
	for _, r in rows do if r.n >= 30 then table.insert(sorted, r) end end
	table.sort(sorted, function(a, b) return if a.zone ~= b.zone then a.zone < b.zone else a.name < b.name end)
	for _, r in sorted do
		table.sort(r.steps)
		local uneven = r.steps[math.ceil(#r.steps / 2)]
		local hz = 1 / r.time
		local fine = r.leg / r.n >= D.NearShare and r.arm / r.n >= D.NearShare and r.place / r.n >= D.NearShare
			and (r.covers == 0 or r.cover / r.covers >= D.NearShare) and uneven <= D.NearUneven
		if not fine then bad += 1 end
		zones[r.zone] = true
		table.insert(lines, string.format("%s  NEAR  %d studs, %s %s: %.1f s, picture %d, place %d, leg %d, arm %d, worn piece %s a second, steps uneven %d%%, saved by Roblox %d%%",
			if fine then "PASS" else "FAIL", r.zone, r.what, r.name, r.time, r.n * hz, r.place * hz, r.leg * hz, r.arm * hz,
			if r.covers > 0 then tostring(math.floor(r.cover * hz + 0.5)) else "none", 100 * uneven, 100 * r.saved / r.n))
	end
	if not ok then bad += 1 table.insert(lines, "FAIL  NEAR  broke off: " .. tostring(err)) end
	for _, z in D.NearStuds do if not zones[z] then bad += 1 table.insert(lines, "FAIL  NEAR  nobody walked at " .. z .. " studs: not measured") end end
	table.insert(lines, string.format("NEAR: %d rows, %d FAIL, game at %d fps | want a new pose on 9 of 10 frames and steps at most %d%% uneven", #sorted, bad, fps, D.NearUneven * 100))
	return table.concat(lines, "\n")
end
return D
