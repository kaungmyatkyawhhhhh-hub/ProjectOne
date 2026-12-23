--!strict
-- FX: every flash, spark, cloud, ring and shake of the match. Only on this player's screen. Pictures: art/fx/fx.py.
-- Nothing is made or destroyed during a fight, and a budget thins the small stuff out before a screen can fill up.
local V3, CF, WHITE = Vector3.new, CFrame.new, Color3.new(1, 1, 1)
local Run = game:GetService("RunService")
local Gui = game:GetService("GuiService")
local Art = require(script.Parent:WaitForChild("Art")) :: any
local FX = {}
local Pic = {
	puff = "85055923486031", star = "127976924869071", glow = "83459165849649", wave = "106725143618123", claw = "89323885253903", note = "103940004167584",
	feather = "140568505751854", chip = "102599060717330", splat = "87049424422340", crack = "78067841409036", snow = "136649095587153", sound = "80568342857691", gust = "116437874332109",
}
for k, id in Pic do
	Pic[k] = "rbxassetid://" .. id
end
FX.Pic = Pic
-- Size = { { time, studs } }, Shine = light of its own, Hot = starts white, Fall = pulled down, Must = never thinned out
local Kinds = {
	smoke = { Pic = "puff", Life = { 0.5, 0.85 }, Size = { { 0, 1.2 }, { 0.3, 2.1 }, { 1, 2.3 } }, Speed = { 3, 9 }, Spread = 180, Drag = 5, Rise = 1.5, Turn = 30, Clear = { { 0, 0.25 }, { 0.45, 0.4 }, { 1, 0.9 } } },
	glow = { Pic = "glow", Life = { 0.1, 0.1 }, Size = { { 0, 1.4 }, { 0.25, 2.5 }, { 1, 1.6 } }, Shine = 0.7, Over = 1.5, Must = true },
	star = { Pic = "star", Life = { 0.16, 0.2 }, Size = { { 0, 1 }, { 0.3, 3.4 }, { 1, 0.4 } }, Shine = 0.75, Hot = true, Over = 2, Turn = 0, Must = true },
	spark = { Pic = "glow", Life = { 0.18, 0.4 }, Size = { { 0, 0.9 }, { 1, 0 } }, Speed = { 12, 26 }, Spread = 180, Drag = 5, Fall = -28, Shine = 1, Hot = true, Along = true, Squash = -1.7 },
	rise = { Pic = "star", Life = { 0.45, 0.95 }, Size = { { 0, 0 }, { 0.2, 0.8 }, { 1, 0 } }, Speed = { 4, 11 }, Spread = 35, Drag = 2, Shine = 1, Hot = true },
	drop = { Pic = "glow", Life = { 0.35, 0.6 }, Size = { { 0, 0.85 }, { 1, 0.3 } }, Speed = { 8, 15 }, Spread = 60, Fall = -46, Shine = 0.35 },
	chip = { Pic = "chip", Life = { 0.45, 0.75 }, Size = { { 0, 0.85 }, { 0.8, 0.7 }, { 1, 0 } }, Speed = { 9, 18 }, Spread = 60, Fall = -48, Spin = 420, Grid = true },
	paper = { Pic = "chip", Life = { 0.9, 1.5 }, Size = { { 0, 0.5 }, { 0.8, 0.5 }, { 1, 0 } }, Speed = { 12, 24 }, Spread = 55, Drag = 3, Fall = -16, Spin = 420, Grid = true, Shine = 0.35 },
	note = { Pic = "note", Life = { 0.45, 0.65 }, Size = { { 0, 0.3 }, { 0.2, 1.5 }, { 0.8, 1.2 }, { 1, 0 } }, Speed = { 8, 14 }, Spread = 75, Drag = 2.5, Rise = 2, Shine = 0.5, Turn = 18 },
	feather = { Pic = "feather", Life = { 0.7, 1.1 }, Size = { { 0, 1.1 }, { 0.8, 1 }, { 1, 0 } }, Speed = { 7, 13 }, Spread = 80, Drag = 4, Fall = -5, Spin = 130, Turn = 180 },
	snow = { Pic = "snow", Life = { 0.5, 0.95 }, Size = { { 0, 0.4 }, { 0.2, 1 }, { 1, 0 } }, Speed = { 8, 18 }, Spread = 75, Drag = 4, Fall = -9, Spin = 120, Shine = 0.7 },
	splat = { Pic = "splat", Life = { 0.2, 0.26 }, Size = { { 0, 1 }, { 0.3, 3.4 }, { 1, 3.8 } }, Turn = 180, Over = 1, Clear = { { 0, 0 }, { 0.5, 0.1 }, { 1, 1 } }, Must = true },
	claw = { Pic = "claw", Life = { 0.16, 0.2 }, Size = { { 0, 1.4 }, { 0.25, 3.6 }, { 1, 4 } }, Shine = 0.9, Hot = true, Turn = 40, Over = 2, Clear = { { 0, 0 }, { 0.45, 0 }, { 1, 1 } }, Must = true },
} :: any
local function range(a: { number }?): NumberRange
	return if a then NumberRange.new(a[1], a[2]) else NumberRange.new(0)
