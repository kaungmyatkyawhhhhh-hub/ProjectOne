--!strict
-- SceneSilbon: the lamps die, seven notes in the dark, only his eyes, then he stands up in the dusk.
local LTD = script.Parent :: any
local Rig = require(LTD:WaitForChild("Rig")) :: any
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local GATE, HERO, VOID = V3(-80, -1.2, 22), V3(-58, -1.2, 22), V3(-80, -80, 22) -- the void is right under him, so the lights are ready at the cut
local Scene = { Length = 7.4, NameAt = 5.72, Gate = GATE, Hero = HERO, Whistle = "rbxassetid://137113885039942", Hit = "rbxassetid://107273903622125" }
function Scene.build(c: any): (any, any)
	local S, k, mix, small, there, new, shake, calm, stage, gui, keep, was, cam = c.S, c.k, c.mix, c.small, c.there, c.new, c.shake, c.calm, c.stage, c.gui, c.keep, c.was, c.cam
	local grade, blur, fade, Lighting = c.grade, c.blur, c.fade, game:GetService("Lighting")
	-- him, on the road, and a second him in the black void
	local gala = (require(LTD:WaitForChild("Config")) :: any).Hard
	local real, dark = Rig.make(S, gala), Rig.make(S, gala)
	real.model.Parent, dark.model.Parent = stage, stage
	for n, p in dark.parts do
		if n ~= "Eyes" then
			p.Color, p.Material = Color3.new(), Enum.Material.Neon -- black neon shows no stray shine
		end
	end
	for _, d in { V3(1, 0, 0), V3(-1, 0, 0), V3(0, 1, 0), V3(0, -1, 0), V3(0, 0, 1), V3(0, 0, -1) } do
		new("Part", { Anchored = true, CanCollide = false, CastShadow = false, Color = Color3.new(), Material = Enum.Material.Neon, Size = (V3(1, 1, 1) * 120 - Vector3.new(math.abs(d.X), math.abs(d.Y), math.abs(d.Z)) * 118) * S, Position = there(VOID + V3(0, 14, 0) + d * 58) }, stage)
	end
	Rig.pose(dark, small(CF(VOID)), { nod = -10, turn = 8 })
	local lid = dark.parts.Eyes.Size
	dark.parts.Hat.Transparency = 1 -- the brim would hide his eyes
	local rim = new("Attachment", { WorldCFrame = small(CFrame.lookAt(GATE + V3(-8, 17, -3), GATE + V3(1, 11, 0))) }, workspace.Terrain)
	local red = new("SpotLight", { Color = rgb(255, 138, 78), Range = 26 * S, Angle = 75, Face = Enum.NormalId.Front, Brightness = 0, Shadows = false }, rim)
	local front = new("Attachment", { WorldCFrame = small(CFrame.lookAt(GATE + V3(13, 15, 9), GATE + V3(1, 11, 0))) }, workspace.Terrain)
	local warm = new("SpotLight", { Color = rgb(255, 190, 134), Range = 30 * S, Angle = 48, Face = Enum.NormalId.Front, Brightness = 0, Shadows = false }, front)
	local dustAt = new("Attachment", { WorldPosition = there(GATE + V3(3, 0.4, 0)) }, workspace.Terrain)
	local dust = new("ParticleEmitter", { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(196, 120, 84)), Size = NumberSequence.new(2 * S, 7 * S), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) }), Speed = NumberRange.new(8 * S, 16 * S), SpreadAngle = Vector2.new(180, 12), Drag = 3, Lifetime = NumberRange.new(0.7, 1.3), Rate = 0, LightInfluence = 1 }, dustAt)
	for _, o in { rim, front, dustAt } do
		table.insert(c.trash, o)
	end
	local lamps = {}
	for _, l in workspace.Map:GetChildren() do
		if l.Name == "Lamp_Glow" and (l.Position - there(GATE)).Magnitude < 32 * S then
			table.insert(lamps, { p = l, c = l.Color, l = l:FindFirstChildWhichIsA("PointLight", true) })
		end
	end
	table.insert(c.undo, function()
		for _, l in lamps do
			l.p.Material, l.p.Color = Enum.Material.Neon, l.c
			if l.l then
				l.l.Enabled = true
			end
		end
	end)
	-- the ring that opens the red dusk
	local ring = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Visible = false }, gui)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
	new("UIStroke", { Thickness = 2400, Color = Color3.new(), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, ring)
	local glow = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Visible = false, ZIndex = 2 }, gui)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, glow)
	local edge = new("UIStroke", { Thickness = 10, Color = rgb(255, 214, 150) }, glow)
	local notes = {} -- one ring for each of the seven notes, so a muted phone sees the whistle too
	for i = 1, 7 do
		local f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Visible = false, ZIndex = 2 }, gui)
		new("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
		notes[i] = { f = f, s = new("UIStroke", { Thickness = 2.5, Color = rgb(255, 206, 130) }, f), at = 0.95 + 0.17 * (i - 1) }
	end
	local cues = {}
	for _, q in { { 0.95, Scene.Whistle, 0.8, 1 }, { 2.75, Scene.Hit, 0.9, 1 }, { 5.72, Scene.Hit, 0.7, 1.15 }, { 6.52, Scene.Hit, 0.8, 1.05 } } do
		local s = new("Sound", { SoundId = q[2], Volume = q[3], PlaybackSpeed = q[4] }, gui)
		table.insert(cues, { q[1], function()
			s:Play()
		end })
	end
	for _, q in { { 5.72, 3.4 }, { 6.52, 6 } } do
		table.insert(cues, { q[1], function()
			dustAt.WorldPosition = there(GATE + V3(q[2], 0.4, 0))
			dust:Emit(22)
		end })
	end
	return function(t: number, out: number)
		local world = t >= 2.75 -- after the ring: red dusk
		local early = t >= 0.95 -- light and sky change while the screen is black, so nothing pops in at the cut
		-- him: bowed with the hat over his face, stands up slowly, looks at you, one step
		local stand, one, two = k(t, 2.9, 4.1), k(t, 5.35, 5.75), k(t, 6.15, 6.55)
		local step = one + two
		local w1, w2 = math.sin(math.pi * one), math.sin(math.pi * two)
		Rig.pose(real, small(CFrame.lookAt(GATE + V3(step * 2.6, 0.25 * (w1 + w2), 0), HERO + V3(0, 0.25 * (w1 + w2), 0))), {
			bow = mix(58, 2, stand) + math.sin(t * 2) * 0.7, nod = mix(30, -4, k(t, 4.2, 4.5)), tilt = 9 * k(t, 4.6, 5.1), armL = mix(38, 4, stand) - 18 * w1 + 14 * w2,
			armOut = 6 * stand, legL = 20 * w1 - 15 * w2, legR = -15 * w1 + 20 * w2, sway = math.sin(t * 1.7) * 1.2 + 2.5 * (w1 - w2) })
		-- in the dark: the lids open, one blink
		dark.parts.Eyes.Size = V3(lid.X, lid.Y * math.max(0.04, k(t, 1, 1.18) * (1 - k(t, 2.12, 2.18) * (1 - k(t, 2.2, 2.28)))), lid.Z)
		for _, p in real.parts do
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
		Lighting.ClockTime = if early then 17.85 else was.ClockTime
		Lighting.ExposureCompensation = if early then c.light.ExposureCompensation else was.ExposureCompensation
		Lighting.Ambient, Lighting.OutdoorAmbient = if early then rgb(84, 78, 134) else was.Ambient, if early then rgb(108, 98, 164) else was.OutdoorAmbient
		local close = t >= 4.15 and t < 5.25 -- his face stays in the shade of the hat, so the eyes burn
		red.Brightness, warm.Brightness = if not early then 0 elseif close then 0.9 else 1.6, if not early then 0 elseif close then 0.9 else 3.4
		front.WorldCFrame = small(CFrame.lookAt(GATE + V3(13 + step * 2.6, 15, 9), GATE + V3(1 + step * 2.6, 11, 0))) -- the light walks with him
		if close then
			Lighting.Ambient, Lighting.OutdoorAmbient = rgb(50, 52, 96), rgb(58, 62, 116)
		end
		real.parts.Eyes.Color = rgb(255, 150, 30):Lerp(rgb(255, 226, 150), k(t, 4.45, 4.6) * (1 - k(t, 4.75, 5.2)))
		-- camera: hard cuts, one slow move in every shot
		local cf, fov, sharp = keep.cf, 60, 0
		local head = GATE + V3(1.7 + step * 2.6, 15.6, 0)
		local near = 24 - 0.8 * (t - 0.95) -- every note brings him closer
		for i = 2, 7 do
			local hop = notes[i].at
			near = mix(near, near * 0.79, if calm then k(t, 0.95, 2.6) else k(t, hop, hop + 0.07))
		end
		if t < 0.95 then -- 1. behind you, looking down the road
			cf, fov = CFrame.lookAt(HERO + V3(9.5 - 1.2 * t, 4.6, 3.6), HERO + V3(-20, 6.5, 0)), 58
		elseif t < 2.75 then -- 2. nothing but his eyes
			cf, fov = CFrame.lookAt(VOID + V3(0.8, 14.6, -2.6 - near), VOID + V3(0, 15.1, -2.6)), 38
		elseif t < 4.15 then -- 3. low over your shoulder while he stands up
			cf, fov = CFrame.lookAt(HERO + V3(7 - 1.6 * (t - 2.75), 3, 4.2), GATE + V3(0, 8.2 + 1.2 * stand, -1)), 62
		elseif t < 5.25 then -- 4. his face
			cf, fov, sharp = CFrame.lookAt(head + V3(9.5 - 3.2 * k(t, 4.15, 5.25), -1.5, 2.6), head + V3(0, -0.1, 0)), 42, 8
		else -- 5. from the ground: he is huge, you are small, his name
			cf, fov = CFrame.lookAt(HERO + V3(18 - 0.7 * (t - 5.25), 3.2, -8), GATE + V3(5, 8.6 + 0.5 * step, -3.8)), 41 -- long lens: keeps you small and him huge
		end
		cam.CFrame, cam.FieldOfView = small(cf) * shake(t, 2.75, 1) * shake(t, 5.72, 1.3) * shake(t, 6.52, 1.6), fov
		blur.FarIntensity, blur.FocusDistance = if sharp > 0 then 0.5 else 0, sharp * S
		local mouth = cam:WorldToViewportPoint(there(VOID + V3(0, 14.3, -2.9)))
		for _, n in notes do
			local a = (t - n.at) / 0.6
			n.f.Visible = t < 2.7 and a > 0 and a < 1
			if n.f.Visible then
				local px = gui.AbsoluteSize.Y * (0.05 + 0.6 * a ^ 0.6)
				n.f.Position, n.f.Size, n.s.Transparency = UDim2.fromOffset(mouth.X, mouth.Y), UDim2.fromOffset(px, px), 0.2 + 0.8 * a
			end
		end
		local far = gui.AbsoluteSize.Magnitude * 1.05
		local open = if calm then 1 else k(t, 2.7, 3.15) ^ 1.6
		ring.Visible, glow.Visible = world and open < 1, world and open < 1
		ring.Size = UDim2.fromOffset(far * open, far * open)
		glow.Size = ring.Size
		edge.Thickness = 4 + 22 * (1 - open)
		fade.BackgroundTransparency = 1 - math.max(k(t, 0.82, 0.95) * (1 - k(t, 0.95, 1.25)), k(t, 2.6, 2.74) * (if world then 0 else 1), out)
	end, cues
end
return Scene
