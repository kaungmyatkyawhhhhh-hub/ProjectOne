-- HeavyLift (ReplicatedStorage.Shared.VFX.HeavyLift), 23 Dec 2026, worker lifting. Owner: "we need to be better than them, not
-- match the level". A NEW RECORD is one lift that looks insanely heavy, ~3 s (build sheet: vault Progress/2026-12-23 Beat
-- Power Lifters, section 2):
--   1 GRIND    the bar really bends, the plates rattle, the arms shake, the camera creeps in, music and gym go quiet
--   2 LOCKOUT  boom, the floor cracks, a dust ring, the trained muscles swell, the bar whips back
--   3 PEOPLE   the nearest regulars turn to watch the grind and cheer the lockout; players near you see the lift too
--   4 WORDS    the weight + NEW RECORD, the rest of the HUD (not the lift buttons) steps aside
-- OFF unless ReplicatedStorage attribute HeavyLift = true (Studio: workspace TestHeavyLift = true); then a record plays as before.
-- The camera part has its own switch, HeavyLiftCamera = false (owner, 10 Dec: camera moves made the game dizzy). Taps: after 1 s
-- each tap PUSHES the bar, two of them finish the grind; a tap after the lockout goes straight to the next rep. The server has
-- paid before any of this starts, nothing here touches money. Reduce Motion: no shake, no camera, no hop. Low graphics:
-- fewer bar pieces and particles, two people. At most one full moment every GAP s, else the small record effect plays.
-- Studio test hook: workspace TestHeavyBand = 1..4.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Loadline = require(Shared.UI.Loadline)
local Audio = require(Shared.Audio)
local UIBus = require(Shared.UI.UIBus)
local Muscles = require(Shared.Config.Muscles)
local LiftMotion = require(Shared.LiftMotion)
local LowEnd = require(Shared.LowEnd)
local LiftIron = require(script.Parent.LiftIron)
local LiftFX = require(script.Parent.LiftFX)
local LiftMoment = require(script.Parent.LiftMoment)

local player = Players.LocalPlayer
local HeavyLift = { AttemptAt = -math.huge } -- AttemptAt = the last PR ATTEMPT that locked out (PRAttempt sets it)

local GAP = 45            -- s between two full moments (yours; also per other lifter)
local PUSH_FROM = 1       -- s into the lift before a tap pushes
local PAUSE, DRIVE, BURST = 0.12, 0.34, 0.24
local GRIND = { 0.95, 1.05, 1.15, 1.3 } -- by band
local TOP, DOWN = 0.85, 0.45 -- the hold at lockout; a curl's / deadlift's way back down
local CREEP = 0.11        -- the camera comes this share of its distance closer
local WATCH, SEE = 45, 60 -- studs: who turns to look; how near another lifter must be to be shown

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local function smooth(x: number): number x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local function out2(x: number): number x = math.clamp(x, 0, 1) return 1 - (1 - x) ^ 2 end

function HeavyLift.On(): boolean
	if ReplicatedStorage:GetAttribute("HeavyLift") == true then return true end
	return RunService:IsStudio() and workspace:GetAttribute("TestHeavyLift") == true
end
local function cameraOn(): boolean return ReplicatedStorage:GetAttribute("HeavyLiftCamera") ~= false and not Loadline.Reduced() end
local function bandOf(frac: number): number
	local test = RunService:IsStudio() and workspace:GetAttribute("TestHeavyBand")
	return if type(test) == "number" then math.clamp(math.floor(test), 1, 4) else LiftMoment.Band(frac)
end

