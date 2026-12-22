-- NKWorld.Effects: pooled shots, poofs, leaves, coins, pulses and damage numbers. Time is ctx.t, so slow motion slows them too.
-- Nothing is created after start(); an effect behind the camera or very far away is not drawn at all.
local Players = game:GetService("Players")
local Models = require(script.Parent.Models)
local Effects = {}

local HIDE = Models.HIDE
local V3, ANG = Vector3.new, CFrame.Angles
local ctx: any
local live: { any } = {}
local free: { [string]: { BasePart } } = {}
local puffs: { any }, puffAt = {}, 1
local numbers: { any }, smallAlive = {}, 0
local GOLD = Color3.fromRGB(255, 208, 66)
local COUNTS = { ball = 24, bar = 22, disc = 14, coin = 44, leaf = 40, spark = 18 }
local SEE = 170 -- studs
local coinChip: GuiObject? = nil

function Effects.start(c: any)
	ctx = c
	for kind, n in COUNTS do
		free[kind] = {}
		for _ = 1, n do
			local p = Instance.new("Part")
			p.Name = kind
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
			p.Material = if kind == "leaf" then Enum.Material.SmoothPlastic else Enum.Material.Neon
			p.Size = Vector3.one
			if kind == "ball" then
				p.Shape = Enum.PartType.Ball
			elseif kind == "disc" or kind == "coin" then
				p.Shape = Enum.PartType.Cylinder
			end
			if kind == "coin" then
				p.Size, p.Color = V3(0.3, 1.3, 1.3), GOLD
			elseif kind == "leaf" then
				p.Size = V3(0.9, 0.14, 0.55)
			elseif kind == "spark" then
				p.Size, p.Color = V3(0.55, 0.55, 0.55), Color3.fromRGB(255, 240, 130)
			end
			p.CFrame = HIDE
			p.Parent = ctx.folder
			table.insert(free[kind], p)
		end
	end
	local host = Instance.new("Part")
	host.Name = "FxHost"
	host.Anchored, host.CanCollide, host.CanTouch, host.CanQuery, host.Transparency = true, false, false, false, 1
	host.Size, host.CFrame = Vector3.one, CFrame.identity
	host.Parent = ctx.folder
	for i = 1, 14 do
		local a = Instance.new("Attachment")
		a.Parent = host
		local e = Instance.new("ParticleEmitter")
		e.Enabled, e.Texture = false, "rbxasset://textures/particles/smoke_main.dds"
		e.Lifetime = NumberRange.new(0.35, 0.7)
		e.SpreadAngle, e.Drag, e.LightInfluence = Vector2.new(180, 180), 4, 0.2
		e.RotSpeed, e.Rotation = NumberRange.new(-120, 120), NumberRange.new(0, 360)
		e.Parent = a
		puffs[i] = { at = a, smoke = e }
	end
	for i = 1, 22 do
		local a = Instance.new("Attachment")
		a.Parent = host
		local g = Instance.new("BillboardGui")
		g.AlwaysOnTop, g.LightInfluence, g.Enabled, g.Adornee = true, 0, false, a
		g.Size = UDim2.fromScale(12, 4)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency, l.Size, l.TextScaled = 1, UDim2.fromScale(1, 1), true
		l.Font = Enum.Font.FredokaOne
		l.Parent = g
		local s = Instance.new("UIStroke")
		s.Thickness, s.Color = 2, Color3.fromRGB(30, 16, 40)
		s.Parent = l
		g.Parent = a
		numbers[i] = { at = a, gui = g, label = l, stroke = s }
	end
end

local function finish(item: any)
	if item.part then
		item.part.CFrame = HIDE
		table.insert(free[item.pool], item.part)
	end
	if item.num then
		item.num.gui.Enabled = false
		item.num.item = nil
		if item.small then
			smallAlive -= 1
		end
	end
end

-- step(k, item): k runs 0..1 over len; done() runs once at the end, also when no part was free
local function play(pool: string?, len: number, step: ((number, any) -> ())?, done: (() -> ())?): any
	local item: any = { t0 = ctx.t, len = len, step = step, done = done, pool = pool }
	if pool then
		item.part = table.remove(free[pool])
		if not item.part then
			item.step = nil
		end
	end
	table.insert(live, item)
	return item
end
Effects.play = play

function Effects.after(len: number, fn: () -> ())
	play(nil, len, nil, fn)
end

function Effects.step()
	local t = ctx.t
	local now = live
	live = {}
	for _, item in now do
		local k = (t - item.t0) / item.len
		if k >= 1 then
			finish(item)
			if item.done then
				item.done()
			end
		else
			if item.step then
				item.step(math.max(k, 0), item)
			end
			table.insert(live, item)
		end
	end
