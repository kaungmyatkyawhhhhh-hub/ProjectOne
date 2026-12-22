--!strict
-- World: everything of the match you see on the map (only on this player's screen). The server sends numbers, this draws them.
local LTD = script.Parent
local Cfg, Art, Boss = require(LTD:WaitForChild("Config")) :: any, require(LTD:WaitForChild("Art")) :: any, require(LTD:WaitForChild("BossScene")) :: any
local Rigs = { Rig = require(LTD:WaitForChild("Rig")) :: any, Hut = require(LTD:WaitForChild("Hut")) :: any } :: any -- the legends' own bodies
local Models = LTD:WaitForChild("Models")
local Cast = Models:WaitForChild("Cast")
local State = LTD:WaitForChild("State")
local UnitFolder = State:WaitForChild("Units")
local V3, CF, rgb, WHITE = Vector3.new, CFrame.new, Color3.fromRGB, Color3.new(1, 1, 1)
local S, ROAD = Cfg.Scale, -1.2 * Cfg.Scale
local World = { units = {} :: any, enemies = {} :: any, selected = nil :: number?, Rigs = Rigs }
local root = Instance.new("Folder")
root.Name = "LTD_World"
root.Parent = workspace
local rad, sin, exp = math.rad, math.sin, math.exp
local moveP, moveC = {}, {} -- all part moves of a frame go out together
local function put(p: BasePart, cf: CFrame)
	table.insert(moveP, p)
	table.insert(moveC, cf)
end
local FAR = CF(0, -200, 0)
local function part(name: string, size: number): BasePart
	local p = Cast:WaitForChild(name):Clone() :: BasePart
	p.Size *= size
	p.Parent = root
	return p
end
-- a body: Kind_Body plus the parts on joints
local function body(kind: string, def: any, size: number): any
	local b = { parts = {}, size = size }
	for _, t in Cast:GetChildren() do
		local n = t.Name:match("^" .. kind .. "_(%w+)$")
		if n then
			local at = def.Joints[n] or Vector3.zero
			table.insert(b.parts, { p = part(t.Name, size), n = n, j = at * size, off = (t.CFrame - at).Position * size })
		end
	end
	return b
end
local NONE = CF()
local function pose(b: any, at: CFrame, turn: any)
	for _, q in b.parts do
		put(q.p, at * CF(q.j) * (turn[q.n] or NONE) * CF(q.off))
	end
end
local function tint(b: any, c: Color3)
	if b.color ~= c then
		b.color = c
		for _, q in b.parts do
			if q.n ~= "Glow" then
				q.p.Color = c
			end
		end
	end
end

-- FX: dust and stars from a few movers, rings, shots
local puffs, puffAt = {}, 0
for i = 1, 14 do
	local a = Instance.new("Attachment")
	a.Parent = workspace.Terrain
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Rate, e.Speed, e.SpreadAngle, e.Drag, e.LightInfluence = "rbxasset://textures/particles/smoke_main.dds", 0, NumberRange.new(2, 6), Vector2.new(180, 60), 4, 0.6
	e.Lifetime, e.Size = NumberRange.new(0.3, 0.6), NumberSequence.new(0.5, 1.7)
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) })
	e.Parent = a
	puffs[i] = { a = a, e = e }
end
local function puff(pos: Vector3, color: Color3, n: number, size: number?)
	puffAt = puffAt % #puffs + 1
	local q = puffs[puffAt]
	q.a.WorldPosition, q.e.Color = pos, ColorSequence.new(color)
	q.e.Size = NumberSequence.new(0.4 * (size or 1), 1.5 * (size or 1))
	q.e:Emit(n)
end
local fx, pools = {}, {} :: any -- fx = { step(age) -> still alive }
local function take(name: string, size: number): BasePart
	local pool = pools[name] or {}
	pools[name] = pool
	local p = table.remove(pool) or part(name, 1)
	p.Size = Cast[name].Size * size
	return p
end
local function giveBack(name: string, p: BasePart)
	p.CFrame = FAR
	table.insert(pools[name], p)