------------------------------------------------------------------------
-- The rep itself: MachineClient's repDepth hands a heavy rep over to Depth. `up` = how far up the weight is (0 bottom, 1 locked out)
------------------------------------------------------------------------
-- h = { t0, y0 = up at the start, stick, down, drive0 = when the drive starts, t2 = grind starts, t3 = the bar breaks free, grind, shown }
local function plan(state, depth: number, phase: string, band: number, now: number)
	local up = if state.contract then depth else 1 - depth
	local lowering = not state.contract and phase == "lower"
	if state.contract and phase ~= "lower" and phase ~= "brace" then return nil end -- (a curl already on its way down)
	local stick = math.max(LiftMotion.StickingPoint[state.pose] or 0.42, if lowering then 0 else up)
	if stick > 0.8 then return nil end -- (too late in the rep to fight it: only the lockout plays)
	local down = if lowering then 0.18 + 0.34 * up else 0
	local drive0 = down + (if lowering then PAUSE else 0)
	local t2 = drive0 + DRIVE
	return { t0 = now, y0 = up, stick = stick, down = down, drive0 = drive0, t2 = t2, grind = GRIND[band], t3 = t2 + GRIND[band], hold = TOP }
end
local function lockT(h): number return h.t3 + BURST end
local function endT(h, state): number return lockT(h) + h.hold + (if state.contract then DOWN else 0) end

local CREST = 0.12 -- how far the bar creeps up during the grind
function HeavyLift.Depth(state, now: number)
	local h, fx = state.heavy, state.fx or {}
	state.fx = fx
	fx.head, fx.chest, fx.strain, fx.brace = 0, 0, 0, nil
	local t = now - h.t0
	local up, phase, u
	if t < h.drive0 then
		u = if h.down > 0 then t / h.down else 1
		up, phase = h.y0 * (1 - smooth(u)), "lower"
		fx.chest, fx.strain = 4, 0.25
	elseif t < h.t2 then
		u = (t - h.drive0) / DRIVE
		local from = if h.down > 0 then 0 else h.y0
		up, phase = from + (h.stick - from) * out2(u), "drive"
		fx.head, fx.strain = 9 * u, 0.4 + 0.5 * u
	elseif t < h.t3 then
		local k = math.clamp(1 - (h.t3 - t) / h.grind, 0, 1)
		u, phase = k, "drive"
		local slip = 0.055 * math.sin(math.pi * math.clamp((k - 0.42) / 0.3, 0, 1)) -- (it nearly gets away: down a little, then won back)
		up = h.stick + CREST * smooth(k) - slip
		fx.head, fx.chest, fx.strain = 14, 5, 1.35
	elseif t < lockT(h) then
		u = (t - h.t3) / BURST
		local from = h.shown or h.stick
		up, phase = from + (1 - from) * smooth(u) ^ 0.8, "drive"
		fx.head, fx.chest, fx.strain = 14, 7, 1 - u
	elseif t < lockT(h) + h.hold then
		u = (t - lockT(h)) / h.hold
		up, phase = 1, "hold"
		fx.head, fx.chest = 8 * (1 - u), 9 * (1 - u)
	elseif state.contract and t < endT(h, state) then
		u = (t - lockT(h) - h.hold) / DOWN
		up, phase = 1 - smooth(u), "press"
	else
		up, phase, u = if state.contract then 0 else 1, "done", 1
	end
	if t >= h.t2 and t < h.t3 then -- (a push moves the clock on: the bar follows fast, it never jumps)
		local prev = h.shown or up
		local dt = math.clamp(now - (h.at or now), 0, 0.1)
		up = prev + (up - prev) * (1 - math.exp(-14 * dt))
		h.shown = up
	end
	h.at = now
	if phase == "drive" then phase = if state.contract then "lower" else "press" end
	fx.phase = phase
	return if state.contract then up else 1 - up, phase, u, fx
end

-- A tap while a heavy rep runs. Returns the rep's new end (os.clock), nil = the tap only queued the next rep.
function HeavyLift.Push(state, now: number): number?
	local h = state.heavy
	local t = now - h.t0
	if t < PUSH_FROM then return nil end
	if t < h.t3 then
		h.t3 = math.max(t, h.t2, h.t3 - 0.55 * h.grind)
	elseif t > lockT(h) + 0.3 then
		h.hold = math.min(h.hold, t - lockT(h))
	else
		h.hold = math.min(h.hold, 0.32)
	end
	return h.t0 + endT(h, state)
