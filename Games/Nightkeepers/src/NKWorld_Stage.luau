-- NKWorld.Stage: light and scenery moments: shaking bushes and trees with somebody inside, BOO, Flare, dawn, road arrows, the boss's arrival, Peek.
local Lighting = game:GetService("Lighting")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("NK"):WaitForChild("Config"))
local Models = require(script.Parent.Models)
local Effects = require(script.Parent.Effects)
local Enemies = require(script.Parent.Enemies)
local Sounds = require(script.Parent.Sounds)
local Cameras = require(script.Parent.Cameras)

local Stage = {}
local ctx: any
local V3, ANG, rad, sin, cos = Vector3.new, CFrame.Angles, math.rad, math.sin, math.cos
local WHITE = Color3.new(1, 1, 1)
-- the Flare is the good moment: gold-white, never red
local FLARE, DAWN = Color3.fromRGB(255, 232, 186), Color3.fromRGB(255, 205, 150)
local FLARE_AIR = Color3.fromRGB(206, 196, 178)
local LEAF, LEAF2, YELLOW, LIME = Color3.fromRGB(142, 214, 70), Color3.fromRGB(178, 236, 98), Color3.fromRGB(255, 226, 90), Color3.fromRGB(190, 255, 70)
local INK, DUST = Color3.fromRGB(24, 18, 34), Color3.fromRGB(150, 136, 140)
local FLAT = V3(1, 0, 1)
local ARRIVE = 2.05 -- seconds from the first dip to the boss's first step

local grade: ColorCorrectionEffect
local lights: { any } = {}
local flareBall: BasePart
local flareK, dawnK, dawnOn, flareFrom = 0, 0, false, -10
local flareHome = Vector3.zero
local touched = false
local baseLight: any
local peek: any = nil
local arrows: { BasePart } = {}
local arrowsOn = false
local arriveAt: number?, arriveStep, dipK = nil, 0, 0
local dimmed: { any }? = nil -- what the boss arrival turned down, with the values to put back

local function part(name: string, shape: Enum.PartType, size: Vector3, color: Color3, t: number, mat: Enum.Material?): BasePart
	local p = Instance.new("Part")
	p.Name, p.Shape, p.Size, p.Color, p.Transparency = name, shape, size, color, t
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Material, p.CFrame = mat or Enum.Material.Neon, Models.HIDE
	p.Parent = ctx.folder
	return p
end

local function put(p: BasePart, cf: CFrame)
	table.insert(ctx.P, p)
	table.insert(ctx.C, cf)
end

------------------------------------------------------------------ HIDING PLACES: three signs (two bushes, one tree). A sign is a light column, jumping leaves and eyes.
local signs: { any } = {}
local plants: { [string]: any } = {} -- "Bushes1" -> { parts, offs, pos }: found once in the map
local kicks: { [string]: number } = {} -- a hard shake when somebody was found there

local function newSign(tree: boolean): any
	local s: any = { tree = tree, eyes = {}, leaves = {}, peep = 0, soundAt = 0 }
	s.beam = part("HideBeam", Enum.PartType.Cylinder, if tree then V3(64, 6, 6) else V3(36, 2.4, 2.4), YELLOW, 0.85)
	local e = if tree then 2.3 else 1.35
	for i = 1, 2 do
		s.eyes[i] = part("HideEye", Enum.PartType.Ball, V3(e, e, e), if tree then Color3.fromRGB(120, 255, 90) else Color3.fromRGB(255, 252, 226), 0)
		s.eyes[i + 2] = part("HidePupil", Enum.PartType.Ball, V3(e, e, e) * 0.5, INK, 0, Enum.Material.SmoothPlastic)
	end
	for i = 1, if tree then 12 else 6 do
		s.leaves[i] = part("HideLeaf", Enum.PartType.Block, if tree then V3(1.7, 0.25, 1.1) else V3(1, 0.16, 0.65), if i % 2 == 0 then LEAF else LEAF2, 0, Enum.Material.SmoothPlastic)
	end
	return s
end

