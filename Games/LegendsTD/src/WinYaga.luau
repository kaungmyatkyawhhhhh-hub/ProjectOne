--!strict
-- WinYaga: the hut lies in the snow with its doors shut. She peeps out, you jump on the roof, and it gets up and runs with you.
-- All times fit the music in art/music_won.py: move one, move both.
local LTD = script.Parent :: any
local Hut, Art = require(LTD:WaitForChild("Hut")) :: any, require(LTD:WaitForChild("Art")) :: any
local V3, CF, rgb, rad = Vector3.new, CFrame.new, Color3.fromRGB, math.rad
local HOME, HERO, ROOF = V3(76, -1.2, -40), V3(59, -1.2, -40), V3(0, 22.8, -1.5)
local Win = { Length = 10.8, NameAt = 7.75, Gate = HOME, Hero = HERO }
local JUMP, LAND, RISE, RUN, BANG, BEAT = 3.9, 4.9, 5.4, 6.2, 7.6, 0.4
function Win.build(c: any): (any, any)
	local S, k, mix, small, there, new, shake, calm, stage, gui, light, cam = c.S, c.k, c.mix, c.small, c.there, c.new, c.shake, c.calm, c.stage, c.gui, c.light, c.cam
	local grade, blur, fade, Lighting = c.grade, c.blur, c.fade, game:GetService("Lighting")
	Lighting.ExposureCompensation, Lighting.Ambient, Lighting.OutdoorAmbient = light.ExposureCompensation, light.Ambient, light.OutdoorAmbient
	local hut = Hut.make(S)
	hut.model.Parent = stage
	local at = new("Attachment", {}, workspace.Terrain)
	local snow = new("ParticleEmitter", { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(244, 249, 255)), Size = NumberSequence.new(2.2 * S, 7 * S), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }), Speed = NumberRange.new(9 * S, 20 * S), SpreadAngle = Vector2.new(180, 25), Drag = 3, Lifetime = NumberRange.new(0.6, 1.3), Rate = 0, LightInfluence = 0.8 }, at)
	local gold = new("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(rgb(255, 224, 120), rgb(255, 170, 60)), LightEmission = 1, LightInfluence = 0, Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.1 * S), NumberSequenceKeypoint.new(1, 0) }), Speed = NumberRange.new(34 * S, 64 * S), SpreadAngle = Vector2.new(50, 50), Acceleration = V3(0, -34 * S, 0), Drag = 1.2, Lifetime = NumberRange.new(1.2, 2.2), RotSpeed = NumberRange.new(-200, 200), Rate = 0 }, at)
	local lampAt = new("Attachment", {}, workspace.Terrain)
	local lamp = new("SpotLight", { Color = rgb(255, 196, 110), Range = 34 * S, Angle = 70, Face = Enum.NormalId.Front, Brightness = 0, Shadows = false }, lampAt)
	local youAt = new("Attachment", {}, workspace.Terrain)
	local you = new("SpotLight", { Color = rgb(255, 226, 190), Range = 34 * S, Angle = 50, Face = Enum.NormalId.Front, Brightness = 0, Shadows = false }, youAt)
	for _, o in { at, lampAt, youAt } do
		table.insert(c.trash, o)
	end
	local where = HOME -- the hut now
	local function puff(what: any, n: number, off: Vector3): () -> ()
		return function()
			at.WorldPosition = there(where + off)
			what:Emit(n)
		end
	end
	local function say(name: string, volume: number, pitch: number?): () -> ()
		return function()
			Art.sound(name, volume, pitch)
		end
	end
	local hit = new("Sound", { SoundId = "rbxassetid://107273903622125", Volume = 0.8 }, gui)
	local cues = { { 0.05, say("snow", 0.3) }, { 2.1, say("creak", 0.4, 1.1) }, { 3.32, say("door", 0.7) }, { 3.5, say("cluck", 0.5) }, { JUMP, say("jump", 0.7) }, { JUMP, function()
			c.act("jump")
		end }, { LAND, say("stomp", 0.6, 1.1) }, { LAND, puff(snow, 24, V3(0, 14.5, 0)) }, { LAND, function()
			c.act("idle")
		end }, { RISE, say("rise", 0.6, 1.5) }, { RISE, puff(snow, 34, V3(0, 0.6, 0)) }, { 5.95, say("cluck", 0.7, 1.15) },
		{ BANG, function()
			hit:Play()
			Art.sound("stomp", 0.8)
			c.act("cheer")
		end }, { BANG, puff(snow, 30, V3(0, 0.6, 0)) }, { BANG, puff(gold, 45, V3(-8, 2, 9)) }, { BANG + 0.05, puff(gold, 45, V3(-8, 2, -9)) }, { BANG + 1.6, puff(gold, 40, V3(-8, 2, 9)) }, { BANG + 2.4, puff(gold, 40, V3(-8, 2, -9)) } } :: any
	for i = 0, 3 do
		table.insert(cues, { RUN + 0.1 + i * 0.34, say("stomp", 0.55, 1.15) })
		table.insert(cues, { RUN + 0.1 + i * 0.34, puff(snow, 16, V3(0, 0.6, 0)) })
	end
	for i = 1, 7 do
		table.insert(cues, { BANG + i * BEAT, say("stomp", 0.3, 1.25) })
	end
	local DARK, LIT = rgb(52, 60, 86), rgb(255, 196, 104)
	return function(t: number, out: number)
		local last = t >= BANG
		-- the hut: slumped, up with a hop, a run, a dance
		local up = k(t, RISE, RISE + 0.6)
		local phase = 9.24 * math.clamp((t - RUN) / (BANG - RUN), 0, 1)
		local go = 1.7 * phase
		where = HOME - V3(go, 0, 0)
		local b = (t - BANG) / BEAT
		local s, bounce = math.sin(b * math.pi), math.abs(math.sin(b * math.pi))
		local crack, open = 0.34 * k(t, 2.1, 2.3), k(t, 3.32, 3.46)
		local lean = k(t, 3.36, 3.65)
		local land = math.sin(math.pi * k(t, LAND, LAND + 0.3))
		local follow = k(t, JUMP, JUMP + 0.5) * (1 - k(t, RISE + 0.1, RISE + 0.5)) -- she looks where you went
		local p = {
			lift = mix(-7.4, -0.8, up) + 1.6 * math.sin(math.pi * k(t, RISE + 0.35, RISE + 0.75)) - 1 * land + 0.25 * math.sin(t * 1.8) * (1 - up), sway = 7 * (1 - up) + 4 * land + math.sin(t * 38) * 1.2 * up * (1 - up) * 4, bow = -6 * (1 - up),
			door = math.max(crack, open), out = math.max(0.5 * k(t, 2.05, 2.3), lean), lean = 14 * lean * (1 - 0.6 * follow), nod = 4 * lean - 34 * follow, look = 24 * math.sin(k(t, 2.45, 3.2) * math.pi * 2) + 12 * follow, tilt = 12 * k(t, 3.55, 3.75) * (1 - follow) } :: any
		if t >= RUN and not last then
			p.footL, p.footR = Hut.step(phase, 2.6, 2.8), Hut.step(phase + math.pi, 2.6, 2.8)
			p.lift, p.sway, p.bow, p.nod = -1 + 1.1 * math.abs(math.sin(phase)), 5 * math.sin(phase), 7, 7 * math.sin(phase * 2)
		elseif last then -- one foot, the other foot
			p = { lift = -1.6 + 1.9 * bounce, sway = 6 * s, yaw = 9 * math.sin(b * math.pi / 2), bow = 3 - 4 * bounce, door = 1, out = 1, lean = 12, nod = 9 * bounce - 6, tilt = 10 * s, look = -6,
				footL = { 0, 3 * math.max(0, s), -14 * math.max(0, s) }, footR = { 0, 3 * math.max(0, -s), -14 * math.max(0, -s) } }
		end
		Hut.pose(hut, small(CFrame.lookAt(where, where - V3(10, 0, 0))), p)
		-- you: on the road, over in a turn, on the ridge
		local ridge = hut.parts.Roof.CFrame * hut.rest.Roof:Inverse() * CF(ROOF * S)
		if t < JUMP then
			c.stand(small(CFrame.lookAt(HERO - V3(0, 0.6 * k(t, JUMP - 0.2, JUMP - 0.05), 0), HOME)))
		elseif t < LAND then
			local a = (t - JUMP) / (LAND - JUMP)
			c.stand(CF(there(HERO):Lerp(ridge.Position, a) + V3(0, 11 * S * 4 * a * (1 - a), 0)) * c.to.Rotation * CFrame.Angles(0, -math.pi / 2 + math.pi * (if calm then a else 3 * a), 0) * CF(0, 2.7 * S, 0) * CFrame.Angles(if calm then 0 else -2 * math.pi * k(a, 0.15, 0.85), 0, 0) * CF(0, -2.7 * S, 0))
		else
			c.stand(ridge * CF(0, 0.3 * bounce * S * (if last then 3 else 0), 0))
		end
		-- light: a grey morning, then the windows and the sun
		local g = k(t, RISE, RUN)
		local lit = math.max(0.5 * crack, 0.8 * open, g)
		hut.parts.Glow.Color = DARK:Lerp(LIT, lit)
		hut.parts.Glow.Material = if lit > 0.05 then Enum.Material.Neon else Enum.Material.SmoothPlastic
		lampAt.WorldCFrame = small(CFrame.lookAt(where + V3(-19, 9, 7), where + V3(-3, 12 + p.lift, 0)))
		lamp.Brightness = 0.5 + 1.2 * lit
		youAt.WorldCFrame = small(CFrame.lookAt(where + V3(-16, 25, 12), where + V3(-1, 23.5 + (p.lift or 0), 0)))
		you.Brightness = if t >= LAND then 3 else 0
		Lighting.Brightness = mix(1.2, light.Brightness, g)
		grade.Brightness, grade.Contrast, grade.Saturation = mix(-0.03, 0.02, g), 0.12, mix(-0.1, 0.18, g)
		grade.TintColor = rgb(190, 206, 250):Lerp(rgb(255, 250, 238), g)
		-- camera
		local cf, fov, sharp = nil :: any, 56, 0
		if t < 2 then -- 1. behind you: a tired house
			cf, fov = CFrame.lookAt(HERO + V3(-8 + 0.5 * t, 4.4, 4.6), HOME + V3(-2, 6.4, -1)), 54
		elseif t < 3.75 then -- 2. who is there
			cf, fov, sharp = CFrame.lookAt(HOME + V3(-15.4 + 1.8 * k(t, 2, 3.7), 6.2, 2.4), HOME + V3(-4, 5.2, -0.3)), 50, 10
		elseif t < RISE - 0.05 then -- 3. from the side: over you go
			cf, fov = CFrame.lookAt(HOME + V3(-11, 4.6, 25), HOME + V3(-7.5, 11.5 + 1.5 * k(t, JUMP, LAND), 0)), 68
		elseif t < RUN then -- 4. in the snow: legs
			cf, fov = CFrame.lookAt(HOME + V3(-17, 1.6, 11), HOME + V3(-1, 6 + 7.5 * up, 0)), 66
		elseif not last then -- 5. beside the hut as it runs
			cf, fov = CFrame.lookAt(where + V3(-13, 4.6, 25), where + V3(-3, 14, 0)), 68
		else -- 6. from the ground: the hut, and you on top
			cf, fov = CFrame.lookAt(where + V3(-25 + 0.8 * (t - BANG), 5, 9), where + V3(0, 14.9, 5.2)), 73
		end
		cam.CFrame, cam.FieldOfView = small(cf) * shake(t, BANG, 1.7) * shake(t, LAND, 1), fov
		blur.FarIntensity, blur.FocusDistance = if sharp > 0 then 0.35 else 0, sharp * S
		fade.BackgroundColor3 = if t < 1 then Color3.new() else rgb(255, 250, 238)
		fade.BackgroundTransparency = 1 - math.max(1 - k(t, 0, 0.3), if last then 0.85 * (1 - k(t, BANG, BANG + 0.3)) else 0, out)
	end, cues
end
return Win
