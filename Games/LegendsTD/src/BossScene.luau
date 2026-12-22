--!strict
-- BossScene: the stage for every legend's entrance (camera, your hero, black bars, name, skip, putting everything back).
-- What happens on it is in SceneSilbon, SceneYaga, ... Every frame is worked out from the time t, so it can be skipped or frozen at any moment.
local Lighting, Players, Run, Gui = game:GetService("Lighting"), game:GetService("Players"), game:GetService("RunService"), game:GetService("GuiService")
local LTD = script.Parent :: any
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local Cfg = require(LTD:WaitForChild("Config")) :: any
local S = Cfg.Scale
local Scene = { Playing = false } :: any
local skip = false
local c = { V3 = V3, S = S } :: any -- what a scene gets to work with
function c.k(t: number, a: number, b: number): number -- smooth 0..1 between two times
	local x = math.clamp((t - a) / (b - a), 0, 1)
	return x * x * (3 - 2 * x)
end
function c.mix(a: any, b: any, x: number): any
	return if type(a) == "number" then a + (b - a) * x else a:Lerp(b, x)
end
function c.small(cf: CFrame): CFrame
	return cf.Rotation + cf.Position * S
end
function c.new(class: string, props: any, parent: Instance?): any
	local o = Instance.new(class) :: any
	for n, v in props do
		o[n] = v
	end
	o.Parent = parent
	return o
end
function c.shake(t: number, at: number, size: number): CFrame
	local a = if c.calm or t < at then 0 else size * math.exp(-(t - at) * 6)
	return CFrame.Angles(a * math.noise(t * 23, 1) * 0.05, a * math.noise(t * 23, 7) * 0.05, a * math.noise(t * 23, 3) * 0.04)
end
local new, k, small = c.new, c.k, c.small
function Scene.skip()
	skip = true
