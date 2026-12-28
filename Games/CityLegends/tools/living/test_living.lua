-- test_living.lua: see test_living.py. arg: 1 = folder of converted modules, 2 = roblox.lua, 3 = good | weak | slow | empty
local clock, real = os.clock, {} -- (the real clock, before the frames take it over)
local R = dofile(arg[2])
local HOW = arg[3]
local WEAK = HOW == "weak"
math.randomseed(tonumber(os.getenv("LIVING_SEED")) or 26)
local bad, said = 0, {}
local function check(ok, what)
	if not ok then bad = bad + 1 print("FAIL  " .. HOW .. ": " .. what) end
	return ok
end
-- (a limit is looked at in every frame: say it once)
local function never(broken, what, more)
	if broken and not said[what] then said[what] = true check(false, what .. " at " .. string.format("%.2f s ", R.now - 1000) .. tostring(more or "")) end
end
local warned = {}
warn = function(...) warned[#warned + 1] = table.concat({ ... }, " ") end

---------------------------------------------------------------------
-- CFrame, for real
---------------------------------------------------------------------
local V = Vector3.new
local v3 = getmetatable(V())
v3.Lerp = function(a, b, t) return a + (b - a) * t end
local C = {}
local function frame(p, x, y, z) return setmetatable({ Position = p, XVector = x, YVector = y, ZVector = z, X = p.X, Y = p.Y, Z = p.Z }, C) end
local function turn(c, v) local x, y, z = c.XVector, c.YVector, c.ZVector return V(x.X * v.X + y.X * v.Y + z.X * v.Z, x.Y * v.X + y.Y * v.Y + z.Y * v.Z, x.Z * v.X + y.Z * v.Y + z.Z * v.Z) end
C.__index = function(c, k)
	if k == "RightVector" then return c.XVector elseif k == "UpVector" then return c.YVector elseif k == "LookVector" then return -c.ZVector end
	return C[k]
end
C.__mul = function(a, b)
	if getmetatable(b) == C then return frame(a.Position + turn(a, b.Position), turn(a, b.XVector), turn(a, b.YVector), turn(a, b.ZVector)) end
	return a.Position + turn(a, b)
end
C.__add = function(a, v) return frame(a.Position + v, a.XVector, a.YVector, a.ZVector) end
C.__sub = function(a, v) return a + v * -1 end
function C:PointToObjectSpace(p) local d = p - self.Position return V(d:Dot(self.XVector), d:Dot(self.YVector), d:Dot(self.ZVector)) end
local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
CFrame = { identity = frame(V(), X, Y, Z) }
CFrame.new = function(a, b, c) return frame(type(a) == "table" and a or V(a, b, c), X, Y, Z) end
CFrame.fromAxisAngle = function(k, a)
	k = k.Unit
	local c, s = math.cos(a), math.sin(a)
	local function r(v) return v * c + k:Cross(v) * s + k * (k:Dot(v) * (1 - c)) end
	return frame(V(), r(X), r(Y), r(Z))
end
CFrame.Angles = function(x, y, z) return CFrame.fromAxisAngle(X, x) * CFrame.fromAxisAngle(Y, y) * CFrame.fromAxisAngle(Z, z) end
CFrame.fromMatrix = function(p, x, y, z) return frame(p, x, y, z or x:Cross(y).Unit) end
CFrame.lookAt = function(p, to) local z = (p - to).Unit local x = Y:Cross(z).Unit return frame(p, x, z:Cross(x), z) end
local function sound(c) -- a real rotation, a real place
	local a, b, d = c.XVector, c.YVector, c.ZVector
	return c.X == c.X and math.abs(c.X) < 1e6 and math.abs(a.Magnitude - 1) < 1e-3 and math.abs(b.Magnitude - 1) < 1e-3 and math.abs(a:Dot(b)) < 1e-3 and (a:Cross(b) - d).Magnitude < 1e-3
end

---------------------------------------------------------------------
-- instances: a property that a class does not have is a mistake
---------------------------------------------------------------------
local mt = getmetatable(R.gui)
local BASE = "Anchored CanCollide CanQuery CanTouch CastShadow CFrame Size Color Material Transparency Reflectance Position AssemblyLinearVelocity Name Parent "
local HAS = {
	Part = BASE, MeshPart = BASE .. "TextureID DoubleSided", Attachment = "WorldPosition WorldCFrame Position Name Parent",
	Beam = "Attachment0 Attachment1 CurveSize0 CurveSize1 Width0 Width1 Name Parent",
	Sound = "SoundId Looped Volume SoundGroup PlaybackSpeed TimePosition RollOffMode RollOffMinDistance RollOffMaxDistance Name Parent IsLoaded IsPlaying TimeLength",
	ParticleEmitter = "TimeScale Shape ShapeStyle ShapeInOut Squash Orientation RotSpeed LightEmission Texture Rate EmissionDirection Lifetime Speed SpreadAngle Acceleration Drag Rotation Size Transparency Color LightInfluence Name Parent",
}
for k, v in pairs(HAS) do HAS[k] = {} for w in v:gmatch("%S+") do HAS[k][w] = true end end
local index, newindex = mt.__index, mt.__newindex
local FACTS = dofile(arg[1] .. "/Facts.lua")
local function idOf(s) return tonumber(s.p.SoundId:match("%d+")) end
local function long(s) return (FACTS.heard[idOf(s)] or { 50 })[1] end
mt.__newindex = function(o, k, v)
	local has = HAS[o.p.ClassName]
	if not has then return newindex(o, k, v) end
	if not has[k] then error(o.p.ClassName .. " has no property " .. tostring(k), 2) end
	if k == "Parent" then return newindex(o, k, v) end
	o.p[k] = v
end
mt.__index = function(o, k)
	if o.p.ClassName == "Sound" then
		if k == "IsPlaying" then return o.p.began ~= nil and (o.p.Looped == true or R.now < o.p.began + (long(o) - (o.p.TimePosition or 0)) / (o.p.PlaybackSpeed or 1)) end
		if k == "TimeLength" then return long(o) end
		if k == "IsLoaded" then return true end
	elseif o.p.ClassName == "Attachment" and k == "WorldPosition" and o.p.WorldCFrame then
		return o.p.WorldCFrame.Position
	end
	return index(o, k)
end
local M
for i = 1, 9 do local name, v = debug.getupvalue(index, i) if name == "M" then M = v end end

local isA = M.IsA
function M.IsA(o, c) return c == "BasePart" and (o.p.ClassName == "Part" or o.p.ClassName == "MeshPart") or isA(o, c) end
local loopsMade, playedShots, lastPitch, born = {}, {}, {}, {}
local function holy(p) return p.X > 9000 and p.X < 9500 end
function M.Play(o)
	o.p.began = R.now
	if o.p.Looped then loopsMade[o] = o.p.Volume return end
	local kind, fact = o.p.Name, FACTS.heard[idOf(o)]
	playedShots[#playedShots + 1] = o
	born[kind] = (born[kind] or 0) + 1
	local at = o.Parent.WorldPosition
	never(holy(at), "a sound in a holy place", kind)
	never(o.p.Volume <= 0 or o.p.Volume > 10, "a volume Roblox does not take", kind)
	never(o.p.TimePosition > fact[3], "a cut that starts after the sound is over", kind .. " " .. idOf(o))
	local speed = o.p.PlaybackSpeed
	if idOf(o) == 9114518070 then speed = speed / 0.8 end
	never(speed < 0.92 - 1e-9 or speed > 1.08 + 1e-9, "pitch outside 0.92 to 1.08", kind .. " " .. speed)
	-- (one alarm keeps its pitch: it is one horn)
	never(kind ~= "LivingAlarm" and lastPitch[kind] and math.abs(lastPitch[kind] - speed) < 0.02 - 1e-9, "the same pitch twice", kind)
	lastPitch[kind] = speed
end
function M.Stop(o) o.p.began = nil end
local emitted = {}
function M.Emit(o, n)
	never(n % 1 ~= 0 or n < 1, "half a drop", n)
	local p = o.Parent
	if p.ClassName == "Attachment" then p = p.Parent end
	never(p.CFrame.Position.Y < 0, "drops from a parked part", p.Name)
	never(p.Name ~= "PuddleSplash" and p.Name ~= "ShutterDust" and holy(p.CFrame.Position), "particles in a holy place", p.Name)
	emitted[#emitted + 1] = { t = R.now, n = n }
	born[p.Name] = (born[p.Name] or 0) + 1
end

---------------------------------------------------------------------
-- a street along X that streams in and out: road |z| < 20 at y 10, pavement to 32 at 10.5, then ground at 10.2; a bridge
---------------------------------------------------------------------
local function bridge(x) return x > 6000 and x < 6400 end
local kit, side = Instance.new("Folder"), Instance.new("Folder")
kit.Name, side.Name = "YgnKitNear", "YangonRoadside"
kit.Parent, side.Parent = workspace, workspace
local terrain, map, roads, collide = Instance.new("Terrain"), Instance.new("Folder"), Instance.new("Folder"), Instance.new("Folder")
terrain.Name, map.Name, roads.Name, collide.Name = "Terrain", "Map", "Roads", "Collide"
terrain.Parent, map.Parent, roads.Parent, collide.Parent = workspace, workspace, map, roads
local box = {}
for _, k in ipairs({ "R", "P", "D" }) do box[k] = Instance.new("Part") box[k]:SetAttribute("RoadBox", k) end
local asked = {}
workspace.p.Raycast = function(_, from, way)
	asked[#asked + 1] = { t = R.now, n = 1 }
	never(way.X ~= 0 or way.Z ~= 0, "a ray that is not straight down")
	local z = math.abs(from.Z)
	local y, hit
	if bridge(from.X) then if z > 24 then return nil end y, hit = 30, box.D
	elseif z < 20 then y, hit = 10, box.R elseif z < 32 then y, hit = 10.5, box.P else y, hit = 10.2, terrain end
	if y > from.Y or y < from.Y + way.Y then return nil end
	return { Position = V(from.X, y, from.Z), Instance = hit, Normal = Y }
end
-- houses behind the pavement, 60 studs high, with a gap now and then
local function house(p) return math.abs(p.Z) > 34 and math.abs(p.Z) < 90 and p.Y < 60 and p.X % 500 < 380 end
workspace.p.Spherecast = function(_, from, r, way)
	asked[#asked + 1] = { t = R.now, n = 1 }
	for i = 0, 160 do
		local p = from + way * (i / 160)
		for dx = -r, r, r do if house(p + V(dx, -r, p.Z > 0 and r or -r)) then return { Position = p } end end
	end
end
workspace.p.GetPartBoundsInRadius = function(_, p, r) for dx = -r, r, r do if house(p + V(dx, -r, p.Z > 0 and r or -r)) then return { box.P } end end return {} end

local plants, plantMoves = {}, {}
local trees, beams, broken, moved, moves = {}, {}, 0, 0, 0
local mine = {} -- our parts -> true
local ours
workspace.p.BulkMoveTo = function(_, parts, cfs)
	moves = moves + 1
	never(moves > 1, "more than one BulkMoveTo in a frame")
	never(#parts ~= #cfs, "parts and places do not match")
	local twice = {}
	for i, q in ipairs(parts) do
		never(twice[q], "a part moved twice in one frame", q.Name)
		twice[q] = true
		never(not sound(cfs[i]), "a broken CFrame", q.Name)
		local t, pl = trees[q], plants[q]
		if pl then
			never(cfs[i].YVector:Dot(Y) < math.cos(math.rad(11)), "a plant that leans too far")
			never((cfs[i] * pl.foot - pl.at).Magnitude > 0.01, "a plant that leaves its foot")
			plantMoves[R.now] = (plantMoves[R.now] or 0) + 1
			never(plantMoves[R.now] > (WEAK and 8 or 24), -- (those that swing, and those put back in the same frame)
				 "too many plants at once", plantMoves[R.now])
		elseif t then
			never(cfs[i].YVector:Dot(Y) < math.cos(math.rad(1)) and t.up, "a tree that leans more than a degree")
			never((cfs[i] * t.foot - t.at).Magnitude > 0.01, "a tree that leaves its foot")
		else
			never(not q:IsDescendantOf(ours), "somebody else's part moved", q.Name)
		end
		q.p.CFrame = cfs[i]
	end
	moved = moved + #parts
end
local function piece(name, cf, size)
	local q = Instance.new("MeshPart")
	q.Name, q.CFrame, q.Size = name, cf, size
	return q
end
local tiles, seed = {}, 0
local PIDS = {}
local function pid() if #PIDS == 0 then for k in pairs(require("LivingRattle").DOORS) do PIDS[#PIDS + 1] = k end table.sort(PIDS) end seed = seed + 1 return PIDS[seed % #PIDS + 1] end
local function buildTile(i, j)
	local main, fine, old = Instance.new("Folder"), Instance.new("Folder"), Instance.new("Folder")
	main.Name, fine.Name, old.Name = i .. "_" .. j, "F" .. i .. "_" .. j, "S" .. i .. "_" .. j
	local s = j == 0 and 1 or -1 -- (the street runs along the line between row -1 and row 0)
	if j == 0 or j == -1 then
		for k = 0, 6 do
			local x = i * 256 + 18 + k * 36
			if not bridge(x) then
				-- (half of the trees come lying on their side, as meshes do)
				local up = k % 2 == 0
				local size = up and V(12, 20, 12) or V(12, 12, 20)
				local at = V(x, 10.5, s * 24)
				local cf = CFrame.new(at + V(0, 10, 0)) * CFrame.Angles(0, k, 0) * (up and CFrame.identity or CFrame.Angles(-math.pi / 2, 0, 0))
				local q = piece(k % 3 == 0 and "OKA_op1" or "OKA_ot1v" .. (k % 4 + 2), cf, size)
				q.Parent = main
				trees[q] = { cf = cf, up = up, at = at, foot = cf:PointToObjectSpace(at) }
			end
		end
		for k = 0, 11 do
			local x = i * 256 + 10 + k * 20
			local named = k % 3 == 0 and "KGR_p" .. pid() or "KGR_p00000000"
			-- (a wall piece: X along the wall, Z out to the street)
			local corner = CFrame.fromMatrix(V(x, 10.5, s * 34), V(-s, 0, 0), Y, V(0, 0, -s))
			local size, middle = V(20, 12, 0.4), V(10, 6, 0.1)
			local q = piece(named, corner * CFrame.new(middle), size)
			q:SetAttribute("C", middle)
			q:SetAttribute("S", size)
			q.Parent = fine
		end
	end
	for _, f in ipairs({ main, fine, old }) do f.Parent = kit end
	return { main, fine, old, ready = R.now + 0.7 }
end
local function buildChunk(k, l)
	local m = Instance.new("Model")
	m.Name = "Roadside"
	m:SetAttribute("Chunk", k .. "," .. l)
	for n = 0, 3 do
		local x, z = k * 192 + n * 48, l == 0 and 26 or -26
		if not bridge(x) then
			local shaft = Instance.new("Part")
			shaft.Name, shaft.CFrame, shaft.Parent = "Shaft", CFrame.new(x, 24, z), m
			local a0, a1, beam = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
			a0.WorldCFrame = CFrame.fromMatrix(V(x, 36, z), V(1, -0.1, 0).Unit, V(0.1, 1, 0).Unit)
			a1.WorldCFrame = CFrame.fromMatrix(V(x + 48, 36, z), V(1, 0.1, 0).Unit, V(-0.1, 1, 0).Unit)
			beam.Attachment0, beam.Attachment1, beam.CurveSize0, beam.CurveSize1, beam.Width0 = a0, a1, 16, 16, 0.1
			for _, o in ipairs({ a0, a1, beam }) do o.Parent = shaft end
			beams[beam] = true
		end
	end
	m.Parent = side
	return { m, ready = 0 }
end
-- the planted middle strip: pieces of 8 studs in chunks of 160, a plant of two meshes on each
local medians = Instance.new("Folder")
medians.Name, medians.Parent = "YangonMedians", workspace
local function buildMedian(k)
	local m = Instance.new("Model")
	m.Name = "Median_" .. k .. ",0"
	for n = 0, 19 do
		local x = k * 160 + 4 + n * 8
		if not bridge(x) then
			local pc, shrub = Instance.new("Model"), Instance.new("Model")
			pc.Name, shrub.Name = "Piece", n % 3 == 0 and "Low" or "Shrub"
			local at = V(x, 10.5, 0)
			for h = 0, 1 do
				local cf = CFrame.new(at + V(0, 0.5 + h, 0)) * CFrame.Angles(0, n, 0)
				local q = piece("Leaves", cf, V(2, 1, 2))
				q.Parent = shrub
				plants[q] = { cf = cf, at = at, foot = cf:PointToObjectSpace(at) }
			end
			shrub.p.GetPivot = function() return CFrame.new(at) end
			shrub.p.GetBoundingBox = function() return CFrame.new(at + V(0, 1, 0)), V(2, 2, 2) end
			shrub.Parent, pc.Parent = pc, m
		end
	end
	m.Parent = medians
	return { m, ready = 0 }
end
-- parked cars at the kerb, every 40 studs
local life, parked = Instance.new("Folder"), Instance.new("Folder")
life.Name, parked.Name = "YangonStreetLife", "ParkedCars"
life.Parent, parked.Parent = workspace, life
local function buildParked(k)
	local list = { ready = 0 }
	for n = 0, 3 do
		local m, root = Instance.new("Model"), Instance.new("Part")
		root.CFrame, root.Size, root.Parent = CFrame.new(k * 160 + n * 40, 12.5, -18) * CFrame.Angles(0, math.pi / 2, 0), V(5.5, 4, 14), m
		root.p.Position = root.CFrame.Position
		m.p.PrimaryPart = root
		m:SetAttribute("Width", 5.5)
		m:SetAttribute("Length", 14)
		m.Parent = parked
		list[#list + 1] = m
	end
	return list
end
local lamps = {}
for x = -4000, 60000, 60 do
	local s = (x // 60) % 2 == 0 and 1 or -1
	local head, at, light = Instance.new("Part"), Instance.new("Attachment"), Instance.new("PointLight")
	-- (every third head looks the wrong way round: the kerb must be found all the same)
	head.CFrame = CFrame.lookAt(V(x, 36, s * 14), V(x, 36, s * 14 + ((x // 60) % 3 == 0 and 1 or -1) * 10))
	at.Parent, light.Parent = head, at
	lamps[#lamps + 1] = { at = V(x, 36, s * 14), u = X, side = x % 1200 == 0, light = light }
end
local function stream(x)
	local want = {}
	for i = x // 256 - 1, x // 256 + 2 do for j = -1, 0 do want["t" .. i .. "_" .. j] = { buildTile, i, j } end end
	for k = x // 192 - 1, x // 192 + 2 do for l = -1, 0 do want["c" .. k .. "_" .. l] = { buildChunk, k, l } end end
	for k = x // 160 - 1, x // 160 + 2 do want["m" .. k] = { buildMedian, k } want["p" .. k] = { buildParked, k } end
	for key, w in pairs(want) do if not tiles[key] then tiles[key] = w[1](math.floor(w[2]), w[3]) end end
	for key, t in pairs(tiles) do
		if not want[key] then
			for _, f in ipairs({ table.unpack(t) }) do
				for _, q in ipairs(f:GetDescendants()) do trees[q], beams[q], plants[q] = nil, nil, nil end
				f:Destroy()
			end
			tiles[key] = nil
		elseif t.ready and R.now >= t.ready then
			for _, f in ipairs({ table.unpack(t) }) do f:SetAttribute("Built", true) end
			t.ready = nil
		end
	end
end

---------------------------------------------------------------------
-- the other modules, as the items read them
---------------------------------------------------------------------
local function group(name) local g = Instance.new("SoundGroup") g.p.Name = name return g end
local garage = false
local hour, raining = 15, false
local Driving = { wet = 0 }
local car, you
function Driving.getRoot() return car end
local Traffic = { cars = {} }
function Traffic.playerCars() return car and { { pos = car.Position, fwd = X, speed = car.AssemblyLinearVelocity.Magnitude, halfLen = 7, width = 6 } } or {} end
for i = 1, 6 do Traffic.cars[i] = { pos = V(i * 90, 11, i % 2 == 0 and 8 or -8), fwd = i % 2 == 0 and X or -X, speed = 40 + i * 6, halfLen = 7, width = 6 } end
local loaded = {
	LowEnd = { on = WEAK }, Config = { spsToMph = 0.783, mapRoot = function() return map end }, HolyPlaces = { at = holy },
	Audio = { bed = group("Bed"), key = group("Key"), feedback = group("Feedback") }, DayCycle = { hour = function() return hour % 24 end },
	Driving = Driving, Traffic = Traffic, UI = { isGarageOpen = function() return garage end }, Weather = { isRaining = function() return raining end },
	LampPools = { each = function(p, r, f) for i = math.max(1, (p.X - r + 4000) // 60), math.min(#lamps, (p.X + r + 4000) // 60 + 2) do f(lamps[math.floor(i)]) end end },
}
function require(name)
	if loaded[name] ~= nil then return loaded[name] end
	local f = assert(io.open(arg[1] .. "/" .. name .. ".lua"), "no module " .. tostring(name))
	local text = f:read("a")
	f:close()
	loaded[name] = assert(load(text, "@" .. name))()
	return loaded[name]
end
Content = { fromUri = function(u) return { uri = u } end, fromObject = function(o) return { o = o } end }
local em = { faces = 0 }
R.services.AssetService = {
	CreateMeshPartAsync = function(_, c) task.wait(0.2) assert(c.uri or c.data) return Instance.new("MeshPart") end,
	CreateEditableMesh = function()
		local n = 0
		local function id() n = n + 1 return n end
		return { AddNormal = id, AddVertex = id, AddTriangle = function(_, a, b, c) assert(a and b and c) em.faces = em.faces + 1 return id() end, SetFaceNormals = function() end, Destroy = function() em.gone = true end }
	end,
	CreateDataModelContentAsync = function(_, c) assert(c.o) return Enum.CreateContentResult.Success, { data = true } end,
}
R.services.ContentProvider = { PreloadAsync = function() end }
R.services.RunService.IsStudio = function() return true end
workspace.p._loose = true
workspace.p.GlobalWind = V(1, 0, 0)
R.cam.p.CFrame = CFrame.identity

---------------------------------------------------------------------
-- frames
---------------------------------------------------------------------
-- os.clock moves with the frames; "slow": every look at the clock costs time, as on a phone that can't keep up
local COST, spent = HOW == "slow" and 0.0001 or 0, 0
os.clock = function() spent = spent + COST return R.now + spent end
local LIMIT = WEAK and { parts = 20, loops = 2, shots = 2, drops = 20, rays = 8, birds = 4, leaves = 10, puddles = 4, ms = 2.5 }
	or { parts = 60, loops = 3, shots = 4, drops = 50, rays = 20, birds = 8, leaves = 24, puddles = 8, ms = 6 }
local rendered, heart = R.services.RunService.RenderStepped, R.services.RunService.Heartbeat
local queued
for i = 1, 20 do local name, v = debug.getupvalue(R.run, i) if name == "queue" then queued = v end end
local most = { parts = 0, rays = 0, drops = 0, loops = 0, shots = 0, ms = 0 }
local eye = V()
local loopWas = {}
local quiet = 0 -- until then a menu may still fade the loops
local LivingMap
local frames = 0
local function shown(q) return q.CFrame.Position.Y > 0 end
local function within(list, value)
	while list[1] and list[1].t <= R.now - 1 + 1e-6 do table.remove(list, 1) end
	local n = 0
	for _, e in ipairs(list) do n = n + (value and e.n or 1) end
	return n
end
local DT = 1 / 60
local function step()
	frames = frames + 1
	R.now, spent, moves, moved = R.now + DT, 0, 0, 0
	for i = #queued, 1, -1 do
		local q = queued[i]
		if q and q.at <= R.now then table.remove(queued, i) assert(coroutine.resume(q.co, table.unpack(q.a, 1, q.a.n))) end
	end
	rendered:Fire(DT)
	heart:Fire(DT)
	-- the limits
	most.parts = math.max(most.parts, moved)
	never(moved > LIMIT.parts, "more parts moved than allowed", moved)
	local n = within(asked)
	most.rays = math.max(most.rays, n)
	never(n > LIMIT.rays, "more rays than allowed", n)
	n = within(emitted, true)
	most.drops = math.max(most.drops, n)
	never(n > LIMIT.drops, "more drops than allowed", n)
	n = 0
	for s in pairs(loopsMade) do
		local v = s.Volume
		never(math.abs(v - (loopWas[s] or 0)) > (s.p.Name == "Crickets" and v < (loopWas[s] or 0) and 0.45 or 0.05) * 0.26 + 1e-9 and v > 0, "a loop that jumps", v - (loopWas[s] or 0))
		loopWas[s] = v
		if s.IsPlaying then n = n + 1 end
	end
	most.loops = math.max(most.loops, n)
	never(n > LIMIT.loops, "more loops than allowed", n)
	n = 0
	local once = {} -- (stopped and played again in one frame: it is in the list twice)
	for i = #playedShots, 1, -1 do if playedShots[i].IsPlaying and not once[playedShots[i]] then n = n + 1 once[playedShots[i]] = true else table.remove(playedShots, i) end end
	most.shots = math.max(most.shots, n)
	never(n > LIMIT.shots, "more one-shots than allowed", n)
	-- in nobody's way
	if ours then
		local count = {}
		for _, q in ipairs(ours.p._kids) do
			if shown(q) then
				local p, name = q.CFrame.Position, q.Name
				count[name] = (count[name] or 0) + 1
				if name == "Crow" then
					never((p - eye).Magnitude < 3, "a bird in the camera")
					never(math.abs(p.Z) < 18 and p.Y < 18, "a bird over the lanes, low", tostring(p.Y))
					never(house(p), "a bird inside a house", string.format("%.0f %.0f %.0f", p.X, p.Y, p.Z))
				elseif name == "Leaf" then
					never(math.abs(p.Z) < 18.4 or math.abs(p.Z) > 23, "a leaf outside its strip", p.Z)
					never(p.Y < 10 or p.Y > 14, "a leaf in the ground or in the sky", p.Y)
					never(holy(p), "a leaf in a holy place")
				elseif name == "Puddle" then
					never(math.abs(p.Z) > 20 or math.abs(p.Y - 10.12) > 0.01, "a puddle that is not on the road", p.Y)
				end
			end
		end
		never((count.Crow or 0) > LIMIT.birds or (count.CrowWing or 0) > 2 * LIMIT.birds, "too many birds", count.Crow)
		never((count.Leaf or 0) > LIMIT.leaves, "too many leaves", count.Leaf)
		never((count.Puddle or 0) > LIMIT.puddles, "too many puddles", count.Puddle)
		if garage and R.now > quiet then
			for name, k in pairs(count) do never(true, "something still shows behind a menu", name .. " " .. k) end
			for s in pairs(loopsMade) do never(R.now > quiet + 6 and s.IsPlaying, "a loop behind a menu") end
		end
	end
end
local function run(seconds, each)
	for _ = 1, math.floor(seconds * 60 + 0.5) do
		if each then each() end
		step()
	end
end

-- you: at x, going at v
local x, v = -2000, 0
local function newCar()
	local model = Instance.new("Model")
	model:SetAttribute("Width", 6)
	model:SetAttribute("Length", 14)
	car = Instance.new("Part")
	car.Name, car.Size, car.Parent = "Root", V(6, 2, 14), model
end
local function newBody()
	local c = Instance.new("Model")
	you = Instance.new("Part")
	you.Name, you.CFrame, you.AssemblyLinearVelocity, you.Parent = "HumanoidRootPart", CFrame.new(x, 13, 0), V(), c
	R.player.p.Character = c
end
local z = 0
local function place()
	x = x + v * DT
	local cf = CFrame.lookAt(V(x, car and 11.5 or 13.4, z), V(x + 1, car and 11.5 or 13.4, z))
	local root = car or you
	root.CFrame, root.AssemblyLinearVelocity = cf, V(v, 0, 0)
	root.p.Position = cf.Position
	eye = cf.Position + V(-18, 7, 0)
	R.cam.p.CFrame = CFrame.lookAt(eye, cf.Position + V(0, 3, 0))
	for i, c in ipairs(Traffic.cars) do
		c.pos = c.pos + c.fwd * (c.speed * DT)
		if math.abs(c.pos.X - x) > 400 then c.pos = V(x + (c.fwd.X > 0 and -300 or 350), 11, c.pos.Z) end
	end
	if frames % 10 == 0 then stream(x) end
	hour = hour + 14 / 24 * 24 / (300 * 60) -- (15:00 to 05:00 in five minutes)
	Driving.wet = math.clamp(Driving.wet + (raining and DT / 20 or -DT / 60), 0, 1)
end
local function drive(speed)
	return function()
		v = v + math.clamp(speed - v, -60 * DT, 40 * DT)
		z = 14 + 3 * math.sin(x / 90) -- (the kerb lane, now and then through its puddles)
		if v > 70 and frames % 400 == 0 then workspace:SetAttribute("LoudAt", R.now) end
		place()
	end
end

---------------------------------------------------------------------
-- five minutes
---------------------------------------------------------------------
newBody()
newCar()
place()
stream(x)
for f in pairs(tiles) do tiles[f].ready = 0 end
stream(x)
LivingMap = require(HOW == "empty" and "LivingMap" or "LivingMapFull")
for _, name in ipairs({ "LivingCrows", "LivingLeaves", "LivingWind", "LivingPuddles", "LivingNight", "LivingRattle", "LivingWake", "LivingMoths", "LivingAlarm", "LivingDrops" }) do
	local it = require(name)
	local own = it.step
	it.step = function(...) local t = clock() own(...) real[it.id] = (real[it.id] or 0) + clock() - t end
end
LivingMap.start(function() return 1 end)
ours = workspace:FindFirstChild("LivingMap")
local seen = {}
local function look()
	local s = LivingMap.stats()
	most.ms = math.max(most.ms, s.msWorst)
	never(s.msWorst > LIMIT.ms + 1e-6, "more time than allowed", s.msWorst)
	for id, it in pairs(s.items) do if type(it) == "table" then for k, n in pairs(it) do n = tonumber(n) if n then seen[k] = math.max(seen[k] or 0, n) end end end end
	seen.held = math.max(seen.held or 0, s.held)
end
local function part(seconds, each) run(seconds, each) look() end
local function menu(seconds, speed)
	garage, quiet = true, R.now + 0.6
	part(seconds, drive(speed))
	garage = false
end
part(3, drive(0))
part(27, drive(60))
part(20, drive(110))
menu(5, 0)
part(20, drive(90))
-- on foot, along the pavement, while the leaves are dry
car, v, z = nil, 0, 22
local function walk(speed) return function() v = speed z = 22 place() end end
part(10, walk(0))
part(10, walk(16))
part(20, walk(25))
-- a flock sits down ahead of you: run past it (26 Dec: that stopped the crows for good)
local function flock()
	local at, n = V(), 0
	for _, q in ipairs(ours.p._kids) do if q.Name == "Crow" and shown(q) then at, n = at + q.CFrame.Position, n + 1 end end
	return n > 0 and at / n or nil, n
end
if HOW ~= "empty" then
	local seat
	for _ = 1, 90 do
		part(1, walk(0))
		seat = flock()
		if seat and LivingMap.stats().items.crows.flock == "sit" and seat.Y < 14 then break end
		seat = nil
	end
	if check(seat, "on foot no flock sat down on a kerb in 90 s") then
		local before = LivingMap.stats().items.crows.flights
		check(math.abs(seat.X - x) > 40, "a flock sat down beside you")
		part(math.abs(seat.X - x) / 25 + 1.5, walk(seat.X > x and 25 or -25))
		local crows = LivingMap.stats().items.crows
		check(type(crows) == "table" and crows.flights == before + 1, "you ran past a sitting flock and it stayed")
	end
end
-- on the roof of a parked car: its alarm, once
do
	local rung = LivingMap.stats().items.alarm.alarms
	x = (x // 160) * 160 + 40
	stream(x)
	part(9, function() v = 0 z = -18 place() you.CFrame = CFrame.new(x, 17.5, -18) you.p.Position = you.CFrame.Position end)
	check(LivingMap.stats().items.alarm.alarms == rung + 1, "you stood on a parked car and its alarm did not go off once")
	z = 22
end
newCar()
raining = true
part(30, drive(70))
newBody() -- (you came back to life in the middle of it)
part(15, drive(50))
newCar()
part(15, drive(55))
raining = false
plantMoves = {}
part(10, drive(130))
car = nil -- (on foot through the wet)
part(20, walk(25))
part(12, walk(0)) -- (stand still in the wet night: crickets, moths)
part(3, walk(16))
part(10, walk(0))
x = 8700 -- (a jump to another part of the town)
stream(x)
part(5, walk(16))
newCar()
part(25, drive(80)) -- (through a holy place)
part(20, drive(100))
menu(8, 0)
part(27, drive(140))
part(20, drive(45))
look()
local minutes = (R.now - 1000) / 60
local text = LivingMap.text()

-- off: everything back, and no work at all
local function atRest(when)
	local n = 0
	for _, q in ipairs(ours.p._kids) do if shown(q) then n = n + 1 end end
	check(n == 0, when .. ": " .. n .. " of our parts are not parked")
	n = 0
	for q, t in pairs(trees) do
		local c = q.CFrame
		if (c.Position - t.cf.Position).Magnitude > 1e-9 or (c.XVector - t.cf.XVector).Magnitude > 1e-9 or (c.YVector - t.cf.YVector).Magnitude > 1e-9 then n = n + 1 end
	end
	check(n == 0, when .. ": " .. n .. " trees are not exactly back")
	n = 0
	for q, t in pairs(plants) do local c = q.CFrame if (c.Position - t.cf.Position).Magnitude > 1e-9 or (c.YVector - t.cf.YVector).Magnitude > 1e-9 then n = n + 1 end end
	check(n == 0, when .. ": " .. n .. " plants are not exactly back")
	for b in pairs(beams) do if b.CurveSize0 ~= 16 or b.CurveSize1 ~= 16 then n = n + 1 end end
	check(n == 0, when .. ": " .. n .. " wires are not exactly back")
	check((workspace.GlobalWind - V(1, 0, 0)).Magnitude < 1e-9, when .. ": GlobalWind is not back")
end
workspace:SetAttribute("LivingOff", true)
atRest("LivingOff")
for s in pairs(loopsMade) do check(not s.IsPlaying, "LivingOff: a loop still plays") end
for _, s in ipairs(playedShots) do check(not s.IsPlaying, "LivingOff: a one-shot still plays") end
local looks, get = 0, Driving.getRoot
Driving.getRoot = function() looks = looks + 1 return get() end
local wasMoves = 0
moves = 0
workspace:SetAttribute("LivingStats", "old")
run(5, function() drive(90)() wasMoves = wasMoves + moves end)
check(looks == 0 and wasMoves == 0 and workspace:GetAttribute("LivingStats") == "old", "LivingOff: there is still work: " .. looks .. " looks, " .. wasMoves .. " moves")
check(LivingMap.stats().on == false, "LivingOff: stats say on")

-- only one item, then all again, then off for good
workspace:SetAttribute("LivingOnly", "wind")
workspace:SetAttribute("LivingOff", nil)
run(15, drive(60))
local only = LivingMap.stats()
check(looks > 0, "LivingOff = nil: it does not start again")
check((only.ms.crows or 0) == 0 and (only.ms.leaves or 0) == 0 and only.ms.wind ~= nil, "LivingOnly: others run too")
check(only.items.wind.trees > 0, "LivingOnly = wind: no tree moves")
workspace:SetAttribute("LivingOnly", nil)
run(20, drive(80))
local after = LivingMap.stats()
check(after.ms.puddles ~= nil and after.ms.nightsound ~= nil, "LivingOnly = nil: the others do not come back")
workspace:SetAttribute("LivingOff", true)
atRest("off again")

-- did it all happen?
for _, w in ipairs(warned) do check(false, "a warning: " .. w) end
check(em.faces == 16 and em.gone, "the puddle's pane")
local function happened(n, what) check((n or 0) > 0, "it never happened in five minutes: " .. what) end
happened(seen.trees, "trees in the wind")
happened(seen.city, "the city loops")
happened(seen.crickets, "crickets")
happened(seen.hushes, "crickets that stop when you walk")
happened(seen.bows, "a median plant that bows")
check(seen.swinging <= (WEAK and 4 or 12), "more plants swing than allowed: " .. seen.swinging)
check(seen.alarms <= 5, "too many car alarms: " .. seen.alarms)
happened(born.LivingSwish, "the sound of the plants")
happened(born.Moths, "moths at a lamp")
happened(seen.scares, "moths that fly off")
happened(seen.alarms, "a car alarm")
happened(born.LivingAlarm, "the sound of the alarm")
happened(born.AlarmGlow, "blinking corners")
happened(seen.showers, "a wet tree")
happened(born.LivingShower, "the sound of a wet tree")
happened(seen.splashes, "a splash")
happened(seen.rattles, "a shutter")
happened(born.LivingWater, "the sound of a splash")
happened(born.LivingRattle, "the sound of a shutter")
if not WEAK then happened(born.LivingGust, "a gust in a tree") happened(seen.wires, "wires in the wind") end
if HOW == "empty" then
	check(LivingMap.stats().items.crows == "off" and LivingMap.stats().items.leaves == "off", "no mesh id, but the birds or leaves are on")
	check(#ours.p._kids == 14, "no mesh id, but there are parts of them: " .. #ours.p._kids)
else
	happened(seen.flights, "birds going up")
	happened(seen.hops, "a leaf that hops")
	happened(born.LivingWings, "the sound of wings")
	if not WEAK then happened(born.LivingLeaves, "leaves under your feet") end
	local SIZE = {}
	for _, q in ipairs(ours.p._kids) do if q.Name == "Crow" then SIZE.crowBody = q.Size elseif q.Name == "Leaf" then SIZE.leaf = q.Size end end
	for k, s in pairs(FACTS.size) do
		if SIZE[k] then check((SIZE[k] - V(s[1], s[2], s[3])).Magnitude < 0.005, k .. " has another size than its file: " .. s[1] .. " " .. s[2] .. " " .. s[3]) end
	end
end
if HOW == "slow" then check(seen.held > 0, "slow, but nothing was held back") end
-- what it cost on this PC, by the real clock (plain Lua with tables for vectors: Roblox is faster, so an upper bound)
local costs = {}
for _, id in ipairs({ "nightsound", "crows", "leaves", "wind", "puddles", "loudwake", "wake", "moths", "alarm", "drops" }) do if real[id] then costs[#costs + 1] = string.format("%s %.2f", id, real[id] * 1000 / (frames * DT)) end end
print("      ms of Lua per second played, this PC: " .. table.concat(costs, ", ") .. string.format(" | %d bows, %d moth scares, %d alarms, %d showers, %d hushes", seen.bows or 0, seen.scares or 0, seen.alarms or 0, seen.showers or 0, seen.hushes or 0))
print(string.format("%s %s: %.1f minutes, %d frames | most: %d parts a frame, %d loops, %d one-shots, %d drops/s, %d rays/s, %.2f ms/s (fake clock) | %d flocks up, %d hops, %d splashes, %d rattles, held back %d/s | %s",
	bad == 0 and "PASS " or "FAIL ", HOW, minutes, frames, most.parts, most.loops, most.shots, most.drops, most.rays, most.ms,
	seen.flights or 0, seen.hops or 0, seen.splashes or 0, seen.rattles or 0, seen.held, "all parked, LivingOff = no work"))
if HOW == "good" then print("      " .. text) end
os.exit(bad == 0 and 0 or 1)