local function plant(folder: string, n: number): any
	local key = folder .. n
	local found = plants[key]
	if found and found.first.Parent then
		return found
	end
	local map = ctx.map()
	local group = map and map:FindFirstChild(folder)
	local model = group and group:FindFirstChild(tostring(n))
	if not model then
		return nil
	end
	local pos: Vector3 = (Config :: any)[folder][n]
	local home = CFrame.new(pos)
	local out: any = { parts = {}, offs = {}, homes = {}, colors = {}, pos = pos, home = home, on = false }
	for _, p in model:GetDescendants() do
		-- trunk, roots and the wooden sign stand still: only leaves dance, and nobody is pushed by a moving wall
		local still = folder == "Trees" and not p:FindFirstAncestor("Leaves")
		if p:IsA("BasePart") and not still then
			table.insert(out.parts, p)
			table.insert(out.offs, home:ToObjectSpace(p.CFrame))
			table.insert(out.homes, p.CFrame)
		end
	end
	if #out.parts == 0 then
		return nil
	end
	out.first = out.parts[1]
	plants[key] = out
	return out
end

-- a quiet green bush lights up lime while somebody hides in it
local LIT = Color3.fromRGB(186, 255, 92)
local function light(p: any, on: boolean)
	for i, x in p.parts do
		if x.Name ~= "Flower" and x.Name ~= "Core" and x.Name ~= "Gap" then
			p.colors[i] = p.colors[i] or x.Color
			x.Color = if on then p.colors[i]:Lerp(LIT, 0.8) else p.colors[i]
		end
	end
end

local function sway(key: string, folder: string, n: number, on: boolean)
	local p = plant(folder, n)
	if not p then
		return
	end
	local t = ctx.t
	local kick = kicks[key]
	local since = if kick then t - kick else 9
	if not on and since > 0.7 then
		kicks[key] = nil
		if p.on then
			p.on = false
			for i, x in p.parts do
				put(x, p.homes[i])
			end
			if folder == "Bushes" then
				light(p, false)
			end
		end
		return
	end
	if not p.on and folder == "Bushes" then
		light(p, true)
	end
	p.on = true
	local near = ctx.see(p.pos, 26)
	if not near or (near > 110 and ctx.frame % 2 == 0) then
		return
	end
	local tree = folder == "Trees"
	-- shivers all the time, and every second or so one big jump
	local beat = (t * (if tree then 0.9 else 1.25) + n * 0.37) % 1
	local jump = if on and beat < 0.35 then sin(beat / 0.35 * math.pi) else 0
	local size = if ctx.reduced then 0.4 else 1
	local z = if on then sin(t * 25) * (if tree then 0.028 else 0.075) * (0.35 + jump) else 0
	local x = if on then sin(t * 19 + 1) * (if tree then 0.014 else 0.05) else 0
	local y = jump * (if tree then 1.1 else 0.8)
	if since < 0.7 then
		z += sin(since * 38) * (if tree then 0.12 else 0.3) * (1 - since / 0.7)
	end
	local cf = p.home * CFrame.new(0, y * size, 0) * ANG(x * size, 0, z * size)
	for i, q in p.parts do
		put(q, cf * p.offs[i])
	end
end

local function hideSign(s: any)
	if s.n then
		s.n = nil
		s.beam.CFrame = Models.HIDE
		for _, list in { s.eyes, s.leaves } do
			for _, p in list do
				p.CFrame = Models.HIDE
			end
		end
	end
end

