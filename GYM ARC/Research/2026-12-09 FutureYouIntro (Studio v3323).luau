-- FutureYouIntro (9 Dec 2026, owner: "Yes, build it"; idea from the Winter Arc playtest's dream intro, never its look):
-- a new player's very first seconds show THEM at the max build, in our best gym under spotlights, a crowd round the
-- platform. TAP TO LIFT: the huge bar goes from the back to overhead, the CRITICAL lockout VFX, the crowd cheers, NEW
-- RECORD. "THIS IS YOU... IN A FEW HOURS." Then a snap cut to black and Benny's intro opens on the skinny you at the
-- Starter Gym (its vision shot is left out after this: UIBus.FutureYouShown).
--  * Once per save: Story "Benny:future" (a save that already saw "Benny:intro" never sees it).
--  * Your own avatar at the top height with the North Star mannequin's fixed max-build muscles (MirrorService
--    "IntroPotential" builds it on the server, your PlayerGui only).
--  * The set is the real Golden Era Gym (streamed in). If the body or the gym isn't ready within READY_WAIT (2 s) the
--    scene is skipped (and marked seen).
--  * PLAY (skip) from second 1 (Onboarding.CutsceneSkipAfter): one tap ends this AND Benny's intro (returns "skipped").
--  * No auto-wait for a slow kid: the lift goes by itself after TAP_WAIT s. About 9-11 s watched.
--  * The ScreenGui is named "IntroCutscene" on purpose: GuiGuard (HUD held), UIBus.MomentGuis (no popups) already know it.
--   FutureYouIntro.ShouldPlay(data) -> bool      FutureYouIntro.Play() -> "watched" | "skipped" | "notready"
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local Shared = script.Parent.Parent
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local UIBus = require(Shared.UI.UIBus)
local Audio = require(Shared.Audio)
local PoseApply = require(Shared.PoseApply)
local Story = require(Shared.Config.Story)

local New = Theme.New
local INK = Color3.fromHex("#0A090B")
local GOLD = Color3.fromHex("#F6C75A")
local LETTERBOX = 0.12
local READY_WAIT = 2
local TAP_WAIT = 3
-- the set: the Golden Era Gym's ground floor, between the press and the deadlift rows. The body faces the back of the
-- gym (+Z) so every camera stands INSIDE (9 Dec first run: facing the door put the camera out on the street)
local STAGE = Vector3.new(-138, 0, 108)
local FACE = Vector3.new(0, 0, 1)
local SKIP_AFTER = (function()
	local ok, Onboarding = pcall(require, Shared.Config.Onboarding)
	return if ok and type(Onboarding.CutsceneSkipAfter) == "number" then Onboarding.CutsceneSkipAfter else 1
end)()