end
local function ring(pos: Vector3, from: number, to: number, time: number, color: Color3, clear: number?)
	local p = take("Ring", 1)
	p.Color = color
	table.insert(fx, { t = 0, step = function(t: number)
		local a = t / time
		if a >= 1 then
			giveBack("Ring", p)
			return false
		end
		local r = from + (to - from) * (1 - (1 - a) ^ 2)
		p.Size, p.Transparency = V3(r * 2, 0.05, r * 2), (clear or 0.2) + (1 - (clear or 0.2)) * a * a
		put(p, CF(pos))
		return true
	end })
end
World.ring, World.puff = ring, puff

-- ENEMIES
local spare = {} :: any
local function enemy(kind: string): any
	local key = if kind == "Boss" then "Boss" .. Cfg.Legend else kind
	local list = spare[key] or {}
	spare[key] = list
	local e = table.remove(list)
	if not e then
		if kind == "Boss" then
			local m = Rigs[Art.Units[Cfg.Legend].Rig]
			e = { m = m, rig = m.make(S), size = S }
			e.rig.model.Parent = root
		else
			local def = Art.Enemies[kind]
			e = { def = def, b = body(kind, def, def.Size), feet = {}, size = def.Size }
			for i = 1, if def.Foot then 2 else 0 do
				e.feet[i] = part(def.FootPart or "Foot", def.Size * def.FootSize)
				e.feet[i].CastShadow = false
			end
			local g = Instance.new("BillboardGui")
			g.Size, g.StudsOffsetWorldSpace, g.LightInfluence, g.MaxDistance, g.Enabled = UDim2.fromScale(if def.Heavy then 3 else 1.9, 0.28), V3(0, def.High * def.Size - def.Size * 1.2, 0), 0, 90, false
			local back = Instance.new("Frame")
			back.Size, back.BackgroundColor3, back.BorderSizePixel = UDim2.fromScale(1, 1), rgb(24, 18, 34), 0
			local fill = Instance.new("Frame")
			fill.Position, fill.Size, fill.BackgroundColor3, fill.BorderSizePixel, fill.Name = UDim2.fromScale(0.03, 0.18), UDim2.fromScale(0.94, 0.64), rgb(255, 74, 74), 0, "Fill"
			fill.Parent, back.Parent, g.Parent = back, g, e.b.parts[1].p
			e.bar, e.fill = g, fill
		end
	end
	e.kind, e.key, e.phase, e.hit, e.hpShown, e.yaw, e.hop, e.call, e.falling = kind, key, math.random() * 6, 9, 1, nil, nil, nil, nil
	e.out, e.dash, e.high = nil, false, 0
	return e
end
local function hide(e: any)
	if e.rig then
		for _, p in e.rig.parts do
			put(p, FAR)
		end
	else
		for _, q in e.b.parts do
			put(q.p, FAR)
		end
		for _, f in e.feet do
			put(f, FAR)
		end
		e.bar.Enabled = false
	end
	table.insert(spare[e.key], e)
end
-- the beaten boss falls and stays on the road until the next match, the way home or his scene
local fallen: any = nil
local film: any = nil -- the camera while it looks at him: { type, cf, t }
function World.look(on: boolean) -- the match is won: go and see him fall, from the side and from above the units
	local cam = workspace.CurrentCamera
	if not on then
		if film then
			cam.CameraType, cam.CFrame = film.type, film.cf
			film = nil
		end
	elseif fallen and fallen.at and not film and not Boss.Playing and not game:GetService("GuiService").ReducedMotionEnabled then
		local at, tall, long = fallen.rest, fallen.m.High * S, not fallen.m.Heavy
		local eye = cam.CFrame.Position - at.Position
		local side = if long then at.RightVector * (if at.RightVector:Dot(eye) < 0 then -1 else 1) else at.LookVector -- the hut shows its door
		local mid = at * V3(0, tall * 0.22, if long then tall * 0.36 else 0)
		film = { type = cam.CameraType, cf = cam.CFrame, t = 0, to = CFrame.lookAt(mid + side * tall * 1.05 + V3(0, tall * 1.35, 0), mid) }
		cam.CameraType = Enum.CameraType.Scriptable
		local mine = film
		table.insert(fx, { t = 0, step = function(t: number)
			if film ~= mine then
				return false
			end
			local x = math.min(1, t / 0.7)
			cam.CFrame = mine.cf:Lerp(mine.to, x * x * (3 - 2 * x))
			return true
		end })
	end