end
local function line(points: any, times: number): NumberSequence
	local k = {}
	for i, q in points do
		k[i] = NumberSequenceKeypoint.new(q[1], math.min(10, q[2] * times))
	end
	return NumberSequence.new(k)
end
local home = Instance.new("Folder")
home.Name = "LTD_FX"
home.Parent = workspace
for name, d in Kinds do
	d.list, d.at = {}, 0
	for i = 1, 6 do
		local a, e = Instance.new("Attachment"), Instance.new("ParticleEmitter")
		a.Parent = workspace.Terrain
		e.Name, e.Rate, e.Texture, e.Lifetime, e.Speed = name, 0, Pic[d.Pic], range(d.Life), range(d.Speed)
		e.SpreadAngle, e.Drag, e.Acceleration = Vector2.new(d.Spread or 0, d.Spread or 0), d.Drag or 0, V3(0, d.Fall or d.Rise or 0, 0)
		e.LightEmission, e.LightInfluence, e.ZOffset = d.Shine or 0, if d.Shine then 0 else 0.55, d.Over or 0
		e.Rotation, e.RotSpeed = NumberRange.new(-(d.Turn or 0), d.Turn or 0), NumberRange.new(-(d.Spin or 0), d.Spin or 0)
		e.Transparency = if d.Clear then line(d.Clear, 1) else NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0), NumberSequenceKeypoint.new(1, 1) })
		if d.Along then
			e.Orientation, e.Squash = Enum.ParticleOrientation.VelocityParallel, NumberSequence.new(d.Squash)
		end
		if d.Pic == "puff" then
			e.FlipbookLayout, e.FlipbookMode = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot
		elseif d.Grid then
			e.FlipbookLayout, e.FlipbookMode, e.FlipbookStartRandom, e.FlipbookFramerate = Enum.ParticleFlipbookLayout.Grid2x2, Enum.ParticleFlipbookMode.Loop, true, NumberRange.new(0)
		end
		e.Parent = a
		d.list[i] = { a = a, e = e }
	end
