-- test_knock.lua: see test_knock.py. arg: 1 = folder of converted modules, 2 = roblox.lua, 4 = common.lua, 5 = CFrame math
local realClock = os.clock
dofile(arg[4])
assert(load(io.open(arg[5]):read("a"), "@cframe"))()
local V = Vector3.new
local ok = function(words, yes, detail) check("knock", words, yes, detail) end

---------------------------------------------------------------------
-- what the stand-in lacks
---------------------------------------------------------------------
local mt = getmetatable(R.gui)
local M
for i = 1, 9 do local name, v = debug.getupvalue(mt.__index, i) if name == "M" then M = v end end
local isa = M.IsA
function M:IsA(c)
	local k = self.ClassName
	return isa(self, c) or c == "BasePart" and k == "Part" or c == "Light" and (k == "SpotLight" or k == "PointLight")
end
function M:FindFirstChildWhichIsA(c) for _, k in ipairs(self:GetChildren()) do if k:IsA(c) then return k end end end
function M:HasTag(t) return self.p._tags ~= nil and self.p._tags[t] == true end
function M:AddTag(t) self.p._tags = self.p._tags or {} self.p._tags[t] = true end
function M:RemoveTag(t) if self.p._tags then self.p._tags[t] = nil end end
local emitted = 0
function M:Emit(n) emitted = emitted + n end
local new = Instance.new
Instance.new = function(c, parent)
	local o = new(c, parent)
	o.p._loose = c == "ParticleEmitter" or c == "Beam" or c == "Attachment" or c == "SpotLight" or c == "PointLight" or c == "SurfaceGui" or nil
	if c == "Beam" then o.p.Enabled = true end
	return o
end
-- nothing may ever write to a car
local carParts, touched = {}, 0
local newindex = mt.__newindex
mt.__newindex = function(o, k, v)
	if carParts[o] then touched = touched + 1 end
	newindex(o, k, v)
	if k == "CFrame" then o.p.Position = v.Position end