end

function Effects.clear()
	for _, item in live do
		finish(item)
	end
	table.clear(live)
end

local function seen(pos: Vector3): boolean
	local d = ctx.see(pos, 12)
	return d ~= nil and d < SEE
end

local function move(p: BasePart, cf: CFrame)
	table.insert(ctx.P, p)
	table.insert(ctx.C, cf)
end

-- fast bolt with a tail; long = its length, t = transparency
function Effects.bolt(from: Vector3, to: () -> Vector3, color: Color3, thick: number, len: number, done: (() -> ())?, long: number?, t: number?)
	local it = play(if seen(from) or seen(to()) then "bar" else nil, len, function(k, item)
		local goal = to()
		local d = goal - from
		if item.part and d.Magnitude > 0.1 then
			local head = from + d * k
			move(item.part, CFrame.lookAt(head, goal) * CFrame.new(0, 0, (long or 3) / 2))
		end
	end, done)
	if it.part then
		it.part.Size, it.part.Color, it.part.Transparency = V3(thick, thick, long or 3), color, t or 0
	end
end

-- round shot, optionally on an arc
function Effects.lob(from: Vector3, to: () -> Vector3, color: Color3, size: number, arc: number, len: number, done: () -> ())
	local it = play(if seen(from) or seen(to()) then "ball" else nil, len, function(k, item)
		if item.part then
			move(item.part, CFrame.new(from:Lerp(to(), k) + V3(0, arc * 4 * k * (1 - k), 0)))
		end
	end, done)
	if it.part then
		it.part.Size, it.part.Color, it.part.Transparency = Vector3.one * size, color, 0
	end
end

-- flat ring of light on the ground that grows and fades
function Effects.pulse(pos: Vector3, color: Color3, radius: number, len: number)
	if not seen(pos) then
		return
	end
	local flat = CFrame.new(pos.X, 0.4, pos.Z) * ANG(0, 0, math.rad(90))
	local it = play("disc", len, function(k, item)
		local d = radius * 2 * (1 - (1 - k) ^ 3) + 0.2
		item.part.Size = V3(0.2, d, d)
		item.part.Transparency = 0.68 + 0.32 * k
		move(item.part, flat)
	end)
	if it.part then
		it.part.Color = color
	end
end

function Effects.poof(pos: Vector3, color: Color3, size: number, count: number)
	if not seen(pos) then
		return
	end
	local p = puffs[puffAt]
	puffAt = puffAt % #puffs + 1
	p.at.WorldPosition = pos
	local e: ParticleEmitter = p.smoke
	e.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.45), color)
	e.Speed = NumberRange.new(size * 2, size * 5)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size * 0.6), NumberSequenceKeypoint.new(0.3, size), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.7) })
	e:Emit(if ctx.reduced then math.ceil(count / 2) else count)
end

-- things that jump out and fall down again: leaves, sparks, coins
local function throw(pool: string, pos: Vector3, n: number, spread: number, high: number, len: number, color: Color3?, color2: Color3?)
	if not seen(pos) then
		return
	end
	n = if ctx.reduced then math.ceil(n / 2) else n
	for i = 1, n do
		local a = i / n * math.pi * 2 + math.random()
		local out = V3(math.cos(a), 0, math.sin(a)) * spread * (0.4 + math.random() * 0.6)
		local top = high * (0.6 + math.random() * 0.6)
		local spin = math.random() * 6
		local it = play(pool, len * (0.8 + math.random() * 0.5), function(k, item)
			local y = math.max(top * 4 * k * (1 - k) - pos.Y * k * k, 0.2 - pos.Y)
			move(item.part, CFrame.new(pos + out * k + V3(0, y, 0)) * ANG(spin + k * 5, spin + k * 11, 0))
		end)
		if not it.part then
			break
		elseif color then
			it.part.Color = if color2 and i % 2 == 0 then color2 else color
		end
	end
end

function Effects.coins(pos: Vector3, n: number, spread: number?)
	throw("coin", pos, n, spread or 4, 5, 0.6)
end
function Effects.leaves(pos: Vector3, color: Color3, n: number, spread: number, color2: Color3?)
	throw("leaf", pos, n, spread, 5, 0.9, color, color2)
end
function Effects.sparks(pos: Vector3, n: number, spread: number)
	throw("spark", pos, n, spread, 4, 0.5)
end

