--!strict
-- WinSilbon: the entrance turned round. He gets up, takes a bow, his hat flies onto your head, and the whistle that killed the lamps lights them again.
-- All times fit the music in art/music_won.py: move one, move both.
local LTD = script.Parent :: any
local Rig, Art = require(LTD:WaitForChild("Rig")) :: any, require(LTD:WaitForChild("Art")) :: any
local V3, CF, rgb, rad = Vector3.new, CFrame.new, Color3.fromRGB, math.rad
local HIM, HERO = V3(-73, -1.2, 22), V3(-58, -1.2, 22)
local Win = { Length = 10.8, NameAt = 8.05, Gate = HIM, Hero = HERO }
local OFF, ON, FIT, NOTE, BANG, BEAT = 3.92, 4.86, 5.6, 6.2, 7.9, 0.4839 -- the hat leaves, lands, is pushed up; first note; the eighth note; one beat
function Win.build(c: any): (any, any)
	local S, k, mix, small, there, new, shake, calm, stage, gui, cam = c.S, c.k, c.mix, c.small, c.there, c.new, c.shake, c.calm, c.stage, c.gui, c.cam
	local grade, blur, fade, Lighting = c.grade, c.blur, c.fade, game:GetService("Lighting")
	Lighting.ExposureCompensation, Lighting.Brightness = c.light.ExposureCompensation, c.light.Brightness
	local him = Rig.make(S, (require(LTD:WaitForChild("Config")) :: any).Hard)
	him.model.Parent = stage
	local hat, big = him.parts.Hat, him.parts.Hat.Size
	local head = c.hero and c.hero:FindFirstChild("Head") :: BasePart?
	local rim = new("Attachment", {}, workspace.Terrain)
	local red = new("SpotLight", { Color = rgb(255, 150, 90), Range = 30 * S, Angle = 75, Face = Enum.NormalId.Front, Brightness = 0, Shadows = false }, rim)
	local front = new("Attachment", {}, workspace.Terrain)
	local warm = new("SpotLight", { Color = rgb(255, 204, 150), Range = 40 * S, Angle = 60, Face = Enum.NormalId.Front, Brightness = 0, Shadows = false }, front)
	local at = new("Attachment", {}, workspace.Terrain)
	local dust = new("ParticleEmitter", { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(214, 150, 104)), Size = NumberSequence.new(2 * S, 7 * S), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) }), Speed = NumberRange.new(8 * S, 16 * S), SpreadAngle = Vector2.new(180, 12), Drag = 3, Lifetime = NumberRange.new(0.7, 1.3), Rate = 0, LightInfluence = 1 }, at)
	local gold = new("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(rgb(255, 224, 120), rgb(255, 170, 60)), LightEmission = 1, LightInfluence = 0, Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8 * S), NumberSequenceKeypoint.new(1, 0) }), Speed = NumberRange.new(26 * S, 52 * S), SpreadAngle = Vector2.new(55, 55), Acceleration = V3(0, -34 * S, 0), Drag = 1.2, Lifetime = NumberRange.new(1.1, 2), RotSpeed = NumberRange.new(-200, 200), Rate = 0 }, at)
	for _, o in { rim, front, at } do
		table.insert(c.trash, o)
	end
	-- every lamp of the map, the nearest first: each note lights a few
	local lamps = {}
	for _, l in workspace.Map:GetChildren() do
		if l.Name == "Lamp_Glow" then
			table.insert(lamps, { p = l, c = l.Color, l = l:FindFirstChildWhichIsA("PointLight", true), d = (l.Position - there(HIM)).Magnitude })
		end
	end
	table.sort(lamps, function(a, b)
		return a.d < b.d
	end)
	table.insert(c.undo, function()
		for _, l in lamps do
			l.p.Material, l.p.Color = Enum.Material.Neon, l.c
			if l.l then
				l.l.Enabled = true
			end
		end
	end)
	local notes = {}
	for i = 1, 7 do
		local f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Visible = false, ZIndex = 2 }, gui)
		new("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
		notes[i] = { f = f, s = new("UIStroke", { Thickness = 4, Color = rgb(255, 222, 140) }, f), at = NOTE + 0.17 * (i - 1) }
	end
	local whistle, hit = new("Sound", { SoundId = Art.Whistle, Volume = 0.75 }, gui), new("Sound", { SoundId = "rbxassetid://107273903622125", Volume = 0.8 }, gui)
	local function say(name: string, volume: number, pitch: number?): () -> ()
		return function()
			Art.sound(name, volume, pitch)
		end
	end
	local function burst(p: Vector3, n: number): () -> ()
		return function()
			at.WorldPosition = there(p)
			gold:Emit(n)
		end
	end
	local cues = { { 1.3, say("creak", 0.35, 0.7) }, { OFF, say("twang", 0.4, 0.8) }, { ON, say("place", 0.7, 1.1) }, { ON + 0.02, say("pop", 0.5, 0.8) }, { FIT, say("pop", 0.35, 1.4) },
		{ NOTE, function()
			whistle:Play()
		end }, { BANG, function()
			hit:Play()
			c.act("cheer")
		end }, { BANG, burst(HERO + V3(0, 1, -5), 40) }, { BANG + 0.05, burst(HERO + V3(-4, 1, 9), 40) }, { BANG + 2 * BEAT, burst(HERO + V3(0, 1, 10), 30) }, { BANG + 4 * BEAT, burst(HERO + V3(0, 1, -5), 30) },
		{ 1.95, function()
			at.WorldPosition = there(HIM + V3(-1, 0.4, 0))
			dust:Emit(26)
		end } } :: any
	return function(t: number, out: number)
		local last = t >= BANG
		local up = k(t, 1.3, 2.05)
		local bow, arm = k(t, 3.35, 3.75) * (1 - k(t, 4.75, 5.4)), k(t, 3.3, 3.7) * (1 - k(t, 4.6, 5.3))
		local blow = k(t, 6.05, 6.2) * (1 - k(t, 7.5, 7.8))
		local b = (t - BANG) / BEAT -- beats of the dance
		local s, bounce = math.sin(b * math.pi), math.abs(math.sin(b * math.pi))
		-- him: flat on his back, up like a plank, bow, whistle; at the end he dances behind you
		local lie = 86 * (1 - up) - 5 * math.sin(math.pi * k(t, 2, 2.35))
		local root = CFrame.lookAt(HIM, HERO) * CF(0, 2.6 * math.sin(rad(math.max(0, lie))), 0) * CFrame.Angles(rad(lie), 0, 0)
		local p = { bow = 52 * bow - 6 * blow + math.sin(t * 2) * 0.7, nod = 26 * k(t, 2, 2.1) * (1 - k(t, 2.45, 2.75)) + 22 * bow - 14 * blow, tilt = 11 * k(t, 2.85, 3.05) * (1 - k(t, 3.25, 3.35)), armL = 8 - 34 * arm, armOut = 4 + 78 * arm, sway = -7 * arm } :: any
		if last then
			local wave = k(t, BANG, BANG + 0.25)
			root = CFrame.lookAt(HERO + V3(-4, 0.8 * bounce, 8), HERO + V3(14, 0.8 * bounce, -2))
			p = { bow = 4 - 5 * bounce, nod = -5 + 7 * bounce, tilt = 7 * s, armL = 168 * wave, armOut = -10 + 16 * s, sway = 5 * s, legL = 15 * s, legR = -15 * s }
		end
		Rig.pose(him, small(root), p)
		-- you: a small dip when the hat lands
		local dip = 0.7 * math.sin(math.pi * k(t, ON, ON + 0.22))
		c.stand(small(CFrame.lookAt(HERO - V3(0, dip, 0), if last then HERO + V3(12, -dip, -5) else HIM + V3(0, -dip, 0))))
		-- his hat: spins over and drops onto your head, too big; then it is pushed up out of your eyes
		if t >= OFF then
			local a = math.clamp((t - OFF) / (ON - OFF), 0, 1)
			local fit = k(t, FIT, FIT + 0.12)
			local wob = if t > ON then math.exp(-(t - ON) * 5) * math.sin((t - ON) * 26) * 9 else 0
			local seat = (if head then head.CFrame else small(CFrame.lookAt(HERO + V3(0, 4.6, 0), HIM))) * CF(0, (0.62 + 0.42 * fit) * S, 0.12 * S * fit) * CFrame.Angles(rad(13 * fit + wob), 0, rad(wob * 0.7)) * CF(0, 0.55 * S, 0) * him.rest.Hat.Rotation
			hat.Size = big * mix(1, 0.6, a)
			if a < 1 then
				local from = hat.CFrame
				hat.CFrame = CF(from.Position:Lerp(seat.Position, a) + V3(0, 7.5 * S * 4 * a * (1 - a), 0)) * from.Rotation:Lerp(seat.Rotation, a) * CFrame.Angles(0, if calm then 0 else math.pi * 4 * a, 0) * CFrame.Angles(rad(14 * math.sin(a * 9)), 0, 0)
			else
				hat.CFrame = seat
			end
		else
			hat.Size = big
		end
		-- light: his dusk, then one step warmer with every note
		local g = 0
		for i, n in notes do
			g += k(t, n.at, n.at + 0.1) / 7
		end
		for i, l in lamps do
			local on = t >= NOTE + 0.17 * math.floor((i - 1) / #lamps * 7)
			l.p.Material, l.p.Color = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic, if on then l.c else rgb(50, 38, 40)
			if l.l then
				l.l.Enabled = on
			end
		end
		Lighting.ClockTime = mix(17.85, 17.5, g)
		Lighting.Ambient, Lighting.OutdoorAmbient = rgb(84, 78, 134):Lerp(rgb(150, 122, 124), g), rgb(108, 98, 164):Lerp(rgb(196, 160, 156), g)
		grade.Brightness, grade.Contrast, grade.Saturation = mix(0.015, 0.03, g), 0.14, mix(0.04, 0.2, g)
		grade.TintColor = rgb(214, 208, 255):Lerp(rgb(255, 242, 220), g)
		local spot = if last then HERO + V3(-3, 0, 5) elseif t >= 4.62 and t < 6.1 then HERO - V3(0, 6, 0) else HIM
		rim.WorldCFrame = small(CFrame.lookAt(spot + V3(-8, 17, -4), spot + V3(1, 10, 0)))
		front.WorldCFrame = small(if t >= 4.62 and t < 6.1 then CFrame.lookAt(HERO + V3(-13, 7, 7), HERO + V3(0, 4, 0)) else CFrame.lookAt(spot + V3(17, 13, 8), spot + V3(1, 8.5, 0)))
		red.Brightness, warm.Brightness = if last then 0.4 else 1.7, if last then 0.5 elseif t >= 2.15 and t < 3.3 then 1.3 else 2.6
		him.parts.Eyes.Color = rgb(70, 44, 20):Lerp(rgb(255, 170, 40), k(t, 2.58, 2.72))
		-- camera
		local cf, fov, sharp = nil :: any, 56, 0
		if t < 2.15 then -- 1. behind you: is he done?
			cf, fov = CFrame.lookAt(HERO + V3(7.5 - 0.5 * t, 3.6 + 0.3 * t, 4.6), HIM + V3(0, 3.2 + 6 * up, -1)), 56
		elseif t < 3.3 then -- 2. his eyes come back
			local h = HIM + V3(1.7, 15.5, 0)
			cf, fov, sharp = CFrame.lookAt(h + V3(9 - 2 * k(t, 2.15, 3.3), -1.2, 2.8), h + V3(0, -0.3, 0)), 42, 8
		elseif t < 4.62 then -- 3. from the side: the bow, and the hat against the sky
			cf, fov = CFrame.lookAt(HIM + V3(9.5 + 0.8 * (t - 3.3), 4.2, 27), HIM + V3(8, 9.4, 0)), 50
		elseif t < 6.1 then -- 4. you
			cf, fov, sharp = CFrame.lookAt(HERO + V3(-8.4 + 0.7 * (t - 4.62), 5.2, 1.8), HERO + V3(0, 4.9, 0)), 42, 7.5
		elseif not last then -- 5. over his shoulder: the plains light up
			cf, fov = CFrame.lookAt(HIM + V3(-15 - 1.2 * (t - 6.1), 15.5, 9.5), HERO + V3(18, 1.5, -5)), 62
		else -- 6. the two of you
			cf, fov = CFrame.lookAt(HERO + V3(15.5 - 0.9 * (t - BANG), 1.9, -6.5), HERO + V3(-2, 8.4, -0.6)), 58
		end
		cam.CFrame, cam.FieldOfView = small(cf) * shake(t, BANG, 1.5) * shake(t, ON, 0.6), fov
		blur.FarIntensity, blur.FocusDistance = if sharp > 0 then 0.4 else 0, sharp * S
		local mouth = cam:WorldToViewportPoint(him.parts.Head.Position)
		for _, n in notes do
			local a = (t - n.at) / 0.6
			n.f.Visible = a > 0 and a < 1 and not last
			if n.f.Visible then
				local px = gui.AbsoluteSize.Y * (0.05 + 0.6 * a ^ 0.6)
				n.f.Position, n.f.Size, n.s.Transparency = UDim2.fromOffset(mouth.X, mouth.Y), UDim2.fromOffset(px, px), 0.2 + 0.8 * a
			end
		end
		fade.BackgroundColor3 = if t < 1 then Color3.new() else rgb(255, 246, 224)
		fade.BackgroundTransparency = 1 - math.max(1 - k(t, 0, 0.3), if last then 0.85 * (1 - k(t, BANG, BANG + 0.3)) else 0, out)
	end, cues
end
return Win