local function stepSign(s: any, n: number, dt: number)
	local tree = s.tree
	local pos: Vector3 = if tree then Config.Trees[n] else Config.Bushes[n]
	local t = ctx.t
	if s.n ~= n then
		s.n, s.t0, s.soundAt = n, t, t
		s.beam.Color = if tree then Config.TreeLooks[n].Color:Lerp(WHITE, 0.25) else YELLOW
		if tree then
			for i, p in s.leaves do
				p.Color = Config.TreeLooks[n].Color:Lerp(WHITE, if i % 2 == 0 then 0.1 else 0.45)
			end
		end
		s.beam.CFrame = CFrame.new(pos + V3(0, s.beam.Size.X / 2, 0)) * ANG(0, 0, rad(90))
		s.shade = -1
	end
	if t >= s.soundAt then
		s.soundAt = t + (if tree then 0.85 else 2.4)
		ctx.sound(if tree then "rustle" else "sneak", pos, if tree then 120 else 75)
	end
	local to = (ctx.focus - pos) * FLAT
	local far = to.Magnitude
	-- the column calls from far away and steps back when you stand there
	local shade = math.floor((1 - 0.12 * math.clamp((far - 10) / 30, 0, 1) + sin(t * 3) * 0.02) * 50) / 50
	if shade ~= s.shade then
		s.shade, s.beam.Transparency = shade, shade
	end
	if not ctx.see(pos + V3(0, 6, 0), 14) then
		return
	end
	-- leaves jump out of it in turn
	local many = #s.leaves
	for i, p in s.leaves do
		local c = t * (if tree then 0.75 else 0.95) + i / many
		local k = c % 1
		local a = math.floor(c) * 2.4 + i * 2.1
		local wide = (if tree then 6 else 2) + k * (if tree then 9 else 4)
		local high = (if tree then 13 else 4.5) * (1 - k) + (if tree then 9 else 6) * 4 * k * (1 - k) * 0.6
		put(p, CFrame.new(pos + V3(cos(a) * wide, high + 0.2, sin(a) * wide)) * ANG(k * 7, a, k * 9))
	end
	-- the eyes look at you: over the top of the bush, or on both sides of the trunk
	local look = if far > 0.5 then to / far else V3(0, 0, 1)
	local right = V3(-look.Z, 0, look.X)
	local shut = (t + n) % 2.3 < 0.13
	local mid, gap, big
	if tree then
		mid = pos + look * (3.6 + sin(t * 2) * 0.1) + V3(0, 5.8 + sin(t * 1.3) * 0.4, 0)
		gap, big = 1.6, 1.15
	else
		local want = if far < 12 then 0 else math.clamp(sin(t * 1.9 + n) * 2 + 0.6, 0, 1) -- ducks down when you come close
		s.peep += (want - s.peep) * math.min(1, dt * 9)
		mid = pos + look * 1.5 + V3(sin(t * 30) * 0.05, 4.9 + s.peep * 1.7, 0)
		gap, big = 0.8, 0.68
	end
	for i = 1, 2 do
		local at = mid + right * (if i == 1 then -gap else gap)
		put(s.eyes[i], if shut then Models.HIDE else CFrame.new(at))
		put(s.eyes[i + 2], if shut then Models.HIDE else CFrame.new(at + look * big * 0.72 + right * sin(t * 1.1) * big * 0.25))
	end
end

local function stepHiding(dt: number)
	local State = ctx.State
	local busy: { [string]: boolean } = {}
	for slot = 1, 3 do
		local n
		if slot == 3 then
			n = if State:GetAttribute("Hiding") == true then State:GetAttribute("HintTree") else 0
		else
			n = State:GetAttribute("Sneak" .. slot)
		end
		local s = signs[slot]
		local folder = if slot == 3 then "Trees" else "Bushes"
		if type(n) == "number" and (Config :: any)[folder][n] then
			stepSign(s, n, dt)
			busy[folder .. n] = true
			sway(folder .. n, folder, n, true)
		else
			hideSign(s)
		end
	end
	for key, p in plants do
		if (p.on or kicks[key]) and not busy[key] then
			local folder, n = key:match("^(%a+)(%d+)$")
			sway(key, folder :: string, tonumber(n) :: number, false)
		end
	end
end

-- Fx "boo": the best second of the game
function Stage.boo(n: any, id: any, coins: number)
	local pos = type(n) == "number" and Config.Bushes[n]
	if type(id) == "number" then
		Enemies.boo(id)
	end
	if not pos then
		return
	end
	kicks["Bushes" .. n] = ctx.t
	plant("Bushes", n)
	local mid = pos + V3(0, 4, 0)
	Effects.leaves(mid, LEAF, 16, 8, LEAF2)
	Effects.sparks(mid, 9, 6)
	Effects.poof(mid, LEAF2, 3, 10)
	Effects.pulse(pos, YELLOW, 9, 0.45)
	Effects.number(pos + V3(0, 9, 0), "BOO!", YELLOW, true, 1.2)
	Effects.toPlayers(mid, 5)
	ctx.sound("boo", pos, 220)
	Cameras.shake(0.5, pos)
	if coins > 0 then
		Effects.after(1, function()
			Effects.number(ctx.focus + V3(0, 5, 0), "+" .. coins, Color3.fromRGB(255, 214, 70), true, 0.9)
		end)
	end