end
FX.load, FX.slow = 0, 0 -- how much was sent lately, how far behind the screen is (0 to 1)
local FULL = 150
-- way = they fly in this direction instead of everywhere
function FX.emit(kind: string, pos: Vector3, color: Color3?, n: number?, size: number?, way: Vector3?)
	local d = Kinds[kind]
	local many = n or 1
	if not d.Must then
		local room = math.clamp(1.25 - FX.load / FULL, 0.12, 1) * (1 - 0.6 * FX.slow)
		many = math.floor(many * room + math.random())
	end
	if many < 1 then
		return
	end
	FX.load += many
	d.at = d.at % #d.list + 1
	local q = d.list[d.at]
	local c = color or WHITE
	if way then
		local side = if math.abs(way.Y) > 0.95 then V3(1, 0, 0) else way:Cross(V3(0, 1, 0)).Unit
		q.a.WorldCFrame = CFrame.fromMatrix(pos, side, way.Unit)
	else
		q.a.WorldCFrame = CF(pos)
	end
	local wide = if way then 24 else d.Spread or 0
	if q.wide ~= wide then
		q.wide, q.e.SpreadAngle = wide, Vector2.new(wide, wide)
	end
	q.e.Color = if d.Hot then ColorSequence.new(c:Lerp(WHITE, 0.4), c) else ColorSequence.new(c)
	q.e.Size = line(d.Size, size or 1)
	q.e:Emit(many)
end
-- things that take time: step(age) -> still alive
local jobs = {}
local function job(step: (number) -> boolean)
	table.insert(jobs, { t = 0, step = step })
end
function FX.after(time: number, f: () -> ())
	job(function(t: number)
		if t < time then
			return true
		end
		f()
		return false
	end)
end
-- pictures flat on the ground, any size: shock rings, juice, cracks
local flats, FAR = {}, CF(0, -220, 0)
function FX.ground(pic: string, pos: Vector3, from: number, to: number, time: number, color: Color3, clear: number?, hold: number?)
	local p = table.remove(flats)
	if not p then
		if #home:GetChildren() > 40 then
			return
		end
		p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
		local d = Instance.new("Decal")
		d.Name, d.Face, d.Parent = "Pic", Enum.NormalId.Top, p
		p.Parent = home
	end
	local d = p.Pic
	local low, keep = clear or 0, hold or 0
	d.Texture, d.Color3, d.Transparency = Pic[pic], color, 1
	p.CFrame = CF(pos) * CFrame.Angles(0, math.random() * 6.28, 0)
	job(function(t: number)
		local a = math.min(1, t / time)
		local r = from + (to - from) * (1 - (1 - a) ^ 3)
		p.Size = V3(r * 2, 0.05, r * 2)
		local fade = if keep > 0 then math.clamp((t - keep) / 0.6, 0, 1) else a * a
		d.Transparency = low + (1 - low) * fade
		if (keep > 0 and t >= keep + 0.6) or (keep == 0 and a >= 1) then
			p.CFrame = FAR
			table.insert(flats, p)
			return false
		end
		return true
	end)
end
-- a short light on the ground around it
local lights, lightAt = {}, 0
for i = 1, 4 do
	local a, l = Instance.new("Attachment"), Instance.new("PointLight")
	a.Parent = workspace.Terrain
	l.Enabled, l.Shadows, l.Parent = false, false, a
	lights[i] = { a = a, l = l, id = 0 }
end
function FX.light(pos: Vector3, color: Color3, reach: number, power: number, time: number)
	lightAt = lightAt % #lights + 1
	local q = lights[lightAt]
	q.id += 1
	local id = q.id
	q.a.WorldPosition, q.l.Color, q.l.Range, q.l.Enabled = pos, color, reach, true
	job(function(t: number)
		if q.id ~= id then
			return false
		end
		q.l.Brightness = power * (1 - t / time)
		if t >= time then
			q.l.Enabled = false
			return false
		end
		return true
	end)
end
-- a tail behind anything that flies. Call with nil to stop it
function FX.tail(p: BasePart, color: Color3?, width: number?)
	local t = p:FindFirstChild("Tail") :: any
	if not color then
		if t then
			t.Enabled = false
			t:Clear()
		end
		return
	end
	if not t then
		t = Instance.new("Trail")
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Name, b.Name, a.Parent, b.Parent = "A", "B", p, p
		t.Name, t.Attachment0, t.Attachment1, t.FaceCamera, t.LightEmission, t.LightInfluence, t.Lifetime, t.MinLength = "Tail", a, b, true, 0.8, 0, 0.16, 0.05
		t.WidthScale, t.Transparency = NumberSequence.new(1, 0.1), NumberSequence.new(0.1, 1)
		t.Parent = p
	end
	local w = (width or 0.8) / 2
	t.Attachment0.Position, t.Attachment1.Position = V3(-w, 0, 0), V3(w, 0, 0)
	t.Color = ColorSequence.new((color :: Color3):Lerp(WHITE, 0.55), color :: Color3)
	t:Clear()
	t.Enabled = true
