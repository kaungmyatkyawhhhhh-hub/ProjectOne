-- FirstMinuteFX (ReplicatedStorage.Shared.VFX.FirstMinuteFX), 26 Dec 2026. Client only: how the new first minute LOOKS
-- (plan: Progress/2026-12-25 New first minute (design).md; owner: "Yes, build it"). One call per moment:
--   FX.Rep(character, { n = 1..10, coins = 12?, good = true?, left = Vector3?, right = Vector3? })   at the TOP of the lift
--   GrowthFX.Play({ first = true, onGrow = ... })            the first growth (growth_edits.luau calls FX.Before / :Reveal)
--   FX.NedLoses(character, ned, { coins = 40?, counter = GuiObject?, onCoin = f(i, of)?, done = f()? })
--   FX.Clear()                                               the player walked off for good, or the first minute is over
-- Switch: every call does nothing (returns false / nil) unless the LocalPlayer has the attribute FirstMinute = true.
-- Honest coins: they are only drawn when `coins` is a number above 0, the amount the server really paid.
-- Rules: nothing over the face (coins and sparks start at the bar's ends and go outward), no white screen, no camera shake
-- here, Reduced Motion: no spinning, no sliding, no camera move; half the pieces on a weak phone. Pictures: VFX Pack TU, by id.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local player = Players.LocalPlayer

local FX = {}
FX.Count = {} -- [moment] = times played (the checks read it)
local C = Color3.fromRGB
local GOLD, PALE, STEEL, DUST = C(255, 200, 70), C(255, 240, 200), C(196, 204, 216), C(150, 152, 160)
local TEX = { coin = 79545767470771, puff = 16867344972, streak = 11200374925, chip = 98755040853572, glint = 12386386944,
	glow = 13580351149, ring = 9973574373, star = 13030806457 }
FX.TEX = TEX
local function id(n: number): string return "rbxassetid://" .. string.format("%d", n) end
function FX.Images(): { string }
	local list = {}
	for _, n in pairs(TEX) do table.insert(list, id(n)) end
	return list
end
-- load the pictures ahead (while PLAY waits for the bench); yields
function FX.Warm()
	local list = {}
	for _, picture in ipairs(FX.Images()) do
		local d = Instance.new("Decal")
		d.Texture = picture
		table.insert(list, d)
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
end
function FX.On(): boolean return player ~= nil and player:GetAttribute("FirstMinute") == true end

local function calm(): boolean
	local ok, Theme = pcall(require, Shared.UI.Theme)
	return ok and Theme.ReducedMotion ~= nil and Theme.ReducedMotion() == true
end
local function low(): boolean
	local ok, LowEnd = pcall(require, Shared.LowEnd)
	if ok and LowEnd.IsLowEnd() then return true end
	local okQ, q = pcall(function() return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value end)
	return okQ and q > 0 and q <= 3
end

-- the layers. n = pieces per place at full strength, grid = flipbook, speed / size in studs, life in seconds (all < 1 s for reps)
FX.Layers = {
	-- both ends of the bar; Right = outward along the bar
	Rep = {
		{ tex = "puff", n = 5, grid = 4, life = { 0.4, 0.7 }, speed = { 3, 7 }, drag = 5, up = 2, spread = 40, spinAt = 180,
			size = { { 0, 0.5 }, { 0.4, 1.3 }, { 1, 1.7 } }, fade = { { 0, 0.35 }, { 0.4, 0.55 }, { 1, 1 } }, colors = { STEEL, DUST }, le = 0.1, br = 1.2 },
		{ tex = "streak", n = 9, life = { 0.18, 0.4 }, speed = { 10, 20 }, drag = 4, up = -30, spread = 38, along = true, calm = true,
			size = { { 0, 0.95 }, { 1, 0.05 } }, fade = { { 0, 0 }, { 0.6, 0.1 }, { 1, 1 } }, colors = { PALE, GOLD }, le = 1, br = 3 },
		{ tex = "chip", n = 3, grid = 8, life = { 0.4, 0.65 }, speed = { 7, 12 }, up = -45, spread = 45, spin = 300,
			size = { { 0, 0.32 }, { 0.8, 0.3 }, { 1, 0 } }, colors = { STEEL }, le = 0.2, br = 1.8 },
		{ tex = "glint", n = 1, life = { 0.22, 0.26 }, speed = { 0, 0 }, calm = true, whole = true,
			size = { { 0, 0.4 }, { 0.35, 2.4 }, { 1, 0 } }, fade = { { 0, 0.2 }, { 0.35, 0.05 }, { 1, 1 } }, colors = { PALE }, le = 1, br = 2 },
	},
	-- from the feet of the new body, along the floor and up its sides
	Grow = {
		{ tex = "puff", n = 16, grid = 4, life = { 0.7, 1.2 }, speed = { 11, 17 }, drag = 3, up = 1.5, flat = true, spinAt = 180, calm = true,
			size = { { 0, 0.8 }, { 0.4, 2.2 }, { 1, 3.2 } }, fade = { { 0, 0.4 }, { 0.4, 0.6 }, { 1, 1 } }, colors = { STEEL, DUST }, le = 0.1, br = 1.2 },
		{ tex = "streak", n = 18, life = { 0.35, 0.7 }, speed = { 16, 30 }, drag = 3, up = -6, flat = true, tilt = true, along = true,
			size = { { 0, 1.8 }, { 1, 0.05 } }, fade = { { 0, 0.1 }, { 0.5, 0.1 }, { 1, 1 } }, colors = { PALE, GOLD }, le = 1, br = 3 },
		{ tex = "chip", n = 8, grid = 8, life = { 0.6, 1 }, speed = { 12, 20 }, up = -34, flat = true, tilt = true, spin = 300,
			size = { { 0, 0.4 }, { 0.8, 0.36 }, { 1, 0 } }, colors = { STEEL, GOLD }, le = 0.3, br = 2 },
	},
	-- the second beat, close up: gold dust drifts up BEHIND the new body while the two are compared
	Rise = {
		{ tex = "glow", n = 14, life = { 1.2, 2 }, speed = { 1.2, 2.6 }, rise = true, box = true, calm = true,
			size = { { 0, 0 }, { 0.2, 0.2 }, { 1, 0 } }, fade = { { 0, 0.1 }, { 0.7, 0.2 }, { 1, 1 } }, colors = { PALE, GOLD }, le = 1, br = 2.5 },
	},
	Slump = {
		{ tex = "puff", n = 6, grid = 4, life = { 0.4, 0.7 }, speed = { 3, 6 }, drag = 4, up = 1, flat = true, spinAt = 180, calm = true,
			size = { { 0, 0.4 }, { 0.4, 1.1 }, { 1, 1.5 } }, fade = { { 0, 0.35 }, { 0.4, 0.55 }, { 1, 1 } }, colors = { STEEL, DUST }, le = 0.1, br = 1.2 },
	},
}
-- how strong rep n is: the first one is the big one, 2 to 10 start small and build up to nearly as big
function FX.Strength(n: number, good: boolean?): number
	local s = if n <= 1 then 1 else 0.3 + 0.055 * (math.min(n, 10) - 2)
	return math.min(1, s * (if good and n > 1 then 1.2 else 1))
end

local function keys(list, k: number)
	local out = {}
	for _, p in ipairs(list) do table.insert(out, NumberSequenceKeypoint.new(p[1], p[2] * k)) end
	return NumberSequence.new(out)
end
local OPEN = { { 0, 0 }, { 0.8, 0 }, { 1, 1 } }
local function emitter(L, parent: Instance, k: number): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Enabled, e.Rate = false, 0
	e.Texture = id(TEX[L.tex])
	e.LightInfluence, e.LightEmission, e.Brightness = 0, L.le or 0, L.br or 1
	e.Color = if L.colors[2] then ColorSequence.new(L.colors[1], L.colors[2]) else ColorSequence.new(L.colors[1])
	e.Size, e.Transparency = keys(L.size, k), keys(L.fade or OPEN, 1)
	e.Lifetime = NumberRange.new(L.life[1], L.life[2])
	e.Speed = NumberRange.new(L.speed[1] * k, L.speed[2] * k)
	e.Drag, e.Acceleration = L.drag or 0, Vector3.new(0, (L.up or 0) * k, 0)
	-- flat = all round along the floor; tilt = also up a little. Else a cone outward (Right)
	if L.box then e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume end
	e.EmissionDirection = if L.rise then Enum.NormalId.Top elseif L.flat then Enum.NormalId.Front else Enum.NormalId.Right
	e.SpreadAngle = if L.flat then Vector2.new(if L.tilt then 35 else 4, 180) else Vector2.new(L.spread or 0, L.spread or 0)
	if L.spinAt then e.Rotation = NumberRange.new(-L.spinAt, L.spinAt) end
	if L.spin then e.Rotation, e.RotSpeed = NumberRange.new(-180, 180), NumberRange.new(-L.spin, L.spin) end
	if L.along then e.Orientation, e.Rotation = Enum.ParticleOrientation.VelocityParallel, NumberRange.new(90) end
	if L.grid then
		e.FlipbookLayout = if L.grid == 8 then Enum.ParticleFlipbookLayout.Grid8x8 else Enum.ParticleFlipbookLayout.Grid4x4
		e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	end
	e.Parent = parent
	return e
end
local function ghostPart(name: string, cf: CFrame, size: Vector3?): Part
	local p = Instance.new("Part")
	p.Name, p.Transparency, p.Anchored = name, 1, true
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	p.Size, p.CFrame = size or Vector3.new(0.2, 0.2, 0.2), cf
	p.Parent = workspace
	return p
end
local function tween(i: Instance, t: number, props, style: Enum.EasingStyle?, dir: Enum.EasingDirection?)
	local tw = TweenService:Create(i, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
-- a picture that stands in the world (coin, star, glow). Its size is in studs, so it shrinks with distance
local function board(tex: string, studs: number, color: Color3, parent: Instance): (BillboardGui, ImageLabel)
	local b = Instance.new("BillboardGui")
	b.Name, b.Size, b.LightInfluence, b.MaxDistance = "FirstMinute_" .. tex, UDim2.fromScale(studs, studs), 0, 120
	b.ClipsDescendants = true
	local i = Instance.new("ImageLabel")
	i.BackgroundTransparency, i.Size, i.Image, i.ImageColor3 = 1, UDim2.fromScale(1, 1), id(TEX[tex]), color
	i.Parent = b
	b.Parent = parent
	return b, i
end

-- COINS. Each is one small picture that this script moves: hop off the bar, one bounce, lie on the floor until they are
-- collected. One loop for all of them, only while something moves.
local FACE = 0 -- the frame that shows the coin's face (it lies still on that one)
local coins, holder, loop = {}, nil, nil
local pending: (() -> ())? = nil -- `done` of a payout still in the air: it always comes, also when the coins are cleared
local function showFrame(i: ImageLabel, f: number)
	i.Position = UDim2.fromScale(-(f % 8), -(f // 8)) -- (the 8x8 sheet slides behind a window of one coin: right at any picture size)
end
local screen: ScreenGui? = nil
local function flight(): ScreenGui
	if screen and screen.Parent then return screen end
	local s = Instance.new("ScreenGui")
	s.Name, s.DisplayOrder, s.IgnoreGuiInset, s.ResetOnSpawn = "FirstMinuteCoins", 84, true, false
	s.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	s.Parent = player:WaitForChild("PlayerGui")
	screen = s
	return s
end
local function drop(c)
	if c.at then c.at:Destroy() end
	if c.gui then c.gui:Destroy() end
	c.gone = true
end
local function step(dt: number)
	dt = math.min(dt, 0.05)
	local moving = false
	for k = #coins, 1, -1 do
		local c = coins[k]
		if c.gone then
			table.remove(coins, k)
		elseif c.wait and c.wait > 0 then
			c.wait -= dt
			moving = true
			if c.wait <= 0 and c.board then c.board.Enabled = true end
		elseif c.mode == "hop" then
			moving = true
			c.v += Vector3.new(0, -46 * dt, 0)
			local p = c.at.Position + c.v * dt
			if p.Y <= c.floor and c.v.Y < 0 then
				p = Vector3.new(p.X, c.floor, p.Z)
				if c.bounced then
					c.mode = "lie"
					showFrame(c.img, FACE)
				else
					c.bounced = true
					c.v = Vector3.new(c.v.X * 0.45, -c.v.Y * 0.35, c.v.Z * 0.45)
				end
			end
			c.at.Position = p
		elseif c.mode == "toYou" then -- from Ned to your belt, a low arc
			moving = true
			c.t += dt / c.time
			local t = math.min(c.t, 1)
			local to = if c.goal.Parent then c.goal.Position - Vector3.new(0, 0.6, 0) else c.from
			c.at.Position = c.from:Lerp(to, t) + Vector3.new(0, math.sin(t * math.pi) * 1.1, 0)
			if t >= 1 then c.arrived(c) end
		elseif c.mode == "toCounter" then
			moving = true
			c.t += dt / c.time
			local t = math.min(c.t, 1)
			local e = t * t * (3 - 2 * t)
			local counter = c.goal
			local to = if counter.Parent then counter.AbsolutePosition + counter.AbsoluteSize / 2 + c.inset else c.from
			local p = c.from:Lerp(to, e) + c.side * math.sin(e * math.pi)
			c.gui.Position = UDim2.fromOffset(p.X, p.Y)
			local px = c.px + (c.endPx - c.px) * e
			c.gui.Size = UDim2.fromOffset(px, px)
			if t >= 1 then
				drop(c)
				c.arrived(c)
			end
		end
		if not c.gone and c.mode ~= "lie" and c.spin then
			c.frame = (c.frame + dt * 40) % 64
			showFrame(c.img, math.floor(c.frame))
		end
	end
	if not moving and loop then
		loop:Disconnect()
		loop = nil
	end
end
local function run()
	if not loop then loop = RunService.RenderStepped:Connect(step) end
end
local function coin(at: Vector3, studs: number)
	if not holder or not holder.Parent then holder = ghostPart("FirstMinuteCoins", CFrame.new()) end
	local a = Instance.new("Attachment")
	a.Position = at -- (the holder stands at 0, 0, 0)
	a.Parent = holder
	local b, img = board("coin", studs, Color3.new(1, 1, 1), a)
	b.Adornee = a
	img.Size = UDim2.fromScale(8, 8)
	showFrame(img, FACE)
	local c = { at = a, board = b, img = img, frame = math.random(0, 63), spin = not calm(), studs = studs }
	table.insert(coins, c)
	run()
	return c
end
local function floorUnder(p: Vector3, character: Model): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local hit = workspace:Raycast(p, Vector3.new(0, -30, 0), params)
	return (if hit then hit.Position.Y else p.Y - 3) + 0.3
end
-- a coin leaves the world and flies over the screen into the counter
local function toCounter(c, counter: GuiObject, wait: number, arrived)
	local camera = workspace.CurrentCamera
	local p, seen = camera:WorldToViewportPoint(c.at.Position)
	local view = camera.ViewportSize
	local px = math.clamp(c.studs * view.Y / (2 * math.tan(math.rad(camera.FieldOfView / 2)) * math.max(p.Z, 1)), 14, 60)
	if not seen then p = Vector3.new(math.clamp(p.X, 0, view.X), view.Y, 1) end -- (behind the camera: it comes in from below)
	c.at:Destroy()
	c.at, c.board = nil, nil
	local f = Instance.new("Frame")
	f.BackgroundTransparency, f.ClipsDescendants, f.AnchorPoint = 1, true, Vector2.new(0.5, 0.5)
	f.Size, f.Position = UDim2.fromOffset(px, px), UDim2.fromOffset(p.X, p.Y)
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency, img.Size, img.Image = 1, UDim2.fromScale(8, 8), id(TEX.coin)
	img.Parent = f
	f.Parent = flight()
	showFrame(img, FACE)
	local layer = counter:FindFirstAncestorWhichIsA("LayerCollector")
	local topBar = if layer and layer:IsA("ScreenGui") and not layer.IgnoreGuiInset then game:GetService("GuiService"):GetGuiInset() else Vector2.zero
	c.gui, c.img, c.mode, c.goal, c.wait, c.t, c.time = f, img, "toCounter", counter, wait, 0, 0.5
	c.from, c.px, c.endPx, c.inset, c.arrived = Vector2.new(p.X, p.Y), px, math.min(px, 26), topBar, arrived
	c.side = if calm() then Vector2.zero else Vector2.new((math.random() - 0.5) * view.X * 0.14, view.Y * 0.05)
end

-- 1. A REP -----------------------------------------------------------------------------------------------------------------
local PILE = 24 -- coins on the floor at most (half on a weak phone)
local rig = nil -- the two ends of the bar, kept for all ten reps
local function repRig(character: Model, k: number)
	if rig and rig.character == character and rig.ends[1].Parent then return rig end
	if rig then for _, p in ipairs(rig.parts) do p:Destroy() end end
	rig = { character = character, ends = {}, layers = { {}, {} }, arms = {}, parts = {} }
	for side = 1, 2 do
		local p = ghostPart("FirstMinuteBar", CFrame.new())
		rig.ends[side] = p
		table.insert(rig.parts, p)
		for i, L in ipairs(FX.Layers.Rep) do rig.layers[side][i] = emitter(L, p, k) end
		-- the arm's short glow: a real light at the elbow, so it is the skin that lights up, no picture on top of the body
		local arm = character:FindFirstChild(if side == 1 then "LeftLowerArm" else "RightLowerArm")
		if arm and arm:IsA("BasePart") then
			local light = Instance.new("PointLight")
			light.Name, light.Color, light.Range, light.Brightness, light.Shadows = "FirstMinuteArm", GOLD, 3.2 * k, 0, false
			light.Parent = arm
			rig.arms[side] = light
			table.insert(rig.parts, light)
		end
	end
	return rig
end
function FX.Rep(character: Model?, opts): boolean
	if not FX.On() or not character then return false end
	opts = opts or {}
	local l, r = character:FindFirstChild("LeftHand"), character:FindFirstChild("RightHand")
	local head = character:FindFirstChild("Head")
	if not (l and r and head) then return false end
	local n = math.max(1, tonumber(opts.n) or 1)
	local power, still, weak = FX.Strength(n, opts.good), calm(), low()
	local k = math.clamp(head.Size.Y / 1.2, 0.8, 1.4)
	-- the bar runs through both hands; without exact ends it reaches 1.5 studs past them
	local across = r.Position - l.Position
	across = if across.Magnitude > 0.5 then across.Unit else head.CFrame.RightVector
	local ends = { opts.left or l.Position - across * 1.5, opts.right or r.Position + across * 1.5 }
	local R = repRig(character, k)
	for side = 1, 2 do
		local out = if side == 1 then -across else across
		R.ends[side].CFrame = CFrame.fromMatrix(ends[side], out, if math.abs(out.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis)
		for i, L in ipairs(FX.Layers.Rep) do
			if still and not L.calm then continue end
			local e = R.layers[side][i]
			e.Size = keys(L.size, k * (0.6 + 0.4 * power))
			e:Emit(if L.whole then 1 else math.max(1, math.floor(L.n * power * (if weak then 0.5 else 1) + 0.5)))
		end
		local light = R.arms[side]
		if light then
			local up = tween(light, 0.1, { Brightness = 2.6 * power })
			up.Completed:Once(function(state)
				if state == Enum.PlaybackState.Completed then tween(light, 0.4, { Brightness = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In) end
			end)
		end
	end
	if type(opts.coins) == "number" and opts.coins > 0 then
		local want = math.min(opts.coins, if n <= 1 then 10 else 2 + math.floor(power * 4))
		local lying = 0
		for _, c in ipairs(coins) do if not c.gone then lying += 1 end end
		want = math.min(math.ceil(want * (if weak then 0.6 else 1)), (if weak then PILE / 2 else PILE) - lying)
		for i = 1, want do
			local side = 1 + i % 2
			local out = if side == 1 then -across else across
			local c = coin(ends[side] + out * 0.3, 0.75 * k)
			local fore = Vector3.yAxis:Cross(out)
			c.mode, c.floor = "hop", floorUnder(ends[side], character)
			c.v = out * (2.5 + math.random() * 4.5) + fore * ((math.random() - 0.5) * 9) + Vector3.new(0, 6 + math.random() * 8, 0)
			c.wait = (i // 2) * 0.025
		end
	end
	FX.Count.Rep = (FX.Count.Rep or 0) + 1
	return true
end

-- 2. THE FIRST GROWTH: called by GrowthFX only (hooks.first). `old` is a copy of the body from before, standing, joints on ---
local Old = {}
Old.__index = Old
function FX.Before(old: Model?)
	if not FX.On() or not old then
		if old then old:Destroy() end
		return nil
	end
	for _, d in ipairs(old:GetDescendants()) do if d:IsA("Light") then d:Destroy() end end
	local grey = old:FindFirstChild("GrowthGlow")
	if grey then grey:Destroy() end
	grey = Instance.new("Highlight")
	grey.Name, grey.DepthMode = "OldSelf", Enum.HighlightDepthMode.Occluded
	grey.FillColor, grey.FillTransparency = C(96, 98, 104), 0.35
	grey.OutlineColor, grey.OutlineTransparency = C(40, 41, 45), 0.4
	grey.Parent = old
	old.Name = "FirstMinuteOldSelf"
	-- (it waits deep under the floor and is moved up when needed: a body that is hidden and shown again can lose its shapes)
	local home = old:GetPivot()
	old:PivotTo(home + Vector3.new(0, -60, 0))
	return setmetatable({ old = old, home = home, things = { old } }, Old)
end
function Old:Destroy()
	if self.dead then return end
	self.dead = true
	for _, t in ipairs(self.things) do pcall(function() t:Destroy() end) end
end
-- s = { base = the feet (Vector3), height = studs, camera = Camera, font = Font? }. Returns how long it wants to be looked at
function Old:Reveal(s): number
	local still, weak = calm(), low()
	local k = s.height / 5
	local cam: Camera = s.camera
	local right = cam.CFrame.RightVector * Vector3.new(1, 0, 1)
	right = if right.Magnitude > 0.1 then right.Unit else Vector3.xAxis
	local toCam = cam.CFrame.Position - s.base
	toCam = (toCam * Vector3.new(1, 0, 1)).Unit
	local gap = s.height * 0.74
	local function keep(i) table.insert(self.things, i) return i end

	-- air and light going outward from the new body
	local feet = keep(ghostPart("FirstMinuteGrow", CFrame.new(s.base + Vector3.new(0, 0.5 * k, 0))))
	for _, L in ipairs(FX.Layers.Grow) do
		if still and not L.calm then continue end
		emitter(L, feet, k):Emit(math.max(1, math.floor(L.n * (if weak then 0.5 else 1) + 0.5)))
	end
	for i = 1, if weak or still then 1 else 2 do
		local ring = keep(ghostPart("FirstMinuteRing", CFrame.new(s.base + Vector3.new(0, 0.12 + i * 0.02, 0)), Vector3.new(2 * k, 0.05, 2 * k)))
		local d = Instance.new("Decal")
		d.Face, d.Texture, d.Color3, d.Transparency = Enum.NormalId.Top, id(TEX.ring), GOLD, 0
		d.Parent = ring
		task.delay((i - 1) * 0.16, function()
			if self.dead then return end
			tween(ring, 0.75, { Size = Vector3.new((13 + 4 * i) * k, 0.05, (13 + 4 * i) * k) }, Enum.EasingStyle.Quart)
			tween(d, 0.75, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end)
	end
	-- a calm gold light BEHIND the new body: comes up softly and stays, so the eye goes to the right one
	local back = keep(ghostPart("FirstMinuteBack", CFrame.new(s.base - toCam * 1.8 * k + Vector3.new(0, s.height * 0.55, 0))))
	local b, glow = board("glow", s.height * 1.7, GOLD, back)
	b.Adornee, glow.ImageTransparency = back, 1
	tween(glow, 0.25, { ImageTransparency = 0.45 })
	local lamp = Instance.new("PointLight")
	lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows = GOLD, s.height * 1.8, 0, false
	lamp.Parent = keep(ghostPart("FirstMinuteLamp", CFrame.new(s.base + (toCam * 0.7 + right * 0.5) * s.height + Vector3.new(0, s.height * 0.7, 0))))
	tween(lamp, 0.25, { Brightness = 1.8 })
	-- two glints over the shoulders, wide of the face, one after the other
	for i, side in ipairs(if still then {} else { -1, 1 }) do
		task.delay(1.1 + 0.3 * i, function()
			if self.dead then return end
			local at = keep(ghostPart("FirstMinuteGlint", CFrame.new(s.base + right * side * s.height * 0.36 + toCam * 0.6 * k + Vector3.new(0, s.height * 0.78, 0))))
			local gb, g = board("glint", 0.1, PALE, at)
			gb.Adornee = at
			tween(gb, 0.16, { Size = UDim2.fromScale(s.height * 0.34, s.height * 0.34) }, Enum.EasingStyle.Back)
			task.delay(0.2, function() if not self.dead then tween(g, 0.35, { ImageTransparency = 1 }) end end)
		end)
	end

	-- the old self steps out of the new body to the left, grey and still; the camera makes room for both
	local up = self.home.Position.Y - s.base.Y
	local face = CFrame.lookAt(Vector3.zero, toCam)
	local function place(x: number) self.old:PivotTo(CFrame.new(s.base + right * -x + Vector3.new(0, up, 0)) * face) end
	-- beat 1: wide, both whole bodies and the air on the floor. Beat 2 (0.75 s): close, from the belt up, where the muscle shows
	local wide = cam.CFrame + right * (-gap / 2)
	local lens = 2 * math.tan(math.rad(cam.FieldOfView / 2))
	local wideness = cam.ViewportSize.X / math.max(cam.ViewportSize.Y, 1)
	local far = math.max(s.height * 0.86 / lens, (gap + s.height * 0.68) / (lens * wideness)) + 0.8 * k -- (a tablet is narrow: further back)
	local middle = s.base + right * (-gap / 2) + Vector3.new(0, s.height * 0.68, 0)
	local close = CFrame.lookAt(middle + toCam * far, middle)
	if still then
		place(gap)
		cam.CFrame = close
	else
		local slide = keep(Instance.new("NumberValue"))
		place(0)
		slide.Changed:Connect(function(x) if not self.dead then place(x) end end)
		tween(slide, 0.45, { Value = gap }, Enum.EasingStyle.Quart)
		tween(cam, 0.45, { CFrame = wide }, Enum.EasingStyle.Quart)
		task.delay(0.75, function() if not self.dead then tween(cam, 0.5, { CFrame = close }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut) end end)
	end
	task.delay(if still then 0 else 0.6, function()
		if self.dead then return end
		local cloud = keep(ghostPart("FirstMinuteRise", CFrame.lookAt(s.base - toCam * 1.3 * k + Vector3.new(0, s.height * 0.5, 0), s.base + Vector3.new(0, s.height * 0.5, 0)), Vector3.new(s.height * 0.85, s.height * 0.6, 0.4)))
		for _, L in ipairs(FX.Layers.Rise) do emitter(L, cloud, k):Emit(if weak then L.n // 2 else L.n) end
	end)
	-- two signs at the belt, once the camera is close
	for i, sign in ipairs({ { "BEFORE", -gap, C(205, 208, 214), 0.55 }, { "NOW!", 0, C(255, 214, 80), 0.8 } }) do
		local at = keep(ghostPart("FirstMinuteSign", CFrame.new(s.base + right * sign[2] + toCam * 0.9 * k + Vector3.new(0, s.height * 0.36, 0))))
		local g = Instance.new("BillboardGui")
		g.Adornee, g.AlwaysOnTop, g.LightInfluence, g.Size = at, true, 0, UDim2.fromScale(2.6 * k, sign[4] * k)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency, t.Size, t.TextScaled, t.Text, t.TextColor3 = 1, UDim2.fromScale(1, 1), true, sign[1], sign[3]
		if s.font then t.FontFace = s.font end
		local line = Instance.new("UIStroke")
		line.Thickness, line.Color = 3, C(16, 16, 20)
		line.Parent = t
		local pop = Instance.new("UIScale")
		pop.Scale = if still then 1 else 0
		pop.Parent = t
		t.Parent = g
		g.Parent = at
		if not still then
			task.delay(0.95 + 0.2 * i, function() if not self.dead then tween(pop, 0.22, { Scale = 1 }, Enum.EasingStyle.Back) end end)
		end
	end
	FX.Count.Growth = (FX.Count.Growth or 0) + 1
	return if still then 2.6 else 3.4
end

-- 3. NED LOSES -------------------------------------------------------------------------------------------------------------
-- He slumps (lifting / onboarding move him): a small puff at his feet, three little stars turn over his head, coins hop out
-- of him to you, and they and the coins by the bench fly into the counter. `onCoin(i, of)` counts the number up.
function FX.NedLoses(character: Model?, ned: Model?, opts): boolean
	if not FX.On() or not character or not ned then return false end
	opts = opts or {}
	local root, head, body = character:FindFirstChild("HumanoidRootPart"), ned:FindFirstChild("Head"), ned:FindFirstChild("HumanoidRootPart")
	if not (root and head and body) then return false end
	local still, weak = calm(), low()
	local feet = ghostPart("FirstMinuteNed", CFrame.new(body.Position.X, floorUnder(body.Position, ned), body.Position.Z))
	for _, L in ipairs(FX.Layers.Slump) do emitter(L, feet, 1):Emit(if weak then 3 else L.n) end
	local stars = {}
	for i = 1, 3 do
		local a = Instance.new("Attachment")
		a.Parent = feet
		local b, img = board("star", 0.55, C(255, 214, 80), a)
		b.Adornee = a
		table.insert(stars, { a = a, img = img, turn = i / 3 * 2 * math.pi })
	end
	local t0, turn = os.clock(), nil
	turn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if t > 1.9 or not head.Parent then
			turn:Disconnect()
			feet:Destroy()
			return
		end
		for _, s in ipairs(stars) do
			local a = s.turn + (if still then 0 else t * 5)
			-- (a flat circle just over his hair, never in front of his face)
			s.a.WorldPosition = head.Position + Vector3.new(math.cos(a) * 0.95, head.Size.Y * 0.5 + 0.95, math.sin(a) * 0.95)
			s.img.ImageTransparency = math.clamp((t - 1.5) / 0.4, 0, 1)
		end
	end)

	local cleared = FX.Count.Clear
	local amount = if type(opts.coins) == "number" then opts.coins else 0
	local fromNed = if amount > 0 then math.min(amount, if weak then 7 else 12) else 0
	local lying = {}
	for _, c in ipairs(coins) do if not c.gone and (c.mode == "lie" or c.mode == "hop") then table.insert(lying, c) end end
	local total, got = fromNed + #lying, 0
	local counter: GuiObject? = opts.counter
	local function arrived()
		got += 1
		if opts.onCoin then task.spawn(opts.onCoin, got, total) end
		if got >= total and pending then
			local f = pending
			pending = nil
			task.spawn(f)
		end
	end
	if pending then task.spawn(pending) end
	pending = opts.done
	if total == 0 and pending then
		task.spawn(pending)
		pending = nil
	end
	local function send(c, wait)
		if counter and counter.Parent then toCounter(c, counter, wait, arrived) else drop(c) arrived() end
	end
	for i = 1, fromNed do
		local c = coin(body.Position + Vector3.new((math.random() - 0.5) * 1.4, 0.2, (math.random() - 0.5) * 1.4), 0.75)
		c.mode, c.from, c.goal, c.t, c.time, c.wait = "toYou", c.at.Position, root, 0, 0.42, 0.12 + i * 0.045
		c.board.Enabled = false -- (not seen until its turn: a row of waiting coins looks odd)
		c.arrived = function(x) send(x, 0) end
	end
	task.delay(0.5, function()
		if FX.Count.Clear ~= cleared then return end -- (cleared meanwhile)
		for i, c in ipairs(lying) do if c.gone then arrived() else send(c, i * 0.035) end end
		run()
	end)
	FX.Count.Ned = (FX.Count.Ned or 0) + 1
	return true
end

function FX.Clear()
	FX.Count.Clear = (FX.Count.Clear or 0) + 1
	for _, c in ipairs(coins) do if not c.gone then drop(c) end end
	table.clear(coins)
	if loop then loop:Disconnect() loop = nil end
	if holder then holder:Destroy() holder = nil end
	if screen then screen:Destroy() screen = nil end
	if rig then for _, p in ipairs(rig.parts) do p:Destroy() end rig = nil end
	if pending then
		local f = pending
		pending = nil
		task.spawn(f)
	end
end
if player then player.CharacterRemoving:Connect(FX.Clear) end -- (a new body gets a new set; the coins are paid by the server, not by these)

return FX
