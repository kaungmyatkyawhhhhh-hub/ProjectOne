--[[
	LivingMap (client, 26 Dec 2026): the small things that make the street answer you. Owner: "Research how the best Roblox
	games make their maps feel alive ... apply those same techniques to my games without hurting the performance."
	Study: City Legends/2026-12-26 Living map - study and build list.md, numbers: build/swarm27/alive.json.

	One loop for everything; one file per item, each { id, start(L), step(L, dt), reset(L), stats() }:
	  crows = LivingCrows, leaves = LivingLeaves, wind = LivingWind, puddles = LivingPuddles, nightsound = LivingNight,
	  loudwake = LivingRattle; second round (28 Dec, City Legends/2026-12-28 Living map - second round.md): wake = LivingWake,
	  moths = LivingMoths, alarm = LivingAlarm, drops = LivingDrops
	Items never open a loop, cast a ray, move a part or play a sound themselves: they ask L (below), and L keeps the limits:
	  * L.move (one BulkMoveTo a frame for all), L.put (must arrive: parking, lying down; waits for room), L.ray, L.emit,
	    L.shot, L.loop. Over a limit = it does not happen.
	  * time: CAP.ms a second. Whoever runs ahead of it waits a frame or more, so it slows down evenly and never goes over.
	What stands near you is read once per map tile (24 pieces a frame), never by a search through the map.
	Nothing runs while a menu covers the screen; respawn, another car or a jump across the map parks everything.

	Studio only, workspace attributes: LivingOff = true (all off, no work at all), LivingOnly = "crows" (only that item).
	LivingStats is written there once a second: workspace:GetAttribute("LivingStats"). Test: tools/living/test_living.py
]]