end
-- a streak from the attacker to the one it hits: who did that is always clear
local bolts, boltAt = {}, 0
for i = 1, 10 do
	local a, b, m = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
	a.Parent, b.Parent = workspace.Terrain, workspace.Terrain
	m.Attachment0, m.Attachment1, m.FaceCamera, m.LightEmission, m.LightInfluence, m.Segments, m.Enabled = a, b, true, 0.8, 0, 6, false
	m.Parent = home
	bolts[i] = { a = a, b = b, m = m, id = 0 }
end
function FX.bolt(from: Vector3, to: Vector3, color: Color3, width: number)
	boltAt = boltAt % #bolts + 1
	local q = bolts[boltAt]
	q.id += 1
	local id = q.id
	q.b.WorldPosition, q.m.Color, q.m.Enabled = to, ColorSequence.new(color, color:Lerp(WHITE, 0.6)), true
	job(function(t: number)
		if q.id ~= id then
			return false
		end
		local a = t / 0.14
		if a >= 1 then
			q.m.Enabled = false
			return false
		end
		q.a.WorldPosition = from:Lerp(to, a * 0.85) -- its end runs after its head
		q.m.Width0, q.m.Width1 = 0, width * (1 - a * a)
		q.m.Transparency = NumberSequence.new(0.7, 0.05 + 0.5 * a)
		return true
	end)
end
-- the camera kicks a little. Only for heavy things, and never for people who turned motion down
local kick, clock = 0, 0
function FX.shake(power: number)
	if not Gui.ReducedMotionEnabled then
		kick = math.max(kick, math.min(power, 0.8))
	end
end
Run:BindToRenderStep("LTD_Shake", Enum.RenderPriority.Camera.Value + 1, function(dt: number)
	if kick > 0.01 then
		clock += dt
		kick *= math.exp(-dt * 7)
		local cam = workspace.CurrentCamera
		if cam.CameraType == Enum.CameraType.Custom then
			cam.CFrame *= CF(math.noise(clock * 24, 1) * kick, math.noise(clock * 24, 9) * kick, 0)
		end
	end
end)
-- +coins, right where it was earned. Kills close together become one number
local pops = {} :: any
local popGui = Instance.new("ScreenGui")
popGui.Name, popGui.ResetOnSpawn, popGui.DisplayOrder, popGui.IgnoreGuiInset = "LTD_Coins", false, -5, true
popGui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
for i = 1, 4 do
	local row, img, txt = Instance.new("Frame"), Instance.new("ImageLabel"), Instance.new("TextLabel")
	row.Visible, row.BackgroundTransparency, row.AnchorPoint = false, 1, Vector2.new(0.5, 0.5)
	img.Size, img.Position, img.BackgroundTransparency, img.SizeConstraint = UDim2.fromScale(0.95, 0.95), UDim2.fromScale(0.02, 0.02), 1, Enum.SizeConstraint.RelativeYY
	Art.icon(img, "Coin")
	txt.Size, txt.Position, txt.BackgroundTransparency, txt.TextScaled, txt.TextXAlignment, txt.TextColor3 = UDim2.fromScale(0.6, 0.86), UDim2.fromScale(0.4, 0.07), 1, true, Enum.TextXAlignment.Left, Color3.fromRGB(255, 226, 92)
	txt.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
	local s = Instance.new("UIStroke")
	s.Thickness, s.Color, s.Parent = 2, Color3.fromRGB(40, 24, 12), txt
	img.Parent, txt.Parent, row.Parent = row, row, popGui
	pops[i] = { row = row, img = img, txt = txt, s = s, age = 9, sum = 0, pos = V3() }
