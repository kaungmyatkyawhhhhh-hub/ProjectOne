--[[
	Knock (client, 27 Dec 2026): a car that drives into a street lamp, power pole, sign, traffic light or street tree knocks it over
	(owner: "run over poles like the roadlights and stuff and trees like jailbreak ... its gonna be just a visual, the car wont get
	affected"). Numbers: shared/KnockData. Off: Config.KnockPoles.
	  * What stands where is read once, when a street tile, roadside piece or park lamp comes in, into a grid of 32 studs. Each frame
	    only the cells under your own car's way are looked at (every 0.1 s for the others' cars), by the way driven since the last
	    look: no pole is jumped over at any speed.
	  * The real parts are moved by code. No physics, no copies, nothing goes over the network, nothing here touches a car.
	  * A lamp that lies is dark (light, glow and its pool on the road); the wires of a fallen power pole are gone until it stands.
	  * It stands again after a while, when nobody sees it or it is far off. A tile that goes away forgets its things.
	  * Big rain trees, toddy palms and transformer platforms only shake. Holy places: nothing moves.
	The older client/Knockables is for the old maps' own props.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local D = require(Shared:WaitForChild("KnockData"))
local HolyPlaces = require(Shared:WaitForChild("HolyPlaces"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local LampPools = require(script.Parent:WaitForChild("LampPools"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))
local RoadFx = require(script.Parent:WaitForChild("RoadFx"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay"))

local Knock = {}

local CELL = 32
local PER_FRAME = 400 -- pieces read a frame when a tile comes in (weak phones half)
local WIRE_REACH = 3.8 -- a wire ends this near to its pole's middle: the arms are 6 wide
local MATES = { Part = true, Plate = true, SMT_splate = true, LampPost = true, LampFoot = true, LampGlobe = true } -- loose parts of a pole

local things: { [number]: { any } } = {} -- cell -> what stands there
local wires: { [number]: { any } } = {} -- cell -> wire ends
local owned: { [Instance]: { any } } = {} -- tile, roadside piece or park part -> its entries in both grids
local queue: { any } = {}
local homes: { [any]: CFrame } = {} -- parts moved now -> where they belong
local moving: { any } = {}
local down: { any } = {}

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
local function remove(list: { any }, item: any)
	local i = table.find(list, item)
	if i then
		table.remove(list, i) -- (the order stays: moving[1] is the oldest)
	end
end

---------------------------------------------------------------------
-- what stands where
---------------------------------------------------------------------
local function cellOf(x: number, z: number): number
	return x // CELL * 65536 + z // CELL
end
local function put(grid: any, owner: Instance, x: number, z: number, item: any)
	local key = cellOf(x, z)
	item.grid, item.key = grid, key
	grid[key] = grid[key] or {}
	table.insert(grid[key], item)
	owned[owner] = owned[owner] or {}
	table.insert(owned[owner], item)
end
-- (a child can be in the first list and also be announced a moment later: only once)
local function claim(owner: Instance): boolean
	if owned[owner] then
		return false
	end
	owned[owner] = {}
	return true
end
local function around(grid: any, x0: number, z0: number, x1: number, z1: number, f: (any) -> ())
	for cx = x0 // CELL, x1 // CELL do
		for cz = z0 // CELL, z1 // CELL do
			local list = grid[cx * 65536 + cz]
			if list then
				for _, item in list do
					f(item)
				end
			end
		end
	end
end

-- a kit piece's foot: C and S are its middle and size in the kit
local function footOf(q: any): Vector3
	local c, s, z = q:GetAttribute("C"), q:GetAttribute("S"), q.Size
	if not c or not s then
		return q.Position - Vector3.new(0, z.Y / 2, 0)
	end
	return q.CFrame * Vector3.new(-c.X * z.X / s.X, -c.Y * z.Y / s.Y, -c.Z * z.Z / s.Z)
end

local function stand(owner: Instance, q: any, name: string, foot: Vector3, more: any?)
	local kind = D.Kinds[name]
	local legs = kind.legs
	for _, side in if legs then { -legs, legs } else { 0 } do
		local at = foot + q.CFrame.RightVector * side
		local rec = { q = q, kind = kind, foot = at, home = q.CFrame, h = kind.h or q.Size.Y, r = kind.r, owner = owner, down = false, rest = 0, pid = string.sub(q.Name, 5) }
		for k, v in more or {} do
			rec[k] = v
		end
		put(things, owner, at.X, at.Z, rec)
	end
end

local function addWire(owner: Instance, beam: any)
	local a, b = beam.Attachment0, beam.Attachment1
	if a and b then
		local w = { beam = beam, off = 0 }
		for _, at in { a.WorldPosition, b.WorldPosition } do
			put(wires, owner, at.X, at.Z, { w = w, at = at })
		end
	end
end

local function read(owner: Instance, q: any)
	local name = q.Name
	local lead, tree = D.Lead[name], D.Trees[string.sub(name, 1, 7)]
	if lead then
		stand(owner, q, lead, footOf(q))
	elseif tree then
		local s = q.Size
		local wide = math.max(s.X, s.Z)
		local falls = if tree == "palm" then s.Y <= D.PalmHigh else s.Y <= D.TreeHigh and wide <= D.TreeWide
		stand(owner, q, if falls then tree else "big", footOf(q), { alone = true, wide = wide })
	elseif name == "Part" and q:GetAttribute("Chunk") then -- (YangonRoadside's concrete shaft: it starts 4.4 over the pavement)
		-- (1 Jan 2027: the real poles say themselves where their foot is, how high they are and what they are)
		stand(owner, q, q:GetAttribute("Kind") or "pole", q:GetAttribute("Foot") or q.Position - Vector3.new(0, q.Size.Y / 2 + 4.4, 0), { pid = "plamp", h = q:GetAttribute("High") })
		for _, b in q:GetChildren() do
			if b:IsA("Beam") then
				addWire(owner, b)
			end
		end
	elseif name == "Wires" then
		for _, b in q:GetChildren() do
			if b:IsA("Beam") then
				addWire(owner, b)
			end
		end
	elseif name == "Piece" then -- (YangonMedians)
		local lamp = q:FindFirstChild("SMT_lamp2")
		if lamp then
			stand(owner, lamp, "lamp", footOf(lamp))
		end
	elseif name == "ToddyPalm" then
		local palm = q:FindFirstChildWhichIsA("BasePart")
		if palm then
			stand(owner, palm, "big", footOf(palm), { alone = true, wide = palm.Size.X })
		end
	end
end

local function readPark(q: any)
	local name = q.Name
	if name == "LampPost" or name == "SMT_lamp2" then
		if claim(q) then
			stand(q, q, if name == "LampPost" then "park" else "lamp", footOf(q))
		end
	elseif name == "PostCollide" then
		q.CanCollide = false -- (the car must not feel a post)
	end
end

local lose: (any) -> ()
local function forget(owner: Instance)
	local list = owned[owner]
	if not list then
		return
	end
	owned[owner] = nil
	for _, item in list do
		local cell = item.grid[item.key]
		if cell then
			remove(cell, item)
			if #cell == 0 then
				item.grid[item.key] = nil
			end
		end
	end
	for i = #down, 1, -1 do
		if down[i].rec.owner == owner then
			lose(down[i])
		end
	end
end

---------------------------------------------------------------------
-- a hit
---------------------------------------------------------------------
local fx: any = nil
local function emitter(part: any, color: Color3, props: any): ParticleEmitter
	local e = Instance.new("ParticleEmitter") :: any
	e.Enabled = false
	e.Color = ColorSequence.new(color)
	for k, v in props do
		e[k] = v
	end
	e.Parent = part
	return e
end
local function buildFx()
	local function box(name: string): any
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
		p.Parent = Workspace
		return p
	end
	local leaf, dust = box("KnockLeaves"), box("KnockDust")
	fx = {
		leafBox = leaf,
		dustBox = dust,
		leaves = emitter(leaf, Color3.fromRGB(74, 104, 46), {
			Texture = "rbxassetid://81696347677167", Lifetime = NumberRange.new(1.2, 2.4), Speed = NumberRange.new(2, 9), SpreadAngle = Vector2.new(180, 180),
			Acceleration = Vector3.new(0, -11, 0), Drag = 1.6, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-220, 220),
			Size = NumberSequence.new(0.55, 0.4), LightInfluence = 1,
		}),
		dust = emitter(dust, Color3.fromRGB(170, 156, 132), {
			Texture = "rbxasset://textures/particles/smoke_main.dds", Lifetime = NumberRange.new(0.7, 1.3), Speed = NumberRange.new(2, 6), SpreadAngle = Vector2.new(80, 80),
			Drag = 2, Rotation = NumberRange.new(0, 360), Size = NumberSequence.new(1.2, 5), Transparency = NumberSequence.new(0.72, 1), LightInfluence = 1,
		}),
	}
end
local function puff(what: string, at: Vector3, size: Vector3, count: number)
	if LowEnd.on or count <= 0 then
		return
	end
	if not fx then
		buildFx()
	end
	local p = fx[if what == "leaves" then "leafBox" else "dustBox"]
	p.Size, p.CFrame = size, CFrame.new(at)
	fx[what]:Emit(count)
end
local function say(key: string?, volume: number, at: Vector3)
	if key and SoundPlay.has(key) then -- (quiet until the owner has heard the sound and it is switched on in the bank)
		Audio.play(key, volume, 1, at :: any)
	end
end

local rays = RaycastParams.new()
rays.FilterType = Enum.RaycastFilterType.Include
rays.RespectCanCollide = true
local function ray(from: Vector3, way: Vector3): RaycastResult?
	local list = { Workspace.Terrain } :: { Instance }
	for _, i in { if Config.mapRoot then Config.mapRoot() else nil, Workspace:FindFirstChild("YgnKitNear") } do
		table.insert(list, i)
	end
	rays.FilterDescendantsInstances = list
	return Workspace:Raycast(from, way, rays)
end

-- everything that goes with the part a thing was found by
local function gather(rec: any): { any }
	local q = rec.q
	if rec.alone then
		return { q }
	end
	local out = {}
	local near, foot = rec.kind.near, rec.foot
	for _, c in q.Parent:GetChildren() do
		if c:IsA("BasePart") and not homes[c] then
			local mine = c == q or rec.whole
			if not mine and string.sub(c.Name, 5) == rec.pid then
				mine = flat(footOf(c) - foot).Magnitude < 1.2 + (rec.kind.legs or 0)
			elseif not mine and near and MATES[c.Name] then
				local v = c.Position - foot
				mine = flat(v).Magnitude < near and v.Y > -2 and v.Y < rec.h + 3
			end
			if mine then
				table.insert(out, c)
			end
		end
	end
	return out
end

local function lightsOut(g: any)
	for i, p in g.parts do
		local tag = if p:HasTag("LampGlow") then "LampGlow" elseif p:HasTag("TrafficLamp") then "TrafficLamp" else nil
		if tag then
			table.insert(g.glow, { p = p, tag = tag, color = p.Color, material = p.Material })
			p:RemoveTag(tag)
			p.Material = Enum.Material.SmoothPlastic
			if tag == "TrafficLamp" then
				p.Color = D.LensOff[p:GetAttribute("State")] or p.Color
			else
				LampPools.dark(g.home[i].Position, true)
				table.insert(g.pools, g.home[i].Position)
			end
		end
		for _, c in p:GetChildren() do
			if c:IsA("Light") or c.Name == "LampLight" or c.Name == "LampHalo" or (p.Name == "Countdown" and c:IsA("SurfaceGui")) then
				table.insert(g.off, { c = c, p = p })
				c.Parent = nil
			end
		end
	end
end
-- (a wire between two fallen poles comes back with the second one)
local function cut(g: any)
	local f, seen = g.rec.foot, {}
	local function off(w: any)
		if not seen[w] then
			seen[w] = true
			w.off += 1
			w.beam.Enabled = false
			table.insert(g.wires, w)
		end
	end
	local r = WIRE_REACH
	around(wires, f.X - r, f.Z - r, f.X + r, f.Z + r, function(e)
		if e.w.beam.Parent and flat(e.at - f).Magnitude < r and e.at.Y > f.Y and e.at.Y < f.Y + g.rec.h + 6 then
			off(e.w)
		end
	end)
end

-- the end of a hit: everything back in its place; gone = its tile was taken away meanwhile
local function finish(g: any, gone: boolean?)
	remove(moving, g)
	remove(down, g)
	if not gone then
		Workspace:BulkMoveTo(g.parts, g.home, Enum.BulkMoveMode.FireCFrameChanged)
	end
	for _, p in g.parts do
		homes[p] = nil
	end
	for _, at in g.pools do
		LampPools.dark(at, false)
	end
	for _, e in g.off do
		if gone or not e.p.Parent then
			e.c:Destroy()
		else
			e.c.Parent = e.p
		end
	end
	for _, e in g.glow do
		if not gone then
			e.p.Color, e.p.Material = e.color, e.material
			e.p:AddTag(e.tag) -- (WorldFx sets the glow by the hour)
		end
	end
	for _, w in g.wires do
		w.off -= 1
		if w.off == 0 and w.beam.Parent then
			w.beam.Enabled = true
		end
	end
	if not gone then
		g.rec.q:SetAttribute("Knocked", nil)
	end
	g.rec.down = false
end
lose = function(g: any)
	finish(g, true)
end

local moveParts, moveTo = {}, {}
local function pose(g: any)
	local k = if g.lie > 0 then g.angle / g.lie else 0
	local s = 1 - (1 - math.min(g.t / 0.7, 1)) ^ 2
	local at = g.rec.foot + g.dir * (g.slide * s) + Vector3.new(0, g.slope * g.slide * s + g.rec.r * k, 0)
	local cf = CFrame.new(at) * CFrame.fromAxisAngle(g.axis, g.angle) * CFrame.Angles(0, g.twist * k, 0)
	for i, p in g.parts do
		table.insert(moveParts, p)
		table.insert(moveTo, cf * g.rel[i])
	end
end
local function flush()
	if #moveParts > 0 then
		Workspace:BulkMoveTo(moveParts, moveTo, Enum.BulkMoveMode.FireCFrameChanged)
		table.clear(moveParts)
		table.clear(moveTo)
	end
end

local function landed(g: any)
	if not g.heard then
		g.heard = true
		local at = g.rec.foot + g.dir * (g.rec.h * 0.6)
		say(g.rec.kind.land, g.loud, at)
		puff("dust", at + Vector3.new(0, 0.5, 0), Vector3.new(3, 1, 3), 5)
	end
end
-- one step; true = it lies (or stands) still
local function advance(g: any, dt: number): boolean
	g.t += dt
	local shake = g.rec.kind.shake
	if shake then
		g.angle = math.rad(shake) * math.exp(-4.5 * g.t) * math.sin(g.t * 14)
		return g.t > 1
	end
	g.spin += 1.5 * D.Gravity / g.rec.h * math.sin(g.angle) * dt
	g.angle += g.spin * dt
	if g.angle >= g.lie then
		g.angle = g.lie
		landed(g)
		g.bounces += 1
		g.spin = if LowEnd.on or g.bounces > D.Bounce[3] then 0 else -math.min(g.spin * D.Bounce[1], D.Bounce[2])
		return g.spin > -0.1 and g.t > 0.7
	end
	return false
end
local function rest(g: any)
	remove(moving, g)
	if g.rec.kind.shake then
		finish(g)
		g.rec.rest = os.clock() + 1.5
		return
	end
	g.angle, g.t = g.lie, math.max(g.t, 1)
	landed(g)
	pose(g)
end

-- dir: the way the car goes (flat, unit); side: where the thing stands across the car, -1 left .. 1 right
local function knock(rec: any, dir: Vector3, speed: number, side: number)
	rec.down = true
	if HolyPlaces.at(rec.foot) then
		return -- (it stays marked, so nobody asks again)
	end
	while #moving >= (if LowEnd.on then D.MovingLow else D.Moving) do
		rest(moving[1])
	end
	local kind, foot, h = rec.kind, rec.foot, rec.h
	local turn = math.rad(D.Turn[1] + (D.Turn[2] - D.Turn[1]) * math.min(math.abs(side), 1))
	dir = CFrame.Angles(0, if side < 0 then turn else -turn, 0) * dir
	local g = {
		rec = rec, parts = gather(rec), home = {}, rel = {}, glow = {}, off = {}, pools = {}, wires = {}, dir = dir, axis = Vector3.yAxis:Cross(dir), t = 0, at = os.clock(),
		angle = 0, spin = math.clamp(D.Kick[1] + speed * D.Kick[2], D.Kick[1], D.Kick[3]), bounces = 0, heard = false, loud = 0.45 + 0.55 * math.min(speed / 90, 1),
		lie = math.rad(88), slope = 0, slide = math.min(speed * D.Slide[1], D.Slide[2]) * (kind.push or 0), twist = 0,
	} :: any
	local arm, reach = nil :: Vector3?, 1.5
	for i, p in g.parts do
		local home = if p == rec.q then rec.home else p.CFrame -- (the wind may lean a tree right now)
		homes[p], g.home[i], g.rel[i] = home, home, home - foot
		local v = flat(home.Position - foot)
		if v.Magnitude > reach then
			arm, reach = v, v.Magnitude
		end
	end
	if kind.shake then
		g.lie, g.slide = 0, 0
	else
		if rec.wide then -- (a crown keeps the trunk off the ground)
			g.lie = math.acos(math.clamp(0.28 * rec.wide / h, 0.1, 0.57))
		else -- (it rolls on its arm's side: the arm, or a sign's plate, lies flat and not in the ground)
			arm = arm or flat(if kind.plate then rec.home.XVector else rec.home.ZVector)
			local a = math.atan2(dir:Cross(arm).Y, dir:Dot(arm))
			g.twist = (if a >= 0 then math.pi / 2 else -math.pi / 2) - a
		end
		local tip = ray(foot + dir * (h * 0.9) + Vector3.new(0, 10, 0), Vector3.new(0, -22, 0))
		local rise = if tip then tip.Position.Y - foot.Y else 0
		if math.abs(rise) < 6 then
			g.slope = rise / (h * 0.9)
			g.lie -= math.atan(g.slope)
		end
		local wall = ray(foot + Vector3.new(0, h * 0.5, 0), dir * h)
		if wall then
			local far = (wall.Position - foot):Dot(dir)
			g.lie = math.min(g.lie, math.max(math.asin(math.clamp(far / h, 0, 1)), math.rad(8)))
			g.slide = math.min(g.slide, far * 0.4)
		end
		lightsOut(g)
		if kind.wires then
			cut(g)
		end
		table.insert(down, g)
	end
	rec.q:SetAttribute("Knocked", true) -- (LivingWind leaves the tree alone)
	table.insert(moving, g)
	say(kind.hit, g.loud, foot + Vector3.new(0, 3, 0))
	if kind.sparks and not LowEnd.on then
		RoadFx.sparks(foot + Vector3.new(0, if #g.wires > 0 or kind.legs then h * 0.85 else 1, 0), -dir, kind.sparks)
	end
	if kind.leaves then
		local w = math.min((rec.wide or 10) * 0.5, 20)
		puff("leaves", foot + Vector3.new(0, h * 0.6, 0), Vector3.new(w, h * 0.3, w), kind.leaves)
	end
end

---------------------------------------------------------------------
-- the cars
---------------------------------------------------------------------
local cars: { [any]: any } = {} -- car -> where it was at the last look

local function slab(p: number, q: number, half: number, t0: number, t1: number): (number, number)
	local d = q - p
	if math.abs(d) < 1e-6 then
		if math.abs(p) > half then
			return 1, 0
		end
		return t0, t1
	end
	local a, b = (-half - p) / d, (half - p) / d
	return math.max(t0, math.min(a, b)), math.min(t1, math.max(a, b))
end

-- everything the car's outline went over since the last look; ahead: and will go over in as long again (your own car: one frame)
local function sweep(car: any, root: any, now: number, ahead: boolean)
	local cf = root.CFrame
	local c = cars[car]
	if not c then
		cars[car] = { cf = cf, at = now }
		return
	end
	local was, dt = c.cf, math.max(now - c.at, 1e-3)
	c.cf, c.at = cf, now
	local way = flat(cf.Position - was.Position)
	local far = way.Magnitude
	if far < D.MinSpeed * dt or far > 20 + 600 * math.min(dt, 0.3) then
		return -- (standing, or put somewhere else)
	end
	local halfW, halfL = (car:GetAttribute("Width") or 7) / 2, (car:GetAttribute("Length") or 16) / 2
	local a, b = was.Position, cf.Position + (if ahead then way else Vector3.zero)
	local r = halfW + halfL + 2
	local dir = way / far
	around(things, math.min(a.X, b.X) - r, math.min(a.Z, b.Z) - r, math.max(a.X, b.X) + r, math.max(a.Z, b.Z) + r, function(rec)
		if rec.down or not rec.q.Parent or now < rec.rest then
			return
		end
		local p, q = was:PointToObjectSpace(rec.foot), cf:PointToObjectSpace(rec.foot)
		if q.Y < -D.Below or q.Y > D.Above then
			return
		end
		if ahead then
			q += q - p
		end
		local t0, t1 = slab(p.X, q.X, halfW + rec.r, 0, 1)
		t0, t1 = slab(p.Z, q.Z, halfL + rec.r, t0, t1)
		if t0 <= t1 then
			knock(rec, dir, far / dt, (rec.foot - cf.Position):Dot(dir:Cross(Vector3.yAxis)) / halfW)
		end
	end)
end

local function otherCars(own: any, now: number)
	local folder, cam = Workspace:FindFirstChild("PlayerCars"), Workspace.CurrentCamera
	local seen = {}
	if folder and cam then
		for _, car in folder:GetChildren() do
			local root = car:IsA("Model") and car.PrimaryPart
			if root and car ~= own and (root.Position - cam.CFrame.Position).Magnitude < D.CarsRange then
				seen[car] = true
				sweep(car, root, now, false)
			end
		end
	end
	for car in cars do
		if car ~= own and not seen[car] then
			cars[car] = nil
		end
	end
end

---------------------------------------------------------------------
-- standing up again
---------------------------------------------------------------------
-- both ways it can be seen, standing and lying, in one ball: is any of it in the picture?
local function seen(g: any, cam: Camera): boolean
	local h = g.rec.h
	local v = g.rec.foot + g.dir * (h * 0.35) + Vector3.new(0, h * 0.35, 0) - cam.CFrame.Position
	local d, r = v.Magnitude, h * 0.75 + (g.rec.wide or 8) / 2
	if d <= r then
		return true
	end
	local s = cam.ViewportSize
	local t = math.tan(math.rad(cam.FieldOfView) / 2)
	local half = math.atan(t * math.sqrt(1 + (s.X / math.max(s.Y, 1)) ^ 2))
	return math.acos(math.clamp(v:Dot(cam.CFrame.LookVector) / d, -1, 1)) < half + math.asin(r / d)
end
local function standUp(now: number)
	local cam = Workspace.CurrentCamera
	for i = #down, 1, -1 do
		local g = down[i]
		if not g.rec.q.Parent then
			lose(g)
		elseif now - g.at > D.Restore and cam then
			local free = (g.rec.foot - cam.CFrame.Position).Magnitude > D.Far or not seen(g, cam)
			for _, c in cars do
				free = free and (c.cf.Position - g.rec.foot).Magnitude > D.Clear
			end
			if free then
				finish(g)
			end
		end
	end
end

---------------------------------------------------------------------
local lastOwn: any = nil
local othersAt, standAt = 0, 0
local function step(dt: number)
	local now = os.clock()
	local job = queue[1]
	if job and not job.owner.Parent then
		table.remove(queue, 1)
		forget(job.owner) -- (gone again before it was read to its end)
	elseif job then
		local to = math.min(job.i + (if LowEnd.on then PER_FRAME / 2 else PER_FRAME), #job.list)
		for i = job.i + 1, to do
			read(job.owner, job.list[i])
		end
		job.i = to
		if to >= #job.list then
			remove(queue, job)
		end
	end
	local own, root = Driving.getModel(), Driving.getRoot()
	if own ~= lastOwn then
		if lastOwn then
			cars[lastOwn] = nil
		end
		lastOwn = own
	end
	if own and root then
		sweep(own, root, now, true)
	end
	if now >= othersAt then
		othersAt = now + D.CarsEvery
		otherCars(own, now)
	end
	for i = #moving, 1, -1 do
		local g = moving[i]
		if not g.rec.q.Parent then
			lose(g)
		elseif advance(g, math.min(dt, 0.1)) then
			rest(g)
		else
			pose(g)
		end
	end
	flush()
	if now >= standAt then
		standAt = now + 1
		standUp(now)
	end
end

local function take(owner: Instance)
	if not claim(owner) then
		return
	end
	local job = { owner = owner, list = owner:GetChildren(), i = 0 }
	table.insert(queue, if #job.list < PER_FRAME then 1 else #queue + 1, job) -- (the street's small tiles before the big ones with the houses)
end
local function watch(name: string, each: (any) -> ())
	task.spawn(function()
		local folder = Workspace:WaitForChild(name, 600)
		if folder then
			folder.ChildAdded:Connect(each)
			folder.ChildRemoved:Connect(forget)
			for _, c in folder:GetChildren() do
				each(c)
			end
		end
	end)
end

local started = false
function Knock.init()
	if started or not Config.KnockPoles then
		return
	end
	started = true
	watch("YgnKitNear", function(tile)
		if string.sub(tile.Name, 1, 1) == "F" then
			return -- (window frames)
		elseif tile:GetAttribute("Built") then
			take(tile)
		else
			tile:GetAttributeChangedSignal("Built"):Once(function()
				take(tile)
			end)
		end
	end)
	watch("YangonRoadside", take)
	watch("YangonMedians", take)
	watch("YangonSignals", function(m)
		local foot = m:GetChildren()[1] -- (the short thick ring on the pavement is made first)
		if foot and claim(m) then
			stand(m, foot, "signal", foot.Position - Vector3.new(0, 0.25, 0), { whole = true })
		end
	end)
	task.spawn(function()
		local parks: Instance? = nil
		for _ = 1, 120 do
			local root = if Config.mapRoot then Config.mapRoot() else nil
			parks = if root then root:FindFirstChild("Parks") else nil
			if parks then
				break
			end
			task.wait(1)
		end
		if parks then
			parks.DescendantAdded:Connect(readPark)
			parks.DescendantRemoving:Connect(forget)
			for _, d in parks:GetDescendants() do
				readPark(d)
			end
		end
	end)
	RunService.Heartbeat:Connect(step)
end

-- (tests and measuring)
function Knock.stats(): any
	local n, w, cells = 0, 0, 0
	for _, list in things do
		n += #list
		cells += 1
	end
	for _, list in wires do
		w += #list
	end
	return { things = n, wireEnds = w, cells = cells, moving = #moving, down = #down, queue = #queue }
end

return Knock