end

------------------------------------------------------------------------
-- People: the nearest regulars turn, watch, cheer. Only their joints on this screen (Root turns the whole body), after the
-- Animator like PoseController; nobody is moved. The server's GymGoerService.Hold keeps the walkers still meanwhile.
------------------------------------------------------------------------
local function rotate(joint, cf: CFrame): CFrame
	local q = joint.C0.Rotation
	return q:Inverse() * cf * q
end
local function busyNpcs()
	local busy = {}
	for _, m in ipairs(CollectionService:GetTagged("Machine")) do
		local o = m:FindFirstChild("Occupant")
		if o and o:IsA("ObjectValue") and o.Value then busy[o.Value] = true end
	end
	return busy
end
local function crowdFor(position: Vector3, most: number)
	local folder = workspace:FindFirstChild("NPCs")
	local list, busy = {}, busyNpcs()
	for _, npc in ipairs(folder and folder:GetChildren() or {}) do
		local root = npc:IsA("Model") and npc:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") and not busy[npc] and (npc:GetAttribute("Pose") or "") == ""
			and (CollectionService:HasTag(npc, "GymNpc") or CollectionService:HasTag(npc, "Legend")) then
			local d = root.Position - position
			if math.abs(d.Y) < 8 and d.Magnitude < WATCH then table.insert(list, { npc = npc, root = root, d = d.Magnitude }) end
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	local out = {}
	for i = 1, math.min(most, #list) do
		local e = list[i]
		e.joints = {}
		for _, j in ipairs(e.npc:GetDescendants()) do
			if j:IsA("Motor6D") or j:IsA("AnimationConstraint") then e.joints[j.Name] = j end
		end
		e.last, e.w, e.arms, e.phase, e.both = e.root.Position, 0, 0, math.random() * 6, i % 2 == 1
		table.insert(out, e)
	end
	return out
end
local function poseCrowd(run, dt: number)
	local now = os.clock()
	local calm = run.calm
	for _, e in ipairs(run.crowd) do
		if not e.root.Parent then continue end
		local moved = (e.root.Position - e.last).Magnitude > 1.2 * dt -- (walking: leave the legs alone)
		e.last = e.root.Position
		local watch = not run.over and not moved
		e.w += math.clamp((if watch then 1 else 0) - e.w, -dt / 0.4, dt / 0.35)
		e.arms += math.clamp((if watch and run.lockedAt and now - run.lockedAt > 0.05 + e.phase * 0.03 then 1 else 0) - e.arms, -dt / 0.35, dt / 0.2)
		if e.w <= 0 then continue end
		local function put(name, cf, w)
			local j = e.joints[name]
			if j then j.Transform = j.Transform:Lerp(rotate(j, cf), smooth(w)) end
		end
		local to = e.root.CFrame:VectorToObjectSpace(run.at - e.root.Position)
		local yaw = if math.abs(to.X) + math.abs(to.Z) > 0.1 then math.atan2(-to.X, -to.Z) else 0
		local rootJoint = e.joints.Root
		if rootJoint then
			local hop = if calm then 0 else 0.28 * math.abs(math.sin(now * 7 + e.phase)) * e.arms
			rootJoint.Transform = CFrame.new(0, hop, 0) * rotate(rootJoint, CFrame.Angles(0, yaw * smooth(e.w), 0))
		end
		if e.arms > 0 then
			local pump = if calm then 0 else 14 * math.sin(now * 9 + e.phase)
			local r = math.rad
			put("RightShoulder", CFrame.Angles(0, 0, r(142 + pump)), e.arms)
			put("RightElbow", CFrame.Angles(0, 0, r(28 - pump)), e.arms)
			if e.both then
				put("LeftShoulder", CFrame.Angles(0, 0, r(-142 - pump)), e.arms)
				put("LeftElbow", CFrame.Angles(0, 0, r(-28 + pump)), e.arms)
			end
		end
	end
end

------------------------------------------------------------------------
-- The lockout's own pieces
------------------------------------------------------------------------
local function dustRing(ground: Vector3, scale: number, count: number)
	local a = Instance.new("Attachment")
	a.Parent = workspace.Terrain
	a.WorldCFrame = CFrame.new(ground + Vector3.new(0, 0.25, 0))
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Rate, e.Drag, e.LightInfluence = SMOKE, 0, 4, 0.6
	e.Color = ColorSequence.new(Loadline.Colors.Chalk)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8 * scale), NumberSequenceKeypoint.new(1, 3 * scale) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.5, 0.72), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime, e.Speed = NumberRange.new(0.7, 1.2), NumberRange.new(13 * scale, 18 * scale)
	e.SpreadAngle, e.EmissionDirection = Vector2.new(180, 4), Enum.NormalId.Front -- (flat: a ring along the floor)
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-50, 50)
	e.Parent = a
	e:Emit(count)
	Debris:AddItem(a, 1.6)