end

-- Fx "tree": the boss was found
function Stage.tree(n: any)
	local pos = type(n) == "number" and Config.Trees[n]
	if not pos then
		return
	end
	Enemies.found()
	if (pos - ctx.focus).Magnitude < 40 and not ctx.reduced then
		-- the payoff: a close look at his shocked face (he turns to the player); walking on ends it
		local dir = ((pos - ctx.focus) * FLAT + V3(0.01, 0, 0)).Unit
		Cameras.moment("found", 1.7, 0.25, function()
			local boss = Enemies.boss()
			if not boss then
				return nil, nil
			end
			local to = (boss.pos - ctx.focus) * FLAT
			if to.Magnitude > 1 then
				local turn = dir:Lerp(to.Unit, 0.12)
				dir = if turn.Magnitude > 0.05 then turn.Unit else to.Unit
			end
			return CFrame.lookAt(boss.pos - dir * 32 + V3(0, 14, 0), boss.pos + V3(0, 12, 0)), 62
		end)
	end
	kicks["Trees" .. n] = ctx.t
	plant("Trees", n)
	local color = Config.TreeLooks[n].Color
	Effects.leaves(pos + V3(0, 12, 0), color, 20, 14, color:Lerp(WHITE, 0.4))
	Effects.pulse(pos, LIME, 14, 0.5)
	Effects.number(pos + V3(0, 14, 0), "FOUND HIM!", LIME, true, 1.4)
	Cameras.shake(1.1, pos)
	Sounds.play("right")
end

------------------------------------------------------------------ setup
function Stage.start(c: any)
	ctx = c
	grade = Instance.new("ColorCorrectionEffect")
	grade.Name, grade.Enabled = "NKWorldGrade", false
	if not ctx.lab then
		grade.Parent = Lighting
	end
	flareBall = part("Flare", Enum.PartType.Ball, V3(3, 3, 3), Color3.fromRGB(255, 214, 110), 0)
	for i = 1, 6 do
		local p = part("FlareLight", Enum.PartType.Ball, V3(1, 1, 1), FLARE, 1)
		p.CFrame = CFrame.new(Config.pointAt((i - 0.5) / 6 * Config.PathLength) + V3(0, 14, 0))
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows, l.Enabled = FLARE, 50, 0, false, false
		l.Parent = p
		lights[i] = l
	end
	for i = 1, 24 do
		arrows[i] = part("RoadArrow", Enum.PartType.Block, V3(0.8, 0.12, 3.2), Color3.fromRGB(255, 232, 160), 0.5)
	end
	signs = { newSign(false), newSign(false), newSign(true) }
end

function Stage.flare(by: any)
	flareFrom = ctx.t
	flareHome = ctx.focus
	for _, who in ctx.people do
		if who.id == by then
			flareHome = who.root.Position
		end
	end
	Sounds.play("flare")
	Cameras.shake(0.35, flareHome)
end

function Stage.dawn()
	dawnOn = true
end

-- ROAD ARROWS: until the first wave, soft chevrons slide from the gate to the motel
local function stepArrows()
	local on = ctx.State:GetAttribute("Wave") == 0 and ctx.State:GetAttribute("Phase") == "Break"
	if on then
		local span = Config.PathLength - 8
		local pairs_ = #arrows / 2
		for i = 1, pairs_ do
			local d = ((i - 1) / pairs_ * span + (if ctx.reduced then 0 else ctx.t * 14)) % span + 4
			local at, dir = Enemies.road(d, 0)
			if ctx.see(at, 4) then
				local cf = CFrame.lookAlong(at + V3(0, 0.36, 0), dir)
				for side = -1, 1, 2 do
					put(arrows[i * 2 - (if side == 1 then 0 else 1)], cf * CFrame.new(side * 1.05, 0, 0) * ANG(0, rad(42 * side), 0))
				end
			end
		end
	elseif arrowsOn then
		for _, p in arrows do
			p.CFrame = Models.HIDE
		end
	end
	arrowsOn = on
