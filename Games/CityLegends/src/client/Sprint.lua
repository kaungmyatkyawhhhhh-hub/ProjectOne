--!strict
--[[
	Sprint (client; owner, 2026-11-26: "make it so that we can sprint and add some fov changing while
	sprinting too and find ways to increase their dopamine"). On foot only, free for everyone.

	  * PC: hold Shift. Gamepad: L3 (toggle).
	  * Phone (27 Dec, as in PUBG Mobile; there was a SPRINT tile): push Roblox's stick to its end and keep going = he runs.
	    Straight up a small lock comes over the stick; slide onto it (it lights up) and let go: he keeps running where the camera
	    looks, until the stick is touched again or he may not run any more (a car, a menu, the stun gun, handcuffs, a hand game).
	    Only the touches are listened to; a render step runs only while the lock is on.
	  * Only while walking on the ground, never in a car, a menu (UI.modalOpen) or a frozen screen
	    (WalkSpeed 0: dealer, workshop).
	  * Walk speed eases from StarterPlayer.CharacterWalkSpeed up to x SPEED_MULT; the FOV widens by
	    FOV_ADD (added on top of whatever the camera has, so it never fights another camera's FOV);
	    a whoosh on start, faster footsteps, soft edge streaks (UI.setSpeedLines), a light head bob
	    (Humanoid.CameraOffset) and a dust puff per stride (not in low-end mode).
	OnFoot.init calls Sprint.init(OnFoot). Studio test hooks: player attribute TestSprint = true holds it on; TestStick = a
	thumb on the stick, pushed that far up (drawing px, 60 = runs, 100 = on the lock), nil = let go.
	Test: tools/round/test_touch.py.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Frame = require(script.Parent:WaitForChild("Frame"))
local PunchData = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("PunchData"))

local Sprint = {}

local SPEED_MULT = 1.6 -- 16 -> 25.6 studs/s
local FOV_ADD = 12 -- 70 -> 82
local RATE_UP = 7 -- per second (eases ~95% of the way in 0.43 s)
local RATE_DOWN = 9 -- (~0.33 s back)
local FOV_RATE_UP = 5 -- (~0.6 s)
local FOV_RATE_DOWN = 6 -- (~0.5 s)
local STEP_SPEED = 1.35 -- footstep sound playback while sprinting
local STRIDE = 0.27 -- seconds between dust puffs
local RUN_AT, RUN_LESS = 52, 40 -- (phone, drawing px from where the thumb came down: PUBG's stick ends at 45. He runs; back this near he walks)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local keyHeld = false -- Shift
local toggled = false -- L3
local pushed = false -- phone: the stick is pushed past its end
local locked = false -- phone: let go on the lock, he runs by himself
local movedOn = false -- walked since it was toggled on (only then does stopping switch it off)
Sprint.k = 0 -- 0 = walking .. 1 = full sprint (eased)
Sprint.shoulder = false -- a work tool in the hands: the camera looks past the shoulder, or his own head hides what he aims at (client/WorkClient)
local side = 0
local fovAdded = 0 -- what we've added to camera.FieldOfView right now
local wasOn = false
local bobT, strideT = 0, 0
local linesOn = false
local dust: ParticleEmitter? = nil
local onFoot: { active: boolean } = { active = false } -- (OnFoot itself, given to init: it requires us)

local function humanoid(): Humanoid?
	local c = player.Character
	return if c then c:FindFirstChildOfClass("Humanoid") else nil
end

local function onGround(h: Humanoid): boolean
	return h.FloorMaterial ~= Enum.Material.Air and h.SeatPart == nil and h.MoveDirection.Magnitude > 0.1
end

-- may sprint right now (on foot, walking, no menu, not frozen by a screen)
local function allowed(h: Humanoid?): boolean
	return h ~= nil
		and onFoot.active
		and not Driving.isDriving()
		and not UI.modalOpen
		and h.Health > 0
		and h.WalkSpeed > 0
		and camera.CameraType == Enum.CameraType.Custom
end

-- (Roblox's running sound is a loop of steps: another pitch about every step, owner 26 Dec)
local STEP = 0.34 -- s
local stepIn, stepPitch = 0, 1
local function footsteps(h: Humanoid, speed: number, dt: number)
	stepIn -= dt * speed
	if stepIn <= 0 then
		stepIn, stepPitch = STEP, SoundPlay.pitch("OwnStep")
	end
	local root = h.Parent and h.Parent:FindFirstChild("HumanoidRootPart")
	local s = root and root:FindFirstChild("Running")
	if s and s:IsA("Sound") then
		s.PlaybackSpeed = speed * stepPitch
	end
end

-- (28 Dec) the same for everybody else near by (Roblox's loop never changes), and for every landing, my own too
local otherIn = 0
local function otherSteps(dt: number)
	otherIn -= dt
	if otherIn > 0 then
		return
	end
	otherIn = STEP
	for _, who in Players:GetPlayers() do
		local root = who.Character and who.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root and (root.Position - camera.CFrame.Position).Magnitude < 150 then
			local run, land = root:FindFirstChild("Running"), root:FindFirstChild("Landing")
			if who ~= player and run and run:IsA("Sound") then
				run.PlaybackSpeed = SoundPlay.pitch("OtherStep")
			end
			if land and land:IsA("Sound") and not land.IsPlaying then
				land.PlaybackSpeed = SoundPlay.pitch("Landing")
			end
		end
	end
end

local function puff(h: Humanoid)
	if LowEnd.on then
		return
	end
	local root = h.Parent and h.Parent:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	if not dust or dust.Parent ~= root then
		local a = Instance.new("Attachment")
		a.Name = "SprintDust"
		a.Position = Vector3.new(0, -2.9, 0.6) -- (at the heels of an R15 / R6 avatar)
		a.Parent = root
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/smoke_main.dds"
		e.Color = ColorSequence.new(Color3.fromRGB(200, 186, 160))
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1) })
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1.6) })
		e.Lifetime = NumberRange.new(0.35, 0.55)
		e.Speed = NumberRange.new(1, 3)
		e.SpreadAngle = Vector2.new(60, 20)
		e.Acceleration = Vector3.new(0, 2, 0)
		e.Rate = 0
		e.LightEmission = 0
		e.Parent = a
		dust = e
	end
	local e = dust :: ParticleEmitter
	e:Emit(2)