end

-- the trained parts swell once and settle. A size someone else writes meanwhile (a growth, a new body) wins: we let go
local function swell(character, machine, calm: boolean)
	local parts = {}
	for index, entry in ipairs(machine and machine.muscles or {}) do
		local body = Muscles.Body[entry.id]
		for _, name in ipairs(body and body.pump or {}) do
			local p = character:FindFirstChild(name)
			if p and p:IsA("BasePart") and not parts[p] then parts[p] = { base = p.Size, wrote = p.Size, k = if index == 1 then 1 else 0.55 } end
		end
	end
	if next(parts) == nil then return end
	local t0 = os.clock()
	local conn
	conn = RunService.Heartbeat:Connect(function()
		local t = os.clock() - t0
		local a = if t < 0.1 then t / 0.1 else math.clamp(1 - (t - 0.35) / 0.9, 0, 1)
		if not calm and t < 0.6 then a *= 1 + 0.25 * math.exp(-6 * t) * math.sin(t * 28) end
		local left = false
		for p, s in pairs(parts) do
			if not p.Parent or (p.Size - s.wrote).Magnitude > 0.004 then parts[p] = nil continue end
			local g = 0.13 * a * s.k
			p.Size = if t >= 1.25 then s.base else s.base * Vector3.new(1 + g, 1 + g * 0.2, 1 + g)
			s.wrote = p.Size
			left = true
		end
		if not left or t >= 1.25 then conn:Disconnect() end
	end)
end