end

------------------------------------------------------------------ BOSS ARRIVAL: lamps dip and it goes quiet, one call, two stomps, then he steps in. Only a picture: the Sim never waits for it.
local function dim(k: number)
	if k <= 0.01 then
		for _, d in dimmed or {} do
			d.o[d.key] = d.was
		end
		dimmed = nil
		return
	end
	if not dimmed then
		dimmed = {}
		local map, audio = ctx.map(), game:GetService("SoundService"):FindFirstChild("NKWorldAudio")
		for _, o in if map then map:GetDescendants() else {} do
			if o:IsA("Light") then
				table.insert(dimmed, { o = o, key = "Brightness", was = o.Brightness, low = o.Brightness * 0.06 })
			elseif o.Name == "LampGlow" and o:IsA("BasePart") then
				table.insert(dimmed, { o = o, key = "Color", was = o.Color, low = Color3.fromRGB(46, 38, 62) })
			end
		end
		for _, o in if audio then audio:GetChildren() else {} do
			if o:IsA("AudioPlayer") and o.Looping then
				table.insert(dimmed, { o = o, key = "Volume", was = o.Volume, low = o.Volume * 0.08 })
			end
		end
	end
	for _, d in dimmed :: { any } do
		d.o[d.key] = if d.key == "Color" then d.was:Lerp(d.low, k) else d.was + (d.low - d.was) * k
	end
end

function Stage.arrive()
	if arriveAt then
		return -- once per run: the wave event and the first snapshot may come in any order
	end
	arriveAt, arriveStep = ctx.t, 0
	Enemies.holdBoss(ctx.t + ARRIVE)
	-- a short look at the gate while he steps in; one step or a jump gives the camera back at once
	if not ctx.reduced then
		local run = ctx.run
		Effects.after(0.9, function()
			if ctx.run ~= run then
				return
			end
			local gate, dir = Config.pointAt(0)
			local from = Config.pointAt(42) + V3(-dir.Z, 0, dir.X) * 7 + V3(0, 6, 0)
			Cameras.moment("arrive", 2.9, 0.45, function(t)
				return CFrame.lookAt(from - dir * t * 1.2, gate + dir * (6 + t * 2) + V3(0, 10, 0)), 62
			end)
		end)
	end
end

-- true when this wave brings the boss
function Stage.wave(n: any): boolean
	local wave = Config.forNight(ctx.State:GetAttribute("Night") or 1).Waves[n]
	for _, g in wave or {} do
		if g[1] == "Boss" then
			Stage.arrive()
			return true
		end
	end
	return false
end

local BEATS = { 0.4, 1.2, 1.65 } -- the call, stomp, stomp
local function stepArrival(dt: number)
	local age = if arriveAt then ctx.t - arriveAt else math.huge
	local want = if age < ARRIVE then 1 else 0
	if want == 0 and dipK == 0 then
		return
	end
	dipK += (want - dipK) * math.min(1, dt * (if want == 1 then 9 else 5))
	if want == 0 and dipK < 0.02 then
		dipK = 0
	end
	dim(dipK)
	while want == 1 and BEATS[arriveStep + 1] and age >= BEATS[arriveStep + 1] do
		arriveStep += 1
		local gate = Config.pointAt(0)
		if arriveStep == 1 then
			Sounds.play("call")
			Effects.number(gate + V3(9, 11, 0), "HUH?!", Color3.fromRGB(150, 255, 226), true, 1.3)
		else
			Sounds.play("stomp")
			Cameras.shake(if arriveStep == 2 then 0.35 else 0.55) -- everybody feels these two
			Effects.poof(gate + V3(arriveStep * 2 - 4, 1, 0), DUST, 3, 6)
		end
	end
end