end
function FX.coins(pos: Vector3, n: number)
	local old = pops[1]
	for _, q in pops do
		if q.age < 0.6 and (q.pos - pos).Magnitude < 18 then
			q.sum += n
			q.age, q.txt.Text = 0.04, "+" .. q.sum
			return
		end
		if q.age > old.age then
			old = q
		end
	end
	old.age, old.sum, old.pos, old.txt.Text = 0, n, pos, "+" .. n
end
-- a line round the boss, so you never lose him in the fight. Something heavy lights him up for a moment, but he stays readable
local flash = Instance.new("Highlight")
flash.Enabled, flash.OutlineTransparency, flash.OutlineColor, flash.FillTransparency, flash.FillColor, flash.DepthMode, flash.Parent = false, 1, Color3.fromRGB(196, 130, 255), 1, Color3.fromRGB(240, 222, 255), Enum.HighlightDepthMode.Occluded, home
local flashAt, struck, lined = 9, nil :: any, nil :: any
function FX.outline(m: Instance?)
	lined = m
end
function FX.flash(m: Instance)
	if flashAt > 0.45 then
		flashAt, struck = 0, m
	end
end
local mean = 1 / 60
function FX.step(dt: number)
	mean += (dt - mean) * 0.03
	FX.slow = math.clamp((mean - 1 / 45) / (1 / 25 - 1 / 45), 0, 1)
	FX.load = math.max(0, FX.load - dt * 260)
	for i = #jobs, 1, -1 do
		local j = jobs[i]
		j.t += dt
		if not j.step(j.t) then
			jobs[i] = jobs[#jobs]
			jobs[#jobs] = nil
		end
	end
	flashAt += dt
	local hot = flashAt < 0.13
	local on = if hot then struck else lined
	flash.FillTransparency = if hot then 0.62 + 0.38 * flashAt / 0.13 else 1
	if flash.Adornee ~= on then
		flash.Adornee, flash.Enabled = on, on ~= nil
	end
	flash.OutlineTransparency = if lined then 0.1 else 1
	for _, q in pops do
		if q.age < 0.85 or q.row.Visible then
			q.age += dt
			local a = q.age / 0.85
			local cam = workspace.CurrentCamera
			local at = cam:WorldToViewportPoint(q.pos + V3(0, 3.8 + 2 * (1 - (1 - math.min(1, a)) ^ 2), 0))
			local h = math.clamp(cam.ViewportSize.Y * 0.05, 20, 46) -- readable on a phone, never huge
			local big = if q.age < 0.16 then 0.55 + 0.75 * math.sin(q.age / 0.16 * 2.2) else 1.15 - 0.15 * math.min(1, (q.age - 0.16) / 0.1)
			q.row.Visible = at.Z > 0 and a < 1
			q.row.Position, q.row.Size = UDim2.fromOffset(at.X, at.Y), UDim2.fromOffset(h * 2.6 * big, h * big)
			local c = math.clamp((a - 0.7) / 0.3, 0, 1)
			q.img.ImageTransparency, q.txt.TextTransparency, q.s.Transparency = c, c, c
		end
	end
end
task.spawn(function() -- the pictures are there before the first shot
	local list = {}
	for _, id in Pic do
		local i = Instance.new("ImageLabel")
		i.Image = id
		table.insert(list, i)
	end
	for _, id in { Art.Bodies, Art.Atlas2, Art.Cards.Silbon, Art.Cards.Yaga, Art.Maps.Plains, Art.Maps.Forest, Art.Maps.Lobby } do
		local i = Instance.new("ImageLabel")
		i.Image = id
		table.insert(list, i)
	end
	game:GetService("ContentProvider"):PreloadAsync(list)
end)
return FX