-- the weight and NEW RECORD, high on the screen (never over the face); everything but the lift controls steps aside
local KEEP = { LoadingScreen = true, Tutorial = true, TouchGui = true, HeavyLift = true, GrowthTransform = true, FlexMoment = true, Chat = true }
local function words(run)
	local pg = player:FindFirstChildOfClass("PlayerGui")
	if not pg then return end
	local hidden = {}
	if not UIBus.TutorialRunning() and player:GetAttribute("WindowOpen") ~= true then
		for _, g in ipairs(pg:GetChildren()) do
			if g:IsA("ScreenGui") and g.Enabled and not KEEP[g.Name] and g ~= run.hudGui then
				g.Enabled = false
				table.insert(hidden, g)
			end
		end
	end
	run.unhide = function()
		run.unhide = nil
		for _, g in ipairs(hidden) do if g.Parent then g.Enabled = true end end
	end
	local viewY = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.Y or 720
	local size = math.clamp(viewY * (0.13 + 0.01 * run.band), 46, 150)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.DisplayOrder, gui.IgnoreGuiInset, gui.ResetOnSpawn = "HeavyLift", 70, true, false
	local holder = Instance.new("CanvasGroup")
	holder.AnchorPoint, holder.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0.07, 0)
	holder.Size, holder.BackgroundTransparency = UDim2.new(1, 0, 0, size * 1.75), 1
	local scale = Instance.new("UIScale")
	scale.Parent = holder
	local function line(text: string, y: number, px: number, color: Color3, stroke: number)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency, l.Position, l.Size = 1, UDim2.fromOffset(0, y), UDim2.new(1, 0, 0, px * 1.1)
		l.FontFace, l.TextSize, l.Text, l.TextColor3 = Loadline.Fonts.Title, math.min(px, 100), text, color
		local s = Instance.new("UIStroke")
		s.Color, s.Thickness, s.Transparency = Color3.fromRGB(12, 13, 16), stroke, 0.1
		s.Parent = l
		if px > 100 then -- (TextSize stops at 100)
			local k = Instance.new("UIScale")
			k.Scale = px / 100
			l.AnchorPoint, l.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, y)
			l.Size = UDim2.new(1 / k.Scale, 0, 0, 110)
			k.Parent = l
		end
		l.Parent = holder
		return l
	end
	line(string.upper(run.weight), 0, size, Color3.new(1, 1, 1), math.max(3, size / 22))
	line("NEW RECORD", size * 1.08, size * 0.42, Loadline.PlateColor(run.band + 1):Lerp(Color3.new(1, 1, 1), 0.25), math.max(2, size / 34))
	holder.Parent, gui.Parent = gui, pg
	if not run.calm then
		scale.Scale = 1.7
		TweenService:Create(scale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end
	local hold = 1.7 + 0.12 * run.band
	task.delay(hold, function()
		TweenService:Create(holder, TweenInfo.new(0.3), { GroupTransparency = 1 }):Play()
		task.wait(0.32)
		gui:Destroy()
		if run.unhide then run.unhide() end
	end)
end

local function strainSound(id: number, volume: number, pitch: number, length: number)
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.PlaybackSpeed = "rbxassetid://" .. id, volume, pitch
	s.SoundGroup = Audio.Group("AlterFX") -- (the duck below quiets Gameplay, Music and Ambience: these must be heard)
	s.Parent = game:GetService("SoundService")
	s:Play()
	Debris:AddItem(s, length)
	return s
end
local CREAK, BREATH, RATTLE = 9113969124, 9113585730, 9113757391

------------------------------------------------------------------------
-- One running moment per lifter
------------------------------------------------------------------------
local runs = {}
local conns = {}
local seen = setmetatable({}, { __mode = "k" }) -- [character] = when its last full moment started
local function rootOf(character) return character and character:FindFirstChild("HumanoidRootPart") end

local function lockout(run, now: number)
	run.lockedAt = now
	local character, band, calm, low = run.character, run.band, run.calm, run.low
	local root = rootOf(character)
	if not root then return end
	local size = 0.92 + 0.14 * band
	local ground = LiftFX.Quake(character, size, run.mine and not calm and not low)
	if ground then dustRing(ground, size, if low then 10 elseif calm then 14 else 20 + 4 * band) end
	swell(character, run.machine, calm)
	local MuscleRig = require(Shared.MuscleRig)
	pcall(MuscleRig.Flash, character, nil, true)
	if run.mine then
		Audio.Duck(1, 0.5)
		Audio.PlayUI("HofBoom", { volume = 0.9 + 0.1 * band })
		task.delay(0.22, function() Audio.Play2D("PersonalRecord") end)
		LiftMoment.PR(character, run.frac, run.model)
		if run.weight then words(run) end
	else
		Audio.PlayAt("BigRep", root)
		LiftIron.Record(run.model, character, band)
	end
	if run.crowd[1] then
		task.delay(0.12, function() if run.crowd[1].root.Parent then Audio.PlayAt("CourtCheer", run.crowd[1].root, { volume = 0.8 + 0.1 * band }) end end)
	end
end

local function finish(run)
	if run.over then return end
	run.over = os.clock()
	LiftIron.Bend(run.model, nil)
	for _, s in ipairs(run.sounds) do if s.Parent then TweenService:Create(s, TweenInfo.new(0.12), { Volume = 0 }):Play() end end
	if run.mine and not run.lockedAt then Audio.Duck(1, 0.3) end
end

-- how hard the bar is being fought right now, 0..1
local function effort(run, now: number): number
	if run.struggle then return run.struggle end
	local h = run.state and run.state.heavy
	if not h then return 0 end
	local t = now - h.t0
	if t < h.drive0 then return 0.45 * smooth(t / math.max(h.drive0, 0.01)) end
	if t < h.t3 then return 0.45 + 0.55 * smooth((t - h.drive0) / (DRIVE + 0.35)) end
	return 1 - 0.55 * smooth((t - h.t3) / BURST)
end

local function step(dt: number)
	local now = os.clock()
	for key, run in pairs(runs) do
		local root = rootOf(run.character)
		if not run.model.Parent or not root or (run.alive and not run.lockedAt and not run.alive()) then
			finish(run)
			if run.unhide and not run.lockedAt then run.unhide() end
			if not root or not run.model.Parent then runs[key] = nil continue end
		end
		if not run.over then
			if not run.lockedAt then
				local h = run.state and run.state.heavy
				local ready = if h then now - h.t0 >= lockT(h) elseif run.state then run.state.lockedOut == true else false
				if ready then lockout(run, now) end
			end
			-- the bend: loads up through the grind, springs back (and once past straight) at the lockout
			local sagFull = 0.15 + 0.045 * run.band
			local sag, shake
			if run.lockedAt then
				local t = now - run.lockedAt
				sag = if run.calm then 0 else sagFull * 0.5 * math.exp(-5 * t) * math.cos(t * 30)
				shake = 0
				if t > 0.9 then finish(run) end
			else
				run.effort = (run.effort or 0) + (effort(run, now) - (run.effort or 0)) * (1 - math.exp(-12 * dt))
				sag, shake = sagFull * run.effort, if run.calm then 0 else run.effort
			end
			if not run.over then LiftIron.Bend(run.model, sag, shake, run.low) end
			if run.mine and not run.lockedAt and run.effort and run.effort > 0.4 and now >= run.nextNoise then
				run.nextNoise = now + 0.5 + math.random() * 0.2
				run.noise = (run.noise or 0) + 1
				table.insert(run.sounds, strainSound(CREAK, 0.55, 0.72 + 0.05 * run.noise, 1.4))
				table.insert(run.sounds, strainSound(RATTLE, 0.35, 0.9, 0.9))
				if run.noise % 2 == 1 then table.insert(run.sounds, strainSound(BREATH, 1.6, 0.85, 1.4)) end
			end
		end
		local lastWatch = if run.lockedAt then run.lockedAt + 2.6 else math.huge
		if run.over and now - math.max(run.over, if run.lockedAt then lastWatch else 0) > 0.6 then runs[key] = nil end
	end
	if next(runs) == nil then
		for _, c in ipairs(conns) do c:Disconnect() end
		table.clear(conns)
		RunService:UnbindFromRenderStep("HeavyLiftCamera")
	end
end

-- after the camera scripts, on top of what they wrote this frame: nothing to put back, and it stops the moment the run does
local function camera()
	local cam = workspace.CurrentCamera
	if not cam or cam.CameraType == Enum.CameraType.Scriptable or not cameraOn() then return end
	for _, run in pairs(runs) do
		if run.mine then
			local now = os.clock()
			local amount
			if run.lockedAt then
				local t = now - run.lockedAt
				amount = CREEP * (1 - smooth(t / 0.45))
				if t < 0.22 then cam.CFrame *= CFrame.new(0, -0.16 * (1 - t / 0.22) ^ 2 * math.cos(t * 50), 0) end -- (one small thump)
			else
				amount = CREEP * smooth((run.effort or 0))
			end
			local root = rootOf(run.character)
			if root and amount > 0.001 then
				local d = (cam.CFrame.Position - root.Position).Magnitude
				if d > 5 then cam.CFrame *= CFrame.new(0, 0, -d * amount) end
			end
		end
	end
end

local function start(run)
	run.calm, run.low = Loadline.Reduced(), LowEnd.IsLowEnd()
	run.sounds, run.nextNoise = {}, 0
	run.at = rootOf(run.character).Position
	run.crowd = crowdFor(run.at, if run.low then 2 else 4)
	local old = runs[run.character]
	if old then finish(old) if old.unhide then old.unhide() end end
	runs[run.character] = run
	if #conns == 0 then
		table.insert(conns, RunService.RenderStepped:Connect(step))
		table.insert(conns, RunService.PreSimulation:Connect(function(dt)
			for _, r in pairs(runs) do
				-- (the watchers go back to what they did 2.6 s after the lockout)
				if r.crowd[1] then
					local over = r.over
					r.over = if r.lockedAt then os.clock() - r.lockedAt > 2.6 else r.over
					poseCrowd(r, dt)
					r.over = over
				end
			end
		end))
		RunService:BindToRenderStep("HeavyLiftCamera", Enum.RenderPriority.Camera.Value + 2, camera)
	end
	return run
end

-- YOUR record (MachineClient.showPersonalRecord). ctx = { session, state = the rep on screen or nil, same = that rep is the
-- record's own, depth, phase, frac, weight = "315 lb", hudGui, alive() }. false = not now, play the small record effect instead.
function HeavyLift.Record(ctx): boolean
	if not HeavyLift.On() then return false end
	local character, now = player.Character, os.clock()
	if not rootOf(character) or now - (seen[character] or -math.huge) < GAP then return false end
	local state = ctx.state
	if state and (state.maxOut or state.setup or state.rack or state.failed or state.family == "None") then return false end
	seen[character] = now
	local band = bandOf(ctx.frac)
	local run = { mine = true, character = character, model = ctx.session.model, machine = ctx.session.machine, frac = ctx.frac, band = band,
		weight = tostring(ctx.weight), hudGui = ctx.hudGui }
	local fresh = now - HeavyLift.AttemptAt > 6 -- (a PR ATTEMPT was the grind already: its rep only locks out)
	if ctx.same and state and not state.lockedOut then
		run.state, run.alive = state, ctx.alive
		if fresh then state.heavy = plan(state, ctx.depth, ctx.phase, band, now) end
	else
		run.state = { lockedOut = true } -- (the answer came after the lockout: the boom now)
	end
	local h = state and state.heavy
	if ctx.same and h then
		ctx.session.repEnd = now + endT(h, state)
		pcall(function() require(Shared.UI.ActiveRep).Stop() end) -- (its mark belongs to the normal rep's timing)
		Audio.Duck(0.22, 0.25)
	end
	UIBus.OwnMomentUntil = math.max(UIBus.OwnMomentUntil or 0, now + (if h then lockT(h) else 0.5) + 2.4) -- (cards and toasts wait)
	start(run)
	return true
end

-- SOMEONE ELSE's record rep, right after MachineClient started it on this screen (the machine's RecordRep attribute)
function HeavyLift.Other(model, character, machine, state, frac: number)
	if not HeavyLift.On() or not state or state.failed or state.family == "None" then return end
	local root, cam, now = rootOf(character), workspace.CurrentCamera, os.clock()
	if not root or not cam or (cam.CFrame.Position - root.Position).Magnitude > SEE or now - (seen[character] or -math.huge) < GAP then return end
	for _, r in pairs(runs) do if not r.over then return end end -- (one at a time; yours always wins)
	seen[character] = now
	local band = bandOf(frac)
	state.heavy = plan(state, if state.contract then 0 else 0.02, "lower", band, now)
	start({ mine = false, character = character, model = model, machine = machine, frac = frac, band = band, state = state })
end

-- the PR ATTEMPT's own struggle bends and rattles the bar too (PRAttempt): amount 0..1, nil = over
function HeavyLift.Struggle(model, amount: number?)
	if not HeavyLift.On() then return end
	if not amount then LiftIron.Bend(model, nil) return end
	LiftIron.Bend(model, 0.24 * amount, if Loadline.Reduced() then 0 else amount, LowEnd.IsLowEnd())
end

return HeavyLift