------------------------------------------------------------------ light
local lightKey = ""
local function stepLight(dt: number)
	local left = (ctx.State:GetAttribute("FlareUntil") or 0) - workspace:GetServerTimeNow()
	local rising = ctx.t - flareFrom < 0.45
	local want = if left > 0 and not rising then 1 else 0
	flareK += (want - flareK) * math.min(1, dt * (if want == 1 then 12 else 3.5))
	dawnK += ((if dawnOn then 1 else 0) - dawnK) * math.min(1, dt * 1.1)
	local high = flareHome * FLAT + V3(0, 32, 0)
	if rising then
		local k = (ctx.t - flareFrom) / 0.45
		put(flareBall, CFrame.new((flareHome + V3(0, 3, 0)):Lerp(high, 1 - (1 - k) ^ 2)))
	elseif flareK > 0.05 then
		put(flareBall, CFrame.new(high + V3(sin(ctx.t * 2), sin(ctx.t * 3) * 0.6, 0)))
	elseif flareBall.CFrame ~= Models.HIDE then
		flareBall.CFrame = Models.HIDE
	end
	if flareK > 0.01 or dawnK > 0.01 or dipK > 0.01 then
		if not touched then
			touched = true
			baseLight = { exposure = Lighting.ExposureCompensation, ambient = Lighting.Ambient, outdoor = Lighting.OutdoorAmbient, clock = Lighting.ClockTime }
			grade.Enabled = true
		end
		local flick = if ctx.reduced or flareK < 0.05 then 1 else 0.96 + 0.04 * sin(ctx.t * 31)
		local key = `{math.round(flareK * flick * 200)}/{math.round(dawnK * 400)}/{math.round(dipK * 200)}`
		if key == lightKey then
			return
		end
		lightKey = key
		grade.TintColor = WHITE:Lerp(Color3.fromRGB(255, 246, 222), flareK):Lerp(Color3.fromRGB(255, 236, 206), dawnK)
		-- the light warms the ground; Hunters and monsters must keep their own colours
		grade.Saturation = -0.04 * flareK + 0.12 * dawnK
		Lighting.ExposureCompensation = baseLight.exposure - 0.12 * flareK * flick + 0.25 * dawnK - 0.7 * dipK
		Lighting.Ambient = baseLight.ambient:Lerp(FLARE_AIR, flareK * 0.4):Lerp(DAWN, dawnK * 0.6)
		Lighting.OutdoorAmbient = baseLight.outdoor:Lerp(FLARE_AIR, flareK * 0.4):Lerp(DAWN, dawnK * 0.6)
		-- a win: the real sun comes up over the motel
		local night = if baseLight.clock > 12 then baseLight.clock - 24 else baseLight.clock
		Lighting.ClockTime = if dawnK > 0.01 then (night + (6.6 - night) * dawnK) % 24 else baseLight.clock
		for _, l in lights do
			l.Enabled = flareK > 0.01 or dawnK > 0.01
			l.Brightness = 0.35 * flareK * flick + 1.2 * dawnK
			l.Color = FLARE:Lerp(DAWN, dawnK)
		end
	elseif touched then
		touched, lightKey = false, ""
		grade.Enabled = false
		Lighting.ExposureCompensation, Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.ClockTime = baseLight.exposure, baseLight.ambient, baseLight.outdoor, baseLight.clock
		for _, l in lights do
			l.Enabled, l.Brightness = false, 0
		end
	end
end

------------------------------------------------------------------ PEEK: low camera on the road, the boss walks out in front of a huge moon, his lamp clicks on, he roars, the camera goes back
local function peekStop()
	if peek then
		Effects.poof(peek.pos + V3(0, 8, 0), Color3.fromRGB(96, 80, 140), 7, 14)
		peek.rig.model:Destroy()
		peek.moon:Destroy()
		peek.lamp:Destroy()
		peek = nil
	end
end

-- once per run, also for a phone that loads after the Peek: look at the gate, where the monsters come from
function Stage.faceGate()
	local to = (Config.pointAt(0) - Config.Spawn) * FLAT -- a run starts at Spawn; focus may still be where the last run ended
	Cameras.face(to.Unit + V3(0, -0.7, 0))
end