end
local setAttribute = M.SetAttribute
function M:SetAttribute(k, v) if carParts[self] then touched = touched + 1 end return setAttribute(self, k, v) end
local moves = 0
workspace.p.BulkMoveTo = function(_, parts, cfs)
	assert(#parts == #cfs, "BulkMoveTo: lists of different length")
	for i, p in ipairs(parts) do
		if carParts[p] then touched = touched + 1 end
		assert(cfs[i].Position.X == cfs[i].Position.X, "NaN")
		p.p.CFrame, p.p.Position = cfs[i], cfs[i].Position
	end
	moves = moves + #parts
end
-- the ground (a height for every place) and one wall across X
local ground, wall = function() return 0 end, nil
workspace.p.Raycast = function(_, from, way)
	if math.abs(way.X) + math.abs(way.Z) < 1e-6 then
		local y = ground(from.X, from.Z)
		return from.Y >= y and from.Y + way.Y <= y and { Position = V(from.X, y, from.Z) } or nil
	end
	if wall and (from.X - wall) * (from.X + way.X - wall) < 0 then return { Position = from + way * ((wall - from.X) / way.X) } end
end
workspace.p.Terrain = new("Folder")
workspace.p.PlayerCars = nil
local function folder(name, parent) local f = new("Folder") f.Name = name f.Parent = parent return f end
local kit, side, med, sig, carsFolder = folder("YgnKitNear", workspace), folder("YangonRoadside", workspace), folder("YangonMedians", workspace), folder("YangonSignals", workspace), folder("PlayerCars", workspace)
local map = folder("Yangon1to1", workspace)
local parks = folder("Parks", map)
C.mapRoot = function() return map end

-- the modules round it
local own = { model = nil }
local only = function(name, t) return setmetatable(t, { __index = function(_, k) error(name .. "." .. tostring(k) .. " must not be used") end }) end
loaded.Driving = only("Driving", { getModel = function() return own.model end, getRoot = function() return own.model and own.model.PrimaryPart end })
loaded.LowEnd = { on = false }
local sounds, dark, sparks, bankOn = {}, {}, 0, true
loaded.SoundPlay = only("SoundPlay", { has = function() return bankOn end })
loaded.Audio = only("Audio", { play = function(key, volume, speed, at) sounds[#sounds + 1] = { key = key, volume = volume, at = at } end })
loaded.RoadFx = only("RoadFx", { sparks = function(at, normal, n) sparks = sparks + n end })
loaded.LampPools = only("LampPools", { dark = function(at, out) dark[string.format("%.2f %.2f %.2f", at.X, at.Y, at.Z)] = out or nil end })
local holy = nil
loaded.HolyPlaces = { at = function(p) return holy ~= nil and (p - holy).Magnitude < 50 end }
local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end

---------------------------------------------------------------------
-- the pieces: middles and sizes as measured in the kit (Studio, 27 Dec)
---------------------------------------------------------------------
local KIT = {
	lamp1 = { SMT = { V(0, 14.53, 3.22), V(1.25, 28.06, 7.68) }, SCO = { V(0, -0.4, 0), V(2, 1.8, 2) }, SNE = { V(0, 28.16, 6.17), V(0.72, 0.17, 1.08) } },
	lamp2 = { SMT = { V(0, 14.53, 0), V(1.25, 28.06, 15.32) }, SCO = { V(0, -0.4, 0), V(2, 1.8, 2) }, SNE = { V(0, 28.16, 0), V(0.72, 0.17, 14.61) } },
	plamp = { SMT = { V(0, 24.71, 4.25), V(0.96, 2.5, 7.62) }, SNE = { V(0, 25.56, 7.17), V(0.72, 0.17, 1.08) } },
	ppolea = { SMT = { V(0, 23.3, 0), V(0.24, 6.8, 6) }, SCO = { V(0, 13, 0), V(0.9, 28, 0.9) } },
	spole = { SMT = { V(0, 4, 0), V(0.18, 9, 0.18) } },
	splate = { SMT = { V(0, 0, 0), V(2.85, 1.05, 0.1) } },
	trafo = { SMT = { V(0, 16.76, 0), V(8.4, 19.88, 6) }, SCO = { V(0, 13, 0), V(8.4, 28, 0.9) } },
	ot1 = { OKA = { V(0.84, 17.08, 0.55), V(57.56, 34.19, 52.02) } },
	op1 = { OKA = { V(-2.63, 17.99, 0.55), V(21.36, 36.73, 19.82) } },
}
local function put(parent, name, size, cf)
	local q = Instance.new("Part")
	q.Name = name
	q.p.Size, q.p.CFrame, q.p.Position, q.p.Color, q.p.Material = size, cf, cf.Position, Color3.fromRGB(200, 200, 200), Enum.Material.Metal
	q.Parent = parent
	return q
end
local function piece(parent, pid, cf, k)
	k = k or 1
	local out = {}
	for kind, d in pairs(KIT[pid]) do
		local q = put(parent, kind .. "_" .. pid, d[2] * k, cf * CFrame.new(d[1] * k))
		q:SetAttribute("C", d[1])
		q:SetAttribute("S", d[2])
		if kind == "SNE" then
			q:AddTag("LampGlow")
			q.p.Material = Enum.Material.Neon
			local a = Instance.new("Attachment", q)
			a.Name = "LampLight"
			Instance.new("SpotLight", a)
			local halo = Instance.new("BillboardGui", q)
			halo.Name = "LampHalo"
		end
		out[kind] = q
	end
	return out
end
local function beam(holder, a, b)
	local w = Instance.new("Beam", holder)
	w.p.Attachment0, w.p.Attachment1 = { WorldPosition = a }, { WorldPosition = b }
	return w
end
local nr = 0
local function tile(fill, first)
	nr = nr + 1
	local f = new("Folder")
	f.Name = (first or "S") .. nr .. "_1"
	f.Parent = kit
	local out = fill(f)
	f:SetAttribute("Built", true)
	return f, out
end
local function unload(owner, parent)
	for _, c in ipairs(owner:GetChildren()) do c:Destroy() end
	owner:Destroy()
	parent.ChildRemoved:Fire(owner)
end

---------------------------------------------------------------------
-- cars and frames
---------------------------------------------------------------------
local SPS = function(kmh) return C.mphToSps(kmh / 1.609) end
local cars = {}
local function car(mine, at, look)
	local m = new("Model")
	m.Name = "Car"
	local root = new("Part")
	root.Parent = m
	m.p.PrimaryPart = root
	m.p._attr = { Width = 7, Length = 16 }
	root.p.CFrame = CFrame.lookAt(at, at + look)
	root.p.Position = at
	m.Parent = carsFolder
	carParts[m], carParts[root] = true, true
	if mine then own.model = m end
	local c = { m = m, root = root, v = V() }
	cars[#cars + 1] = c
	return c
end
local function gone(c) carParts[c.m], carParts[c.root] = nil, nil if own.model == c.m then own.model = nil end c.m:Destroy() table.remove(cars, table.find(cars, c)) end
local function frames(seconds, fps, each)
	local dt = 1 / (fps or 60)
	for _ = 1, math.floor(seconds / dt + 0.5) do
		R.now = R.now + dt
		for _, c in ipairs(cars) do
			local cf = c.root.p.CFrame
			c.root.p.CFrame = cf + c.v * dt
			c.root.p.Position = cf.Position + c.v * dt
		end
		R.services.RunService.Heartbeat:Fire(dt)
		if each then each() end
	end
end
local cam = R.cam
local function look(from, to) cam.p.CFrame, cam.p.FieldOfView = CFrame.lookAt(from, to), 70 end
local AWAY = V(0, 0, 1)
look(V(0, 10, 0), V(0, 10, 100))

local Knock, D = require("Knock"), require("KnockData")
C.KnockPoles = false
Knock.init()
frames(0.2)
ok("Config.KnockPoles = false: nothing runs", kit.p.ChildAdded == nil and Knock.stats().things == 0)
C.KnockPoles = true
Knock.init()
Knock.init()
local st = Knock.stats

-- one drive along +Z through x = at.X + off; returns the thing's parts
local function drive(at, off, kmh, fps, phase, mine)
	local v = SPS(kmh)
	local c = car(mine ~= false, at + V(off, 2, -60 + (phase or 0)), V(0, 0, 1))
	frames(0.12, fps)
	c.v = V(0, 0, v)
	return c, 120 / v
end
local function up(q) return q.CFrame.YVector.Y end
local X0 = 1000
local function spot() X0 = X0 + 400 return V(X0, 0, 1000) end

---------------------------------------------------------------------
-- a lamp at 20 km/h
---------------------------------------------------------------------
local p = spot()
look(p + V(0, 30, -120), p)
local t1, lamp = tile(function(f) return piece(f, "lamp1", CFrame.new(p) * CFrame.Angles(0, math.pi / 2, 0)) end)
local homes = {}
for k, q in pairs(lamp) do homes[k] = q.CFrame end
local head, halo, light = lamp.SNE, lamp.SNE:FindFirstChild("LampHalo"), lamp.SNE:FindFirstChild("LampLight")
frames(0.1)
ok("a tile is read once, one thing a lamp", st().things == 1 and st().queue == 0)
local c, t = drive(p, 0, 20)
local most, hitAt, downAt = 0, nil, nil
frames(7.8, 60, function()
	most = math.max(most, st().moving)
	hitAt = hitAt or st().down == 1 and R.now
	downAt = downAt or #sounds == 2 and R.now
end)
local h = lamp.SMT.Position - p
ok("20 km/h: the lamp lies, in the way the car drove, a little to the side", up(lamp.SMT) < 0.1 and h.Z > 8 and math.abs(h.X) > 2 and downAt - hitAt > 0.4 and downAt - hitAt < 1.5, string.format("down in %.2f s, %.1f along, %.1f aside, foot %.2f up", downAt - hitAt, h.Z, h.X, lamp.SCO.Position.Y))
ok("its arm lies flat on the road, not in it", head.Position.Y > -0.5 and head.Position.Y < 3, string.format("head %.2f over the road", head.Position.Y))
ok("its light is out: glow, sprite, real light and the pool on the road", not head:HasTag("LampGlow") and head.Material ~= Enum.Material.Neon and halo.Parent == nil and light.Parent == nil and count(dark) == 1)
ok("two sounds: hit, then the fall", #sounds == 2 and sounds[1].key == "KnockPole" and sounds[2].key == "KnockPoleLand")
ok("nothing moves any more when it lies", st().moving == 0 and most == 1)
local before = moves
frames(1)
ok("...and costs nothing", moves == before)
-- standing up
c.v = V()
c.root.p.CFrame, c.root.p.Position = CFrame.new(p + V(0, 2, 10)), p + V(0, 2, 10)
look(p + V(0, 30, -120), p)
frames(60, 10)
ok("it stays down while somebody looks at it (60 s)", up(lamp.SMT) < 0.1 and st().down == 1)
look(p + V(0, 30, -120), p + V(0, 30, -300))
frames(3, 10)
ok("...and while a car stands on the place", up(lamp.SMT) < 0.1)
gone(c)
frames(2, 10)
local same = true
for k, q in pairs(lamp) do same = same and q.CFrame == homes[k] end
ok("unseen: back on its exact place", same and st().down == 0)
ok("its light is back: glow, sprite, real light and pool", head:HasTag("LampGlow") and halo.Parent == head and light.Parent == head and count(dark) == 0 and head:GetAttribute("Knocked") == nil and lamp.SMT:GetAttribute("Knocked") == nil)
look(p + V(0, 30, -120), p)
c = drive(p, 0, 60)
frames(4)
gone(c)
ok("it can be knocked over again", up(lamp.SMT) < 0.1)
look(p + V(0, 30, -120), p + V(0, 30, -300))
frames(30, 10)
ok("not before 40 s, seen or not", up(lamp.SMT) < 0.1)
look(p + V(0, 60, -600), p)
frames(12, 10)
ok("far off (600 studs): it stands though you look that way", up(lamp.SMT) > 0.999)
unload(t1, kit)

---------------------------------------------------------------------
-- 250 km/h, every phase, slow frames, other players' cars; near misses
---------------------------------------------------------------------
local function run(kmh, off, fps, phase, mine, y)
	local at = spot()
	look(at + V(0, 30, -80), at)
	local f, l = tile(function(f2) return piece(f2, "lamp1", CFrame.new(at + V(0, y or 0, 0))) end)
	frames(0.1)
	local c2, secs = drive(at, off, kmh, fps, phase, mine)
	frames(secs + 0.15, fps)
	local hit = st().down == 1
	gone(c2)
	unload(f, kit)
	return hit
end
local missed, tries = 0, 0
for _, fps in ipairs({ 60, 30, 12 }) do
	for phase = 0, 19 do
		for _, off in ipairs({ 0, -3.4, 3.9 }) do
			tries = tries + 1
			if not run(250, off, fps, phase) then missed = missed + 1 end
		end
	end
end
ok("250 km/h: never jumped over (60, 30 and 12 frames a second)", missed == 0, tries .. " drives, " .. missed .. " missed")
missed = 0
for phase = 0, 19 do if not run(250, 1, 60, phase, false) then missed = missed + 1 end end
ok("...nor by another player's car, looked at ten times a second", missed == 0)
local wrong = 0
for _, kmh in ipairs({ 20, 100, 250 }) do
	for _, off in ipairs({ 4.3, -4.3, 6 }) do if run(kmh, off) then wrong = wrong + 1 end end
	for _, off in ipairs({ 4.0, -4.0 }) do if not run(kmh, off) then wrong = wrong + 1 end end
end
ok("near miss: 0.2 studs past the car's side stays up, 0.1 inside falls", wrong == 0, wrong .. " wrong")
ok("a lamp 20 over or 24 under the car (a flyover) stays up", not run(100, 0, 60, 0, true, 20) and not run(100, 0, 60, 0, true, -24))
do
	local at = spot()
	look(at + V(0, 30, -80), at)
	local f = tile(function(f2) return piece(f2, "lamp1", CFrame.new(at)) end)
	frames(0.1)
	local c2 = car(true, at + V(0, 2, -60), V(0, 0, 1))
	frames(0.1)
	c2.root.p.CFrame = c2.root.p.CFrame + V(0, 0, 120)
	frames(0.3)
	local jump = st().down
	c2.root.p.CFrame = CFrame.lookAt(at + V(0, 2, -12), at + V(0, 2, 0))
	c2.v = V(0, 0, 2)
	frames(6)
	ok("a car put somewhere else, or creeping (2 studs/s), knocks nothing", jump == 0 and st().down == 0)
	gone(c2)
	unload(f, kit)
end

---------------------------------------------------------------------
-- ten in a row; weak phones
---------------------------------------------------------------------
local function row(kmh, n, gap)
	local at = spot()
	look(at + V(0, 30, -80), at)
	local f, all = tile(function(f2)
		local l = {}
		for i = 1, n do l[i] = piece(f2, "spole", CFrame.new(at + V(0, 0, (i - 1) * gap))) end
		return l
	end)
	frames(0.1)
	sounds, sparks, emitted = {}, 0, 0
	local top = 0
	local c2, secs = drive(at, 0, kmh)
	frames(secs + n * gap / SPS(kmh) + 2.5, 60, function() top = math.max(top, st().moving) end)
	local lying = 0
	for i = 1, n do if up(all[i].SMT) < 0.1 then lying = lying + 1 end end
	gone(c2)
	return lying, top, f
end
local lying, top, f10 = row(250, 10, 5)
ok("ten posts in a row at 250 km/h: all lie, at most 6 move at once", lying == 10 and top <= 6, lying .. " lie, " .. top .. " at once")
unload(f10, kit)
loaded.LowEnd.on = true
lying, top, f10 = row(250, 10, 5)
ok("weak phone: at most 3 at once, no sparks, no dust", lying == 10 and top <= 3 and sparks == 0 and emitted == 0, top .. " at once")
unload(f10, kit)
loaded.LowEnd.on = false
bankOn = false
lying, top, f10 = row(100, 3, 20)
ok("sounds switched off in the bank: quiet, no wrong sound", #sounds == 0 and lying == 3)
unload(f10, kit)
bankOn = true

---------------------------------------------------------------------
-- a tile that goes away while things fall or lie, and comes back
---------------------------------------------------------------------
do
	for _, wait in ipairs({ 0.1, 5 }) do
		local at = spot()
		look(at + V(0, 30, -80), at)
		local fill = function(f2) return piece(f2, "lamp1", CFrame.new(at)) end
		local f, l = tile(fill)
		local halo2, light2 = l.SNE:FindFirstChild("LampHalo"), l.SNE:FindFirstChild("LampLight")
		frames(0.1)
		local c2 = drive(at, 0, 100)
		frames(52 / SPS(100) + wait)
		local was = st()
		unload(f, kit)
		frames(0.2)
		local now = st()
		ok(wait < 1 and "tile gone in the middle of the fall" or "tile gone while it lies", was.down == 1 and (wait > 1 or was.moving == 1) and now.down == 0 and now.moving == 0 and now.things == 0 and now.cells == 0 and halo2.p._dead and light2.p._dead and count(dark) == 0)
		gone(c2)
		local f2, l2 = tile(fill)
		frames(0.1)
		c2 = drive(at, 0, 100)
		local stood = up(l2.SMT) > 0.999
		frames(5)
		ok("...it comes back standing, lit, and falls again", stood and st().down == 1 and up(l2.SMT) < 0.1)
		gone(c2)
		unload(f2, kit)
	end
	for i = 1, 300 do
		local at = V(i * 300, 0, 5000)
		local f = tile(function(f2)
			piece(f2, "lamp1", CFrame.new(at))
			piece(f2, "ot1", CFrame.new(at + V(20, 0, 0)), 0.4)
			beam(folder("Wires", f2), at, at + V(100, 20, 0))
		end)
		if i % 3 > 0 then frames(0.04) end
		unload(f, kit)
	end
	frames(0.5)
	local s = st()
	ok("300 tiles in and out: nothing is kept", s.things == 0 and s.wireEnds == 0 and s.cells == 0 and s.queue == 0 and s.down == 0)
end

---------------------------------------------------------------------
-- trees
---------------------------------------------------------------------
do
	local function tree(pid, k, kmh)
		local at = spot()
		look(at + V(0, 30, -80), at)
		local f, q = tile(function(f2) return piece(f2, pid, CFrame.new(at) * CFrame.Angles(0, 1, 0), k).OKA end, "")
		frames(0.1)
		local home = q.CFrame
		q.p.CFrame = CFrame.new(at) * CFrame.Angles(0.01, 0, 0) * (home - at) -- (LivingWind leans it)
		sounds, emitted = {}, 0
		local c2 = drive(at, 0.5, kmh or 60)
		local low, marked = 1, false
		frames(7, 60, function() low = math.min(low, up(q)) marked = marked or q:GetAttribute("Knocked") == true end)
		local r = { low = low, up = up(q), home = q.CFrame == home, key = sounds[1] and sounds[1].key, n = #sounds, leaves = emitted, marked = marked, now = q:GetAttribute("Knocked") }
		gone(c2)
		look(at + V(0, 30, -80), at + V(0, 30, -300))
		frames(45, 10)
		r.back = q.CFrame == home
		unload(f, kit)
		return r
	end
	local a = tree("ot1", 0.5)
	ok("a small street tree falls, with leaves, the wind leaves it alone, and it stands again straight", a.up < 0.75 and a.key == "KnockTree" and a.n == 2 and a.leaves > 10 and a.marked and a.back, string.format("lies at %.0f degrees", math.deg(math.acos(a.up))))
	local b = tree("ot1", 0.95)
	ok("a big rain tree only shakes, under 2 degrees, and stands as before", b.low > math.cos(math.rad(2)) and b.low < 1 and b.home and b.key == "KnockLeaves" and b.leaves > 10 and b.now == nil and b.back)
	local d = tree("op1", 1)
	ok("a palm falls", d.up < 0.3 and d.back, string.format("%.0f degrees", math.deg(math.acos(d.up))))
	holy = V(X0 + 400, 0, 1000)
	local e = tree("ot1", 0.5)
	ok("pagoda grounds: nothing moves, no sound", e.low > 0.999 and e.n == 0 and not e.marked)
	holy = nil
end

---------------------------------------------------------------------
-- power poles, wires, roadside poles, platforms, signs, signals, park lamps, medians
---------------------------------------------------------------------
do
	local at = spot()
	look(at + V(0, 30, -80), at)
	local A, B = at, at + V(0, 0, 105)
	local w = {}
	local f, l = tile(function(f2)
		local wires = put(f2, "Wires", V(1, 1, 1), CFrame.new(at))
		w[1] = beam(wires, A + V(2.9, 26, 0), B + V(2.9, 26, 0))
		w[2] = beam(wires, B + V(0, 26, 0), B + V(60, 26, 0))
		w[3] = beam(wires, A + V(40, 26, 0), A + V(60, 26, 0))
		return { piece(f2, "ppolea", CFrame.new(A)), piece(f2, "ppolea", CFrame.new(B)) }
	end)
	frames(0.1)
	local c2 = drive(at, 0, 60)
	frames(3)
	ok("a power pole: only its own wires are gone", not w[1].Enabled and w[2].Enabled and w[3].Enabled and up(l[1].SCO) < 0.1 and up(l[2].SCO) > 0.999)
	frames(5)
	ok("...the next pole too: a wire between two fallen ones waits for both", not w[1].Enabled and not w[2].Enabled and w[3].Enabled)
	gone(c2)
	look(at + V(0, 30, -80), at + V(0, 30, -300))
	local early, one = false, false
	frames(48, 10, function()
		local n = st().down
		one = one or n == 1
		early = early or n > 0 and w[1].Enabled
	end)
	ok("...and all wires are back", one and not early and w[1].Enabled and w[2].Enabled and st().down == 0)
	unload(f, kit)
end
do -- as YangonRoadside builds it: loose parts in one model
	local at = spot()
	look(at + V(0, 30, -80), at)
	local m = new("Model")
	m.Name = "Roadside"
	local loose = {}
	for b = 0, 3 do loose[#loose + 1] = put(m, "Part", V(0.95, 1.1, 0.95), CFrame.new(at + V(0, 1.1 * (b + 0.5), 0))) end
	local shaft = put(m, "Part", V(0.95, 22.6, 0.95), CFrame.new(at + V(0, 4.4 + 11.3, 0)))
	shaft:SetAttribute("Chunk", "1,1")
	loose[#loose + 1] = shaft
	loose[#loose + 1] = put(m, "Part", V(0.35, 0.35, 5), CFrame.new(at + V(0, 27.2, 0)))
	loose[#loose + 1] = put(m, "Part", V(1.3, 1.8, 0.7), CFrame.new(at + V(0, 11, 0.83)))
	local bracket = piece(m, "plamp", CFrame.new(at))
	loose[#loose + 1], loose[#loose + 2] = bracket.SMT, bracket.SNE
	local others = { put(m, "Part", V(4, 5.8, 0.5), CFrame.new(at + V(4, 5, 0))), put(m, "Manhole", V(0.1, 2, 2), CFrame.new(at + V(1, 0, 0))), put(m, "Part", V(20, 8, 0.5), CFrame.new(at + V(0, 45, 0))) }
	local w = beam(shaft, at + V(0, 27, 2.4), at + V(0, 27, 105))
	m.Parent = side
	frames(0.1)
	local c2 = drive(at, 1, 60)
	frames(5)
	local all, none = true, true
	for _, q in ipairs(loose) do all = all and q.Position.Y < 6 end
	for _, q in ipairs(others) do none = none and up(q) > 0.999 end
	ok("a roadside pole: all its loose parts and its lamp fall, the board and the manhole beside it stay", all and none and not w.Enabled and count(dark) == 1)
	gone(c2)
	unload(m, side)
	ok("...its piece goes away: forgotten", st().things == 0 and st().wireEnds == 0 and st().down == 0 and count(dark) == 0)
end
do
	local at = spot()
	look(at + V(0, 30, -80), at)
	local f, l = tile(function(f2) return piece(f2, "trafo", CFrame.new(at)) end)
	frames(0.1)
	local c2 = drive(at, 6, 60)
	local low, home = 1, l.SCO.CFrame
	frames(5, 60, function() low = math.min(low, up(l.SCO)) end)
	ok("a transformer platform (two legs): hit at one leg it shakes and stands", low < 1 and low > 0.999 and l.SCO.CFrame == home and st().down == 0)
	gone(c2)
	unload(f, kit)
	at = spot()
	look(at + V(0, 30, -80), at)
	f, l = tile(function(f2) return { piece(f2, "spole", CFrame.new(at)).SMT, piece(f2, "splate", CFrame.new(at + V(0, 8, 0))).SMT, put(f2, "Plate", V(2.7, 0.9, 0.05), CFrame.new(at + V(0, 8, 0.08))), piece(f2, "splate", CFrame.new(at + V(9, 8, 0))).SMT } end)
	frames(0.1)
	sounds = {}
	c2 = drive(at, 0, 40)
	frames(5)
	ok("a street sign: post, plate and lettering fall together, the next one's plate stays", up(l[1]) < 0.1 and up(l[2]) < 0.1 and up(l[3]) < 0.1 and up(l[4]) > 0.999 and sounds[1].key == "KnockSign", string.format("plate %.2f over the road", l[2].Position.Y))
	gone(c2)
	unload(f, kit)
end
do -- as YangonSignals builds it
	local at = spot()
	look(at + V(0, 30, -80), at)
	local m = new("Model")
	m.Name = "YangonSignal"
	put(m, "Part", V(0.5, 1.5, 1.5), CFrame.new(at + V(0, 0.25, 0)) * CFrame.Angles(0, 0, math.pi / 2))
	put(m, "Part", V(21, 1, 1), CFrame.new(at + V(0, 10.5, 0)) * CFrame.Angles(0, 0, math.pi / 2))
	local lens = put(m, "Lamp", V(0.25, 1.4, 1.4), CFrame.new(at + V(-23, 20.5, 0)))
	lens:SetAttribute("State", "G")
	lens:AddTag("TrafficLamp")
	lens.p.Color, lens.p.Material = Color3.fromRGB(0, 255, 90), Enum.Material.Neon
	local lit = lens.Color
	local clock = put(m, "Countdown", V(1.7, 1.6, 0.06), CFrame.new(at + V(-20, 20.5, 0)))
	local gui = Instance.new("SurfaceGui", clock)
	m.Parent = sig
	sig.ChildAdded:Fire(m) -- (told twice, as it can happen)
	frames(0.1)
	local c2 = drive(at, 0, 60)
	frames(5)
	ok("traffic lights: the arm lies on the road, lamp and count-down dark", lens.Position.Y < 3 and lens.Position.Y > -1 and not lens:HasTag("TrafficLamp") and lens.Color == D.LensOff.G and gui.Parent == nil, string.format("head %.2f over the road", lens.Position.Y))
	gone(c2)
	look(at + V(0, 30, -80), at + V(0, 30, -300))
	frames(45, 10)
	ok("...and work again when they stand", lens:HasTag("TrafficLamp") and lens.Color == lit and lens.Material == Enum.Material.Neon and gui.Parent == clock and lens.Position.Y == 20.5)
	unload(m, sig)
	-- a park lamp and the car meet's post
	at = spot()
	look(at + V(0, 30, -80), at)
	local post, foot, globe = put(parks, "LampPost", V(0.7, 13, 0.7), CFrame.new(at + V(0, 6.5, 0))), put(parks, "LampFoot", V(1.6, 1, 1.6), CFrame.new(at + V(0, 0.5, 0))), put(parks, "LampGlobe", V(2.4, 2.4, 2.4), CFrame.new(at + V(0, 14, 0)))
	globe:AddTag("LampGlow")
	Instance.new("PointLight", globe)
	local other = put(parks, "LampPost", V(0.7, 13, 0.7), CFrame.new(at + V(12, 6.5, 0)))
	local collide = put(parks, "PostCollide", V(0.6, 30, 0.6), CFrame.new(at + V(30, 15, 0)))
	collide.p.CanCollide = true
	for _, q in ipairs({ post, foot, globe, other, collide }) do parks.DescendantAdded:Fire(q) end
	c2 = drive(at, 0, 40)
	frames(5)
	ok("a park lamp: post, foot and globe fall, the light is out, the next lamp stays", up(post) < 0.1 and up(globe) < 0.1 and up(foot) < 0.1 and up(other) > 0.999 and #globe:GetChildren() == 0)
	ok("the car meet's invisible post no longer stops a car", collide.CanCollide == false)
	gone(c2)
	for _, q in ipairs({ post, foot, globe, other, collide }) do parks.DescendantRemoving:Fire(q) q:Destroy() end
	frames(0.1)
	ok("...streamed out while it lies: forgotten", st().things == 0 and st().down == 0)
	-- the lamps of the planted middle strip
	at = spot()
	look(at + V(0, 30, -80), at)
	m = new("Model")
	m.Name = "Median_1,1"
	local pc = new("Model")
	pc.Name = "Piece"
	pc.Parent = m
	local l = piece(pc, "lamp2", CFrame.new(at) * CFrame.Angles(0, 0.4, 0))
	local bed = put(pc, "Part", V(3, 0.5, 8), CFrame.new(at + V(0, 0.25, 0)))
	m.Parent = med
	frames(0.1)
	c2 = drive(at, 0, 80)
	frames(5)
	local y = l.SNE.CFrame.ZVector.Y * 7.3
	ok("a median's double lamp falls flat, both arms on the ground, the plant bed stays", up(l.SMT) < 0.1 and math.abs(y) < 0.7 and up(bed) > 0.999, string.format("arm ends %.2f up and down", y))
	gone(c2)
	unload(m, med)
end

---------------------------------------------------------------------
-- slopes and walls
---------------------------------------------------------------------
do
	local function lie(kmh)
		local at = spot()
		look(at + V(0, 30, -80), at)
		wall = wall and at.X + 9 * wall or nil
		local f, l = tile(function(f2) return piece(f2, "ppolea", CFrame.new(at + V(0, ground(at.X, at.Z), 0))).SCO end)
		frames(0.1)
		local c2 = drive(at + V(0, ground(at.X, at.Z), 0), -1.5, kmh)
		frames(5)
		local cf = l.CFrame
		local tip, foot = cf * V(0, 14, 0), cf * V(0, -13, 0)
		gone(c2)
		unload(f, kit)
		return tip, foot, at
	end
	ground = function(_, z) return (z - 1000) * 0.12 end
	local tip, foot = lie(40)
	ok("on a slope it lies along the ground", math.abs(tip.Y - ground(0, tip.Z)) < 1.6 and math.abs(foot.Y - ground(0, foot.Z)) < 1.6, string.format("top %.2f, foot %.2f over it", tip.Y - ground(0, tip.Z), foot.Y - ground(0, foot.Z)))
	ground = function() return 0 end
	wall = 1
	local tip2, _, at = lie(40)
	ok("beside a house it leans on the wall, not through it", tip2.X < at.X + 10.5 and tip2.Y > 8, string.format("top %.1f of 9 studs aside, %.1f up", tip2.X - at.X, tip2.Y))
	wall = nil
end

---------------------------------------------------------------------
-- cost: a dense district (6,000 trees, 400 lamps) and a car at 250 km/h
---------------------------------------------------------------------
do
	local fs = {}
	for i = 0, 5 do
		fs[#fs + 1] = tile(function(f2)
			for k = 0, 999 do put(f2, "OKA_ot1", V(20, 15, 20), CFrame.new(V(100000 + i * 256 + (k % 32) * 8, 7.5, (k // 32) * 8))) end
			for k = 0, 66 do piece(f2, "lamp1", CFrame.new(V(100000 + i * 256 + (k % 8) * 32 + 4, 0, (k // 8) * 32 + 4))) end
		end)
	end
	look(V(100000, 30, -200), V(100000, 0, 100))
	local n0 = realClock()
	frames(1)
	local read = (realClock() - n0) * 1000
	local s = st()
	local c2 = car(true, V(99000, 2, 5000), V(1, 0, 0))
	c2.v = V(198, 0, 0)
	n0 = realClock()
	frames(10)
	ok("6,400 things are known; where none is near a frame costs next to nothing", s.things == 6402 and s.queue == 0, string.format("%.0f ms to read them all over many frames, then %.4f ms a frame (plain Lua, this PC)", read, (realClock() - n0) * 1000 / 600))
	gone(c2)
	for _, f in ipairs(fs) do unload(f, kit) end
end
ok("nothing ever wrote to a car", touched == 0, touched)
ok("no car is remembered, nothing is left", st().things == 0 and st().moving == 0 and st().down == 0)
finish()