end
local function lie(e: any)
	fallen = e
	local from, yaw = e.at, if e.m.Heavy then 0 else e.m.aim(Cfg, e.at, e.shown, e.m.High * S)
	e.rest = from * CFrame.Angles(0, yaw, 0)
	local start: number?, cue, landed = nil, 1, false
	table.insert(fx, { t = 0, step = function(now: number)
		local p = State:GetAttribute("Phase")
		if Boss.Playing or p == "Ready" or p == "Count" or (not e.falling and now > 0.5) then -- not falling = he won
			World.look(false)
			e.m.lights(e, 1)
			hide(e)
			fallen = nil
			return false
		elseif e.falling then
			start = start or now
			local t, f = now - start :: number, e.m.Fall
			if t < 5 then
				local x = math.clamp((t - 0.1) / 1.2, 0, 1)
				e.at = from * CFrame.Angles(0, yaw * x * x * (3 - 2 * x), 0)
				e.m.fall(e, t)
			end
			while f.Cues[cue] and t >= f.Cues[cue][1] do
				Art.sound(f.Cues[cue][2], f.Cues[cue][3], f.Cues[cue][4])
				cue += 1
			end
			if not landed and t >= f.Down then
				landed = true
				for _, d in f.Marks do -- dust along the body
					puff((e.at * CF(if e.m.Heavy then d * S else 0, 0.4, if e.m.Heavy then 0 else d * S)).Position, f.Dust, 14, 2.4)
				end
				ring(e.at.Position + V3(0, 0.3, 0), 1, 8, 0.45, f.Dust, 0.25)
			end
		end
		return true
	end })
end
local gap, lastAt, honkAt = 0.1, 0, 0
function World.snap(b: buffer, shots: any)
	local now, seen = os.clock(), {}
	if now - lastAt < 0.4 then
		gap += (math.clamp(now - lastAt, 0.03, 0.2) - gap) * 0.2
	end
	lastAt = now
	for i = 0, buffer.readu8(b, 4) - 1 do
		local o = 5 + i * 7
		local id, d, hp = buffer.readu16(b, o), buffer.readu16(b, o + 3) / 50, buffer.readu8(b, o + 5) / 255
		local e = World.enemies[id]
		if Cfg.KindOrder[buffer.readu8(b, o + 2)] == "Boss" and now - (World.FellAt or -9) < 2 then
			continue -- an old picture: he is falling already
		end
		if not e then
			e = enemy(Cfg.KindOrder[buffer.readu8(b, o + 2)])
			e.shown, e.hp = d, 1
			World.enemies[id] = e
			if e.kind ~= "Boss" and d > 6 * S then -- out of the boss or a big sack: it hops onto the road
				puff(Cfg.pointAt(d) + V3(0, 1, 0), e.def.Dust, 6)
				e.out = 0
			end
		end
		e.from, e.to, e.t0 = e.shown, d, now
		if hp < e.hp then
			e.hit = 0
		end
		local how = buffer.readu8(b, o + 6)
		if how == 2 and not e.dash and e.pos then -- hit for the first time: off it goes
			puff(e.pos + V3(0, 0.8, 0), e.def.Dust, 5, 0.9)
			if now - honkAt > 0.25 then
				honkAt = now
				Art.sound("honk", 0.22, 1.15 + math.random() * 0.25)
			end
		end
		e.hp, e.slowed, e.dash = hp, how == 1, how == 2
		seen[id] = true
	end
	for _, s in shots do
		World.shoot(s[1], s[2])
	end
	for id, e in World.enemies do
		if not seen[id] then
			World.enemies[id] = nil
			if e.kind ~= "Boss" and State:GetAttribute("Phase") ~= "Result" then
				local p = Cfg.pointAt(e.to)
				if e.to < Cfg.PathLength - 2 then
					local heavy = e.def.Heavy
					puff(p + V3(0, 0.6, 0), e.def.Dust, if heavy then 16 else 8, if heavy then 1.8 else 1)
					Art.sound("poof", if heavy then 0.5 else 0.28, 0.9 + math.random() * 0.25)
					if e.kind == "Goose" and math.random() < 0.25 then
						Art.sound("honk", 0.16, 1 + math.random() * 0.3)
					end
				end
			end
			if e.kind == "Boss" and e.at and not Boss.Playing then
				lie(e)
			else
				hide(e)
			end
		end
	end