local function peekShot(t: number): (CFrame?, number?)
	if not peek then
		return nil, nil
	end
	local k = t / peek.len
	if k > 0.1 and not peek.glow.Enabled then
		peek.glow.Enabled = true
		Models.tint(peek.rig, "none")
		Sounds.play("lamp")
	end
	local walk = math.clamp((k - 0.06) / 0.36, 0, 1)
	local roar = math.clamp((k - 0.46) / 0.08, 0, 1) * math.clamp((0.98 - k) / 0.08, 0, 1)
	local steps = math.floor(walk * 3 + 0.5)
	if steps ~= peek.steps then
		peek.steps = steps
		Sounds.play("stomp")
		Cameras.shake(0.3)
	end
	if roar > 0.3 and not peek.roared then
		peek.roared = true
		Sounds.play("roar")
		Cameras.shake(0.7)
	end
	peek.walk, peek.roar, peek.t = walk, roar, t
	return CFrame.lookAt(peek.cam + peek.dir * (if ctx.reduced then 0 else k * 2.5), peek.pos + V3(0, 12, 0)), 58
end

local function stepPeek()
	if not peek or not peek.walk then
		return
	end
	local s = sin(peek.walk * math.pi * 3)
	local joints, pivot = peek.rig.joints, Models.pivot
	local up = peek.roar * rad(125)
	local groups = {
		legL = pivot(joints.legL, ANG(s * 0.5, 0, 0)), legR = pivot(joints.legR, ANG(-s * 0.5, 0, 0)),
		armL = pivot(joints.armL, ANG(-s * 0.5, 0, -0.1 - up)), armR = pivot(joints.armR, ANG(s * 0.5, 0, 0.1 + up)),
		head = pivot(joints.head, ANG(peek.roar * 0.15 + (if ctx.reduced then 0 else sin(peek.t * 45) * 0.04 * peek.roar), 0, 0)),
	}
	Models.idle(peek.rig, ctx.t, groups, 0)
	Models.setScale(peek.rig, 1 + peek.roar * 0.08)
	Models.pose(peek.rig, CFrame.lookAlong(peek.pos + peek.dir * (1 - peek.walk) * 6, -peek.dir) * ANG(0, 0, s * 0.06), groups, ctx.P, ctx.C)
end

-- left = seconds until the phase ends. About 3 s on the first night, shorter when they know him.
function Stage.peekStart(left: number)
	local len = math.min(if (ctx.State:GetAttribute("Night") or 1) == 1 then 3.2 else 2.2, left - 0.2)
	if peek or len < 1.5 then
		return
	end
	local rig = Models.new("Boss", nil, ctx.folder)
	Models.tint(rig, "dark")
	local pos, dir = Config.pointAt(20)
	local cam = Config.pointAt(50) + V3(-dir.Z, 0, dir.X) * 5 + V3(0, 4.5, 0)
	local away = ((pos - cam) * FLAT).Unit
	local moon = part("PeekMoon", Enum.PartType.Cylinder, V3(0.5, 40, 40), Color3.fromRGB(150, 92, 60), 0)
	local behind = pos + away * 9 + V3(0, 14, 0)
	moon.CFrame = CFrame.lookAlong(behind, -away) * ANG(0, rad(90), 0)
	-- a warm lamp in front of him, so face and body show in full colour
	local lamp = part("PeekLamp", Enum.PartType.Ball, V3(1, 1, 1), DAWN, 1)
	lamp.CFrame = CFrame.new(pos - away * 13 + V3(0, 15, 9))
	local glow = Instance.new("PointLight")
	glow.Color, glow.Range, glow.Brightness, glow.Shadows, glow.Enabled = Color3.fromRGB(255, 226, 180), 30, 0.3, false, false
	glow.Parent = lamp
	peek = { rig = rig, moon = moon, lamp = lamp, glow = glow, pos = pos, cam = cam, dir = away, len = len, steps = 0 }
	Cameras.moment("peek", len, 0, peekShot, peekStop)
end

------------------------------------------------------------------ every frame
function Stage.step(dt: number)
	stepArrival(dt)
	stepLight(dt)
	stepArrows()
	stepHiding(dt)
	stepPeek()
end

function Stage.clear()
	dawnOn, flareFrom = false, -10
	arriveAt, dipK = nil, 0
	dim(0)
	table.clear(kicks)
end

return Stage