end

---------------------------------------------------------------------
-- the phone's stick
---------------------------------------------------------------------
local stick: any = nil -- the touch that walks (true = the test hook's)
local from = Vector2.zero
local onLock = false
local lockSpot, lockUp = Vector2.zero, 100

local function unlock()
	if locked then
		locked = false
		RunService:UnbindFromRenderStep("RunLock")
		UI.runMark(nil)
	end
end
local function thumbDown(input: any, at: Vector2) -- at = px in UI.footPad
	unlock()
	stick, from, pushed, onLock = input, at, false, false
	lockSpot, lockUp = (UI :: any).runSpot(at)
end
local function thumbMoved(at: Vector2)
	local d = (at - from) / Pack.scaleNow()
	local far, up = d.Magnitude, -d.Y
	pushed = far >= (if pushed then RUN_LESS else RUN_AT)
	local ahead = pushed and up > 0 and math.abs(d.X) < up * 0.7
	onLock = ahead and up >= lockUp - 10 -- (its lower half counts)
	UI.runMark(if ahead then lockSpot else nil, onLock)
end
local function thumbUp()
	local keep = onLock and allowed(humanoid()) and player:GetAttribute("Slow") == nil and UI.footPad.Visible
	stick, pushed, onLock = nil, false, false
	if not keep then
		UI.runMark(nil)
		return
	end
	locked = true
	Audio.ui("Tab")
	-- (after Roblox's own controls, which say "stand still" in every frame without a thumb)
	RunService:BindToRenderStep("RunLock", Enum.RenderPriority.Input.Value + 1, function()
		player:Move(Vector3.new(0, 0, -1), true)
	end)
end

-- a new finger: on Roblox's stick (its field: the left 40%, the lower two thirds) and not on a button of ours?
local function touched(input: InputObject)
	local pad = UI.footPad
	if not pad or not pad.Visible or (stick and stick ~= true and stick.UserInputState ~= Enum.UserInputState.End and stick.UserInputState ~= Enum.UserInputState.Cancel) then
		return
	end
	local at = Vector2.new(input.Position.X, input.Position.Y)
	local p, size = at - pad.AbsolutePosition, pad.AbsoluteSize
	if p.X > size.X * 0.4 or p.Y < size.Y / 3 then
		return
	end
	local own = player.PlayerGui:FindFirstChild("TouchGui")
	for _, o in player.PlayerGui:GetGuiObjectsAtPosition(at.X, at.Y) do
		if o:IsA("GuiButton") and not (own and o:IsDescendantOf(own)) then
			return
		end
	end
	thumbDown(input, p)
end

local function step(dt: number)
	local h = humanoid()
	local ok = allowed(h)
	otherSteps(dt)
	local tester = RunService:IsStudio() and player:GetAttribute("TestSprint") == true
	if toggled and h and h.MoveDirection.Magnitude > 0.1 then
		movedOn = true
	elseif toggled and movedOn and h and h.MoveDirection.Magnitude < 0.05 then
		toggled, movedOn = false, false -- (stopping switches it off; L3 while standing waits)
	end
	local slow = player:GetAttribute("Slow") :: number? -- (27 Dec: the stun gun or the handcuffs, server/Guns)
	if locked and (not ok or slow ~= nil or GuiService.MenuIsOpen or not UI.footPad.Visible) then
		unlock()
	end
	local want = ok and h ~= nil and slow == nil and (keyHeld or toggled or pushed or locked or tester) and (onGround(h) or (wasOn and h.FloorMaterial == Enum.Material.Air))
	-- (a jump mid-sprint keeps the speed; a sprint only starts on the ground)
	local target = if want then 1 else 0
	local rate = if target > Sprint.k then RATE_UP else RATE_DOWN
	Sprint.k += (target - Sprint.k) * (1 - math.exp(-dt * rate))
	if math.abs(target - Sprint.k) < 0.002 then
		Sprint.k = target
	end
	local k = Sprint.k
	if want and not wasOn then
		Audio.whoosh(0.22, 2.3)
	end
	if h and ok then
		local base = StarterPlayer.CharacterWalkSpeed
		-- (27 Dec: Punched = somebody's fist pushed him a moment ago, server/Punch)
		h.WalkSpeed = base * (1 + (SPEED_MULT - 1) * k) * (if player:GetAttribute("Punched") then PunchData.SlowTo else 1) * (slow or 1) * ((player:GetAttribute("Push") :: number?) or 1) -- (Push: behind the trolley, server/Trolley)
		footsteps(h, 1 + (STEP_SPEED - 1) * k, dt)
		bobT += dt * (6 + 5 * k)
		side += ((if Sprint.shoulder then 1 else 0) - side) * (1 - math.exp(-dt * 7))
		if side < 0.004 then
			side = 0
		end
		h.CameraOffset = (if k > 0 and onGround(h) then Vector3.new(math.sin(bobT) * 0.05 * k, math.abs(math.sin(bobT)) * 0.12 * k, 0) else Vector3.zero) + Vector3.new(2.6, 0.5, 0) * side
		if want and onGround(h) then
			strideT += dt
			if strideT >= STRIDE then
				strideT = 0
				puff(h)
			end
		end
	elseif h and (wasOn or k > 0) then
		-- (a car / menu / screen took over: drop the boost at once, its own code sets what it needs)
		Sprint.k, k, side = 0, 0, 0
		if h.WalkSpeed > 0 then
			h.WalkSpeed = StarterPlayer.CharacterWalkSpeed
		end
		h.CameraOffset = Vector3.zero
		footsteps(h, 1, 0)
	end
	wasOn = want
	-- FOV: only ever add our part on top (another screen's camera keeps its own FOV)
	-- (a menu that leaves the walking camera alone: ease back; a car or a screen's own camera: forget it)
	local fovTarget = if ok then FOV_ADD * k else 0
	if onFoot.active and not Driving.isDriving() and camera.CameraType == Enum.CameraType.Custom then
		local add = fovAdded + (fovTarget - fovAdded) * (1 - math.exp(-dt * (if fovTarget > fovAdded then FOV_RATE_UP else FOV_RATE_DOWN)))
		if math.abs(add - fovTarget) < 0.01 then
			add = fovTarget
		end
		camera.FieldOfView += add - fovAdded
		fovAdded = add
	else
		fovAdded = 0 -- (forget it: the new camera owner set its own FOV)
	end
	if k > 0 or linesOn then
		UI.setSpeedLines(k * 0.55) -- (one last 0 clears them; in a car Driving draws its own)
		linesOn = k > 0
	end
	UI.setSprintButton(ok, want) -- (the phone's main button is there while he may walk)
end

function Sprint.init(owner: { active: boolean })
	onFoot = owner
	UserInputService.InputBegan:Connect(function(input, processed)
		if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
			keyHeld = true -- (Shift is only a modifier elsewhere on foot: Shift + F doors, Shift + P photo)
		elseif input.KeyCode == Enum.KeyCode.ButtonL3 and not processed then
			toggled, movedOn = not toggled, false
		elseif UI.isTouch and input.UserInputType == Enum.UserInputType.Touch then
			touched(input)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
			keyHeld = false
		elseif stick and input == stick then
			thumbUp()
		end
	end)
	if UI.isTouch then
		UserInputService.InputChanged:Connect(function(input)
			if stick and input == stick then
				thumbMoved(Vector2.new(input.Position.X, input.Position.Y) - UI.footPad.AbsolutePosition)
			end
		end)
		if RunService:IsStudio() then
			player:GetAttributeChangedSignal("TestStick"):Connect(function()
				local up = player:GetAttribute("TestStick")
				local size = UI.footPad.AbsoluteSize
				if type(up) ~= "number" then
					thumbUp()
					return
				elseif not stick then
					thumbDown(true, Vector2.new(size.X * 0.16, size.Y * 0.72))
				end
				thumbMoved(from - Vector2.new(0, up * Pack.scaleNow()))
			end)
		end
	end
	player.CharacterAdded:Connect(function()
		unlock()
		stick, pushed, onLock = nil, false, false
		Sprint.k, fovAdded, wasOn, toggled, movedOn, dust = 0, 0, false, false, false, nil
	end)
	Frame.Connect(step)
end

return Sprint