local FutureYouIntro = {}
FutureYouIntro.Key = "Benny:future"
FutureYouIntro.Lines = { first = "THIS IS YOU...", second = "...IN A FEW HOURS", tap = "TAP TO LIFT!", record = "NEW RECORD!" }
-- sounds: the intro's own licensed clips (IntroCutscene.Sounds)
local SOUNDS = {
	Brave = { id = 9042336057, volume = 0.45 }, -- APM "Brave - 30"
	Riser = { id = 1837834284, volume = 0.8 },
	Boom = { id = 1837830196, volume = 0.9 },
	Clank = { id = 9116750726, volume = 1.4 },
	Cheer = { id = 9112766176, volume = 1.0 },
	Thump = { id = 1837830314, volume = 0.7 },
}
-- the lift: the bar on the upper back (Benny's carry) -> locked out overhead; legs dip and drive
local CARRY = { RightShoulder = { 34, 0, 60 }, LeftShoulder = { 34, 0, -60 }, RightElbow = { 0, 0, 128 }, LeftElbow = { 0, 0, -128 },
	RightHip = { 14, 0, 0 }, LeftHip = { 14, 0, 0 }, RightKnee = { -22, 0, 0 }, LeftKnee = { -22, 0, 0 } }
local LOCK = { RightShoulder = { 0, 0, 166 }, LeftShoulder = { 0, 0, -166 }, RightElbow = { 0, 0, 0 }, LeftElbow = { 0, 0, 0 },
	RightHip = { 0, 0, 0 }, LeftHip = { 0, 0, 0 }, RightKnee = { 0, 0, 0 }, LeftKnee = { 0, 0, 0 }, Neck = { 12, 0, 0 } }
local CHEER = { RightShoulder = { 0, 0, 150 }, LeftShoulder = { 0, 0, -150 }, RightElbow = { 0, 0, 25 }, LeftElbow = { 0, 0, -25 } }
local CROWD = { "Sal", "Marcus", "Kira", "Tank", "Vera", "Gunnar", "Onyx", "Coach Dex" }

local function seen(data, key): boolean
	local s = type(data) == "table" and data.story
	return type(s) == "table" and type(s.seen) == "table" and s.seen[key] == true
end

function FutureYouIntro.ShouldPlay(data): boolean
	local okO, Onboarding = pcall(require, Shared.Config.Onboarding)
	if okO and Onboarding.FutureYouIntro == false then return false end
	if not Story.On() then return false end
	return not seen(data, FutureYouIntro.Key) and not seen(data, "Benny:intro")
end

local function tween(instance, props, t, style, dir)
	local tw = TweenService:Create(instance, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
local function fadeText(label: TextLabel, show: boolean, t: number)
	local goal = if show then 0 else 1
	tween(label, { TextTransparency = goal }, t)
	for _, s in ipairs(label:GetDescendants()) do if s:IsA("UIStroke") then tween(s, { Transparency = goal }, t) end end
end
local function lerpPose(a, b, k)
	local out = {}
	for joint, va in pairs(a) do
		local vb = b[joint] or { 0, 0, 0 }
		out[joint] = { va[1] + (vb[1] - va[1]) * k, va[2] + (vb[2] - va[2]) * k, va[3] + (vb[3] - va[3]) * k }
	end
	for joint, vb in pairs(b) do
		if not a[joint] then out[joint] = { vb[1] * k, vb[2] * k, vb[3] * k } end
	end
	return out
end

-- a still copy: no scripts, prompts, sounds, tags; only the root anchored (the joints carry the rest)
local function prepare(model: Model): (Model?, BasePart?)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("Sound") or d:IsA("ProximityPrompt") or d:IsA("BillboardGui") or d:IsA("ClickDetector") then d:Destroy()
		elseif d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = false, false, false, false end
	end
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then model:Destroy() return nil, nil end
	root.Anchored = true
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	end
	return model, root
end

-- a copy of a town NPC wears its muscle stage meshes (MuscleClient dresses only the NPCs in the world; 9 Dec run 2: the
-- undressed copies stood as grey see-through ghosts), as IntroCutscene does for Benny
local function dressMuscles(model: Model)
	if not model:GetAttribute("MuscleG") then return end
	pcall(function()
		local MuscleRig = require(Shared.MuscleRig)
		local style = MuscleRig.StyleFrom(model, model)
		local torso, leg = model:FindFirstChild("UpperTorso"), model:FindFirstChild("LeftUpperLeg")
		if torso and torso:IsA("BasePart") and torso.Color ~= style.skin then style.top = torso.Color end
		if leg and leg:IsA("BasePart") then style.shorts = leg.Color end
		-- (a bare-legged avatar: shorts, never skin)
		if style.shorts == style.skin then style.shorts = Color3.fromHex("#141417") end
		local rig = MuscleRig.new(model, { static = false, keepBody = true, style = style })
		rig:Snap(MuscleRig.Decode(model:GetAttribute("MuscleG")))
		model.Destroying:Connect(function() rig:Destroy() end)
	end)
end

-- the bar: the game's own plates (PlateLook), a huge stack, sized to the body
local function makeBar(height: number): Model
	local model = Instance.new("Model")
	model.Name = "FutureBar"
	local barLen = height * 1.05
	local function cyl(name, length, dia, x, color, mat)
		local p = Instance.new("Part")
		p.Name = name
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(length, dia, dia)
		p.CFrame = CFrame.new(x, 0, 0)
		p.Color = Color3.fromHex(color)
		p.Material = mat or Enum.Material.Metal
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.Parent = model
		return p
	end
	model.PrimaryPart = cyl("Bar", barLen, height * 0.022, 0, "#C9CCD2")
	local okP, PlateLook = pcall(require, Shared.PlateLook)
	for _, side in ipairs({ -1, 1 }) do
		local x = barLen * 0.3
		cyl("Collar", height * 0.02, height * 0.045, side * x, "#C9CCD2")
		x += height * 0.012
		if okP then
			local k = (height * 0.26) / PlateLook.Diameter({ lb = 45 })
			for i = 1, 6 do
				local plate = PlateLook.Build({ lb = 45 }, i == 6)
				plate:ScaleTo(k)
				local t = PlateLook.Thickness({ lb = 45 }) * k
				x += t / 2
				plate:PivotTo(CFrame.new(side * x, 0, 0) * (if side < 0 then CFrame.Angles(0, math.pi, 0) else CFrame.identity))
				x += t / 2 + 0.01
				for _, part in ipairs(plate:GetChildren()) do
					if part:IsA("BasePart") then part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false end
					part.Parent = model
				end
				plate:Destroy()
			end
		end
	end
	return model
end

-- (9 Dec run 7: the server's body took over READY_WAIT once) ask for it while the menu is still up
local pre = { fired = false, rig = nil :: Model? }
function FutureYouIntro.Prefetch()
	if pre.fired then return end
	pre.fired = true
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local event = remotes and remotes:FindFirstChild("PlayerEvent")
	local action = remotes and remotes:FindFirstChild("PlayerAction")
	if not (event and action) then return end
	local conn
	conn = event.OnClientEvent:Connect(function(kind, payload)
		if kind ~= "IntroPotential" or pre.rig or type(payload) ~= "table" or typeof(payload.rig) ~= "Instance" then return end
		local okC, c = pcall(function() return payload.rig:Clone() end)
		if okC and c then pre.rig = c end
		conn:Disconnect()
	end)
	action:FireServer("IntroPotential")
	task.spawn(function() pcall(function() player:RequestStreamAroundAsync(STAGE, 6) end) end)
end

function FutureYouIntro.Play(): string
	local player = Players.LocalPlayer
	local character = player.Character
	local realRoot = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not realRoot then return "notready" end
	local camera = Workspace.CurrentCamera
	local playerGui = player:WaitForChild("PlayerGui")
	local reduced = Theme.ReducedMotion and Theme.ReducedMotion() or false
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")

	local connections, hiddenGuis, extras = {}, {}, {}
	local done, skipped, tapped = false, false, false
	local gui: ScreenGui? = nil
	local wasAnchored = realRoot.Anchored
	local wasFov = camera.FieldOfView
	local result = "watched"
	UIBus.StoryBusy = true
	UIBus.IntroPlaying = true

	local function markSeen()
		local story = remotes and remotes:FindFirstChild("Story")
		if story then story:FireServer("Seen", FutureYouIntro.Key) end
	end
	local function cleanup(keepCover: boolean)
		done = true
		for _, c in ipairs(connections) do c:Disconnect() end
		connections = {}
		for _, x in ipairs(extras) do if x.Parent then x:Destroy() end end
		extras = {}
		camera.FieldOfView = wasFov
		camera.CameraType = Enum.CameraType.Custom
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then camera.CameraSubject = hum end
		if realRoot.Parent then realRoot.Anchored = wasAnchored end
		for g in pairs(hiddenGuis) do if g.Parent then g.Enabled = true end end
		hiddenGuis = {}
		if gui then
			-- the snap cut: the black stays up until Benny's intro has its own (opens black) or 3 s, so the HUD never flickers
			-- on in between
			local mine = gui
			if keepCover then
				for _, ch in ipairs(mine:GetChildren()) do if ch.Name ~= "Cover" then ch:Destroy() end end
				local t0 = os.clock()
				task.spawn(function()
					while mine.Parent and os.clock() - t0 < 3 do
						local other = false
						for _, g in ipairs(playerGui:GetChildren()) do if g ~= mine and g.Name == "IntroCutscene" then other = true end end
						if other then break end
						task.wait()
					end
					task.wait(0.15)
					mine:Destroy()
				end)
			else
				mine:Destroy()
			end
		end
		pcall(Audio.Duck, 1, 0.6)
		UIBus.StoryBusy = false
		UIBus.IntroPlaying = false
	end

	local ok, err = pcall(function()
		gui = Theme.ScreenGui({ Name = "IntroCutscene", DisplayOrder = 96 })
		gui:SetAttribute("NoHudFade", true)
		gui:SetAttribute("FutureYou", true)
		gui.IgnoreGuiInset = true
		gui.ScreenInsets = Enum.ScreenInsets.None
		gui.Parent = playerGui
		local cover = New("Frame", { Name = "Cover", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = gui })
		New("Frame", { Name = "BarTop", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = UDim2.fromScale(1, LETTERBOX), ZIndex = 5, Parent = gui })
		New("Frame", { Name = "BarBottom", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, LETTERBOX), ZIndex = 5, Parent = gui })
		local words = Kit.Root(gui, "Words")
		words.ZIndex = 10
		-- plain outlined text only (owner rule: no plates); the Display font like the intro's titles
		local display = require(Shared.UI.UIFonts).Display
		local function label(name: string, y: number, maxSize: number, scaleY: number): TextLabel
			local l = Kit.Text({ Name = name, Text = "", Font = "Chunky", TextSize = maxSize, AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, y), Size = UDim2.new(0.8, 0, scaleY, 0), TextTransparency = 1, ZIndex = 12, Parent = words })
			l.FontFace = display
			l:SetAttribute("KeepFont", true)
			l.TextColor3 = Color3.new(1, 1, 1)
			l:SetAttribute("KeepColor", true)
			for _, gr in ipairs(l:GetChildren()) do if gr:IsA("UIGradient") then gr:Destroy() end end
			local st = l:FindFirstChildOfClass("UIStroke") or New("UIStroke", { Parent = l })
			st.Color, st.Thickness, st.Transparency = INK, 2, 1
			l.TextScaled = true
			New("UITextSizeConstraint", { MinTextSize = 16, MaxTextSize = maxSize, Parent = l })
			return l
		end
		local line = label("Line", 0.2, 34, 0.07)       -- THIS IS YOU... (upper third: off the body's head)
		local tapText = label("Tap", 0.8, 30, 0.06)     -- TAP TO LIFT! (above the bottom bar)
		local record = label("Record", 0.36, 46, 0.09)  -- NEW RECORD!
		record.TextColor3 = GOLD

		-- PLAY = skip (the intro's own skip button: kids read "PLAY" as "start the game")
		local skipButton = Kit.Button("Gold", "Play", { Name = "Skip", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 1 - LETTERBOX / 2, 0),
			Visible = false, ZIndex = 40, Parent = words }, { width = 104, height = 36, textSize = 16 })
		Theme.SetChrome(skipButton)
		table.insert(connections, skipButton.Activated:Connect(function()
			if skipped or done then return end
			skipped = true
			result = "skipped"
			pcall(Audio.PlayUI, "Click")
			skipButton.Visible = false
			tween(cover, { BackgroundTransparency = 0 }, 0.2)
		end))
		-- the tap: anywhere on the picture (under PLAY), or Space / ButtonA / a mouse click
		local tapArea = New("TextButton", { Name = "TapToLift", Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Size = UDim2.fromScale(1, 1 - LETTERBOX),
			ZIndex = 30, Active = true, Parent = words })
		local canTap = false
		table.insert(connections, tapArea.Activated:Connect(function() if canTap then tapped = true end end))
		table.insert(connections, UserInputService.InputBegan:Connect(function(input)
			if not canTap then return end
			if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then tapped = true end
		end))

		local function hideScreens()
			for _, g in ipairs(playerGui:GetChildren()) do
				if g:IsA("ScreenGui") and g.Enabled and g ~= gui and g.Name ~= "Freecam" then
					hiddenGuis[g] = true
					g.Enabled = false
				end
			end
		end
		hideScreens()
		table.insert(connections, RunService.RenderStepped:Connect(function() if not done then hideScreens() end end))
		pcall(function() tween(Audio.Group("Music"), { Volume = 0 }, 0.4) end)
		realRoot.Anchored = true
		task.delay(SKIP_AFTER, function() if not done and not skipped then skipButton.Visible = true end end)

		local function wait(t: number)
			local t0 = os.clock()
			repeat RunService.RenderStepped:Wait() until done or skipped or os.clock() - t0 >= t
			if skipped then error("SKIPPED", 0) end
		end
		local sfx = Instance.new("SoundGroup")
		sfx.Name = "FutureYouIntro"
		sfx.Parent = game:GetService("SoundService")
		table.insert(connections, { Disconnect = function() task.delay(2, function() sfx:Destroy() end) end })
		local function own(key: string, pitch: number?, loop: boolean?): Sound?
			local def = SOUNDS[key]
			if not def or skipped or done then return nil end
			local s = Instance.new("Sound")
			s.SoundId = "rbxassetid://" .. def.id
			s.Volume = def.volume
			s.PlaybackSpeed = pitch or 1
			s.Looped = loop == true
			s.SoundGroup = sfx
			s.Parent = game:GetService("SoundService")
			s:Play()
			table.insert(extras, s)
			return s
		end

		-- 1) READY: the body (server) and the gym (streamed in), at most READY_WAIT s, else no scene
		local futureRig: Model? = pre.rig
		local event = remotes and remotes:FindFirstChild("PlayerEvent")
		local action = remotes and remotes:FindFirstChild("PlayerAction")
		if event and action and not futureRig then
			table.insert(connections, event.OnClientEvent:Connect(function(kind, payload)
				if kind ~= "IntroPotential" or done or futureRig or type(payload) ~= "table" or typeof(payload.rig) ~= "Instance" then return end
				local okC, c = pcall(function() return payload.rig:Clone() end)
				if okC and c then futureRig = c end
			end))
			if not pre.fired then action:FireServer("IntroPotential") end
		end
		local streamed = false
		task.spawn(function()
			pcall(function() player:RequestStreamAroundAsync(STAGE, READY_WAIT) end)
			streamed = true
		end)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		local function floorY(x: number, z: number): number?
			local gym = Workspace:FindFirstChild("Town") and Workspace.Town:FindFirstChild("GoldenEraGym")
			if not gym then return nil end
			params.FilterDescendantsInstances = { gym }
			local hit = Workspace:Raycast(Vector3.new(x, 8, z), Vector3.new(0, -14, 0), params)
			return hit and hit.Position.Y
		end
		local t0 = os.clock()
		local ground: number? = nil
		while os.clock() - t0 < READY_WAIT and not skipped do
			ground = ground or (streamed and floorY(STAGE.X, STAGE.Z)) or nil
			futureRig = futureRig or pre.rig
			if futureRig and ground then break end
			RunService.Heartbeat:Wait()
		end
		ground = ground or floorY(STAGE.X, STAGE.Z)
		futureRig = futureRig or pre.rig
		if skipped then error("SKIPPED", 0) end
		if not (futureRig and ground) then
			result = "notready"
			gui:SetAttribute("NotReady", (futureRig and "gym" or "body"))
			error("NOTREADY", 0)
		end
		gui:SetAttribute("ReadySeconds", math.floor((os.clock() - t0) * 100) / 100)

		-- 2) the set: future you on the platform, the bar on the back, the crowd round, spotlights
		local fut, futRoot = prepare(futureRig :: Model)
		if not (fut and futRoot) then result = "notready" error("NOTREADY", 0) end
		fut.Name = "FutureYou"
		local folder = New("Folder", { Name = "FutureYouSet", Parent = Workspace })
		table.insert(extras, folder)
		-- (9 Dec run 3: in HallStatues the statue code turned it round, its back to every camera) our own set, dressed here
		fut.Parent = folder
		dressMuscles(fut)
		table.insert(extras, fut)
		local function stand(model: Model, root: BasePart, pos: Vector3, face: Vector3)
			model:PivotTo(CFrame.lookAt(pos, pos + face) * root.CFrame:ToObjectSpace(model:GetPivot()))
			local box, size = model:GetBoundingBox()
			model:PivotTo(model:GetPivot() + Vector3.new(0, pos.Y - (box.Position.Y - size.Y / 2), 0))
		end
		local spot = Vector3.new(STAGE.X, ground, STAGE.Z)
		-- (9 Dec run 6, measured: head and root follow stand(); the camera sits on +FACE) face the camera
		stand(fut, futRoot, spot, FACE)
		PoseApply.Apply(fut, CARRY, 1)
		local _, fsize = fut:GetBoundingBox()
		local H = fsize.Y
		local bar = makeBar(H)
		bar.Parent = folder
		local rHand, lHand = fut:FindFirstChild("RightHand") :: BasePart?, fut:FindFirstChild("LeftHand") :: BasePart?
		local function barFollow()
			if not (rHand and lHand) then return end
			local mid = (rHand.Position + lHand.Position) / 2
			local axis = lHand.Position - rHand.Position
			axis = if axis.Magnitude > 0.01 then axis.Unit else Vector3.xAxis
			local up = Vector3.yAxis - axis * axis:Dot(Vector3.yAxis)
			up = if up.Magnitude > 0.01 then up.Unit else Vector3.zAxis
			bar:PivotTo(CFrame.fromMatrix(mid, axis, up))
		end
		-- the crowd: the town's people (if streamed in), in an arc in front, facing you
		local crowd = {}
		local npcs = Workspace:FindFirstChild("NPCs")
		local n = 0
		for _, name in ipairs(CROWD) do
			local src = npcs and npcs:FindFirstChild(name)
			if src and src:IsA("Model") and n < 6 then
				local was = src.Archivable
				src.Archivable = true
				local okC, c = pcall(function() return src:Clone() end)
				src.Archivable = was
				local m, root = nil, nil
				if okC and c then m, root = prepare(c) end
				if m and root then
					n += 1
					m.Name = "FutureCrowd" .. n
					local old = m:FindFirstChild("MuscleMeshes")
					if old then old:Destroy() end
					for _, d in ipairs(m:GetChildren()) do
						if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Transparency >= 1 then d.Transparency = 0 end
					end
					m.Parent = folder
					dressMuscles(m)
					table.insert(extras, m)
					local side = if n % 2 == 1 then -1 else 1
					local row = math.ceil(n / 2)
					local ang = math.rad(side * (38 + row * 22))
					local dir = (CFrame.Angles(0, ang, 0) * FACE)
					local p = spot + dir * (H * 1.15 + row * 1.6)
					local gy = floorY(p.X, p.Z) or ground
					p = Vector3.new(p.X, gy, p.Z)
					stand(m, root, p, (spot - p) * Vector3.new(1, 0, 1))
					table.insert(crowd, { m = m, base = m:GetPivot(), phase = n * 0.7 })
				end
			end
		end
		gui:SetAttribute("Crowd", n)
		-- spotlights: three warm cones from above
		for i, off in ipairs({ Vector3.new(0, 0, 0), Vector3.new(-6, 0, 3), Vector3.new(6, 0, 3) }) do
			local p = New("Part", { Name = "Spot" .. i, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1,
				Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(spot + off + Vector3.new(0, H * 2.2, 0)), Parent = folder })
			New("SpotLight", { Face = Enum.NormalId.Bottom, Angle = if i == 1 then 55 else 40, Range = H * 4, Brightness = if i == 1 then 14 else 6,
				Color = Color3.fromRGB(255, 226, 180), Shadows = i == 1, Parent = p })
		end
		local front = New("Part", { Name = "KeyLight", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1,
			Size = Vector3.new(1, 1, 1), CFrame = CFrame.lookAt(spot + FACE * H * 1.2 + Vector3.new(0, H * 0.9, 0), spot + Vector3.new(0, H * 0.6, 0)), Parent = folder })
		New("SpotLight", { Face = Enum.NormalId.Front, Angle = 70, Range = H * 4, Brightness = 5, Color = Color3.fromRGB(255, 240, 220), Parent = front })
		local chestPart = fut:FindFirstChild("UpperTorso") or futRoot
		New("PointLight", { Name = "FutureGlow", Range = H * 1.6, Brightness = 1.6, Color = Color3.fromRGB(255, 226, 186), Parent = chestPart })
		local grade = New("ColorCorrectionEffect", { Name = "FutureGrade", Brightness = 0.07, Contrast = 0.18, Saturation = 0.08, TintColor = Color3.fromRGB(255, 236, 206), Parent = camera })
		table.insert(extras, grade)

		-- the camera: eased shots, held every frame; the pose and the bar every frame too
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = 60
		local camFrom, camTo, camT0, camLen = CFrame.new(), CFrame.new(), 0, 0.01
		local shake = 0
		local function shot(e1: Vector3, l1: Vector3, e2: Vector3?, l2: Vector3?, len: number?)
			camFrom, camTo = CFrame.lookAt(e1, l1), CFrame.lookAt(e2 or e1, l2 or l1)
			camT0, camLen = os.clock(), len or 0.01
		end
		local lift = 0 -- 0 = bar on the back, 1 = locked out
		local cheering = 0
		local function holdPose()
			PoseApply.Apply(fut, lerpPose(CARRY, LOCK, lift), 1)
			barFollow()
			for _, c in ipairs(crowd) do
				if c.m.Parent then
					PoseApply.Apply(c.m, CHEER, cheering)
					local hop = if cheering > 0 then math.max(0, math.sin(os.clock() * 9 + c.phase)) * 0.45 * cheering else 0
					c.m:PivotTo(c.base + Vector3.new(0, hop, 0))
				end
			end
		end
		table.insert(connections, RunService.RenderStepped:Connect(function(dt)
			if done then return end
			if camera.CameraType ~= Enum.CameraType.Scriptable then camera.CameraType = Enum.CameraType.Scriptable end
			local k = math.clamp((os.clock() - camT0) / camLen, 0, 1)
			k = k * k * (3 - 2 * k)
			local cf = camFrom:Lerp(camTo, k)
			if shake > 0 and not reduced then
				cf = cf * CFrame.new((math.random() - 0.5) * shake, (math.random() - 0.5) * shake, 0)
				shake = math.max(0, shake - dt * 2.5)
			end
			camera.CFrame = cf
			holdPose()
		end))
		table.insert(connections, RunService.PreSimulation:Connect(function() if not done then holdPose() end end))
		holdPose()

		local function at(fwd: number, side: number, up: number): Vector3
			local right = FACE:Cross(Vector3.yAxis)
			return spot + FACE * fwd + right * side + Vector3.new(0, up, 0)
		end
		local chest = Vector3.new(spot.X, spot.Y + H * 0.62, spot.Z)
		-- 3) shot 1: wide and low from the crowd, pushing in; "THIS IS YOU..."
		shot(at(H * 3.1, H * 0.9, H * 0.45), chest, at(H * 2.2, H * 0.5, H * 0.4), chest + Vector3.new(0, H * 0.05, 0), 3.2)
		local bed = own("Brave")
		if bed then local full = bed.Volume bed.Volume = 0 tween(bed, { Volume = full }, 0.8) end
		tween(cover, { BackgroundTransparency = 1 }, 0.35)
		wait(0.7)
		line.Text = FutureYouIntro.Lines.first
		fadeText(line, true, 0.3)
		own("Thump")
		wait(1.6)

		-- 4) shot 2: low hero angle; TAP TO LIFT (or it goes by itself after TAP_WAIT s)
		shot(at(H * 1.9, -H * 0.3, H * 0.36), chest + Vector3.new(0, H * 0.12, 0), at(H * 1.7, -H * 0.25, H * 0.32), chest + Vector3.new(0, H * 0.16, 0), TAP_WAIT + 1)
		own("Riser")
		tapText.Text = FutureYouIntro.Lines.tap
		fadeText(tapText, true, 0.2)
		canTap = true
		local tapFrom = os.clock()
		while not tapped and os.clock() - tapFrom < TAP_WAIT do
			tapText.Rotation = math.sin((os.clock() - tapFrom) * 8) * 2
			wait(0)
		end
		canTap = false
		tapText.Rotation = 0
		fadeText(tapText, false, 0.15)
		gui:SetAttribute("TapSeconds", math.floor((os.clock() - tapFrom) * 100) / 100)
		gui:SetAttribute("Tapped", tapped)

		-- 5) the lift: dip, drive, lockout; CRITICAL VFX, the crowd erupts, NEW RECORD
		own("Clank", 0.8)
		local liftFrom = os.clock()
		while os.clock() - liftFrom < 0.55 do
			local a = (os.clock() - liftFrom) / 0.55
			lift = 1 - (1 - a) ^ 3
			wait(0)
		end
		lift = 1
		own("Boom")
		own("Cheer")
		shake = if reduced then 0 else 0.5
		pcall(function()
			local LiftFX = require(Shared.VFX.LiftFX)
			LiftFX.Critical(fut, folder, false)
		end)
		local flash = New("Frame", { Name = "Flash", BackgroundColor3 = Color3.fromRGB(255, 244, 214), BackgroundTransparency = if reduced then 0.7 else 0.15,
			BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 15, Parent = gui })
		tween(flash, { BackgroundTransparency = 1 }, 0.35)
		task.spawn(function()
			local c0 = os.clock()
			while not done and os.clock() - c0 < 0.4 do cheering = math.min(1, (os.clock() - c0) / 0.4) RunService.RenderStepped:Wait() end
			cheering = 1
		end)
		shot(at(H * 2.4, H * 0.8, H * 0.55), chest + Vector3.new(0, H * 0.3, 0), at(H * 2.7, H * 0.95, H * 0.6), chest + Vector3.new(0, H * 0.3, 0), 2.6)
		record.Text = FutureYouIntro.Lines.record
		fadeText(record, true, 0.15)
		wait(1.1)
		fadeText(line, false, 0.2)
		wait(0.2)
		line.Text = FutureYouIntro.Lines.second
		fadeText(line, true, 0.3)
		wait(1.5)

		-- 6) the snap cut: a white flash to black (Benny's intro opens on the skinny you)
		local snap = New("Frame", { Name = "Snap", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1), ZIndex = 19, Parent = gui })
		tween(snap, { BackgroundTransparency = if reduced then 0.6 else 0 }, 0.08)
		own("Thump", 0.7)
		if bed then tween(bed, { Volume = 0 }, 0.25) end
		wait(0.1)
		cover.BackgroundTransparency = 0
	end)
	if not ok and err ~= "SKIPPED" and err ~= "NOTREADY" then
		warn("[FutureYouIntro] " .. tostring(err))
		result = "notready"
	end
	if result ~= "notready" then UIBus.FutureYouShown = true end
	pcall(function() player:SetAttribute("FutureYouResult", result) end)
	markSeen()
	if result == "skipped" then
		local story = remotes and remotes:FindFirstChild("Story")
		if story then
			story:FireServer("Seen", "Benny:intro")
			story:FireServer("Seen", "Benny:meet")
		end
	end
	cleanup(result == "watched")
	return result
end

return FutureYouIntro
