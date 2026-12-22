--!strict
-- BossScene: El Silbon's entrance. Every frame is worked out from the time t, so it can be skipped or frozen at any moment.
local Lighting, Players, Run, Gui = game:GetService("Lighting"), game:GetService("Players"), game:GetService("RunService"), game:GetService("GuiService")
local LTD = script.Parent
local Rig = require(LTD:WaitForChild("Rig")) :: any
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local Scene = { Length = 6.4, Playing = false, Whistle = "rbxassetid://137113885039942", Hit = "rbxassetid://107273903622125" }
local GATE, HERO, VOID = V3(-80, -1.2, 22), V3(-58, -1.2, 22), V3(0, 600, 0)
local skip = false
local function k(t: number, a: number, b: number): number -- smooth 0..1 between two times
	local x = math.clamp((t - a) / (b - a), 0, 1)
	return x * x * (3 - 2 * x)
end
local function mix(a: any, b: any, x: number): any
	return if type(a) == "number" then a + (b - a) * x else a:Lerp(b, x)
end
local function new(class: string, props: any, parent: Instance?): any
	local o = Instance.new(class) :: any
	for n, v in props do
		o[n] = v
	end
	o.Parent = parent
	return o
end
function Scene.skip()
	skip = true
end
function Scene.play(onSkip: (() -> ())?)
	if Scene.Playing then
		return
	end
	Scene.Playing, skip = true, false
	local me, cam = Players.LocalPlayer, workspace.CurrentCamera
	local calm = Gui.ReducedMotionEnabled
	local keep = { type = cam.CameraType, cf = cam.CFrame, fov = cam.FieldOfView }
	local stage = new("Folder", { Name = "BossStage" }, workspace)
	-- him, on the road, and a second him in the black void
	local real, dark = Rig.new(LTD.Models.Silbon), Rig.new(LTD.Models.Silbon)
	real.model.Parent, dark.model.Parent = stage, stage
	for n, p in dark.parts do
		if n ~= "Eyes" then
			p.Color, p.Material = Color3.new(), Enum.Material.SmoothPlastic
		end
	end
	for _, d in { V3(1, 0, 0), V3(-1, 0, 0), V3(0, 1, 0), V3(0, -1, 0), V3(0, 0, 1), V3(0, 0, -1) } do
		new("Part", { Anchored = true, CanCollide = false, CastShadow = false, Color = Color3.new(), Material = Enum.Material.Neon, Size = V3(1, 1, 1) * 120 - Vector3.new(math.abs(d.X), math.abs(d.Y), math.abs(d.Z)) * 118, Position = VOID + V3(0, 14, 0) + d * 58 }, stage)
	end
	Rig.pose(dark, CF(VOID), { nod = -10, turn = 8 })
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
			hero:PivotTo(CFrame.lookAt(HERO, GATE * V3(1, 0, 1) + V3(0, -1.2, 0)) + V3(0, hum.HipHeight + root.Size.Y / 2, 0))
			local idle = ch:FindFirstChild("Animate") and ch.Animate:FindFirstChild("idle")
			local anim = idle and idle:FindFirstChildOfClass("Animation")
			if anim then
				pcall(function()
					hum:LoadAnimation(anim):Play(0)
				end)
			end
		end
	end
	local rim = new("Attachment", { WorldPosition = GATE + V3(-7, 11, 0) }, workspace.Terrain)
	local red = new("PointLight", { Color = rgb(255, 84, 40), Range = 30, Brightness = 0, Shadows = false }, rim)
	local front = new("Attachment", { WorldPosition = GATE + V3(9, 13, 7) }, workspace.Terrain)
	local warm = new("PointLight", { Color = rgb(255, 170, 104), Range = 24, Brightness = 0, Shadows = false }, front)
	local dust = new("ParticleEmitter", { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(196, 120, 84)), Size = NumberSequence.new(2, 7), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) }), Speed = NumberRange.new(8, 16), SpreadAngle = Vector2.new(180, 12), Drag = 3, Lifetime = NumberRange.new(0.7, 1.3), Rate = 0, LightInfluence = 1 }, new("Attachment", { WorldPosition = GATE + V3(3, 0.4, 0) }, workspace.Terrain))
	local lamps = {}
	for _, l in workspace.Map:GetChildren() do
		if l.Name == "Lamp_Glow" and (l.Position - GATE).Magnitude < 32 then
			table.insert(lamps, { p = l, c = l.Color, l = l:FindFirstChildWhichIsA("PointLight", true) })
		end
	end
	local grade = new("ColorCorrectionEffect", { Name = "BossGrade" }, Lighting)
	local blur = new("DepthOfFieldEffect", { FarIntensity = 0, NearIntensity = 0, InFocusRadius = 9 }, Lighting)
	local was = { Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime }
	-- picture: black bars, the ring that opens the red dusk, his name, skip
	local gui = new("ScreenGui", { Name = "BossScene", ScreenInsets = Enum.ScreenInsets.None, DisplayOrder = 50, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, me.PlayerGui)
	local ring = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Visible = false }, gui)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
	new("UIStroke", { Thickness = 2400, Color = Color3.new(), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, ring)
	local glow = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Visible = false, ZIndex = 2 }, gui)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, glow)
	local edge = new("UIStroke", { Thickness = 10, Color = rgb(255, 214, 150) }, glow)
	local fade = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(), BackgroundTransparency = 1, ZIndex = 3 }, gui)
	local bars = {}
	for i = 0, 1 do
		bars[i] = new("Frame", { AnchorPoint = Vector2.new(0, i), Position = UDim2.fromScale(0, i), Size = UDim2.fromScale(1, 0), BackgroundColor3 = Color3.new(), BorderSizePixel = 0, ZIndex = 4 }, gui)
	end
	local font = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
	local name = new("TextLabel", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(0.95, 0.79), Size = UDim2.fromScale(0.5, 0.15), BackgroundTransparency = 1, FontFace = font, Text = "EL SILBÓN", TextScaled = true, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = rgb(255, 238, 214), TextTransparency = 1, ZIndex = 5 }, gui)
	local line = new("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(0.947, 0.79), Size = UDim2.fromScale(0.6, 0.05), BackgroundTransparency = 1, FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold), Text = "The Whistler of the Plains", TextScaled = true, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = rgb(255, 176, 96), TextTransparency = 1, ZIndex = 5 }, gui)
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
	local sounds = { { at = 0.95, s = new("Sound", { SoundId = Scene.Whistle, Volume = 0.8 }, gui) }, { at = 2.75, s = new("Sound", { SoundId = Scene.Hit, Volume = 0.9 }, gui) }, { at = 5.15, s = new("Sound", { SoundId = Scene.Hit, Volume = 0.7, PlaybackSpeed = 1.15 }, gui) } }
	cam.CameraType = Enum.CameraType.Scriptable

	local function shake(t: number, at: number, size: number): CFrame
		local a = if calm or t < at then 0 else size * math.exp(-(t - at) * 6)
		return CFrame.Angles(a * math.noise(t * 23, 1) * 0.05, a * math.noise(t * 23, 7) * 0.05, a * math.noise(t * 23, 3) * 0.04)
	end
	local function frame(t: number)
		local world = t >= 2.75 -- after the ring: red dusk
		local out = k(t, 6.05, 6.4)
		-- him: bowed with the hat over his face, stands up slowly, looks at you, one step
		local stand, step = k(t, 2.9, 4.05), k(t, 4.85, 5.2)
		Rig.pose(real, CFrame.lookAt(GATE + V3(step * 2.6, 0, 0), HERO), {
			bow = mix(58, 2, stand) + math.sin(t * 2) * 0.7, nod = mix(30, -4, k(t, 3.7, 4.35)), tilt = 9 * k(t, 4.3, 4.7), armL = mix(38, 4, stand) - 14 * step,
			armOut = 6 * stand, legL = 13 * step, legR = -9 * step, sway = math.sin(t * 1.7) * 1.2 })
		for i, p in real.parts do
			p.LocalTransparencyModifier = if world then 0 else 1
		end
		-- light: gate lamps die one by one, then only his eyes, then dusk
		for i, l in lamps do
			local off = t > 0.3 + i * 0.16
			l.p.Material, l.p.Color = if off then Enum.Material.SmoothPlastic else Enum.Material.Neon, if off then rgb(50, 38, 40) else l.c
			if l.l then
				l.l.Enabled = not off
			end
		end
		local dim = k(t, 0.25, 0.9)
		grade.Brightness = if world then 0.015 elseif t >= 0.95 then 0 else -0.12 * dim
		grade.Contrast = if world then 0.16 else 0.1 * dim
		grade.Saturation = if world then 0.08 elseif t >= 0.95 then 0 else -0.35 * dim
		grade.TintColor = if world then rgb(214, 208, 255) else rgb(255, 255, 255):Lerp(rgb(150, 160, 220), dim)
		Lighting.ClockTime = if world then 17.85 else was.ClockTime
		Lighting.Ambient, Lighting.OutdoorAmbient = if world then rgb(84, 78, 134) else was.Ambient, if world then rgb(108, 98, 164) else was.OutdoorAmbient
		local close = t >= 4.1 and t < 4.95 -- his face stays in the shade of the hat, so the eyes burn
		red.Brightness, warm.Brightness = if not world then 0 elseif close then 0.35 else 2, if not world then 0 elseif close then 0.1 else 1
		if close then
			Lighting.Ambient, Lighting.OutdoorAmbient = rgb(50, 52, 96), rgb(58, 62, 116)
		end
		real.parts.Eyes.Color = rgb(255, 150, 30):Lerp(rgb(255, 226, 150), k(t, 4.15, 4.35) * (1 - k(t, 4.4, 4.8)))
		-- camera: hard cuts, one slow move in every shot
		local cf, fov, sharp = keep.cf, 60, 0
		local head = GATE + V3(1.7 + step * 2.6, 15.6, 0)
		if t < 0.95 then -- 1. behind you, looking down the road
			cf, fov = CFrame.lookAt(HERO + V3(9.5 - 1.2 * t, 4.6, 3.6), HERO + V3(-20, 6.5, 0)), 58
		elseif t < 2.75 then -- 2. nothing but his eyes
			cf, fov = CFrame.lookAt(VOID + V3(1.2, 13.6, -12 + 3 * k(t, 0.95, 2.75)), VOID + V3(0, 15.3, -2.4)), 38
		elseif t < 4.1 then -- 3. low over your shoulder while he stands up
			cf, fov = CFrame.lookAt(HERO + V3(7 - 1.6 * (t - 2.75), 3, 4.2), GATE + V3(0, 8.2 + 1.2 * stand, -1)), 62
		elseif t < 4.95 then -- 4. his face
			cf, fov, sharp = CFrame.lookAt(head + V3(9.5 - 2.6 * k(t, 4.1, 4.95), -1.5, 2.6), head + V3(0, -0.1, 0)), 42, 8
		else -- 5. from the ground: he is huge, you are small, his name
			cf, fov = CFrame.lookAt(HERO + V3(8.5 + 1.2 * (t - 4.95), 0.9, -8.5), GATE + V3(4, 8.6, -1)), 64
		end
		cam.CFrame, cam.FieldOfView = cf * shake(t, 2.75, 1) * shake(t, 5.15, 1.5), fov
		blur.FarIntensity, blur.FocusDistance = if sharp > 0 then 0.5 else 0, sharp
		-- picture
		local size = gui.AbsoluteSize
		local far = size.Magnitude * 1.05
		local open = if calm then 1 else k(t, 2.7, 3.15) ^ 1.6
		ring.Visible, glow.Visible = world and open < 1, world and open < 1
		ring.Size = UDim2.fromOffset(far * open, far * open)
		glow.Size = ring.Size
		edge.Thickness = 4 + 22 * (1 - open)
		fade.BackgroundTransparency = 1 - math.max(k(t, 0.82, 0.95) * (1 - k(t, 0.95, 1.25)), k(t, 2.6, 2.74) * (if world then 0 else 1), out)
		for i = 0, 1 do
			bars[i].Size = UDim2.fromScale(1, 0.1 * k(t, 0, 0.3))
		end
		local show = k(t, 5.15, 5.35) * (1 - out)
		name.TextTransparency, line.TextTransparency = 1 - show, 1 - k(t, 5.35, 5.55) * (1 - out)
		ink[1].Transparency, ink[2].Transparency = name.TextTransparency, line.TextTransparency
		name.Position = UDim2.fromScale(0.95 + 0.02 * (1 - k(t, 5.15, 5.45)), 0.79)
	end
	local t, puffed = 0, false
	while t < Scene.Length and not skip do
		local held = Run:IsStudio() and workspace:GetAttribute("LTD_SceneAt")
		if held then
			t = held :: number
		end
		frame(t)
		if not held then
			for _, s in sounds do
				if t >= s.at and not s.done then
					s.done = true
					s.s:Play()
				end
			end
			if t > 5.15 and not puffed then
				puffed = true
				dust:Emit(22)
			end
		end
		local dt = Run.RenderStepped:Wait()
		t += dt
	end
	-- everything back exactly as it was
	for n, v in was do
		(Lighting :: any)[n] = v
	end
	for _, l in lamps do
		l.p.Material, l.p.Color = Enum.Material.Neon, l.c
		if l.l then
			l.l.Enabled = true
		end
	end
	for _, g in hidden do
		g.Enabled = true
	end
	Gui.TouchControlsEnabled = sticks
	for _, o in { stage, gui, safe, grade, blur, rim, front, dust.Parent } do
		o:Destroy()
	end
	cam.CameraType, cam.CFrame, cam.FieldOfView = keep.type, keep.cf, keep.fov
	Scene.Playing = false
end
return Scene
