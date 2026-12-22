--!nonstrict
-- LoadedReveal (22 Dec 2026, vault GYM ARC/VFX direction.md): the top aura roll. YOU, in the dark, being loaded:
--   0.00 you, edge-lit, seen from the side   0.35 / 0.70 / 1.05 the plate is loaded behind you piece by piece (iron, gold rim, light core);
--        every piece that locks in lights the room one step more (ember, orange, gold; it only climbs, so it never flickers)
--   1.20 the wreath swings in wide   1.40 the light is sucked in   1.58 HIT: it slams shut and the light bursts out of it (no white flash)
--   1.83 then the tier, the name, the odds and the perk under you, while the light pours down and pools at your feet
-- LoadedReveal.Play({ parent, root, look, rarity, color, name, odds, perk, result, sound = fn, skip = () -> bool, go = (() -> bool)? })
--   go: the scene is drawn behind a black cover until it says true, so your body and the light are loaded on the first frame you see
--   yields until the words are up; returns { Destroy }. A tap jumps to the hit. Reduced Motion: starts on the finished picture.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Shared = script.Parent.Parent
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local LoadedAura = require(script.Parent.LoadedAura)
local CHIP = "rbxassetid://85326621530302"
local LoadedReveal = {}
local HIT, WORDS = 1.58, 1.83
local FLY = 0.35 -- seconds a piece is on its way; it locks in at FLY * its turn
local ORDER = { PlateDark = 1, PlateGold = 2, PlateLit = 3 }
local FROM = { { Vector3.new(-9, 0.6, -2), 70, 50 }, { Vector3.new(9, 0.6, -2), -70, -50 }, { Vector3.new(0, 7.5, -1), 0, 90 } } -- where from (body heights / 4), yaw, roll
local EMBER = { [0] = Color3.fromHex("#FF6A2C"), Color3.fromHex("#FF7E36"), Color3.fromHex("#FFB566"), Color3.new(1, 1, 1) }
LoadedReveal.TimeScale = 1 -- (screenshots only)

local function lerp(a, b, t) return a + (b - a) * t end
local function out3(t) return 1 - (1 - math.clamp(t, 0, 1)) ^ 3 end

local function bodyCopy(): Model?
	local character = Players.LocalPlayer.Character
	if not character then return nil end
	local was = character.Archivable
	character.Archivable = true
	local copy = character:Clone()
	character.Archivable = was
	if not copy then return nil end
	for _, d in copy:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("ParticleEmitter") or d:IsA("Highlight") or d:IsA("Light") then d:Destroy()
		elseif d:IsA("BasePart") then d.Anchored = true end
	end
	local hum = copy:FindFirstChildOfClass("Humanoid")
	if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
	return copy
end

