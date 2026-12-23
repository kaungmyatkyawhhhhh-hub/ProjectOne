--!strict
-- World: everything of the match you see on the map (only on this player's screen). The server sends numbers, this draws them.
local LTD = script.Parent
local Cfg, Art, Boss = require(LTD:WaitForChild("Config")) :: any, require(LTD:WaitForChild("Art")) :: any, require(LTD:WaitForChild("BossScene")) :: any
local FX = require(LTD:WaitForChild("FX")) :: any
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
local function pose(b: any, at: CFrame, turn: any, flat: number?) -- flat = how hard it is pressed by a hit, 0 to 1
	local k = flat or 0
	local sq = V3(1 + 0.18 * k, 1 - 0.26 * k, 1 + 0.18 * k)
	if k > 0 or b.flat then
		b.flat = k > 0
		for _, q in b.parts do
			q.size = q.size or q.p.Size
			q.p.Size = q.size * sq
		end
	end
	for _, q in b.parts do
		put(q.p, at * CF(q.j * sq) * (turn[q.n] or NONE) * CF(q.off * sq))
	end
end
World.body, World.pose = body, pose
local function tint(b: any, c: Color3, bright: boolean?)
	if b.bright ~= bright then
		b.bright = bright
		for _, q in b.parts do
			if q.n ~= "Glow" then
				q.was = q.was or q.p.Material
				q.p.Material = if bright then Enum.Material.Neon else q.was
			end
		end
	end
	if b.color ~= c then
		b.color = c
		for _, q in b.parts do
			if q.n ~= "Glow" then
				q.p.Color = c
			end
		end
	end
end

-- clouds and shots (the pictures and lights are in FX)
local function puff(pos: Vector3, color: Color3, n: number, size: number?)
	FX.emit("smoke", pos, color:Lerp(WHITE, 0.25), math.max(1, math.ceil(n * 0.4)), 0.75 * (size or 1))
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
	FX.ground("wave", pos, from, to, time, color, clear or 0.1)
end
World.ring, World.puff = ring, puff

-- ENEMIES
local spare = {} :: any
local function enemy(kind: string): any
	local key = if kind == "Boss" then "Boss" .. Cfg.Legend .. (if Cfg.Hard then "!" else "") else kind
	local list = spare[key] or {}
	spare[key] = list
	local e = table.remove(list)
	if not e then
		if kind == "Boss" then
			local m = Rigs[Art.Units[Cfg.Legend].Rig]
			e = { m = m, rig = m.make(S, Cfg.Hard), size = S }
			e.rig.model.Parent = root
		else
			local def = Art.Enemies[kind]
			e = { def = def, b = body(kind, def, def.Size), feet = {}, size = def.Size }
			for i = 1, if def.Foot then 2 else 0 do
				e.feet[i] = part(def.FootPart or "Foot", def.Size * def.FootSize)
				e.feet[i].CastShadow = false
			end
			local g = Instance.new("BillboardGui")
			g.Size, g.StudsOffsetWorldSpace, g.LightInfluence, g.MaxDistance, g.Enabled = UDim2.fromScale(if def.Heavy then 3.3 else 2.2, if def.Heavy then 0.62 else 0.52), V3(0, def.High * def.Size - def.Size * (if def.Heavy then 1.9 else 1.35), 0), 0, 90, false
			local back = Instance.new("Frame")
			back.Size, back.BackgroundColor3, back.BorderSizePixel = UDim2.fromScale(1, 1), rgb(12, 11, 20), 0
			local round = Instance.new("UICorner")
			round.CornerRadius, round.Parent = UDim.new(0.3, 0), back
			local fill = Instance.new("Frame")
			fill.Position, fill.Size, fill.BackgroundColor3, fill.BorderSizePixel, fill.Name = UDim2.fromScale(0.035, 0.18), UDim2.fromScale(0.93, 0.64), rgb(104, 226, 96), 0, "Fill"
			local lit, soft = Instance.new("UIGradient"), Instance.new("UICorner") -- lit at the top like every bar on the screen
			lit.Rotation, lit.Color, lit.Parent = 90, ColorSequence.new(rgb(255, 255, 255), rgb(176, 172, 186)), fill
			soft.CornerRadius, soft.Parent = UDim.new(0.3, 0), fill
			fill.Parent, back.Parent, g.Parent = back, g, e.b.parts[1].p
			e.bar, e.fill = g, fill
		end
	end
	e.kind, e.key, e.phase, e.hit, e.hpShown, e.yaw, e.hop, e.call, e.falling = kind, key, math.random() * 6, 9, 1, nil, nil, nil, nil
	e.due, e.by, e.tall = nil, nil, if kind == "Boss" then e.m.High * S * 0.42 else 0.45 * e.def.High * e.def.Size
	e.out, e.dash, e.high = nil, false, 0
	if e.rig and e.rig.parts.Hat then
		e.rig.parts.Hat.Transparency = 0
	end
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
		if Boss.Playing or p == "Ready" or p == "Vote" or p == "Count" or (not e.falling and now > 0.5) then -- not falling = he won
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
			if Cfg.Endless and t > f.Down + 1.3 then -- the next wave is coming: he goes up in dust
				for _, d in f.Marks do
					puff((e.at * CF(if e.m.Heavy then d * S else 0, 0.6, if e.m.Heavy then 0 else d * S)).Position, f.Dust:Lerp(WHITE, 0.4), 16, 2.6)
				end
				FX.emit("star", e.at.Position + V3(0, 1, 0), rgb(255, 214, 120), 1, 2)
				Art.sound("poof", 0.5, 0.8)
				e.m.lights(e, 1)
				hide(e)
				fallen = nil
				return false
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
local stepEnemy: any
local dying = 0
-- beaten: it is knocked off the road, away from who hit it, and bursts in the air. Big ones shake and burst where they stand
local function burst(e: any, pos: Vector3)
	local d, heavy = e.def.Dust, e.def.Heavy
	FX.emit("smoke", pos, d:Lerp(WHITE, 0.5), if heavy then 6 else 2, if heavy then 1.5 else 0.75)
	FX.emit("chip", pos, d, if heavy then 12 else 5, if heavy then 1.5 else 0.95)
	FX.emit("glow", pos, rgb(255, 206, 110), 1, if heavy then 1.8 else 0.55)
	Art.sound("poof", if heavy then 0.55 else 0.3, 0.9 + math.random() * 0.25)
	if heavy then
		FX.emit("star", pos, rgb(255, 210, 110), 1, 1.4)
		FX.ground("wave", V3(pos.X, 0.15, pos.Z), 1, 7, 0.35, d:Lerp(WHITE, 0.4), 0.1)
		FX.light(pos, rgb(255, 200, 120), 10, 1.6, 0.2)
		FX.shake(0.28)
	end
	if e.kind == "Goose" and math.random() < 0.25 then
		Art.sound("honk", 0.16, 1 + math.random() * 0.3)
	end
end
local function die(e: any)
	local pay = Cfg.Enemies[e.kind].Coins
	if dying > 14 or not e.pos then
		if e.pos then
			burst(e, e.pos + V3(0, e.tall, 0))
			FX.coins(e.pos + V3(0, e.tall, 0), pay)
		end
		hide(e)
		return
	end
	dying += 1
	local wait = math.clamp((e.due or 0) - os.clock(), 0, 0.4) -- until the shot has landed
	local last, from, away, turn = 0, nil :: CFrame?, V3(), V3(1, 0, 0)
	local heavy = e.def.Heavy
	local time = if heavy then 0.2 else 0.2 + math.random() * 0.07
	local high = 2.3 + math.random() * 1.2
	table.insert(fx, { t = 0, step = function(t: number)
		local dt, now = t - last, os.clock()
		last = t
		local p = State:GetAttribute("Phase")
		if p == "Ready" or p == "Vote" then
			dying -= 1
			hide(e)
			return false
		elseif t < wait then
			e.from, e.to, e.t0 = e.shown, e.shown, now
			stepEnemy(e, dt, now)
			return true
		end
		if not from then
			from = CF(e.pos) * CFrame.Angles(0, e.yaw or 0, 0)
			local d = e.pos - (e.by or (e.pos - V3(0, 0, 1)))
			d = V3(d.X, 0, d.Z)
			away = if d.Magnitude > 0.1 then d.Unit else V3(0, 0, 1)
			away = (away + V3(away.Z, 0, -away.X) * (math.random() - 0.5) * 1.1).Unit -- a crowd scatters
			turn = away:Cross(V3(0, 1, 0))
			e.bar.Enabled = false
			FX.coins(e.pos + V3(0, e.tall, 0), pay)
			FX.emit("star", e.pos + V3(0, e.tall, 0), rgb(255, 224, 130), 1, if heavy then 1.6 else 1)
		end
		local a = math.min(1, (t - wait) / time)
		local mid = V3(0, e.tall, 0)
		local at = from :: CFrame
		if heavy then
			at = at * CF(sin(t * 70) * 0.22, 0.5 * a, 0) * CFrame.Angles(rad(14 * a), 0, rad(8 * sin(t * 55)))
		else
			local go = away * 4.6 * (1 - (1 - a) ^ 2) + V3(0, high * 4 * a * (1 - a) + 0.7 * a, 0)
			at = CF(at.Position + go + mid) * CFrame.fromAxisAngle(turn, -a * 7) * at.Rotation * CF(-mid)
		end
		if a >= 1 then
			dying -= 1
			burst(e, (at * CF(mid)).Position)
			hide(e)
			return false
		end
		pose(e.b, at, {})
		for i, f in e.feet do
			local k = if i == 1 then 1 else -1
			put(f, at * CF(e.def.Foot.X * k * e.size, e.def.Foot.Y * e.size, 0) * CFrame.Angles(rad(40 * k), 0, 0) * CF(V3(0, -0.42, -0.14) * e.size * e.def.FootSize))
		end
		tint(e.b, WHITE, if t - wait < 0.05 then true else nil)
		return true
	end })
end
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
		if hp < e.hp and (e.due or 0) < now then -- shots on their way show their own hit when they land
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
		e.hp, e.slowed, e.dash, e.lies, e.bows = hp, how == 1, how == 2, how == 3, how == 4
		seen[id] = true
	end
	for _, s in shots do
		World.shoot(s[1], s[2])
	end
	for id, e in World.enemies do
		if not seen[id] then
			World.enemies[id] = nil
			if e.kind == "Boss" and e.at and not Boss.Playing then
				lie(e)
			elseif e.kind ~= "Boss" and State:GetAttribute("Phase") ~= "Result" and e.to < Cfg.PathLength - 2 then
				die(e)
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
function stepEnemy(e: any, dt: number, now: number)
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
		if e.phase // math.pi ~= step and not e.hop then -- every step of a boss is felt, a hut's most of all
			local foot = pos + dir * 1.2 + V3(0, ROAD + 0.2, 0)
			puff(foot, if e.m.Heavy then rgb(240, 246, 255) else rgb(226, 190, 130), 6, if e.m.Heavy then 1.2 else 0.9)
			FX.ground("wave", foot, 0.5, if e.m.Heavy then 4.5 else 3, 0.3, if e.m.Heavy then rgb(225, 240, 255) else rgb(240, 206, 150), 0.35)
			FX.shake(if e.m.Heavy then 0.16 else 0.09)
			if e.m.Heavy then
				Art.sound("stomp", 0.2, 1.25)
			end
		end
		return
	end
	local def, z = e.def, e.size
	e.phase += math.max(0, e.shown - was) / (def.Stride * z * 0.32)
	local s = sin(e.phase)
	e.push = Art.punch(e.push or 0, e.hit, dt)
	local knock = if e.push > 0.02 then e.push else 0
	if knock > 0 and e.by then -- pushed off its line, away from who hit it, and back
		local d = V3(pos.X - e.by.X, 0, pos.Z - e.by.Z)
		if d.Magnitude > 0.1 then
			at += d.Unit * (if def.Heavy then 0.5 else 1.15) * knock
		end
	end
	local lift = (math.abs(s) * 0.22 + (def.Hop or 0) * math.abs(sin(e.phase * 0.5))) * z + (if def.Heavy then 0.1 else 0.45) * knock
	if e.out then
		e.out += dt * (State:GetAttribute("Speed") or 1)
		lift += 2.6 * math.max(0, sin(math.min(1, e.out / 0.38) * math.pi))
	end
	e.lay = (e.lay or 0) + ((if e.lies then 1 else 0) - (e.lay or 0)) * math.min(1, dt * 11) -- a daruma that fell: flat on its back, and up again
	local up = at * CF(0, lift, 0) * CFrame.Angles(rad(if e.dash then -26 else -4 + 30 * knock + 84 * e.lay), 0, rad((def.Roll or 6) * s))
	local arms = {} :: any
	if def.Arms == "swing" then
		arms = { ArmL = CFrame.Angles(rad(30 * s), 0, 0), ArmR = CFrame.Angles(rad(-30 * s), 0, 0) }
	elseif def.Arms == "flap" then
		local w = rad(20 + 48 * math.abs(sin(e.phase * 1.4)))
		arms = { ArmL = CFrame.Angles(0, 0, -w), ArmR = CFrame.Angles(0, 0, w) }
	elseif def.Arms == "pound" then
		arms = { Club = CF(0, 1.1 * z * math.abs(sin(e.phase)), 0) }
	end
	pose(e.b, up, arms, if knock > 0 then knock else nil)
	for i = 1, #e.feet do
		local k = if i == 1 then 1 else -1
		put(e.feet[i], up * CF(def.Foot.X * k * z, def.Foot.Y * z, 0) * CFrame.Angles(rad(38 * s * k), 0, 0) * CF(V3(0, -0.42, -0.14) * z * def.FootSize))
	end
	tint(e.b, if e.hit < 0.05 then WHITE elseif knock > 0 then rgb(255, 150, 130) elseif e.slowed then rgb(255, 196, 120) else WHITE, if e.hit < 0.05 then true else nil)
	local show = e.hp < 0.999
	if e.bar.Enabled ~= show then
		e.bar.Enabled = show
	end
	if show and math.abs(e.hpShown - e.hp) > 0.003 then
		e.hpShown += (e.hp - e.hpShown) * math.min(1, dt * 14)
		e.fill.Size = UDim2.fromScale(0.93 * e.hpShown, 0.64)
		e.fill.BackgroundColor3 = if e.hpShown > 0.6 then rgb(104, 226, 96) elseif e.hpShown > 0.3 then rgb(255, 200, 60) else rgb(255, 74, 74)
	end
end

-- UNITS
local LARGE = 1.17 -- on the map they stand a little bigger than their models: you look down from far
local function build(kind: string): any
	local def = table.clone(Art.Units[kind])
	def.Size *= if def.Rig then 1 else LARGE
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
	-- winds up just before the next shot, snaps, swings past and settles
	local hit = if u.shot < 0.6 then exp(-u.shot * 7) * math.cos(u.shot * 11) * 1.15 else 0
	if u.busy and u.level then
		local rate = Cfg.Units[u.kind].Rate[u.level] / (State:GetAttribute("Speed") or 1)
		local lead = math.min(0.26, rate * 0.4)
		local x = (u.shot - (rate - lead)) / lead
		if x > 0 and x < 1.6 then
			hit -= 0.42 * math.min(1, x) ^ 2
		elseif x >= 1.6 then
			u.busy = false
		end
	end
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
		t = { ArmR = CFrame.Angles(rad(14 + 120 * hit), 0, rad(-14 * hit)), Head = CFrame.Angles(rad(3 * s - 10 * hit), rad(6 * sin(u.phase * 0.7) + 8 * hit), 0) }
		at *= CF(0, 0.12 * math.abs(hit), -0.55 * hit) * CFrame.Angles(rad(-13 * hit), rad(14 * hit), 0)
	elseif move == "nod" then
		t = { Head = CFrame.Angles(rad(2 * s + 26 * hit), 0, 0) }
		at *= CF(0, 0.2 * math.abs(hit), 0.55 * hit) * CFrame.Angles(rad(9 * hit), 0, 0)
	elseif move == "crow" then
		t = { Head = CFrame.Angles(rad(3 * s + 30 * hit), 0, 0), ArmL = CFrame.Angles(0, 0, rad(-5 - 75 * hit)), ArmR = CFrame.Angles(0, 0, rad(5 + 75 * hit)) }
		at *= CF(0, 0.75 * hit, 0) * CFrame.Angles(rad(14 * hit), 0, 0)
	else
		local side = if (u.count or 0) % 2 == 0 then 1 else -1
		local h = CFrame.Angles(rad(3 * s - 10 * hit), rad(9 * sin(u.phase * 0.9)), 0)
		t = { Head = h, Glow = h, ArmL = CFrame.Angles(rad(8 + (if side == 1 then 95 else 15) * hit), 0, 0), ArmR = CFrame.Angles(rad(8 + (if side == 1 then 15 else 95) * hit), 0, 0) }
		at *= CF(0, 0.5 * math.max(0, hit), -1.7 * hit) * CFrame.Angles(rad(-20 * hit), rad(side * 16 * hit), 0)
	end
	pose(u.b, at, t)
	tint(u.b, if u.stun > 0 then rgb(150, 150, 200) else WHITE)
end
local GROW = { 1, 1.08, 1.17, 1.28 }
local BOSS_HIT = 0.55 -- what a hit shows on the boss: small, or he drowns in light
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
		def.Size *= GROW[level] * (if def.Rig then 1 else LARGE)
		u = { kind = kind, def = def, shot = 9, stun = if old then old.stun else 0, born = 0, phase = if old then old.phase else math.random() * 6, yaw = if old then old.yaw else math.pi, hat = if old then old.hat else nil }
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
			local c = Art.Levels[level] -- higher levels celebrate bigger
			ring(pos + V3(0, 0.2, 0), 0.6, 3 + level, 0.5, c, 0)
			FX.emit("glow", pos + V3(0, 1.8, 0), c, 1, 1.2 + level * 0.3)
			FX.emit("star", pos + V3(0, 2.4, 0), c, 1, 0.9 + level * 0.3)
			FX.emit("rise", pos + V3(0, 0.6, 0), c, 5 + level * 3, 1.1)
			FX.light(pos + V3(0, 2, 0), c, 14, 3, 0.4)
			Art.sound("upgrade", 0.45, ({ 1, 1, 4 / 3, 3 / 2 })[level]) -- A, D, E: in tune with the music
		else
			puff(pos + V3(0, 0.3, 0), rgb(226, 190, 130), 12, 1)
			FX.after(0.24, function() -- when it touches down
				ring(pos + V3(0, 0.2, 0), 0.8, 4, 0.35, rgb(255, 236, 196), 0.1)
				FX.emit("chip", pos + V3(0, 0.4, 0), rgb(196, 146, 84), 5, 0.7)
			end)
			Art.sound("place", 0.6)
		end
		if level >= 3 then -- the best levels keep a glint of their own
			local m = Instance.new("ParticleEmitter")
			m.Texture, m.Color, m.LightEmission, m.LightInfluence = "rbxassetid://127976924869071", ColorSequence.new(Art.Levels[level]:Lerp(WHITE, 0.4)), 1, 0
			m.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.4, if level == 4 then 0.9 else 0.6), NumberSequenceKeypoint.new(1, 0) })
			m.Rate, m.Lifetime, m.Speed, m.EmissionDirection = if level == 4 then 4 else 2, NumberRange.new(0.9, 1.4), NumberRange.new(1.2, 2.6), Enum.NormalId.Top
			m.Parent = u.base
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
		if State:GetAttribute("Phase") ~= "Ready" and State:GetAttribute("Phase") ~= "Vote" then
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
	u.shot, u.count, u.busy = 0, (u.count or 0) + 1, true
	local big, tone, reach = ({ 1, 1.12, 1.28, 1.5 })[u.level], def.Tone, Cfg.Units[u.kind].Range[u.level]
	local up = V3(0, e.tall, 0)
	local hit = if e.rig then big * BOSS_HIT else big
	local function land(q: any, g: Vector3, size: number, light: boolean?) -- what every hit shows, on top of the unit's own
		q.hit = 0
		if q.rig then
			if size > 1.2 then
				FX.flash(q.rig.model)
			end
			size *= BOSS_HIT
		end
		FX.emit("glow", g, tone, 1, (if light then 0.42 else 0.7) * size)
		local d = V3(g.X - at.X, 0, g.Z - at.Z)
		local away = ((if d.Magnitude > 0.1 then d.Unit else V3(0, 0, 1)) + V3(0, 0.45, 0)).Unit
		FX.emit("spark", g, tone, if light then 3 else 6, size, away)
		if not light and not q.rig then -- the ground gives too
			FX.emit("smoke", V3(g.X, 0.3, g.Z), q.def.Dust:Lerp(WHITE, 0.35), 1, 0.55, away)
		end
	end
	local function everyone(f: (any, Vector3, number) -> ()) -- the nearest few in reach, one after the other as the wave arrives
		local n = 0
		for _, q in World.enemies do
			if q.pos and n < 7 then
				local far = (q.pos - at).Magnitude
				if far <= reach then
					n += 1
					q.by, q.due = at, os.clock() + far / 110
					FX.after(far / 110, function()
						f(q, q.pos + V3(0, q.tall, 0), far)
					end)
				end
			end
		end
	end
	if (goal - at).Magnitude > 0.1 then
		u.want = math.atan2(at.X - goal.X, at.Z - goal.Z)
	end
	Art.sound(def.Say, if def.Say == "caw" then 0.3 else 0.22, (def.Pitch or 1) * (0.94 + math.random() * 0.12))
	local high = def.High * def.Size
	if def.Shot then
		local p = take(def.Shot, def.ShotSize)
		local toward = if (goal - at).Magnitude > 0.1 then (goal - at).Unit else V3(0, 0, -1)
		local start = at + V3(0, high * 0.55, 0) + toward * 1.1
		local fly = math.clamp((goal - at).Magnitude / 52, 0.12, 0.28) * (if def.Arc then 1.9 else 1)
		local heavy = u.kind == "Yaga"
		p.Size *= 1 + (big - 1) * 0.8
		e.by, e.due = at, os.clock() + fly
		FX.emit("glow", start, tone, 1, 0.6 * big)
		FX.emit("star", start, tone, 1, 0.55 + 0.12 * big)
		if heavy then
			FX.emit("snow", start, WHITE, 4, 0.8)
			FX.light(start, tone, 8, 1.5, 0.15)
		end
		local shown = 0
		table.insert(fx, { t = 0, step = function(t: number)
			local a = t / fly
			local g = (if e.pos then e.pos else goal) + up
			if a >= 1 then
				FX.tail(p)
				giveBack(def.Shot, p)
				Art.sound(def.Hit, 0.2, 0.9 + math.random() * 0.2)
				local floor = V3(g.X, 0.12, g.Z)
				land(e, g, if heavy then 1.3 * big else big)
				if u.kind == "Llanero" then
					FX.emit("star", g, tone, 1, 0.7 * hit)
					FX.emit("chip", g, rgb(168, 158, 170), 3, 0.7)
				elseif u.kind == "Abuela" then
					FX.emit("star", g, tone, 1, 1.35 * hit)
					FX.emit("splat", g, tone, 1, 0.6 * big)
					FX.shake(0.05)
				elseif u.kind == "Capybara" then
					FX.emit("splat", g, tone, 1, 1.1 * hit)
					FX.emit("drop", g, tone, 9, big)
					FX.ground("splat", floor, 1, 3.4 * big, 0.14, tone, 0.12, 1.3)
					ring(floor, 0.6, Cfg.Units[u.kind].Splash, 0.32, tone, 0.2)
				elseif heavy then -- the pestle comes down: ground breaks, snow flies
					FX.emit("star", g, tone, 1, 1.3 * hit)
					FX.emit("smoke", floor, rgb(206, 226, 255), 3, big)
					FX.emit("snow", floor + V3(0, 0.6, 0), WHITE, 7, big)
					FX.emit("chip", floor + V3(0, 0.4, 0), rgb(120, 92, 86), 6, 1.1)
					FX.ground("crack", floor, 1.4, 3.6 * big, 0.08, rgb(34, 20, 30), 0.15, 1.4)
					ring(floor + V3(0, 0.06, 0), 1, Cfg.Units[u.kind].Splash, 0.34, tone, 0)
					FX.light(g, tone, 11, 1.8, 0.22)
					FX.shake(0.2)
				end
				return false
			end
			shown += 1
			if shown == 2 then
				FX.tail(p, tone, def.Tail)
			end
			put(p, CFrame.lookAt(start:Lerp(g, a) + V3(0, (def.Arc or 0.3) * 4 * a * (1 - a), 0), g) * CFrame.Angles(if def.Spin then t * 34 else 0, 0, 0))
			return true
		end })
	elseif u.kind == "Gallo" then -- a crow you can see: gold sound, feathers, a glint on everyone it reaches
		local beak = at + V3(0, high * 0.8, 0)
		FX.emit("star", beak, tone, 1, 1.2 * big)
		FX.emit("glow", beak, tone, 1, 1.1 * big)
		FX.emit("feather", beak, rgb(236, 70, 40), 3, big)
		FX.emit("feather", beak, rgb(30, 178, 178), 2, big)
		FX.ground("sound", at + V3(0, 0.25, 0), 0.6, reach * 0.55, 0.26, tone, 0.3)
		everyone(function(q, g)
			FX.bolt(beak, g, tone, 1.3 * big)
			FX.ground("sound", V3(g.X, 0.2, g.Z), 0.4, 1.5 * big, 0.24, tone, 0)
			land(q, g, 0.9 * big, true)
			FX.emit("star", g, tone, 1, 0.4 * big * (if q.rig then BOSS_HIT else 1))
		end)
	elseif u.kind == "Silbon" then -- the whistle: notes and wind roll out, everyone in it is shaken
		local mouth = at + V3(0, high * 0.82, 0)
		FX.emit("star", mouth, tone, 1, 0.75 * big)
		FX.emit("glow", mouth, tone, 1, 0.7 * big)
		FX.emit("note", mouth, tone:Lerp(WHITE, 0.45), 3, 0.9 * big)
		FX.light(mouth, tone, 12, 1.2, 0.25)
		FX.ground("sound", at + V3(0, 0.25, 0), 0.6, reach * 0.5, 0.26, tone, 0.35)
		everyone(function(q, g)
			FX.bolt(mouth, g, tone, 1.6 * big)
			FX.ground("sound", V3(g.X, 0.2, g.Z), 0.4, 1.6 * big, 0.24, tone, 0)
			FX.emit("star", g, tone, 1, 0.6 * big * (if q.rig then BOSS_HIT else 1))
			land(q, g, big, true)
			FX.emit("note", g, WHITE, 1, 0.55)
		end)
	else -- claws: he is there in a red blink and tears
		local tail = take("Pebble", 1)
		tail.Material, tail.Color = Enum.Material.Neon, tone
		local start = at + V3(0, high * 0.45, 0)
		e.by, e.due = at, os.clock() + 0.09
		table.insert(fx, { t = 0, step = function(t: number)
			local a = t / 0.09
			local g = (e.pos or goal) + up
			if a >= 1 then
				giveBack("Pebble", tail)
				tail.Material, tail.Color = Enum.Material.SmoothPlastic, WHITE
				land(e, g, big)
				FX.emit("claw", g, tone, 1, big)
				return false
			end
			tail.Size = V3(0.22, 0.22, math.max(0.3, (g - start).Magnitude * 0.6))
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
			local px = math.max(26, cam.ViewportSize.Y * (if u.hat then 2.9 else 1.9) / (p.Z * 2 * math.tan(rad(cam.FieldOfView / 2))))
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
			task.delay(i * 0.18, ring, e.pos + V3(0, 0.3, 0), 1, Cfg.Whistle.Range, 0.7, rgb(190, 130, 255), 0.05)
		end
		local mouth = e.pos + V3(0, e.tall * 2, 0)
		FX.emit("star", mouth, rgb(190, 130, 255), 1, 2.6)
		FX.emit("glow", mouth, rgb(190, 130, 255), 1, 2.4)
		FX.emit("note", mouth, rgb(214, 176, 255), 12, 1.6)
		FX.ground("gust", e.pos + V3(0, 0.4, 0), 3, Cfg.Whistle.Range, 0.7, rgb(214, 176, 255), 0.25)
		FX.light(mouth, rgb(190, 130, 255), 26, 2.2, 0.5)
		FX.shake(0.4)
		for _, u in World.units do
			if (u.pos - e.pos).Magnitude <= Cfg.Whistle.Range then
				u.stun = Cfg.Whistle.Stun
			end
		end
	end
end
-- the Kappa goes under: a splash where he goes in, rings on the water above him, a bigger splash where he comes up
local function dive(e: any, speed: number)
	local function splash(big: number)
		local at = V3(e.pos.X, ROAD + 0.2, e.pos.Z)
		FX.emit("snow", at + V3(0, 0.6, 0), rgb(214, 246, 255), math.floor(16 * big), 1.3 * big, V3(0, 1, 0))
		FX.emit("smoke", at + V3(0, 0.4, 0), rgb(176, 230, 246), math.floor(8 * big), 1.2 * big)
		FX.ground("wave", at, 1, 7 * big, 0.45, rgb(206, 244, 255), 0.1)
		FX.shake(0.25 * big)
		Art.sound("splash", 0.6 * big, 1.25 - 0.2 * big)
	end
	local rings = 6
	FX.after(Cfg.Hop.Crouch / speed, function()
		if e.pos and not e.falling then
			splash(1)
		end
	end)
	for i = 1, rings do
		FX.after((Cfg.Hop.Crouch + Cfg.Hop.Air * i / (rings + 1)) / speed, function()
			if e.pos and not e.falling then
				FX.ground("wave", V3(e.pos.X, ROAD + 0.2, e.pos.Z), 0.6, 4, 0.4, rgb(206, 244, 255), 0.35)
			end
		end)
	end
	FX.after((Cfg.Hop.Crouch + Cfg.Hop.Air) / speed, function()
		if e.pos and not e.falling then
			splash(1.5)
		end
	end)
end
function World.hop()
	local e = World.boss()
	if e and e.pos and Cfg.Hop.Under then
		e.hop = 0
		dive(e, State:GetAttribute("Speed") or 1)
		return
	end
	if e and e.pos then
		local speed = State:GetAttribute("Speed") or 1
		e.hop = 0
		Art.sound("jump", 0.6)
		task.delay((Cfg.Hop.Crouch + Cfg.Hop.Air) / speed, function() -- down it comes
			if e.pos and not e.falling then
				ring(e.pos + V3(0, 0.6, 0), 1, 14, 0.5, rgb(225, 240, 255), 0)
				puff(e.pos + V3(0, 0.4, 0), rgb(240, 246, 255), 26, 2.4)
				FX.ground("crack", V3(e.pos.X, 0.12, e.pos.Z), 3, 8, 0.1, rgb(34, 20, 30), 0.1, 2)
				FX.emit("chip", e.pos + V3(0, 0.6, 0), rgb(120, 92, 86), 16, 1.6)
				FX.emit("snow", e.pos + V3(0, 1, 0), WHITE, 18, 1.6)
				FX.light(e.pos + V3(0, 3, 0), rgb(190, 220, 255), 20, 2, 0.35)
				FX.shake(0.7)
				Art.sound("stomp", 0.7)
			end
		end)
	end
end
-- HIS HAT (hard): it flies from his head onto your best unit. The unit is stuck under it until somebody taps it or it flies home
function World.hat(id: number)
	local u, e = World.units[id], World.boss()
	if not u or not e or not e.at or not e.rig.parts.Hat then
		return
	end
	local own = e.rig.parts.Hat
	local p, h = own:Clone() :: BasePart, { on = false, off = false }
	local small, big, pos = own.Size, own.Size * 1.95, u.pos
	p.Parent, own.Transparency, u.hat = root, 1, h
	local g = Instance.new("BillboardGui")
	g.Size, g.AlwaysOnTop, g.LightInfluence, g.Enabled, g.Adornee = UDim2.new(2.4, 26, 1, 10), true, 0, false, p
	local plate = Instance.new("TextLabel")
	plate.Size, plate.BackgroundColor3, plate.TextColor3, plate.Text, plate.TextScaled = UDim2.fromScale(1, 1), rgb(214, 58, 62), WHITE, "TAP!", true
	plate.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
	local round, edge, inside = Instance.new("UICorner"), Instance.new("UIStroke"), Instance.new("UIPadding")
	round.CornerRadius, round.Parent = UDim.new(0.16, 0), plate
	edge.Color, edge.Thickness, edge.ApplyStrokeMode, edge.Parent = WHITE, 2, Enum.ApplyStrokeMode.Border, plate
	inside.PaddingTop, inside.PaddingBottom, inside.Parent = UDim.new(0.1, 0), UDim.new(0.1, 0), plate
	plate.Parent, g.Parent = g, p
	local from, rest, beat = own.CFrame, CF(pos + V3(0, 0.1 + big.Y * 0.44, 0)) * own.CFrame.Rotation, 0
	local gone: number?, was = nil, from
	Art.sound("jump", 0.5, 1.35)
	FX.emit("star", from.Position, rgb(255, 214, 90), 1, 1.6)
	table.insert(fx, { t = 0, step = function(t: number)
		local alive = World.boss() == e and not e.falling
		local now = World.units[id]
		if not gone and (h.off or not now or now.hat ~= h or State:GetAttribute("Phase") ~= "Wave") then -- off it goes
			gone, h.on, g.Enabled = t, false, false
			if now and now.hat == h then
				now.hat, now.born = nil, 0
			end
			puff(pos + V3(0, 1, 0), rgb(255, 232, 190), 10, 1.2)
			FX.emit("star", pos + V3(0, 1.8, 0), rgb(255, 224, 130), 1, 1.8)
			ring(pos + V3(0, 0.2, 0), 0.8, 5, 0.35, rgb(255, 224, 130), 0)
			Art.sound("pop", 0.6, 0.8)
		end
		if gone then -- back onto his head, or up and away when he is beaten
			if not alive then
				own.Transparency = 0
			end
			local a = (t - gone) / 0.45
			if a >= 1 then
				own.Transparency = 0
				p:Destroy()
				return false
			end
			local goal = if alive then own.CFrame.Position else pos + V3(0, 14, 0)
			p.Size = big:Lerp(small, a)
			put(p, CF(was.Position:Lerp(goal, a * a) + V3(0, 10 * a * (1 - a), 0)) * CFrame.Angles(0, t * 18, 0) * was.Rotation)
			return true
		end
		local a = t / 0.5
		if a < 1 then
			p.Size = small:Lerp(big, a)
			was = CF(from.Position:Lerp(rest.Position, a) + V3(0, 14 * a * (1 - a), 0)) * CFrame.Angles(0, t * 20, 0) * from.Rotation
		else
			if not h.on then -- down it comes
				h.on, p.Size, g.Enabled = true, big, true
				Art.sound("stomp", 0.6, 1.2)
				ring(pos + V3(0, 0.2, 0), 1, 7, 0.4, rgb(255, 206, 90), 0)
				puff(pos + V3(0, 0.4, 0), rgb(226, 190, 130), 16, 1.5)
				FX.shake(0.25)
			end
			local k = (t - 0.5) % 0.9 / 0.9 -- somebody jumps about in there
			local up = if k < 0.4 then sin(k / 0.4 * math.pi) else 0
			was = rest * CF(0, 0.55 * up, 0) * CFrame.Angles(rad(7 * up), 0, rad(9 * up * (if (t - 0.5) // 0.9 % 2 == 0 then 1 else -1)))
			g.StudsOffsetWorldSpace = V3(0, 2.5 + 0.25 * sin(t * 9), 0)
			if (t - 0.5) // 0.9 ~= beat then
				beat = (t - 0.5) // 0.9
				ring(pos + V3(0, 0.2, 0), 1.4, 4.4, 0.5, rgb(255, 80, 74), 0)
			end
		end
		put(p, was)
		return true
	end })
end
function World.unhat(id: number)
	local u = World.units[id]
	if u and u.hat then
		u.hat.off = true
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
			local mid = e.at.Position + V3(0, 0.55 * e.m.High * S, 0)
			puff(mid, rgb(255, 232, 190), 12, 1.8)
			FX.emit("glow", mid, rgb(255, 224, 150), 1, 1.8)
			FX.emit("star", mid, rgb(255, 214, 120), 1, 2.6)
			FX.emit("spark", mid, rgb(255, 200, 100), 26, 2)
			FX.emit("chip", mid, rgb(214, 166, 112), 12, 1.6)
			FX.ground("sound", V3(mid.X, 0.25, mid.Z), 1.5, 13, 0.5, rgb(255, 206, 110), 0.1)
			FX.light(mid, rgb(255, 210, 130), 18, 2.2, 0.35)
			FX.flash(e.m and e.rig.model)
			FX.shake(0.7)
		end
	end
end
function World.step(dt: number)
	local now = os.clock()
	FX.step(dt)
	local boss = nil
	for _, e in World.enemies do
		stepEnemy(e, dt, now)
		boss = if e.rig then e.rig.model else boss
	end
	FX.outline(if Boss.Playing then nil else boss)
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
		if u.hat and u.hat.on then -- under his hat
			for _, p in if u.rig then u.rig.parts else {} do
				away(p)
			end
			for _, q in if u.b then u.b.parts else {} do
				away(q.p)
			end
			continue
		end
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