end
function World.boss(): any
	for _, e in World.enemies do
		if e.kind == "Boss" then
			return e
		end
	end
	return nil
end
local function stepEnemy(e: any, dt: number, now: number)
	local a = math.clamp((now - e.t0) / gap, 0, 1.2)
	local was = e.shown
	e.shown = e.from + (e.to - e.from) * a
	local pos, dir = Cfg.pointAt(e.shown)
	local want = math.atan2(-dir.X, -dir.Z)
	e.yaw = if e.yaw then e.yaw + ((want - e.yaw + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 9) else want
	e.hit += dt
	local at = CF(pos.X, ROAD, pos.Z) * CFrame.Angles(0, e.yaw, 0)
	e.pos = at.Position
	if e.rig then
		if Boss.Playing then -- the entrance shows its own
			for _, p in e.rig.parts do
				put(p, FAR)
			end
			return
		end
		local step = e.phase // math.pi
		if e.hop then
			e.hop += dt * (State:GetAttribute("Speed") or 1)
		else
			e.phase += math.max(0, e.shown - was) / (e.m.Stride * S)
		end
		if e.call then
			e.call -= dt
		end
		e.at = at
		e.m.walk(e, at)
		if e.m.Heavy and e.phase // math.pi ~= step then -- a hut makes heavy steps
			puff(pos + dir * 1.2 + V3(0, ROAD + 0.2, 0), rgb(240, 246, 255), 5, 1)
			Art.sound("stomp", 0.2, 1.25)
		end
		return
	end
	local def, z = e.def, e.size
	e.phase += math.max(0, e.shown - was) / (def.Stride * z * 0.32)
	local s = sin(e.phase)
	local knock = if e.hit < 0.16 then 1 - e.hit / 0.16 else 0
	local lift = (math.abs(s) * 0.22 + (def.Hop or 0) * math.abs(sin(e.phase * 0.5))) * z
	if e.out then
		e.out += dt * (State:GetAttribute("Speed") or 1)
		lift += 2.6 * math.max(0, sin(math.min(1, e.out / 0.38) * math.pi))
	end
	local up = at * CF(0, lift, 0) * CFrame.Angles(rad(if e.dash then -26 else -4 + 16 * knock), 0, rad((def.Roll or 6) * s))
	local arms = {} :: any
	if def.Arms == "swing" then
		arms = { ArmL = CFrame.Angles(rad(30 * s), 0, 0), ArmR = CFrame.Angles(rad(-30 * s), 0, 0) }
	elseif def.Arms == "flap" then
		local w = rad(20 + 48 * math.abs(sin(e.phase * 1.4)))
		arms = { ArmL = CFrame.Angles(0, 0, -w), ArmR = CFrame.Angles(0, 0, w) }
	elseif def.Arms == "pound" then
		arms = { Club = CF(0, 1.1 * z * math.abs(sin(e.phase)), 0) }
	end
	pose(e.b, up, arms)
	for i = 1, #e.feet do
		local k = if i == 1 then 1 else -1
		put(e.feet[i], up * CF(def.Foot.X * k * z, def.Foot.Y * z, 0) * CFrame.Angles(rad(38 * s * k), 0, 0) * CF(V3(0, -0.42, -0.14) * z * def.FootSize))
	end
	tint(e.b, if knock > 0 then rgb(255, 128, 118) elseif e.slowed then rgb(255, 196, 120) else WHITE)
	local show = e.hp < 0.999
	if e.bar.Enabled ~= show then
		e.bar.Enabled = show
	end
	if show and math.abs(e.hpShown - e.hp) > 0.003 then
		e.hpShown += (e.hp - e.hpShown) * math.min(1, dt * 14)
		e.fill.Size = UDim2.fromScale(0.94 * e.hpShown, 0.64)
	end
end

-- UNITS
local function build(kind: string): any
	local def = Art.Units[kind]
	local u = { kind = kind, def = def, shot = 9, aim = 0, yaw = nil, born = 0, stun = 0, phase = math.random() * 6 }
	if def.Rig then
		u.rig = Rigs[def.Rig].make(def.Size)
		u.rig.model.Parent = root
	else
		u.b = body(kind, def, def.Size)
	end
	return u
end
local function each(u: any, f: (BasePart) -> ())
	for _, p in if u.rig then u.rig.parts else {} do
		f(p)
	end
	for _, q in if u.b then u.b.parts else {} do
		f(q.p)
	end
	if u.base then
		f(u.base)
		f(u.rim)
	end
end
local function drop(u: any)
	each(u, function(p)
		p:Destroy()
	end)
	if u.rig then
		u.rig.model:Destroy()
	end
end
local function poseUnit(u: any, at: CFrame, dt: number)
	u.phase += dt
	u.shot += dt
	u.stun = math.max(0, u.stun - dt)
	local def, s = u.def, sin(u.phase * 2.2)
	local hit = if u.shot < 0.4 then exp(-u.shot * 9) else 0 -- 1 right at the shot, then back
	if u.stun > 0 then
		at *= CFrame.Angles(0, 0, rad(7 * sin(u.phase * 9)))
		hit = 0
	end
	if u.rig then
		Rigs[def.Rig].unit(u.rig, at, s, hit)
		return
	end
	local t: any, move = nil, def.Move
	at *= CF(0, 0.03 * s, 0)
	if move == "throw" then
		t = { ArmR = CFrame.Angles(rad(14 + 100 * hit), 0, 0), Head = CFrame.Angles(rad(3 * s - 6 * hit), rad(6 * sin(u.phase * 0.7)), 0) }
		at *= CFrame.Angles(rad(-7 * hit), 0, 0)
	elseif move == "nod" then
		t = { Head = CFrame.Angles(rad(2 * s + 26 * hit), 0, 0) }
		at *= CF(0, 0, 0.25 * hit)
	elseif move == "crow" then
		t = { Head = CFrame.Angles(rad(3 * s + 30 * hit), 0, 0), ArmL = CFrame.Angles(0, 0, rad(-5 - 75 * hit)), ArmR = CFrame.Angles(0, 0, rad(5 + 75 * hit)) }
		at *= CF(0, 0.35 * hit, 0) * CFrame.Angles(rad(8 * hit), 0, 0)
	else
		local side = if (u.count or 0) % 2 == 0 then 1 else -1
		local h = CFrame.Angles(rad(3 * s - 10 * hit), rad(9 * sin(u.phase * 0.9)), 0)
		t = { Head = h, Glow = h, ArmL = CFrame.Angles(rad(8 + (if side == 1 then 95 else 15) * hit), 0, 0), ArmR = CFrame.Angles(rad(8 + (if side == 1 then 15 else 95) * hit), 0, 0) }
		at *= CF(0, 0, -0.9 * hit) * CFrame.Angles(rad(-14 * hit), 0, 0)
	end
	pose(u.b, at, t)
	tint(u.b, if u.stun > 0 then rgb(150, 150, 200) else WHITE)
end
local GROW = { 1, 1.07, 1.14, 1.24 }
-- a lamp steps aside while a unit stands on its spot
local lamps, hidden = {}, {} :: { BasePart }
function World.legend() -- another map came in
	lamps = {}
	for _, p in workspace:WaitForChild("Map"):GetChildren() do
		if p:IsA("BasePart") and (p.Name == "Lamp" or p.Name == "Lamp_Glow") then
			table.insert(lamps, p)
		end
	end
end
World.legend()
local function clearLamps()
	for _, p in lamps do
		local near = false
		for _, u in World.units do
			near = near or (Vector2.new(p.Position.X, p.Position.Z) - Vector2.new(u.pos.X, u.pos.Z)).Magnitude < 2.4
		end
		p.LocalTransparencyModifier = if near then 1 else 0
	end
end
function World.stage(mid: Vector3?) -- home: no tree, lamp or fence between the camera and you, or hanging into the picture
	for _, p in hidden do
		p.LocalTransparencyModifier = 0
	end
	hidden = {}
	for _, p in if mid then workspace:WaitForChild("Map"):GetChildren() else {} do
		if p:IsA("BasePart") and p.Size.Magnitude < 25 and p.Position.Y + p.Size.Y / 2 > 3 then
			local d = p.Position - mid :: Vector3
			if math.abs(d.X) < 9 and d.Z > -1 and d.Z < 34 then
				p.LocalTransparencyModifier = 1
				table.insert(hidden, p)
			end
		end
	end
end
local function sync(c: Instance)
	local id = tonumber(c.Name) :: number
	local u = World.units[id]
	local kind, level = c:GetAttribute("kind") :: string, c:GetAttribute("level") :: number
	if not u or u.level ~= level then -- a new level is a slightly bigger body and a new rim colour
		local old = u
		if old then
			drop(old)
		end
		local def = table.clone(Art.Units[kind])
		def.Size *= GROW[level]
		u = { kind = kind, def = def, shot = 9, stun = if old then old.stun else 0, born = 0, phase = if old then old.phase else math.random() * 6, yaw = if old then old.yaw else math.pi }
		if def.Rig then
			u.rig = Rigs[def.Rig].make(def.Size)
			u.rig.model.Parent = root
		else
			u.b = body(kind, def, def.Size)
		end
		u.base, u.rim = part("Plinth", 0.56), part("PlinthRim", 0.56)
		u.rim.Color = Art.Levels[level]
		if level >= 3 then
			u.rim.Material = Enum.Material.Neon
		end
		u.level, u.id = level, id
		World.units[id] = u
		local pos = c:GetAttribute("pos") :: Vector3
		u.pos = pos
		clearLamps()
		if old then
			ring(pos + V3(0, 0.2, 0), 0.6, 3, 0.45, Art.Levels[level], 0)
			puff(pos + V3(0, 1.6, 0), Art.Levels[level], 12, 0.7)
			Art.sound("upgrade", 0.45, ({ 1, 1, 4 / 3, 3 / 2 })[level]) -- A, D, E: in tune with the music
		else
			puff(pos + V3(0, 0.3, 0), rgb(226, 190, 130), 12, 1)
			Art.sound("place", 0.6)
		end
	end
	u.owner, u.spent, u.star = c:GetAttribute("owner"), c:GetAttribute("spent"), c:GetAttribute("star")
end
UnitFolder.ChildAdded:Connect(function(c)
	sync(c)
	c.AttributeChanged:Connect(function()
		sync(c)
	end)
end)
UnitFolder.ChildRemoved:Connect(function(c)
	local id = tonumber(c.Name) :: number
	local u = World.units[id]
	if u then
		if State:GetAttribute("Phase") ~= "Ready" then
			puff(u.pos + V3(0, 1, 0), rgb(226, 190, 130), 12, 1)
		end
		drop(u)
		World.units[id] = nil
		clearLamps()
	end
	if World.selected == id then
		World.select(nil)
	end
end)
function World.shoot(uid: number, eid: number)
	local u, e = World.units[uid], World.enemies[eid]
	if not u or not e or not e.t0 then
		return
	end
	local def = u.def
	local at, goal = u.pos, e.pos or Cfg.pointAt(e.shown)
	u.shot, u.count = 0, (u.count or 0) + 1
	if (goal - at).Magnitude > 0.1 then
		u.want = math.atan2(at.X - goal.X, at.Z - goal.Z)
	end
	Art.sound(def.Say, if def.Say == "caw" then 0.3 else 0.22, (def.Pitch or 1) * (0.94 + math.random() * 0.12))
	local high = def.High * def.Size
	if def.Shot then
		local p = take(def.Shot, def.ShotSize)
		local start = at + V3(0, high * 0.55, 0)
		local fly = math.clamp((goal - at).Magnitude / 52, 0.12, 0.28) * (if def.Arc then 1.9 else 1)
		table.insert(fx, { t = 0, step = function(t: number)
			local a = t / fly
			local g = (if e.pos then e.pos else goal) + V3(0, 0.9, 0)
			if a >= 1 then
				giveBack(def.Shot, p)
				puff(g, if def.Ring then def.Ring else rgb(255, 240, 214), 6, 0.8)
				Art.sound(def.Hit, 0.2, 0.9 + math.random() * 0.2)
				if def.Ring then
					ring(V3(g.X, ROAD + 0.15, g.Z), 0.4, Cfg.Units[u.kind].Splash, 0.3, def.Ring, 0.25)
				end
				return false
			end
			put(p, CFrame.lookAt(start:Lerp(g, a) + V3(0, (def.Arc or 0.3) * 4 * a * (1 - a), 0), g) * CFrame.Angles(if def.Spin then t * 34 else 0, 0, 0))
			return true
		end })
	elseif def.Ring then
		ring(at + V3(0, 0.25, 0), 0.8, Cfg.Units[u.kind].Range[u.level], 0.42, def.Ring, 0.35)
	else -- claws: a red slash on the enemy
		local tail = take("Pebble", 1)
		tail.Material, tail.Color = Enum.Material.Neon, def.Streak
		local start = at + V3(0, high * 0.45, 0)
		table.insert(fx, { t = 0, step = function(t: number)
			local a = t / 0.12
			local g = (e.pos or goal) + V3(0, 0.9, 0)
			if a >= 1 then
				giveBack("Pebble", tail)
				tail.Material, tail.Color = Enum.Material.SmoothPlastic, WHITE
				puff(g, def.Streak, 4, 0.5)
				return false
			end
			tail.Size = V3(0.16, 0.16, math.max(0.3, (g - start).Magnitude * 0.45))
			put(tail, CFrame.lookAt(start:Lerp(g, a), g))
			return true
		end })
	end
end

-- PICK, GHOST, RANGE
local range = part("Disc", 1)
range.Transparency, range.CFrame = 0.82, FAR
local edge = part("Ring", 1)
edge.Transparency, edge.CFrame = 0.25, FAR
local function showRange(pos: Vector3?, r: number, color: Color3)
	if pos then
		range.Size, edge.Size = V3(r * 2, 0.05, r * 2), V3(r * 2, 0.05, r * 2)
		range.Color, edge.Color = color, color
		range.CFrame, edge.CFrame = CF(pos + V3(0, 0.12, 0)), CF(pos + V3(0, 0.16, 0))
	else
		range.CFrame, edge.CFrame = FAR, FAR
	end
end
function World.select(id: number?)
	World.selected = id
	if not id then
		showRange(nil, 1, WHITE)
	end
end
-- the unit under this point of the screen
function World.pick(at: Vector2): number?
	local cam, best, near = workspace.CurrentCamera, nil, math.huge
	for id, u in World.units do
		local mid = u.pos + V3(0, u.def.High * u.def.Size * 0.45, 0)
		local p, on = cam:WorldToViewportPoint(mid)
		if on then
			local px = math.max(26, cam.ViewportSize.Y * 1.9 / (p.Z * 2 * math.tan(rad(cam.FieldOfView / 2))))
			local d = (Vector2.new(p.X, p.Y) - at).Magnitude
			if d < px and p.Z < near then
				best, near = id, p.Z
			end
		end
	end
	return best
end
-- the place on the ground under this point of the screen
function World.ground(at: Vector2): Vector3?
	local ray = workspace.CurrentCamera:ViewportPointToRay(at.X, at.Y)
	if ray.Direction.Y > -0.02 then
		return nil
	end
	local p = ray.Origin - ray.Direction * (ray.Origin.Y / ray.Direction.Y)
	return V3(math.clamp(p.X, -Cfg.Bounds.X, Cfg.Bounds.X), 0, math.clamp(p.Z, -Cfg.Bounds.Z, Cfg.Bounds.Z))
end
local ghost: any = nil
function World.ghost(kind: string?)
	if ghost then
		drop(ghost)
		ghost = nil
		showRange(nil, 1, WHITE)
	end
	if kind then
		World.select(nil)
		ghost = build(kind)
		each(ghost, function(p)
			p.Transparency, p.CastShadow = 0.35, false
		end)
	end
end
function World.ghostAt(pos: Vector3): boolean
	if not ghost then
		return false
	end
	local spots = {}
	for _, u in World.units do
		table.insert(spots, u.pos)
	end
	ghost.pos, ghost.ok = pos, (Cfg.canPlace(pos, spots))
	return ghost.ok
end
function World.whistle()
	local e = World.boss()
	if e and e.pos then
		e.call = 1.6
		for i = 0, 2 do
			task.delay(i * 0.18, ring, e.pos + V3(0, 0.3, 0), 1, Cfg.Whistle.Range, 0.7, rgb(190, 130, 255), 0.1)
		end
		for _, u in World.units do
			if (u.pos - e.pos).Magnitude <= Cfg.Whistle.Range then
				u.stun = Cfg.Whistle.Stun
			end
		end
	end
end
function World.hop()
	local e = World.boss()
	if e and e.pos then
		local speed = State:GetAttribute("Speed") or 1
		e.hop = 0
		Art.sound("jump", 0.6)
		task.delay((Cfg.Hop.Crouch + Cfg.Hop.Air) / speed, function() -- down it comes
			if e.pos and not e.falling then
				ring(e.pos + V3(0, 0.3, 0), 1, 7, 0.5, rgb(225, 240, 255), 0.1)
				puff(e.pos + V3(0, 0.4, 0), rgb(240, 246, 255), 26, 2.4)
				Art.sound("stomp", 0.7)
			end
		end)
	end
end
function World.fall()
	local e = World.boss()
	World.FellAt = os.clock()
	if e and e.at and not Boss.Playing then -- do not wait for the picture: it can come late or get lost
		for id, q in World.enemies do
			if q == e then
				World.enemies[id] = nil
			end
		end
		lie(e)
	end
	e = e or fallen
	if e then
		e.falling = true
		if e.at then
			puff(e.at.Position + V3(0, 0.55 * e.m.High * S, 0), WHITE, 22, 2.4)
		end
	end
end
function World.step(dt: number)
	local now = os.clock()
	for _, e in World.enemies do
		stepEnemy(e, dt, now)
	end
	local scene = Boss.Playing -- the entrance is filmed on the map: units would stand in the picture
	local function away(p: BasePart)
		put(p, FAR)
	end
	for _, u in World.units do
		if scene then
			each(u, away)
			continue
		end
		u.yaw += (((u.want or u.yaw) - u.yaw + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 14)
		u.born += dt
		local pop = if u.born < 0.3 then 0.6 * (1 - u.born / 0.3) ^ 2 else 0
		put(u.base, CF(u.pos + V3(0, 0.09, 0)))
		put(u.rim, CF(u.pos + V3(0, 0.17, 0)))
		poseUnit(u, CF(u.pos + V3(0, 0.18 + pop * 2.4, 0)) * CFrame.Angles(0, u.yaw, 0), dt)
	end
	if scene then
		if ghost then
			each(ghost, away)
		end
		showRange(nil, 1, WHITE)
	elseif ghost and ghost.pos then
		poseUnit(ghost, CF(ghost.pos) * CFrame.Angles(0, math.pi, 0), dt)
		showRange(ghost.pos, Cfg.Units[ghost.kind].Range[1], if ghost.ok then rgb(90, 255, 130) else rgb(255, 70, 70))
	elseif World.selected and World.units[World.selected] then
		local u = World.units[World.selected]
		showRange(u.pos, Cfg.Units[u.kind].Range[u.level], rgb(120, 200, 255))
	end
	for i = #fx, 1, -1 do
		local f = fx[i]
		f.t += dt
		if not f.step(f.t) then
			fx[i] = fx[#fx]
			fx[#fx] = nil
		end
	end
	if #moveP > 0 then
		workspace:BulkMoveTo(moveP, moveC, Enum.BulkMoveMode.FireCFrameChanged)
		table.clear(moveP)
		table.clear(moveC)
	end
end
for _, c in UnitFolder:GetChildren() do
	sync(c)
	c.AttributeChanged:Connect(function()
		sync(c)
	end)
end
return World