-- the ray through the coin counter on the screen, whatever camera is in use
local function counterRay(): Ray?
	local cam = workspace.CurrentCamera
	if not cam then
		return nil
	end
	if not coinChip or not coinChip.Parent then
		local me = Players.LocalPlayer
		local gui = me and me:FindFirstChildOfClass("PlayerGui")
		local found = gui and gui:FindFirstChild("coin", true)
		coinChip = if found and found:IsA("GuiObject") then found else nil
	end
	if coinChip then
		local at = coinChip.AbsolutePosition + coinChip.AbsoluteSize / 2
		return cam:ScreenPointToRay(at.X, at.Y)
	end
	return cam:ViewportPointToRay(cam.ViewportSize.X * 0.15, cam.ViewportSize.Y * 0.07)
end

-- earned coins: they pop up, then fly in an arc to the coin counter
function Effects.bank(pos: Vector3, n: number, spread: number?)
	if not seen(pos) then
		return
	elseif ctx.reduced then
		Effects.coins(pos, math.min(n, 3), spread)
		return
	end
	local w = spread or 3
	local ray: Ray? = nil
	local rayAt = -1
	for i = 1, math.min(n, #free.coin) do
		local a = i / n * math.pi * 2 + math.random()
		local out = V3(math.cos(a) * w, 3 + math.random() * 3, math.sin(a) * w)
		local spin = math.random() * 6
		play("coin", 0.6 + i * 0.03 + math.random() * 0.15, function(k, item)
			if rayAt ~= ctx.t then
				ray, rayAt = counterRay(), ctx.t -- one lookup a frame: the camera may move
			end
			local at = pos + out * (1 - (1 - math.min(1, k * 2.5)) ^ 2)
			if ray and k > 0.25 then
				local f = (k - 0.25) / 0.75
				local away = math.min((pos - ctx.cam.Position).Magnitude * 0.6, 30)
				local goal = ray.Origin + ray.Direction.Unit * math.max(away, 6)
				at = at:Lerp(goal, f * f) + V3(0, away * 0.12 * 4 * f * (1 - f), 0)
			end
			move(item.part, CFrame.new(at) * ANG(0, spin + k * 14, 0))
		end)
	end
end

-- found something: every player gets a string of coins that chases them, wherever they run
function Effects.toPlayers(pos: Vector3, each: number)
	for _, who in ctx.people do
		for i = 1, each do
			local a = math.random() * math.pi * 2
			local out = V3(math.cos(a) * 4, 6 + math.random() * 4, math.sin(a) * 4)
			local spin = math.random() * 6
			play("coin", 0.65 + i * 0.07, function(k, item)
				local root = who.root
				local goal = if root.Parent then root.Position else pos
				local at = pos + out * (1 - (1 - math.min(1, k * 2.4)) ^ 2)
				local f = math.max(0, (k - 0.3) / 0.7)
				move(item.part, CFrame.new(at:Lerp(goal, f * f)) * ANG(0, spin + k * 14, 0))
			end)
		end
	end
end

-- big = Flare hit or a call-out; small ones are dropped when the screen is full
function Effects.number(pos: Vector3, text: string, color: Color3, big: boolean, len: number?)
	if (not big and smallAlive >= 12) or not seen(pos) then
		return
	end
	local slot
	for _, n in numbers do
		if not n.item then
			slot = n
			break
		end
	end
	if not slot then
		return
	end
	-- studs, but smaller close by: readable from far away and not in the face of a player who stands there
	local near = math.clamp((ctx.cam.Position - pos).Magnitude / 80, 0.3, 1.1)
	local h = (if big then 6 else 3.2) * near
	local start = pos + V3((math.random() - 0.5) * 2, 0, 0)
	slot.label.Text, slot.label.TextColor3 = text, color
	slot.label.TextTransparency, slot.stroke.Transparency = 0, 0
	slot.at.WorldPosition = start
	slot.gui.Size = UDim2.fromScale(h * 3, h)
	slot.gui.Enabled = true
	local item = play(nil, len or (if big then 0.9 else 0.6), function(k)
		local pop = if k < 0.15 then 0.6 + k / 0.15 * 0.6 elseif k < 0.3 then 1.2 - (k - 0.15) / 0.15 * 0.2 else 1
		slot.gui.Size = UDim2.fromScale(h * 3 * pop, h * pop)
		slot.at.WorldPosition = start + V3(0, k * 3, 0)
		local fade = math.max(0, (k - 0.65) / 0.35)
		slot.label.TextTransparency, slot.stroke.Transparency = fade, fade
	end)
	item.num, item.small = slot, not big
	slot.item = item
	if not big then
		smallAlive += 1
	end
end

return Effects