function LoadedReveal.Play(o)
	local New = Theme.New
	local calm = Theme.ReducedMotion()
	local def = LoadedAura.Looks[o.look]
	local own, conns, dead = {}, {}, false
	local view = New("ViewportFrame", { Name = "LoadedStage", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2,
		Ambient = Color3.new(0, 0, 0), LightColor = Color3.new(0, 0, 0), LightDirection = Vector3.new(0.5, -0.8, 1), Parent = o.parent })
	table.insert(own, view)
	local world = Instance.new("WorldModel")
	world.Parent = view
	local cam = Instance.new("Camera")
	cam.FieldOfView = 32
	cam.Parent = view
	view.CurrentCamera = cam
	-- you stand in your own copy of the stage on top, so light can fall between the plate and your back
	local you = view:Clone()
	you.Name, you.ZIndex = "LoadedYou", 4
	you:ClearAllChildren()
	you.Parent = o.parent
	table.insert(own, you)
	local youWorld, youCam = Instance.new("WorldModel"), Instance.new("Camera")
	youWorld.Parent, youCam.Parent = you, you
	youCam.FieldOfView = 32
	you.CurrentCamera = youCam
	local handle = {}
	function handle.Destroy()
		if dead then return end
		dead = true
		for _, c in conns do c:Disconnect() end
		for _, x in own do x:Destroy() end
	end

	local copy = bodyCopy()
	local s, neck = 1, Vector3.new(0, 4, 0)
	if copy then
		local root = copy:FindFirstChild("HumanoidRootPart")
		local torso = copy:FindFirstChild("UpperTorso") or copy:FindFirstChild("Torso")
		local hum = copy:FindFirstChildOfClass("Humanoid")
		copy.PrimaryPart = root
		copy:PivotTo(CFrame.new(0, hum.HipHeight + root.Size.Y / 2, 0) * CFrame.Angles(0, math.pi, 0))
		neck = torso.CFrame.Position + Vector3.new(0, torso.Size.Y * 0.5, 0)
		s = math.max(neck.Y / 4, 0.5)
		copy.Parent = youWorld
	end
	local rig = LoadedAura.Rig(o.look, 0.84 * s)
	-- (Metal has no room to reflect in here and goes brown: plain, brighter gold instead)
	for _, p in rig.pieces do
		if not p.lit then
			p.part.Material = Enum.Material.SmoothPlastic
			if p.color.R > 0.6 then p.color = p.color:Lerp(Color3.fromHex("#FFD56A"), if p.wreath then 0.3 else 0.6) end
		end
	end
	rig.model.Parent = world
	local back = CFrame.new(0, neck.Y + 0.1 * s, -1.0 * s)

	-- the light: unlit pictures placed by the stage camera, behind the plate (z 1) and between plate and body (z 3).
	-- (no Beams in a ViewportFrame, and decals in there get shaded to mud)
	local F = 0.5 / math.tan(math.rad(16)) -- screen heights per stud at 1 stud away
	local function layer(z)
		local f = New("Frame", { Name = "Light" .. z, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1), SizeConstraint = Enum.SizeConstraint.RelativeYY, ZIndex = z, Parent = o.parent })
		table.insert(own, f)
		return f
	end
	local behind, between = layer(1), layer(3)
	local function glow(on, image)
		local img = New("ImageLabel", { Name = "Glow", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Image = image, ImageTransparency = 1, Parent = on })
		return function(at, w, h, alpha, turn, tint)
			local p = cam.CFrame:PointToObjectSpace(at)
			local k = F / math.max(-p.Z, 0.1)
			img.Position, img.Size = UDim2.fromScale(0.5 + p.X * k, 0.5 - p.Y * k), UDim2.fromScale(w * k, h * k)
			img.ImageTransparency, img.Rotation = 1 - math.clamp(alpha, 0, 1), turn or 0
			img.ImageColor3 = tint or Color3.new(1, 1, 1)
		end
	end
	local K = 0.84 * s
	local pool = glow(behind, def.pool)
	local coronas = { glow(behind, def.corona[1]), glow(behind, def.corona[2]), glow(behind, def.corona[1]), glow(between, def.corona[1]) }
	local fallTop = back.Position.Y - 1.62 * K
	local falls = {}
	for _, side in { -1, 1 } do
		local clip = New("Frame", { Name = "Fall", BackgroundTransparency = 1, ClipsDescendants = true, AnchorPoint = Vector2.new(0.5, 0), Parent = behind })
		local strip = New("ImageLabel", { Name = "Strip", BackgroundTransparency = 1, Image = def.fall, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromScale(1, 3), ImageTransparency = 1, Parent = clip })
		table.insert(falls, { side = side, clip = clip, strip = strip })
	end

	-- the words, under you (never over the face)
	local words = New("CanvasGroup", { Name = "Words", BackgroundTransparency = 1, GroupTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, 52),
		Size = UDim2.fromOffset(620, 150), ZIndex = 20, Parent = o.root })
	table.insert(own, words)
	local shade = New("Frame", { Name = "Shade", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0.5), ZIndex = 5, BackgroundTransparency = 0, Visible = false, Parent = o.parent }, {
		New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 0.25), NumberSequenceKeypoint.new(1, 0) }) }) })
	table.insert(own, shade)
	Kit.RarityTag(string.upper(o.rarity), o.color, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(0, 24), ZIndex = 21, Parent = words },
		{ top = true, textSize = 15 })
	local function line(name, text, y, size, font, color)
		if not text or text == "" then return end
		Kit.Text({ Name = name, Text = text, Font = font, TextSize = size, TextColor3 = color, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, y),
			Size = UDim2.new(1, 0, 0, size + 6), ZIndex = 21, Parent = words })
	end
	line("Name", string.upper(o.name), 28, 46, "Title", Color3.fromHex("#FFF3C8"))
	line("Perk", o.perk and (string.upper(o.perk) .. "  ·  " .. string.upper(o.odds)) or o.odds, 84, 17, "Chunky", def.light)
	line("Result", o.result, 110, 15, "Chunky", Color3.fromHex("#6BE07A"))
	local wordsPop = New("UIScale", { Scale = 1, Parent = words })

	-- knurl chips thrown off by the hit: up and out, then they fall
	local chips = {}
	local function throw(n)
		if calm then return end
		if game:GetService("UserInputService").TouchEnabled then n = math.ceil(n / 2) end
		for i = 1, n do
			local a = (i / n) * math.pi * 2 + math.random() * 0.3
			local k = 8 + math.random() * 14
			local img = New("ImageLabel", { Name = "Chip", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(k, k * 1.6), Image = CHIP,
				ImageColor3 = def.chip[1]:Lerp(def.chip[2], math.random()), Rotation = math.random(-40, 40), ZIndex = 6, Parent = o.parent })
			table.insert(chips, { img = img, vx = math.cos(a) * (0.35 + math.random() * 0.35), vy = math.sin(a) * 0.5 - 0.35, spin = math.random(-160, 160), life = 0.8 + math.random() * 0.5,
				x = 0.5 + math.cos(a) * 0.12, y = 0.36 + math.sin(a) * 0.2 })
			table.insert(own, img)
		end
	end

	local t = if calm then WORDS else 0
	local clunks, struck, shown, warm = 0, false, false, 0
	local cover = o.go and New("Frame", { Name = "Cover", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 8, Parent = o.parent })
	if cover then table.insert(own, cover) end
	local function step(dt)
		if dead then return end
		if cover and o.go() then
			TweenService:Create(cover, TweenInfo.new(0.12), { BackgroundTransparency = 1 }):Play()
			cover = nil
		end
		if cover then dt = 0 elseif o.skip() and t < HIT then t = HIT end
		t += dt * LoadedReveal.TimeScale
		if t >= HIT and not struck and not cover then
			struck = true
			rig.dress(1)
			o.sound("hit")
			throw(14)
		end
		for i = 1, 3 do if t >= FLY * i and clunks < i and t < HIT then clunks = i o.sound("clunk", i) throw(4) end end
		warm += (clunks - warm) * math.min(dt * LoadedReveal.TimeScale * 14, 1) -- 0..3, a quick climb after each piece
		if not struck then
			local k = warm / 3
			view.Ambient = Color3.fromHex("#4A3D34"):Lerp(Color3.fromHex("#A08462"), k)
			view.LightColor = Color3.fromHex("#B06A3C"):Lerp(Color3.fromHex("#FFD796"), k)
			rig.dress(if clunks >= 3 then 0.8 else 0.55)
			for _, p in rig.pieces do 
				if p.lit and clunks < 3 then p.part.Color = Color3.fromHex("#C2500E") elseif p.lit then p.part.Color = p.color end
				if p.part.Name == "PlateDark" then p.part.Color = Color3.fromHex("#75675A") end -- (its real near-black can't be seen on a dark stage)
			end
		else
			-- the light itself is the flash: you go bright, then settle
			local glow = (1 - math.clamp((t - HIT) / 0.45, 0, 1)) ^ 2 * (if calm then 0 else 1)
			view.Ambient = Color3.fromHex("#CFC6B8"):Lerp(Color3.fromHex("#FFF3D8"), glow)
			view.LightColor = Color3.fromHex("#FFF6E6")
		end
		-- the wreath waits out of sight, hangs wide for a breath, then slams shut
		local open = if t < 1.20 then 2.6 elseif t < HIT - 0.05 then lerp(2.6, 1.0, out3((t - 1.20) / 0.30)) elseif t < HIT then lerp(1.0, -0.06, (t - HIT + 0.05) / 0.05)
			else -0.06 * (1 - out3((t - HIT) / 0.2))
		for _, p in rig.pieces do if p.wreath then p.part.Transparency = 1 - math.clamp((t - 1.20) / 0.12, 0, 1) end end
		rig.place(back, if t < HIT then math.max(open, 0) else open, if t < HIT then 0 else math.rad(3) * math.sin((t - HIT) * 1.2),
			if t < 1.40 then 0 elseif t < HIT then 0.4 * out3((t - 1.40) / 0.13) else open)
		for _, p in rig.pieces do
			local n = ORDER[p.part.Name]
			if n then
				local left = if t < HIT and not cover then 1 - math.clamp((t - FLY * (n - 1)) / FLY, 0, 1) else 0
				p.part.Transparency = if left == 1 then 1 else 0
				if left > 0 then
					local from, k = FROM[n], 1 - (1 - left) ^ 2 -- picks up speed all the way in, then stops dead: it locks
					local away = back * CFrame.new(from[1] * s * k) * CFrame.Angles(0, math.rad(from[2]) * k, math.rad(from[3]) * k) * back:Inverse()
					p.part.CFrame = away * p.part.CFrame
				end
			end
		end
		-- camera: low, creeping in; a short push on the hit, then still
		local push = if t < HIT then lerp(17.5, 16.2, t / HIT) else 15.2 + 0.8 * (1 - out3((t - HIT) / 0.25))
		local mid = Vector3.new(0, neck.Y - 0.75 * s, 0)
		local side = math.rad(30) * (if t < HIT then 1 - math.clamp(t / 1.45, 0, 1) ^ 0.8 else 0) -- starts beside you, square on by the breath
		cam.CFrame = CFrame.lookAt(mid + Vector3.new(math.sin(side) * push * s, -0.5 * s, math.cos(side) * push * s), mid)
		youCam.CFrame = cam.CFrame
		you.Ambient, you.LightColor = view.Ambient, view.LightColor
		-- the light: a little more with every catch, sucked in with the breath, thrown out by the hit
		local time = (t - HIT) * (if calm then 0 else 1)
		local breath = if t < HIT then math.clamp((t - 1.40) / 0.14, 0, 1) else 0
		local heat = if t < HIT then lerp(0.12 + 0.26 * warm, 0.35, breath) else 1
		local tint = if t < HIT then EMBER[math.floor(warm)]:Lerp(EMBER[math.min(math.floor(warm) + 1, 3)], warm % 1) else nil
		local blast = if t < HIT or calm then 0 else (1 - math.clamp((t - HIT) / 0.6, 0, 1)) ^ 2
		local grow = if t < HIT then lerp(0.5 + 0.13 * warm, 0.45, breath) else (1 + 0.025 * math.sin(time * 2.6)) * (0.5 + 0.5 * out3((t - HIT) / 0.10)) + 0.4 * blast
		local centre = back.Position
		for i, set in coronas do
			local wave = math.sin(time * (if i == 2 then 1.7 else 2.4) + i)
			local size = 10 * K * grow * (if i == 2 then 1 + 0.04 * wave elseif i == 3 then 0.97 else 1)
			local a = if i == 1 then 1 elseif i == 2 then 0.65 + 0.25 * wave elseif i == 3 then 0.2 + 0.15 * wave else 0.14
			set(centre, size, size, heat * a + (if i == 4 then 0.55 else 0.6) * blast, 4 * math.sin(time * 0.9) * (if i == 2 then -1 else 1), tint)
		end
		local pour = if t < HIT then 0 else out3((t - HIT) / 0.4)
		pool(Vector3.new(0, 0.05, 0), (if t < HIT then 5 + 0.6 * warm else 7.5) * s, 1.9 * s, if t < HIT then lerp(0.35 + 0.15 * warm, 0.3, breath) else math.max(pour, 0.3), 0, tint)
		for _, f in falls do
			local p = cam.CFrame:PointToObjectSpace(Vector3.new(f.side * 1.5 * s, fallTop, back.Position.Z))
			local k = F / -p.Z
			f.clip.Position, f.clip.Size = UDim2.fromScale(0.5 + p.X * k, 0.5 - p.Y * k), UDim2.fromScale(1.15 * s * k, fallTop * k * pour)
			f.strip.Position = UDim2.fromScale(0, -1.5 + (time * 0.55) % 1.5)
			f.strip.ImageTransparency = 1 - 0.95 * pour
		end
		for _, c in chips do
			c.life -= dt * LoadedReveal.TimeScale
			c.vy += 1.1 * dt * LoadedReveal.TimeScale
			c.x += c.vx * dt * LoadedReveal.TimeScale
			c.y += c.vy * dt * LoadedReveal.TimeScale
			c.img.Position = UDim2.fromScale(c.x, c.y)
			c.img.Rotation += c.spin * dt * LoadedReveal.TimeScale
			c.img.Visible = c.life > 0
		end
		if t >= WORDS and not shown and not cover then
			shown = true
			shade.Visible = true
			wordsPop.Scale = if calm then 1 else 1.18
			TweenService:Create(wordsPop, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			TweenService:Create(words, TweenInfo.new(0.1), { GroupTransparency = 0 }):Play()
		end
	end
	table.insert(conns, RunService.RenderStepped:Connect(step))
	while not shown and not dead do task.wait() end
	return handle
end
return LoadedReveal