local AssetService = game:GetService("AssetService")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local HolyPlaces = require(Shared:WaitForChild("HolyPlaces"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local DayCycle = require(script.Parent:WaitForChild("DayCycle"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local Frame = require(script.Parent:WaitForChild("Frame"))
local LampPools = require(script.Parent:WaitForChild("LampPools"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay"))
local Traffic = require(script.Parent:WaitForChild("Traffic"))
local UI = require(script.Parent:WaitForChild("UI"))
local Weather = require(script.Parent:WaitForChild("Weather"))

-- mesh ids (tools/living/make_birds.py makes the files). "" = what needs it stays off, nothing stands in for it
local MESH = {
	crowBody = "rbxassetid://106026577763200",
	crowWing = "rbxassetid://137781829003250",
	leaf = "rbxassetid://106744748433461",
}
-- the files' sizes in studs; their colours are baked into the corners, so the part stays white
local SIZE = { crowBody = Vector3.new(0.228, 0.476, 1.2), crowWing = Vector3.new(1.128, 0.063, 0.489), leaf = Vector3.new(0.294, 0.087, 0.7) }

-- one-shots: real recordings (Pro Sound Effects), cut and levelled by measurement (tools/sound/measured.json), not by ear.
-- SoundBank's event "Living<name>" plays instead when it is there. A take = { id, volume, from, len } in seconds of the file
-- (piece = anywhere in it); speed = its normal pitch, x 0.92 to 1.08 each time; near = full volume, ear = not heard past this
local SOUNDS = {
	Wings = { near = 20, ear = 220, takes = { { id = 9112908055, volume = 0.5, from = 0.5, len = 2 }, { id = 9117341635, volume = 2, from = 1.2, len = 2 } } },
	Caw = { near = 25, ear = 240, takes = { { id = 9118065622, volume = 0.6, from = 0.15 }, { id = 9118066003, volume = 0.3, from = 0.05 }, { id = 9118066963, volume = 0.3, from = 0.15 } } },
	Rattle = { near = 20, ear = 140, takes = { { id = 9125434858, volume = 0.45, from = 0, len = 0.75 }, { id = 9113754340, volume = 0.45, from = 0.2, len = 0.7 },
		{ id = 9113754340, volume = 0.45, from = 4, len = 1.2 }, { id = 9112889536, volume = 0.35, len = 1.3, piece = true } } },
	Leaves = { near = 10, ear = 60, takes = { { id = 9114576507, volume = 0.25, from = 0.2, len = 1.6 }, { id = 9114576499, volume = 0.25, from = 0.35, len = 1.6 } } },
	Water = { near = 15, ear = 120, takes = { { id = 9120392288, volume = 0.6, from = 4, len = 2 }, { id = 9120392589, volume = 0.4, from = 5.5, len = 1.3 }, { id = 9120392725, volume = 0.4, from = 5, len = 2.2 } } },
	WetStep = { near = 10, ear = 50, takes = { { id = 9117941991, volume = 0.4, from = 0, len = 0.5 } } },
	Gust = { near = 40, ear = 180, takes = { { id = 9114518779, volume = 4, from = 4, len = 4.5 }, { id = 9114518070, volume = 0.12, from = 0.34, len = 1.5, speed = 0.8 } } },
	-- (28 Dec) a car's wind in the median plants; water shaken out of a tree (rain on canvas: drops on something soft);
	-- a parked car's alarm: always the same horn, its pitch comes with the call
	Swish = { near = 14, ear = 90, takes = { { id = 9114518077, volume = 0.8, from = 0.05, len = 1.2 }, { id = 9114518245, volume = 0.14, from = 0.14, len = 1.4 } } },
	Shower = { near = 14, ear = 80, takes = { { id = 9112853981, volume = 4, len = 1.3, piece = true }, { id = 9112853972, volume = 4.2, len = 1.3, piece = true } } },
	Alarm = { near = 14, ear = 200, fade = 0.04, takes = { { id = 9113019386, volume = 1.3, from = 0.146, len = 0.2 } } },
}

-- the limits for all items together (alive.json: budget_all_items_together, budget_low_end)
local CAP = { ms = 6, parts = 60, loops = 3, shots = 4, drops = 50, rays = 20, scan = 24 }
local CAP_LOW = { ms = 2.5, parts = 20, loops = 2, shots = 2, drops = 20, rays = 8, scan = 12 }

local NEAR = 125 -- studs: trees, wires and shutters are known this far
local TILE = 256 -- YangonKitStream's tiles
local CHUNK = 192 -- YangonRoadside's
local MEDIAN = 160 -- YangonMedians'
local PIECE = 6 -- a median piece costs as much reading as so many others
local JUMP = 150 -- studs in one step: a teleport
local FADE = 0.05 -- a loop's volume moves this much a second at most
local WET_UP, WET_DOWN = 60, 480 -- s: puddles full after a minute of rain, gone 8 minutes later
local GUST_RISE, GUST_LASTS, GUST_RUN = 1.4, 5, 45 -- s up, s in all, studs/s down the street
local PARK = CFrame.new(0, -60, 0) -- the map starts thousands of studs from here

local LivingMap = {}

local ITEMS = {
	require(script.Parent:WaitForChild("LivingCrows")),
	require(script.Parent:WaitForChild("LivingLeaves")),
	require(script.Parent:WaitForChild("LivingWind")),
	require(script.Parent:WaitForChild("LivingPuddles")),
	require(script.Parent:WaitForChild("LivingNight")),
	require(script.Parent:WaitForChild("LivingRattle")),
	require(script.Parent:WaitForChild("LivingWake")),
	require(script.Parent:WaitForChild("LivingMoths")),
	require(script.Parent:WaitForChild("LivingAlarm")),
	require(script.Parent:WaitForChild("LivingDrops")),
}
local DOORS = require(script.Parent:WaitForChild("LivingRattle")).DOORS

---------------------------------------------------------------------
-- L: what the items read and ask for
---------------------------------------------------------------------
local L = {
	PARK = PARK,
	SIZE = SIZE,
	now = 0,
	low = false,
	covered = true, -- a menu is over the screen
	cam = CFrame.identity,
	eye = Vector3.zero, -- the camera's place
	look = Vector3.zAxis, -- where it looks, flat
	pos = Vector3.zero, -- you: your car, or your character
	vel = Vector3.zero, -- flat
	speed = 0, -- studs/s (Config.spsToMph)
	dir = Vector3.zAxis, -- the way you go; standing still: the way you look
	driving = false,
	root = nil :: BasePart?, -- your car's root
	running = false, -- on foot and fast
	hour = 12,
	rain = 0, -- how wet the road is, 0..1
	raining = false, -- it rains now
	wet = 0, -- the puddles: slower than the road, 0..1
	holy = false, -- you are inside a holy circle
	gust = 0, -- the wind where you are, 0..1
	gustNo = 0, -- counts the gusts
	wind = Vector3.new(0.8, 0, 0.6),
	loudAt = -1e9, -- your car popped or crashed (os.clock)
	trees = {} :: { any }, -- near ones, the nearest to the camera first: { q, cf, foot, d, phase }
	wires = {} :: { any }, -- { beam, at, c0, c1, d, phase }
	doors = {} :: { any }, -- closed shop shutters: { at, top, out, last }
	plants = {} :: { any }, -- plants on the middle strips: { parts, cfs, foot }
	panels = 0, -- shop and house fronts near you: how much of a city this is
	perch = nil :: any, -- the wire birds sit on: it hangs still
}
L.holyAt = HolyPlaces.at

local folder: Folder? = nil
local cap = CAP
local scaleOf: (() -> number)? = nil

function L.flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- moved parts -------------------------------------------------------
local moveParts, moveTo = {}, {}
local pending: { [any]: CFrame } = {}
-- this frame only; false = no room (the next frame has a newer place anyway)
function L.move(part: any, cf: CFrame): boolean
	local n = #moveParts + 1
	if n > cap.parts then
		return false
	end
	pending[part] = nil
	moveParts[n], moveTo[n] = part, cf
	return true
end
-- sure to arrive, in this frame or one of the next
function L.put(part: any, cf: CFrame)
	pending[part] = cf
end
-- at once, for a part whose particles come out in this frame (and an older L.put must not take it away again)
function L.place(part: any, cf: CFrame)
	pending[part] = nil
	part.CFrame = cf
end
local function flush(): number
	for part, cf in pending do
		local n = #moveParts + 1
		if n > cap.parts then
			break
		end
		moveParts[n], moveTo[n] = part, cf
		pending[part] = nil
	end
	local n = #moveParts
	if n > 0 then
		Workspace:BulkMoveTo(moveParts, moveTo, Enum.BulkMoveMode.FireCFrameChanged)
		table.clear(moveParts)
		table.clear(moveTo)
	end
	return n
end

-- so many a second --------------------------------------------------
local rayLog, dropLog = {}, {}
local function room(list: { any }, most: number): number
	while list[1] and list[1].t <= L.now - 1 do
		table.remove(list, 1)
	end
	for _, e in list do
		most -= e.n
	end
	return most
end
function L.emit(e: ParticleEmitter, n: number)
	n = math.min(math.floor(n), room(dropLog, cap.drops))
	if n > 0 then
		table.insert(dropLog, { t = L.now, n = n })
		e:Emit(n)
	end
end
local function oneRay(): boolean
	if room(rayLog, cap.rays) < 1 then
		return false
	end
	table.insert(rayLog, { t = L.now, n = 1 })
	return true
end

local roadParams = RaycastParams.new()
roadParams.FilterType = Enum.RaycastFilterType.Include
local collide: Instance? = nil
-- the ground under a place: asked?, height, kind (RoadBox: R road, D deck, P pavement, M median; T terrain), its slope.
-- asked = false: no ray left in this second, ask again
function L.ground(p: Vector3, up: number, down: number): (boolean, number?, string?, Vector3?)
	if not (collide and collide.Parent) then
		local map = Config.mapRoot()
		local roads = map and map:FindFirstChild("Roads")
		collide = roads and roads:FindFirstChild("Collide")
		if not collide then
			return false
		end
		roadParams.FilterDescendantsInstances = { collide, Workspace.Terrain }
	end
	if not oneRay() then
		return false
	end
	local hit = Workspace:Raycast(p + Vector3.new(0, up, 0), Vector3.new(0, -(up + down), 0), roadParams)
	if not hit then
		return true
	end
	return true, hit.Position.Y, if hit.Instance == Workspace.Terrain then "T" else hit.Instance:GetAttribute("RoadBox"), hit.Normal
end
-- nothing solid within `r` of the way from a to b, and nothing within `round` of b: asked?, free
local solidParams, solidOver = RaycastParams.new(), OverlapParams.new()
solidParams.FilterType, solidOver.FilterType = Enum.RaycastFilterType.Exclude, Enum.RaycastFilterType.Exclude
solidOver.MaxParts = 1
function L.free(a: Vector3, b: Vector3, r: number, round: number): (boolean, boolean)
	if not oneRay() then
		return false, false
	end
	local out: { Instance } = { folder :: Folder }
	for _, name in { "PlayerCars", "Traffic" } do
		local cars = Workspace:FindFirstChild(name)
		if cars then
			table.insert(out, cars)
		end
	end
	solidParams.FilterDescendantsInstances, solidOver.FilterDescendantsInstances = out, out
	if Workspace:Spherecast(a, r, b - a, solidParams) then
		return true, false
	end
	return true, round == 0 or #Workspace:GetPartBoundsInRadius(b, round, solidOver) == 0
end

--[[ the kerb beside a lamp or a tree: walks from `from` along each of `ways` in steps of 2 studs until the road turns into
	pavement or back, then halves that step three times (a quarter of a stud is near enough). One ray a call:
	nil = still looking (call again), false = no kerb here.
	{ edge (on the kerb line, road height), out (road -> pavement, flat), along, roadY, paveY, up (the road's slope) } ]]
local kerbs = setmetatable({}, { __mode = "k" }) :: any
function L.kerb(key: any, from: Vector3, ways: { Vector3 }): any
	local k = kerbs[key]
	if k == nil then
		k = { way = 1, near = -2, far = nil, halved = 0 }
		kerbs[key] = k
	elseif k == false or k.edge then
		return k
	end
	local way = ways[k.way]
	local along = if k.far then (k.near + k.far) / 2 else k.near + 2
	local at = from + way * along
	local asked, y, kind, slope = L.ground(Vector3.new(at.X, k.y or from.Y, at.Z), if k.y then 4 else 1, if k.y then 5 else 45)
	if not asked then
		return nil
	end
	local road = kind == "R"
	if not y or not (road or kind == "P" or kind == "M" or kind == "T") or (k.y and math.abs(y - k.y) > 1.5) or along > 18 then
		-- (a bridge, a wall, no ground, too far: not this way)
		local nextWay = k.way + 1
		kerbs[key] = if ways[nextWay] then { way = nextWay, near = -2, far = nil, halved = 0 } else false
		return if ways[nextWay] then nil else false
	end
	if road then
		k.roadY, k.up = y, slope
	else
		k.paveY = y
	end
	if k.road == nil or k.road == road then
		k.road, k.y, k.near = road, y, along
	else
		k.far = along
	end
	if k.far then
		k.halved += 1
		if k.halved > 3 then
			local out = if k.road then way else -way
			local edge = from + way * ((k.near + k.far) / 2)
			kerbs[key] = { edge = Vector3.new(edge.X, k.roadY, edge.Z), out = out, along = out:Cross(Vector3.yAxis), roadY = k.roadY, paveY = k.paveY, up = k.up }
			return kerbs[key]
		end
	end
	return nil
end

-- the kerb a street lamp stands on; its head hangs over the road, the pole is most likely the way the head looks
function L.lampKerb(lamp: any): any
	local out = lamp.u:Cross(Vector3.yAxis)
	local holder = lamp.light and lamp.light.Parent
	local head = holder and holder.Parent
	if head and head:IsA("BasePart") and head.CFrame.LookVector:Dot(out) < 0 then
		out = -out
	end
	return L.kerb(lamp, lamp.at, { out, -out })
end

-- the street lamps round a place (LampPools' own list, read only)
function L.lamps(p: Vector3, r: number): { any }
	local out = {}
	local each = (LampPools :: any).each
	if each then
		each(p, r, function(lamp)
			if L.flat(lamp.at - p).Magnitude <= r then
				table.insert(out, lamp)
			end
		end)
	end
	return out
end
-- calls f(pos, fwd, speed, halfLen, width) for every moving car within r of a place, yours too
function L.cars(p: Vector3, r: number, f: (Vector3, Vector3, number, number, number) -> ())
	for _, list in { Traffic.cars, Traffic.playerCars() } do
		for _, c in list do
			local dx, dz = c.pos.X - p.X, c.pos.Z - p.Z
			if dx * dx + dz * dz < r * r and c.speed > 2 then
				f(c.pos, c.fwd, c.speed, c.halfLen, c.width)
			end
		end
	end
end

-- the parked cars that stand now (YangonStreetLife's pool: models with a PrimaryPart, Width, Length)
local parkedCars: Instance? = nil
function L.parked(): { any }
	if not (parkedCars and parkedCars.Parent) then
		local life = Workspace:FindFirstChild("YangonStreetLife")
		parkedCars = life and life:FindFirstChild("ParkedCars")
	end
	return if parkedCars then parkedCars:GetChildren() else {}
end

-- wind: one gust after another runs down the street ------------------
local gustAt, gustFrom, gustPower, nextGust = -100, Vector3.zero, 1, 0
function L.gustAt(p: Vector3): number
	local t = L.now - gustAt - (p - gustFrom):Dot(L.wind) / GUST_RUN
	if t <= 0 or t >= GUST_LASTS then
		return 0
	end
	local k = if t < GUST_RISE then t / GUST_RISE else 1 - (t - GUST_RISE) / (GUST_LASTS - GUST_RISE)
	return gustPower * k * k * (3 - 2 * k)
end

-- pieces ------------------------------------------------------------
-- a quiet part of ours, parked
function L.part(p: any, name: string): any
	p.Name = name
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.CFrame = PARK
	p.Parent = folder
	return p
end
-- a mesh from the table as a template to clone; nil = no id yet, or it does not load (this waits: only from start)
function L.mesh(kind: string): any
	local id = MESH[kind]
	if id == "" then
		return nil
	end
	local ok, p = pcall(function()
		return AssetService:CreateMeshPartAsync(Content.fromUri(if tonumber(id) then "rbxassetid://" .. id else id))
	end)
	if not ok then
		warn("[LivingMap] mesh " .. kind .. " does not load: " .. tostring(p))
		return nil
	end
	p.Size, p.Color, p.Material = SIZE[kind], Color3.new(1, 1, 1), Enum.Material.SmoothPlastic
	return p
end

-- sounds ------------------------------------------------------------
local loopList: { any } = {}
local voices: { [any]: Sound } = {} -- take -> its Sound
local lastTake: { [string]: any } = {}
local shotList: { any } = {} -- playing now: { s, stop, fade }
-- a loop for the whole game: set its .goal, the volume follows slowly (.down = how fast it may fall, a second). The last one made is the first to go on weak phones
function L.loop(id: number, name: string): any
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = "rbxassetid://" .. id
	s.Looped = true
	s.Volume = 0
	s.SoundGroup = Audio.bed
	s.Parent = SoundService
	local loop = { s = s, goal = 0, volume = 0 }
	table.insert(loopList, loop)
	return loop
end
local function stepLoops(dt: number, off: boolean)
	for i, l in loopList do
		local goal = if off or L.covered or i > cap.loops then 0 else l.goal
		local was = l.volume
		l.volume = if off or i > cap.loops then 0 else was + math.clamp(goal - was, -(l.down or FADE) * dt, FADE * dt)
		if l.volume ~= was then
			l.s.Volume = l.volume
			if l.volume > 0 and not l.s.IsPlaying then
				l.s.TimePosition = math.random() * 30 -- (two of them never start together)
				l.s:Play()
			elseif l.volume <= 0 then
				l.s:Stop()
			end
		end
	end
end
-- one sound at a place, loud = 0..1; false = not now (too many, too far, a holy place, not loaded yet)
-- pitch: only for a sound that must stay the same from one play to the next; else it changes by itself
function L.shot(kind: string, where: Vector3, loud: number, pitch: number?): boolean
	local def = SOUNDS[kind]
	if L.covered or #shotList >= cap.shots or (where - L.eye).Magnitude > def.ear or L.holy or HolyPlaces.at(where) then
		return false
	end
	local took, bank = SoundPlay.play("Living" .. kind, loud, pitch, where)
	if took then
		if bank then
			table.insert(shotList, { s = nil, stop = L.now + math.min(bank.TimeLength or 2, 4) })
		end
		return bank ~= nil
	end
	local first, take, s = math.random(#def.takes), nil, nil
	for i = 0, #def.takes - 1 do
		take = def.takes[(first + i) % #def.takes + 1]
		local v = voices[take]
		if v and v.IsLoaded and not v.IsPlaying and (take ~= lastTake[kind] or #def.takes == 1) then
			s = v
			break
		end
	end
	if not s then
		return false
	end
	lastTake[kind] = take
	local long = s.TimeLength
	local len = take.len or long - (take.from or 0)
	local at = s.Parent :: Attachment
	at.WorldPosition = where
	s.Volume = take.volume * loud
	s.PlaybackSpeed = (take.speed or 1) * (pitch or SoundPlay.pitch("Living" .. kind))
	s.TimePosition = if take.piece then math.random() * math.max(long - len, 0) else take.from or 0
	s:Play()
	table.insert(shotList, { s = s, stop = L.now + len / s.PlaybackSpeed, volume = s.Volume, fade = def.fade or 0.3 })
	return true
end
local function stepShots(off: boolean)
	for i = #shotList, 1, -1 do
		local v = shotList[i]
		local left = v.stop - L.now
		if left <= 0 or off then
			if v.s then
				v.s:Stop()
			end
			table.remove(shotList, i)
		elseif v.s and left < v.fade then
			v.s.Volume = v.volume * left / v.fade -- (a piece out of a recording ends softly)
		end
	end
end
local function makeVoices()
	local list = {}
	for kind, def in SOUNDS do
		for i, take in def.takes do
			if LowEnd.on and i > 2 then
				break -- (memory: two takes are enough to never repeat one)
			end
			local at = Instance.new("Attachment")
			at.Name = "Living" .. kind
			at.Parent = Workspace.Terrain
			local s = Instance.new("Sound")
			s.Name = "Living" .. kind
			s.SoundId = "rbxassetid://" .. take.id
			s.RollOffMode, s.RollOffMinDistance, s.RollOffMaxDistance = Enum.RollOffMode.InverseTapered, def.near, def.ear
			s.Parent = at
			voices[take] = s
			table.insert(list, s)
		end
	end
	task.spawn(pcall, ContentProvider.PreloadAsync, ContentProvider, list)
end

---------------------------------------------------------------------
-- what stands near you: each tile's pieces are read once, a few a frame
---------------------------------------------------------------------
local TREES = { OKA_ot1 = true, OKA_op1 = true, OKA_op2 = true } -- street trees (all shapes) and two palms
local areas: { [Instance]: any } = {} -- (cleared by findAreas) tile folder or roadside model -> { x, z, trees, wires, doors, panels }
local chunkAt = setmetatable({}, { __mode = "k" }) :: any
local queue: { any } = {}
local wantAt, wantUntil = Vector3.zero, 0

-- somebody needs the pieces round a place further off (for the next 3 s)
function L.want(p: Vector3)
	wantAt, wantUntil = p, L.now + 3
end

local function addArea(key: Instance, kids: { Instance }, x: number, z: number)
	local a = { x = x, z = z, trees = {}, wires = {}, doors = {}, plants = {}, panels = 0 }
	areas[key] = a
	table.insert(queue, { a = a, kids = kids, i = 0 })
end

local PLANTS = { Shrub = true, Low = true, Spiky = true } -- (ReplicatedStorage.MedianKit)
local function read(a: any, q: any)
	local name = q.Name
	if name == "Piece" then -- (YangonMedians: 8 studs of strip with its plants)
		for _, m in q:GetChildren() do
			if PLANTS[m.Name] and m:IsA("Model") then
				local parts, cfs = {}, {}
				for _, p in m:GetDescendants() do
					if p:IsA("BasePart") then
						table.insert(parts, p)
						table.insert(cfs, p.CFrame)
					end
				end
				if #parts > 0 and #parts <= 4 then -- (more would eat the whole limit)
					local mid, size = m:GetBoundingBox()
					local at = m:GetPivot().Position
					table.insert(a.plants, { parts = parts, cfs = cfs, foot = Vector3.new(at.X, mid.Position.Y - size.Y / 2, at.Z) })
				end
			end
		end
	elseif name == "Beam" then
		local a0, a1 = q.Attachment0, q.Attachment1
		if a0 and a1 then
			local p0, p1 = a0.WorldPosition, a1.WorldPosition
			table.insert(a.wires, { beam = q, at = (p0 + p1) / 2, c0 = q.CurveSize0, c1 = q.CurveSize1, phase = p0.X * 0.13 + p0.Z * 0.07 })
		end
	elseif TREES[string.sub(name, 1, 7)] and not q:GetAttribute("Knocked") then
		local cf, s = q.CFrame, q.Size
		local half = (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2
		table.insert(a.trees, { q = q, cf = cf, foot = cf.Position - Vector3.new(0, half, 0), phase = cf.X * 0.11 + cf.Z * 0.17 })
	elseif string.sub(name, 1, 4) == "KGR_" then
		a.panels += 1
		local xs = DOORS[string.sub(name, 6)]
		local c, s = q:GetAttribute("C"), q:GetAttribute("S")
		if xs and c and s then
			-- (the piece's own frame: X along the wall from its corner, Y up from the pavement, Z to the street)
			local k = q.Size.X / s.X
			local cf = q.CFrame * CFrame.new(-c.X * k, -c.Y, -c.Z)
			for _, x in xs do
				table.insert(a.doors, { at = cf * Vector3.new(x * k, 4.4, 0.3), top = cf * Vector3.new(x * k, 8.6, 0.4), out = -cf.LookVector, last = -1e9 })
			end
		end
	end
end

local function findAreas()
	for key in areas do
		if not key.Parent then
			areas[key] = nil
		end
	end
	local spots = { L.pos }
	if L.speed > 30 then
		table.insert(spots, L.pos + L.vel * 2.5)
	end
	if L.now < wantUntil then
		table.insert(spots, wantAt)
	end
	local kit = Workspace:FindFirstChild("YgnKitNear")
	local side = Workspace:FindFirstChild("YangonRoadside")
	local medians = Workspace:FindFirstChild("YangonMedians")
	for _, p in spots do
		if kit then
			for i = math.floor((p.X - NEAR) / TILE), math.floor((p.X + NEAR) / TILE) do
				for j = math.floor((p.Z - NEAR) / TILE), math.floor((p.Z + NEAR) / TILE) do
					for _, pre in { "", "F", "S" } do -- (houses and trees, the fine pieces, the old street layer's cables)
						local f = kit:FindFirstChild(pre .. i .. "_" .. j)
						if f and not areas[f] and f:GetAttribute("Built") then
							local from = if pre == "S" then f:FindFirstChild("Wires") else f
							addArea(f, if from then from:GetChildren() else {}, (i + 0.5) * TILE, (j + 0.5) * TILE)
						end
					end
				end
			end
		end
		for _, m in if side then side:GetChildren() else {} do
			if not areas[m] then
				local at = chunkAt[m]
				if not at then
					local i, j = string.match(m:GetAttribute("Chunk") or "", "^(%-?%d+),(%-?%d+)$")
					at = if i then Vector3.new((tonumber(i) + 0.5) * CHUNK, 0, (tonumber(j) + 0.5) * CHUNK) else Vector3.new(1e9, 0, 0)
					chunkAt[m] = at
				end
				if math.abs(at.X - p.X) < NEAR + CHUNK / 2 and math.abs(at.Z - p.Z) < NEAR + CHUNK / 2 then
					addArea(m, m:GetDescendants(), at.X, at.Z)
				end
			end
		end
		for i = math.floor((p.X - NEAR) / MEDIAN), if medians then math.floor((p.X + NEAR) / MEDIAN) else -math.huge do
			for j = math.floor((p.Z - NEAR) / MEDIAN), math.floor((p.Z + NEAR) / MEDIAN) do
				local m = (medians :: Instance):FindFirstChild("Median_" .. i .. "," .. j)
				if m and not areas[m] then
					addArea(m, m:GetChildren(), (i + 0.5) * MEDIAN, (j + 0.5) * MEDIAN)
				end
			end
		end
	end
end
local function readSome()
	local left = cap.scan
	while left > 0 and queue[1] do
		local job = queue[1]
		job.i += 1
		local q = job.kids[job.i]
		if not q then
			table.remove(queue, 1)
		elseif q.Parent then
			read(job.a, q)
			left -= if q.Name == "Piece" then PIECE - 1 else 0
		end
		left -= 1
	end
end

local function nearer(a: any, b: any): boolean
	return a.d < b.d
end
local function collect(list: { any }, from: { any }, at: string)
	for _, e in from do
		local p = e[at]
		local dx, dz = p.X - L.eye.X, p.Z - L.eye.Z
		local d = math.sqrt(dx * dx + dz * dz)
		if d < NEAR then
			e.d = d
			table.insert(list, e)
		end
	end
end
local function nearLists()
	table.clear(L.trees)
	table.clear(L.wires)
	table.clear(L.doors)
	table.clear(L.plants)
	L.panels = 0
	for key, a in areas do
		if key.Parent and math.abs(a.x - L.eye.X) < NEAR + TILE / 2 and math.abs(a.z - L.eye.Z) < NEAR + TILE / 2 then
			collect(L.trees, a.trees, "foot")
			collect(L.wires, a.wires, "at")
			collect(L.doors, a.doors, "at")
			collect(L.plants, a.plants, "foot")
			L.panels += a.panels
		end
	end
	table.sort(L.trees, nearer)
	table.sort(L.wires, nearer)
	table.sort(L.doors, nearer)
end
-- the wire whose middle is nearest to a place (it was asked for with L.want), with its curve: at(0..1)
function L.wireAt(p: Vector3, r: number): (any, ((number) -> Vector3)?)
	local best, bd = nil, r
	for key, a in areas do
		if key.Parent and math.abs(a.x - p.X) < r + TILE / 2 and math.abs(a.z - p.Z) < r + TILE / 2 then
			for _, w in a.wires do
				local d = L.flat(w.at - p).Magnitude
				if d < bd and w.beam.Parent and w.beam.Enabled then
					best, bd = w, d
				end
			end
		end
	end
	if not best then
		return nil, nil
	end
	local b = best.beam
	local a0, a1 = b.Attachment0.WorldCFrame, b.Attachment1.WorldCFrame
	local p0, p3 = a0.Position, a1.Position
	local p1, p2 = p0 + a0.RightVector * best.c0, p3 - a1.RightVector * best.c1
	return best, function(t: number): Vector3
		local u = 1 - t
		return p0 * (u * u * u) + p1 * (3 * u * u * t) + p2 * (3 * u * t * t) + p3 * (t * t * t) + Vector3.new(0, b.Width0 / 2, 0)
	end
end

---------------------------------------------------------------------
-- you
---------------------------------------------------------------------
local body: BasePart? = nil
local character: any = nil
local lastCar: BasePart? = nil
local fresh = true

local function resetItems()
	for _, it in ITEMS do
		if it.ready then
			it.reset(L)
		end
	end
end

-- four times a second
local function readSlow(dt: number)
	local low = LowEnd.on or (scaleOf ~= nil and scaleOf() <= 0.5)
	if low ~= L.low then
		L.low = low
		cap = if low then CAP_LOW else CAP
		resetItems()
	end
	local me = Players.LocalPlayer
	local c = me and me.Character or nil
	if c ~= character then
		character, body = c, nil
		resetItems()
	end
	if c and not (body and body.Parent) then
		body = c:FindFirstChild("HumanoidRootPart")
	end
	-- (photo mode holds the camera too, but it is the street you look at: Police.lua asks the same)
	local photo = me ~= nil and me:FindFirstChild("PlayerGui") ~= nil and (me :: any).PlayerGui:FindFirstChild("PhotoMode") ~= nil
	local covered = Driving.menuHold or Driving.loadHold or (Driving.cameraHold and not photo) or Driving.workshopOpen or UI.isGarageOpen()
	if covered and not L.covered then
		resetItems()
	end
	L.covered = covered
	L.hour = DayCycle.hour()
	L.rain = math.clamp(Driving.wet or 0, 0, 1)
	L.raining = Weather.isRaining()
	L.wet = math.clamp(L.wet + (if L.raining then dt / WET_UP else -dt / WET_DOWN), 0, 1)
	L.holy = HolyPlaces.at(L.pos)
end

local function readFrame(): boolean
	local cam = Workspace.CurrentCamera
	if not cam then
		return false
	end
	local cf = cam.CFrame
	L.cam, L.eye = cf, cf.Position
	local look = L.flat(cf.LookVector)
	if look.Magnitude > 0.05 then
		L.look = look.Unit
	end
	local root = Driving.getRoot()
	local was = L.pos
	L.root, L.driving = root, root ~= nil
	local p = root or (if body and body.Parent then body else nil)
	L.pos = if p then p.Position else L.eye
	L.vel = if p then L.flat(p.AssemblyLinearVelocity) else Vector3.zero
	L.speed = L.vel.Magnitude
	L.dir = if L.speed > 4 then L.vel / L.speed else L.look
	L.running = root == nil and L.speed > 14
	if (root and lastCar and root ~= lastCar) or (not fresh and (L.pos - was).Magnitude > JUMP) then
		resetItems()
	end
	lastCar = root or lastCar
	fresh = false
	return true
end

---------------------------------------------------------------------
-- the loop
---------------------------------------------------------------------
local conns: { any } = {}
local only: string? = nil
local late, slow, second, dear = 0, 0, 0, 0 -- dear = what a step cost lately, s
local spent: { [string]: number } = {} -- this second, s
local sum, windowAt, held, mostMoved = 0, 0, 0, 0
local before = { ms = {}, total = 0, worst = 0, moved = 0, held = 0 }

local function took(id: string, from: number): number
	local t = os.clock()
	spent[id] = (spent[id] or 0) + t - from
	sum += t - from
	return t
end

local function secondOver(length: number)
	before.moved, before.held = mostMoved, held
	table.clear(before.ms)
	before.total = 0 -- (all of it, hiccups too: what is read in Studio)
	for id, s in spent do
		before.ms[id] = s * 1000 / length
		before.total += before.ms[id]
	end
	before.worst = math.max(before.worst, before.total)
	table.clear(spent)
	sum, windowAt, held, mostMoved = 0, L.now, 0, 0
	if RunService:IsStudio() then
		Workspace:SetAttribute("LivingStats", LivingMap.text())
	end
end

local function step(dt: number)
	local t0 = os.clock()
	L.now = t0
	if t0 - windowAt >= 1 then
		secondOver(t0 - windowAt)
	end
	late += dt
	stepShots(false) -- (never held back: a sound must fade and end in time)
	-- (what this second may have used when this step is over)
	if (sum + dear) * 1000 > cap.ms * (0.15 + 0.8 * (t0 - windowAt)) then
		held += 1
		dear *= 0.98 -- (one hiccup must not stop it for good)
		return
	end
	dt = math.min(late, 0.25)
	late = 0
	if not readFrame() then
		return
	end
	slow += dt
	if slow >= 0.25 then
		second += 1
		readSlow(slow)
		slow = 0
		if not L.covered then
			if second % 2 == 0 then
				findAreas()
			end
			if second % 4 == 1 then
				nearLists()
			end
		end
	end
	if t0 >= nextGust then
		gustAt, gustFrom, gustPower = t0, L.pos - L.wind * 60, 0.7 + math.random() * 0.3
		nextGust = t0 + (if L.rain > 0.2 then 9 + math.random() * 4 else 9 + math.random() * 11)
		L.gustNo += 1
	end
	L.gust = L.gustAt(L.pos)
	stepLoops(dt, false)
	if not L.covered then
		readSome()
	end
	local t = took("core", t0)
	if not L.covered then
		for _, it in ITEMS do
			if it.ready and (only == nil or only == it.id) then
				local ok, err = pcall(it.step, L, dt)
				if not ok then
					it.ready = false
					warn("[LivingMap] " .. it.id .. " stopped: " .. tostring(err))
					pcall(it.reset, L)
				end
				t = took(it.id, t)
			end
		end
	end
	mostMoved = math.max(mostMoved, flush())
	-- (one hiccup of the phone is not our price: a step counts for at most a fifth of a second's budget, or a bird would hang
	-- in the air until the second is over)
	local cost, most = took("core", t) - t0, cap.ms / 5000
	sum -= math.max(0, cost - most)
	dear = math.min(math.max(cost, dear * 0.9), most)
end

local function run()
	if #conns > 0 then
		return
	end
	L.now, fresh, late, windowAt, L.covered = os.clock(), true, 0, os.clock(), true
	table.insert(conns, Workspace:GetAttributeChangedSignal("LoudAt"):Connect(function()
		L.loudAt = os.clock()
	end))
	table.insert(conns, Frame.Connect(step))
end
-- everything back where it was, no loop, no sound
local function stop()
	for _, c in conns do
		c:Disconnect()
	end
	table.clear(conns)
	resetItems()
	stepLoops(0, true)
	stepShots(true)
	for part, cf in pending do
		part.CFrame = cf
	end
	table.clear(pending)
	table.clear(moveParts)
	table.clear(moveTo)
	table.clear(queue)
	table.clear(areas)
end

-- one table for a look from Studio: ms of script per second of play for each item, parts moved, sounds on ...
function LivingMap.stats(): any
	local playing = 0
	for _, l in loopList do
		playing += if l.volume > 0 then 1 else 0
	end
	local items = {}
	for _, it in ITEMS do
		items[it.id] = if it.ready then it.stats() else "off"
	end
	return {
		on = #conns > 0, low = L.low, covered = L.covered, held = before.held,
		msTotal = before.total, msWorst = before.worst, ms = table.clone(before.ms), limit = cap.ms, moved = before.moved,
		loops = playing, shots = #shotList, rays = cap.rays - room(rayLog, cap.rays), drops = cap.drops - room(dropLog, cap.drops),
		trees = #L.trees, wires = #L.wires, shutters = #L.doors, plants = #L.plants, panels = L.panels, waiting = #queue, gust = L.gust, wet = L.wet,
		items = items,
	}
end
function LivingMap.text(): string
	local s = LivingMap.stats()
	local out = {
		string.format("%s%s%s | %.2f ms a second of %.1f (worst %.2f), held back %d | parts moved %d | loops %d, shots %d, rays %d, drops %d | trees %d, wires %d, shutters %d, plants %d, fronts %d | gust %.2f, wet %.2f",
			if s.on then "on" else "off", if s.low then " low-end" else "", if s.covered then " (menu)" else "", s.msTotal, s.limit, s.msWorst, s.held, s.moved,
			s.loops, s.shots, s.rays, s.drops, s.trees, s.wires, s.shutters, s.plants, s.panels, s.gust, s.wet),
		string.format("core %.2f", s.ms.core or 0),
	}
	for _, it in ITEMS do
		local more = {}
		if it.ready then
			for k, v in it.stats() do
				table.insert(more, k .. " " .. tostring(v))
			end
			table.sort(more)
		end
		table.insert(out, string.format("%s %s", it.id, if it.ready then string.format("%.2f", s.ms[it.id] or 0) .. " (" .. table.concat(more, ", ") .. ")" else "off"))
	end
	return table.concat(out, " | ")
end

local function switches()
	local one = Workspace:GetAttribute("LivingOnly")
	one = if type(one) == "string" and one ~= "" then one else nil
	if one ~= only then
		only = one
		resetItems()
	end
	if Workspace:GetAttribute("LivingOff") == true then
		stop()
	else
		run()
	end
end

local started = false
function LivingMap.start(qualityScale: (() -> number)?)
	if started or (Config :: any).LivingMap == false then
		return
	end
	started = true
	scaleOf = qualityScale
	folder = Instance.new("Folder")
	folder.Name = "LivingMap"
	folder.Parent = Workspace
	makeVoices()
	for _, it in ITEMS do
		task.spawn(function()
			local ok, ready = pcall(it.start, L)
			if not ok then
				warn("[LivingMap] " .. it.id .. " did not start: " .. tostring(ready))
			end
			it.ready = ok and ready == true
		end)
	end
	if RunService:IsStudio() then
		Workspace:GetAttributeChangedSignal("LivingOff"):Connect(switches)
		Workspace:GetAttributeChangedSignal("LivingOnly"):Connect(switches)
		switches()
	else
		run()
	end
end

return LivingMap