end
function Scene.play(onSkip: (() -> ())?)
	if Scene.Playing then
		return
	end
	Scene.Playing, skip = true, false
	local L = require(LTD:WaitForChild("Scene" .. Cfg.Legend)) :: any
	local me, cam = Players.LocalPlayer, workspace.CurrentCamera
	c.calm, c.cam, c.trash, c.undo = Gui.ReducedMotionEnabled, cam, {}, {}
	c.keep = { type = cam.CameraType, cf = cam.CFrame, fov = cam.FieldOfView }
	local keep = c.keep
	local stage = new("Folder", { Name = "BossStage" }, workspace)
	c.stage = stage
	-- the player's own avatar as the hero
	local ch, hero = me.Character, nil :: any
	if ch then
		ch.Archivable = true
		hero = ch:Clone()
		for _, d in hero:GetDescendants() do
			if d:IsA("LuaSourceContainer") or d:IsA("ForceField") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
			end
		end
		hero.Name = "Hero"
		local hum = hero:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
		end
		local root = hero:FindFirstChild("HumanoidRootPart")
		hero.Parent = stage
		if root and hum then
			root.Anchored = true
			local tall = hum.HipHeight + root.Size.Y / 2 + (if hum.RigType == Enum.HumanoidRigType.R6 then 2 else 0)
			hero:ScaleTo(hero:GetScale() * S) -- a giant on the map, but small in front of the legend
			hero:PivotTo(small(CFrame.lookAt(L.Hero, L.Gate) + V3(0, tall, 0)))
			local idle = ch:FindFirstChild("Animate") and ch.Animate:FindFirstChild("idle")
			local anim = idle and idle:FindFirstChildOfClass("Animation")
			if anim then
				pcall(function()
					hum:LoadAnimation(anim):Play(0)
				end)
			end
		end
	end
	c.grade = new("ColorCorrectionEffect", { Name = "BossGrade" }, Lighting)
	c.blur = new("DepthOfFieldEffect", { FarIntensity = 0, NearIntensity = 0, InFocusRadius = 9 * S }, Lighting)
	-- the real players are giants here: out of sight while it plays
	local ghosts, names = {}, {}
	for _, p in Players:GetPlayers() do
		for _, d in if p.Character then p.Character:GetDescendants() else {} do
			if d:IsA("BasePart") or d:IsA("Decal") then
				table.insert(ghosts, d)
			elseif d:IsA("Humanoid") then
				names[d] = d.DisplayDistanceType
				d.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
		end
	end
	local was = { Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime }
	c.was = was
	-- picture: black bars, name, skip
	local gui = new("ScreenGui", { Name = "BossScene", ScreenInsets = Enum.ScreenInsets.None, DisplayOrder = 50, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, me.PlayerGui)
	c.gui = gui
	c.fade = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(), BackgroundTransparency = 1, ZIndex = 3 }, gui)
	local bars = {}
	for i = 0, 1 do
		bars[i] = new("Frame", { AnchorPoint = Vector2.new(0, i), Position = UDim2.fromScale(0, i), Size = UDim2.fromScale(1, 0), BackgroundColor3 = Color3.new(), BorderSizePixel = 0, ZIndex = 4 }, gui)
	end
	local font = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
	local name = new("TextLabel", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(0.95, 0.79), Size = UDim2.fromScale(0.44, 0.14), BackgroundTransparency = 1, FontFace = font, Text = Cfg.Title, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = rgb(255, 238, 214), TextTransparency = 1, ZIndex = 5 }, gui)
	local line = new("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(0.947, 0.79), Size = UDim2.fromScale(0.6, 0.05), BackgroundTransparency = 1, FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold), Text = Cfg.Sub, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = rgb(255, 176, 96), TextTransparency = 1, ZIndex = 5 }, gui)
	local ink = { new("UIStroke", { Color = rgb(30, 12, 20), Thickness = 3, Transparency = 1 }, name), new("UIStroke", { Color = rgb(30, 12, 20), Thickness = 1.5, Transparency = 1 }, line) }
	-- SKIP sits top right, clear of the title and of the notch
	local safe = new("ScreenGui", { Name = "BossSkip", ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, DisplayOrder = 51, ResetOnSpawn = false }, me.PlayerGui)
	local sticks = Gui.TouchControlsEnabled
	Gui.TouchControlsEnabled = false
	local btn = new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 10), Size = UDim2.fromOffset(96, 44), BackgroundColor3 = rgb(20, 16, 26), BackgroundTransparency = 0.35, FontFace = font, Text = "SKIP", TextSize = 18, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, ZIndex = 6 }, safe)
	new("UICorner", { CornerRadius = UDim.new(0, 8) }, btn)
	new("UIStroke", { Color = rgb(255, 214, 150), Transparency = 0.5, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, btn)
	btn.Activated:Connect(function()
		skip = true
		if onSkip then
			onSkip()
		end
	end)
	local hidden = {}
	for _, g in me.PlayerGui:GetChildren() do
		if g:IsA("ScreenGui") and g ~= gui and g ~= safe and g.Enabled and g.Name ~= "TouchGui" then
			g.Enabled = false
			table.insert(hidden, g)
		end
	end
	-- the scene itself: frame(t) draws a moment, cues = { at, what happens once }
	local frame, cues = L.build(c)
	cam.CameraType = Enum.CameraType.Scriptable
	local t = 0
	while t < L.Length and not skip do
		local held = Run:IsStudio() and workspace:GetAttribute("LTD_SceneAt")
		if held then
			t = held :: number
		end
		for _, g in ghosts do
			g.LocalTransparencyModifier = 1
		end
		local out = k(t, L.Length - 0.35, L.Length)
		frame(t, out)
		for i = 0, 1 do
			bars[i].Size = UDim2.fromScale(1, 0.1 * k(t, 0, 0.3))
		end
		local show = k(t, L.NameAt, L.NameAt + 0.12) * (1 - out)
		name.TextTransparency, line.TextTransparency = 1 - show, 1 - k(t, L.NameAt + 0.23, L.NameAt + 0.43) * (1 - out)
		ink[1].Transparency, ink[2].Transparency = name.TextTransparency, line.TextTransparency
		name.Position = UDim2.fromScale(0.95 + 0.03 * (1 - k(t, L.NameAt, L.NameAt + 0.28)), 0.79)
		if not held then
			for _, q in cues do
				if t >= q[1] and not q.done then
					q.done = true
					q[2]()
				end
			end
		end
		t += Run.RenderStepped:Wait()
	end
	-- everything back exactly as it was
	for n, v in was do
		(Lighting :: any)[n] = v
	end
	for _, f in c.undo do
		f()
	end
	for _, g in ghosts do
		g.LocalTransparencyModifier = 0
	end
	for h, d in names do
		h.DisplayDistanceType = d
	end
	for _, g in hidden do
		g.Enabled = true
	end
	Gui.TouchControlsEnabled = sticks
	for _, o in { stage, gui, safe, c.grade, c.blur } do
		o:Destroy()
	end
	for _, o in c.trash do
		o:Destroy()
	end
	cam.CameraType, cam.CFrame, cam.FieldOfView = keep.type, keep.cf, keep.fov
	Scene.Playing = false
end
return Scene
