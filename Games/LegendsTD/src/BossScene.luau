--!strict
-- BossScene: the stage for every legend's entrance and for winning one (camera, your hero, black bars, name, skip, putting everything back).
-- What happens on it is in SceneSilbon, SceneYaga, ... and WinSilbon, WinYaga, ... Every frame is worked out from the time t, so it can be skipped or frozen at any moment.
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
-- a scene is written in full-size studs on its legend's own road. These two put it on the road of the map you are on
function c.small(cf: CFrame): CFrame
	cf = c.to * cf
	return cf.Rotation + cf.Position * S
end
function c.there(p: Vector3): Vector3
	return (c.to * p) * S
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
-- the win music (art/music_won.py), loaded early so it starts with the picture
local songs = {} :: any
for name, r in { Silbon = { 0, 13.95 }, Yaga = { 14.3, 28.25 } } :: any do
	songs[name] = new("Sound", { Name = "LTD_won_" .. name, SoundId = "rbxassetid://76555279423622", Volume = 0.5, PlaybackRegionsEnabled = true, PlaybackRegion = NumberRange.new(r[1], r[2]) }, game:GetService("SoundService"))
end
function Scene.skip()
	skip = true
end
-- won = the scene for winning the legend. Says if it was seen to the end
function Scene.play(onSkip: (() -> ())?, won: boolean?): boolean
	if Scene.Playing then
		return false
	end
	Scene.Playing, skip = true, false
	local L = require(LTD:WaitForChild((if won then "Win" else "Scene") .. Cfg.Legend)) :: any
	local me, cam = Players.LocalPlayer, workspace.CurrentCamera
	c.calm, c.cam, c.trash, c.undo, c.to = Gui.ReducedMotionEnabled, cam, {}, {}, Cfg.stage()
	c.keep = { type = cam.CameraType, cf = cam.CFrame, fov = cam.FieldOfView }
	local keep = c.keep
	local stage = new("Folder", { Name = "BossStage" }, workspace)
	c.stage = stage
	-- the player's own avatar as the hero
	local ch, hero = me.Character, nil :: any
	local tall, player, doing = 0, nil :: any, nil :: any
	function c.stand(at: CFrame) -- your feet, in the world
		if hero and hero.PrimaryPart then
			hero:PivotTo(at * CF(0, tall * S, 0))
		end
	end
	function c.act(name: string) -- one of the avatar's own moves; "idle" ends it
		if doing then
			doing:Stop(0.1)
			doing = nil
		end
		local f = name ~= "idle" and player and ch and ch:FindFirstChild("Animate") and (ch :: any).Animate:FindFirstChild(name)
		local a = f and f:FindFirstChildOfClass("Animation")
		if a then
			pcall(function()
				doing = player:LoadAnimation(a)
				doing.Priority, doing.Looped = Enum.AnimationPriority.Action, name == "cheer"
				doing:Play(0.1)
			end)
		end
	end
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
			player = hum
			tall = hum.HipHeight + root.Size.Y / 2 + (if hum.RigType == Enum.HumanoidRigType.R6 then 2 else 0)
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
	c.hero = hero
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
	local was = { Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, ExposureCompensation = Lighting.ExposureCompensation }
	c.was = was
	c.light = Cfg.Maps[Cfg.Legends[Cfg.Legend].Map].Look.Light -- a scene brings the light it was made in, on any map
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
	local line = new("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(0.947, 0.79), Size = UDim2.fromScale(0.6, 0.05), BackgroundTransparency = 1, FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold), Text = if won then Cfg.Won else Cfg.Sub, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = rgb(255, 176, 96), TextTransparency = 1, ZIndex = 5 }, gui)
	local ink = { new("UIStroke", { Color = rgb(30, 12, 20), Thickness = 3, Transparency = 1 }, name), new("UIStroke", { Color = rgb(30, 12, 20), Thickness = 1.5, Transparency = 1 }, line) }
	-- SKIP sits top right, clear of the title and of the notch
	local safe = new("ScreenGui", { Name = "BossSkip", ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, DisplayOrder = 51, ResetOnSpawn = false }, me.PlayerGui)
	local sticks = Gui.TouchControlsEnabled
	Gui.TouchControlsEnabled = false
	local btn = new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 10), Size = UDim2.fromOffset(96, 44), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.1, Text = "", AutoButtonColor = false, ZIndex = 6 }, safe)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(44, 48, 74), rgb(12, 11, 20)) }, btn)
	local word = new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, FontFace = font, Text = "SKIP", TextSize = 19, TextColor3 = Color3.new(1, 1, 1), ZIndex = 7 }, btn)
	new("UIStroke", { Color = rgb(20, 14, 32), Thickness = 1.6, LineJoinMode = Enum.LineJoinMode.Round }, word)
	new("UICorner", { CornerRadius = UDim.new(0, 7) }, btn)
	new("UIStroke", { Color = rgb(20, 14, 32), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, ZIndex = 1 }, btn)
	new("UIStroke", { Color = rgb(150, 158, 190), Thickness = 1.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, BorderStrokePosition = Enum.BorderStrokePosition.Inner, ZIndex = 2 }, btn)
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
	-- every map has other trees: at each cut, what stands right in front of the lens steps aside
	local props, aside, eye = {}, {} :: { [BasePart]: number }, V3(0, 1e6, 0)
	for _, p in workspace.Map:GetChildren() do
		if p:IsA("BasePart") and p.Size.Magnitude < 25 then
			table.insert(props, p)
		end
	end
	local function clear()
		for p, d in aside do
			p.LocalTransparencyModifier = d
		end
		table.clear(aside)
	end
	local function cut()
		clear()
		for _, p in props do
			local r, h = p.CFrame:PointToObjectSpace(eye), p.Size / 2
			local off = V3(math.max(0, math.abs(r.X) - h.X), math.max(0, math.abs(r.Y) - h.Y), math.max(0, math.abs(r.Z) - h.Z))
			if off.Magnitude < 2.6 and p.Position.Y + h.Y > eye.Y - 0.3 then
				aside[p] = p.LocalTransparencyModifier
				p.LocalTransparencyModifier = 1
			end
		end
	end
	table.insert(c.undo, clear)
	-- the scene itself: frame(t) draws a moment, cues = { at, what happens once }
	local frame, cues = L.build(c)
	cam.CameraType = Enum.CameraType.Scriptable
	local t = 0
	local song = won and not me:GetAttribute("NoMusic") and songs[Cfg.Legend]
	if song then
		song.TimePosition = song.PlaybackRegion.Min
		song:Play()
	end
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
		local now = cam.CFrame.Position
		if (now - eye).Magnitude > 1 then
			eye = now
			cut()
		end
		eye = now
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
	if song and skip then
		song:Stop()
	end
	Scene.Playing = false
	return not skip
end
return Scene
