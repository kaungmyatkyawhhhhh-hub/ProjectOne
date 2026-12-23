--!strict
-- SceneYaga: a quiet house in the snow with its back to you. It grows hen's legs, turns round (as in the old tales) and the door flies open.
local LTD = script.Parent :: any
local Hut, Art = require(LTD:WaitForChild("Hut")) :: any, require(LTD:WaitForChild("Art")) :: any
local V3, rgb = Vector3.new, Color3.fromRGB
local GATE, HERO = V3(82, -1.2, -40), V3(56, -1.2, -40)
local Scene = { Length = 8.2, NameAt = 6.15, Gate = GATE, Hero = HERO, Hit = "rbxassetid://107273903622125" }
local STEPS = { 3.05, 3.5, 3.95 } -- it turns in three stomps
function Scene.build(c: any): (any, any)
	local S, k, mix, small, there, new, shake, stage, gui, light, cam = c.S, c.k, c.mix, c.small, c.there, c.new, c.shake, c.stage, c.gui, c.light, c.cam
	local grade, blur, fade, Lighting = c.grade, c.blur, c.fade, game:GetService("Lighting")
	Lighting.ExposureCompensation, Lighting.Ambient, Lighting.OutdoorAmbient = light.ExposureCompensation, light.Ambient, light.OutdoorAmbient
	local hut = Hut.make(S)
	hut.model.Parent = stage
	-- snow heaped round the sleeping house
	local heaps = {}
	for i = 1, 9 do
		local a = i / 9 * 6.28
		local p = LTD.Models.Forest.Drift:Clone()
		p.Size *= S * (1.1 + 0.25 * math.sin(i * 2.1))
		p.Parent = stage
		heaps[i] = { p = p, at = GATE + V3(math.cos(a) * 6.4, 0.2, math.sin(a) * 6.4), yaw = -a + 1.57 }
	end
	local snowAt = new("Attachment", { WorldPosition = there(GATE) }, workspace.Terrain)
	local snow = new("ParticleEmitter", { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(244, 249, 255)), Size = NumberSequence.new(2.2 * S, 7 * S), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }), Speed = NumberRange.new(9 * S, 20 * S), SpreadAngle = Vector2.new(180, 25), Drag = 3, Lifetime = NumberRange.new(0.6, 1.3), Rate = 0, LightInfluence = 0.8 }, snowAt)
	local lampAt = new("Attachment", { WorldPosition = there(GATE) }, workspace.Terrain) -- light out of the open door
	local lamp = new("SpotLight", { Color = rgb(255, 186, 96), Range = 46 * S, Angle = 90, Face = Enum.NormalId.Front, Brightness = 0, Shadows = false }, lampAt)
	local faceAt = new("Attachment", {}, workspace.Terrain)
	local faceLight = new("SpotLight", { Color = rgb(255, 214, 160), Range = 22 * S, Angle = 60, Face = Enum.NormalId.Front, Brightness = 0, Shadows = false }, faceAt)
	for _, o in { snowAt, lampAt, faceAt } do
		table.insert(c.trash, o)
	end
	local function poof(x: number, n: number, y: number?): () -> ()
		return function()
			snowAt.WorldPosition = there(GATE + V3(x, y or 0.6, 0))
			snow:Emit(n)
		end
	end
	local function say(name: string, volume: number, pitch: number?): () -> ()
		return function()
			Art.sound(name, volume, pitch)
		end
	end
	local hit = new("Sound", { SoundId = Scene.Hit, Volume = 0.8 }, gui)
	local cues = { { 0.05, say("snow", 0.3) }, { 0.85, say("creak", 0.5, 0.8) }, { 0.9, poof(0, 10, 12) }, { 1.55, say("rise", 0.85) }, { 1.6, poof(-4, 26) }, { 2.1, poof(0, 20) }, { 2.55, poof(2, 16) },
		{ 4.75, say("door", 0.9) }, { 4.95, say("cluck", 0.7) }, { 6.15, poof(-9, 26) }, { 6.95, poof(-13, 30) }, { 6.95, say("stomp", 0.8, 0.95) },
		{ 6.15, function()
			hit:Play()
			Art.sound("stomp", 0.9)
		end } } :: any
	for i, at in STEPS do
		table.insert(cues, { at + 0.2, say("stomp", 0.75, 1.12 - 0.06 * i) })
		table.insert(cues, { at + 0.2, poof(0, 18) })
	end
	local DARK, LIT = rgb(52, 60, 86), rgb(255, 196, 104)
	local facing = CFrame.lookAt(GATE, HERO)
	return function(t: number, out: number)
		-- the hut: asleep, up on its legs, round in three steps, door, two stomps at you
		local up = k(t, 1.55, 2.7)
		local lift = -7.7 + 7.4 * up - 0.9 * math.sin(math.pi * k(t, 2.55, 2.95))
		local round, feet = 0, { L = { 0, 0, 0, 0 }, R = { 0, 0, 0, 0 } } :: any
		for i, at in STEPS do
			local a = k(t, at, at + 0.24)
			round += a / 3
			lift += 0.7 * math.sin(math.pi * a) - 0.8 * math.sin(math.pi * k(t, at + 0.2, at + 0.45))
			local f = if i % 2 == 1 then feet.L else feet.R
			f[2] += 3 * math.sin(math.pi * a)
		end
		local one, two = k(t, 5.8, 6.15), k(t, 6.6, 6.95)
		local w1, w2 = math.sin(math.pi * one), math.sin(math.pi * two)
		local go = 4.2 * (one + two)
		if t >= 5.7 then -- the feet step, the house follows
			feet.L = { -2.1 * one + 2.1 * two, 3.6 * w1, -26 * w1 }
			feet.R = { 2.1 * one - 2.1 * two, 3.6 * w2, -26 * w2 }
			lift -= 0.9 * (math.sin(math.pi * k(t, 6.1, 6.4)) + math.sin(math.pi * k(t, 6.9, 7.2))) + 0.5
		end
		local shiver = if t < 1.55 then k(t, 0.85, 0.95) * math.sin(t * 58) * 0.9 * (1 - k(t, 1.2, 1.4)) else math.sin(t * 40) * 0.6 * up * (1 - up) * 4
		local open, lean = k(t, 4.72, 4.86), k(t, 4.8, 5.05)
		Hut.pose(hut, small(facing * CFrame.new(0, 0, -go) * CFrame.Angles(0, math.rad(180 * (1 - round)), 0)), {
			lift = lift, sway = shiver + 5 * (w1 - w2), bow = 4 * math.sin(math.pi * k(t, 4.72, 5.1)) + 5 * k(t, 5.7, 5.9), footL = feet.L, footR = feet.R,
			door = open + 0.08 * math.sin((t - 4.86) * 30) * math.exp(-math.max(0, t - 4.86) * 7) * open, out = lean, lean = 14 * lean, nod = mix(-26, 6, k(t, 4.85, 5.1)) + 2 * math.sin(t * 5), look = mix(24, -4, k(t, 5.1, 5.35)), tilt = 13 * k(t, 5.3, 5.55) })
		-- the windows wake up on the last step, the door light spills out
		local lit = math.max(k(t, 4.15, 4.3) * (0.75 + 0.25 * math.sin(t * 9)), open)
		hut.parts.Glow.Color = DARK:Lerp(LIT, lit)
		hut.parts.Glow.Material = if lit > 0.05 then Enum.Material.Neon else Enum.Material.SmoothPlastic
		local yours = -go
		lampAt.WorldCFrame = small(CFrame.lookAt(GATE + V3(yours - 3, 13 + lift, 0), HERO + V3(0, 2, 0)))
		faceAt.WorldCFrame = small(CFrame.lookAt(GATE + V3(yours - 17, 14 + lift, 5), GATE + V3(yours - 5, 12.8 + lift, 0)))
		lamp.Brightness, faceLight.Brightness = 2.2 * open, 1.5 * open
		for i, h in heaps do -- the snow falls off as it gets up
			h.p.CFrame = small(CFrame.new(h.at - V3(0, 2.2 * k(t, 1.55 + i * 0.05, 2.2 + i * 0.05), 0)) * CFrame.Angles(0, h.yaw, 0))
		end
		-- light: a cloud comes over, then the warm door
		local dim = k(t, 0.2, 1.3)
		grade.Brightness, grade.Contrast, grade.Saturation = -0.05 * dim, 0.14 * dim, -0.06 * dim + 0.12 * open
		grade.TintColor = rgb(255, 255, 255):Lerp(rgb(186, 204, 250), dim * (1 - 0.35 * open))
		Lighting.Brightness = mix(light.Brightness, 1.1, dim)
		-- camera
		local cf, fov, sharp = c.keep.cf, 60, 0
		if t < 1.5 then -- 1. behind you: a house at the end of the road
			cf, fov = CFrame.lookAt(HERO + V3(-9.5 + 1.4 * t, 4.8, 4), GATE + V3(-2, 6.4, 0)), 50
		elseif t < 2.8 then -- 2. in the snow: it has feet
			cf, fov = CFrame.lookAt(GATE + V3(-11.5, 1.5 + 0.8 * up, 8.5), GATE + V3(0, 2.6 + 2.4 * up, 0.5)), 58
		elseif t < 4.45 then -- 3. low over your shoulder: it turns round
			cf, fov = CFrame.lookAt(HERO + V3(-7.5 + 1.1 * (t - 2.8), 2.6, 5), GATE + V3(0, 11.6, -0.5)), 56
		elseif t < 5.7 then -- 4. the door
			cf, fov, sharp = CFrame.lookAt(GATE + V3(-21 + 4.5 * k(t, 4.45, 5.5), 11.6, 3.4), GATE + V3(-3, 12.7, -0.2)), 40, 14
		else -- 5. from the ground: the hut is huge, you are small, her name
			cf, fov = CFrame.lookAt(HERO + V3(-14 + 0.7 * (t - 5.7), 2.6, 9), GATE + V3(-7, 10.6, 5.6)), 47
		end
		local cam2 = small(cf) * shake(t, 6.15, 1.6) * shake(t, 6.95, 1.8) * shake(t, 4.75, 0.8)
		for _, at in STEPS do
			cam2 *= shake(t, at + 0.2, 0.9)
		end
		cam.CFrame, cam.FieldOfView = cam2, fov
		blur.FarIntensity, blur.FocusDistance = if sharp > 0 then 0.35 else 0, sharp * S
		fade.BackgroundTransparency = 1 - math.max(1 - k(t, 0, 0.25), out)
	end, cues
end
return Scene
