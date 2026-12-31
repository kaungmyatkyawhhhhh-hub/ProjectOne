--[[
	RoadWear (client, 2026-12-27): the asphalt main roads look driven on.

	Why: seven blind judges (real photo or game?) named the road first or second in every picture: "the same grain
	everywhere, no tyre marks, stains, patches or cracks".

	How: flat Beams on the road, a fixed number made once and moved to what is near (as LampPools): nothing is made while
	driving. Pictures: tools/roads/road_wear.py, nearly black with alpha, so a mark only takes light away: right in sun,
	in a tree's shadow and at night, whatever light a Beam gets.
	  * marks: repair patches, a strip of newer asphalt, a cut across the road, sealed cracks, a paving joint, a stretch of
	    heavier wear (always before a stop line). Which one lies where comes from the place itself (hash), so the same spot
	    has the same mark on every phone, always. Measured in real Yangon photos: see the vault note.
	  * lanes: one broad darker band per lane. In normal mode the wear meshes on the roads (RMeshW, tools/road_surface/
	    lane_wear.py) already do that, on the painted lanes' own middle: MESH_WEAR. Low-end mode hides those (tag LowHide),
	    there Beams do it, close by.
	  * only main roads: the lane data (RivieraTraffic) has no side street in it, those are concrete.
	  * height: rays on the road's collision at both ends and the middle; long ones at the quarters too.
	  * more in reach than Beams: the reach shrinks until they fit, and marks fade towards it, so nothing pops.

	RoadWear.start()
	Off: Config.RoadWear = false, or in Studio the workspace attribute RoadWearOff = true.
	Vault: City Legends/2026-12-27 Road wear - study and build.md
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local RivieraTraffic = require(Shared:WaitForChild("RivieraTraffic")) :: any
local WorldFx = require(script.Parent:WaitForChild("WorldFx")) :: any
local LowEnd = require(script.Parent:WaitForChild("LowEnd")) :: any
local CalmBoxes = require(script.Parent:WaitForChild("CalmBoxes"))

local RoadWear = {}

local LANE = "rbxassetid://86735071742420" -- imports/sync/roads/road_lane.png
local PATCH = "rbxassetid://117951525531865" -- imports/sync/roads/road_patch.png
local CRACK = "rbxassetid://81091860649944" -- imports/sync/roads/road_crack.png
local MESH_WEAR = true -- normal mode: the roads' own wear meshes draw the lane bands (false = Beams do it there too)

local COUNT, COUNT_LOW = 76, 30 -- Beams (normal, low-end)
local REACH, REACH_LOW, REACH_MIN = 280, 170, 90 -- studs from the camera; shrinks to REACH_MIN when there is too much
local FADE = 80 -- the last studs of the reach
local BEHIND, BEHIND_LOW = 90, 25 -- marks behind the camera count only this near
local LIFT = 0.16 -- over the driving boxes, as LampPools (the drawn road lies within 0.11 of them at 90 % of places, 27 Dec)
local LANE_STRENGTH, LANE_STOP = 0.8, 1 -- a lane's band; the stretch before a stop line
local NIGHT, WET = 0.5, 0.75 -- this much weaker at night (the lamps' light patches lie on it) and on a soaked road
local BEAT, STEP = 0.2, 0.2 -- seconds between two looks; the most a strength changes in one
local MEASURES = 3 -- new marks measured in one look (3 to 5 short rays each)
local CELL, RUN = 256, 8 -- studs; lane pieces (24 studs each) kept together in the index

-- the chance of each mark for one 24-stud piece of one lane: { kind, chance }. A six-lane road has 75 pieces in 100 m
local KINDS = { { "strip", 0.018 }, { "patch", 0.032 }, { "cut", 0.015 }, { "crack", 0.045 }, { "joint", 0.02 }, { "heavy", 0.045 } }

type Mark = {
	kind: string,
	a: Vector3, -- its two ends (a cut: any two, it finds the road's edges itself)
	b: Vector3,
	c: Vector3, -- its middle, and how far it reaches from there
	r: number,
	ta: Vector3, -- the way it runs at each end (flat)
	tb: Vector3,
	wide: number,
	strength: number,
	e0: number, -- 0 = that end fades to nothing (a lane begins or ends there)
	e1: number,
	image: string,
	soft: boolean?, -- fades out at both ends
	segments: number,
	shape: { a0: CFrame, a1: CFrame, c0: number, c1: number } | false | nil, -- nil = not measured yet, false = no road there
	tries: number,
	nextTry: number,
	slot: any,
	beat: number, -- the last look that wanted it
}
type Slot = { beam: Beam, a0: Attachment, a1: Attachment, mark: Mark?, k0: number, k1: number, w0: number, w1: number, s0: number, s1: number }
type Piece = { l: any, k: number, n: number, c: Vector3, u: Vector3 }

local lanes: { any } = {}
local runs: { [number]: { number } } = {} -- [cell] = lane * 4096 + first point
local stops: { [Vector3]: boolean } = {} -- the lane points where cars wait for a light
local marks: { [number]: { Mark } } = {} -- [cell], made when it comes near
local withLanes = false -- the cells hold lane bands too

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
local function cellKey(cx: number, cz: number): number
	return cx * 4096 + cz
end
local function cellAt(p: Vector3): number
	return cellKey(math.floor(p.X / CELL), math.floor(p.Z / CELL))
end
local function point(l: any, k: number): Vector3
	local p = l.pts
	return Vector3.new(p[3 * k - 2], p[3 * k - 1], p[3 * k])
end
-- the way a lane runs at point k
local function heading(l: any, k: number, n: number): Vector3
	local v = flat(point(l, math.min(k + 1, n)) - point(l, math.max(k - 1, 1)))
	return if v.Magnitude > 0.1 then v.Unit else Vector3.xAxis
end

-- dice that fall the same way on every device: whole numbers only
local roll = 1
local function seed(p: Vector3)
	local x, z = math.floor(p.X) * 73856093 % 4294967296, math.floor(p.Z) * 19349663 % 4294967296
	roll = bit32.bxor(x, z) % 2147483646 + 1
end
local function dice(lo: number, hi: number): number
	roll = roll * 16807 % 2147483647
	return lo + (hi - lo) * roll / 2147483647
end

---------------------------------------------------------------------
-- which marks there are
---------------------------------------------------------------------
-- once, spread over about 30 frames: which lane pieces lie in which cell
local function index(g: any)
	lanes = g.lanesData
	for _, s in g.signals or {} do
		stops[s.pos] = true
	end
	local seen: { [number]: number } = {}
	local id, work = 0, 0
	for li, l in lanes do
		if l.yangon and not l.skip then
			local n = #l.pts // 3
			for from = 1, n - 1, RUN do
				id += 1
				for k = from, math.min(from + RUN - 1, n - 1) do
					local key = cellAt((point(l, k) + point(l, k + 1)) / 2)
					if seen[key] ~= id then
						seen[key] = id
						local list = runs[key]
						if not list then
							list = {}
							runs[key] = list
						end
						table.insert(list, li * 4096 + from)
					end
				end
			end
			work += n
			if work > 5000 then
				work = 0
				task.wait()
			end
		end
	end
end

-- how wide the lane is there: the distance to the lane beside it. 0 = another lane lies on it and comes first
local function roomAt(pieces: { Piece }, i: number): number
	local q = pieces[i]
	local n = q.u:Cross(Vector3.yAxis)
	local room = 10.5
	for j, p in pieces do
		local d = p.c - q.c
		if math.abs(d.X) < 17 and math.abs(d.Z) < 17 and p.l ~= q.l and math.abs(d.Y) < 6 then
			if math.abs(d:Dot(q.u)) < 13 and math.abs(p.u:Dot(q.u)) > 0.9 then
				local side = math.abs(d:Dot(n))
				if side < 5 and j < i then
					return 0
				elseif side >= 5 and side < room then
					room = side
				end
			end
		end
	end
	return room
end

local function newMark(kind: string, a: Vector3, b: Vector3, ta: Vector3, tb: Vector3, wide: number, strength: number, image: string, segments: number): Mark
	return { kind = kind, a = a, b = b, c = (a + b) / 2, r = (b - a).Magnitude / 2, ta = ta, tb = tb, wide = wide, strength = strength, e0 = 1, e1 = 1, image = image, segments = segments, tries = 0, nextTry = 0, beat = 0 }
end

-- one mark on lane piece q (dice already seeded with its place), or nil when it doesn't fit there
local function make(kind: string, q: Piece, room: number): Mark?
	local l, k, n = q.l, q.k, q.n
	local side = if dice(0, 1) < 0.5 then -1 else 1
	if kind == "strip" or kind == "joint" or kind == "heavy" then
		-- along the lane, bending with it
		local last = k + math.floor(if kind == "heavy" then dice(2, 4) else dice(3, 6))
		if last > n or (kind == "strip" and room < 7) then
			return nil
		end
		local ta, tb = heading(l, k, n), heading(l, last, n)
		if ta:Dot(tb) < 0.985 then
			return nil
		end
		local wide, off, strength, image = 10 * math.clamp(room / 10, 0.75, 1.05), 0, dice(0.5, 0.9), LANE
		if kind == "strip" then
			wide, strength, image = math.min(room - 1.8, 7) * dice(0.72, 1), dice(0.4, 0.55), PATCH
			off = side * (room / 2 - 0.8 - wide / 2)
		elseif kind == "joint" then
			wide, strength, image = dice(0.3, 0.45), dice(0.75, 1), PATCH
			off = side * (room / 2 - 0.9)
		end
		local na, nb = ta:Cross(Vector3.yAxis), tb:Cross(Vector3.yAxis)
		local m = newMark(kind, point(l, k) + na * off, point(l, last) + nb * off, ta, tb, wide, strength, image, 6)
		m.soft = kind == "heavy"
		return m
	end
	local u, half, wide, strength, image, off = q.u, 0, 4, 0, CRACK, 0
	if kind == "patch" then
		if room < 7 then
			return nil
		end
		-- (31 Dec: softer and smaller, two judges took the big hard ones for a fault)
		half, wide, strength, image = dice(2.5, 6), dice(3.6, math.min(room - 1.6, 6.5)), dice(0.4, 0.6), PATCH
		off = side * (room / 2 - 0.8 - wide / 2) * dice(0, 1)
	elseif kind == "cut" then
		-- across the whole road, never quite square to it
		local turn = dice(-0.07, 0.07)
		u = CFrame.fromAxisAngle(Vector3.yAxis, math.pi / 2 + turn):VectorToWorldSpace(u)
		half, wide, strength, image = 6, dice(1.5, 2.6), dice(0.4, 0.6), PATCH
	else -- a crack: mostly along the lane, one in five across it
		local over = dice(0, 1) < 0.2
		u = CFrame.fromAxisAngle(Vector3.yAxis, (if over then math.pi / 2 else 0) + dice(-0.1, 0.1)):VectorToWorldSpace(u)
		half, strength = if over then dice(4.5, 6.5) else dice(11, 21), dice(0.75, 1)
		wide = if over then 2.4 else 4
		off = if over then 0 else side * dice(0.1, 0.36) * room
	end
	local c = q.c + q.u:Cross(Vector3.yAxis) * off
	return newMark(kind, c - u * half, c + u * half, u, u, wide, strength, image, if kind == "cut" then 4 else 2)
end

-- does it lie on a mark that is already there?
local function clear(list: { Mark }, m: Mark): boolean
	for _, o in list do
		if o.kind ~= "lane" and (o.kind == "heavy") == (m.kind == "heavy") then
			local d = flat(o.c - m.c)
			local along = math.abs(d:Dot(m.ta))
			local over = math.abs(d:Dot(m.ta:Cross(Vector3.yAxis)))
			if (m.kind == "cut" or o.kind == "cut") and along < 14 then
				return false -- (a cut runs across every lane)
			elseif along < (m.r + o.r) * 0.9 and over < (m.wide + o.wide) / 2 + 0.4 then
				return false
			end
		end
	end
	return true
end

local function fill(key: number)
	local list: { Mark } = {}
	marks[key] = list
	local pieces: { Piece } = {}
	for _, id in runs[key] do
		local l, from = lanes[id // 4096], id % 4096
		local n = #l.pts // 3
		for k = from, math.min(from + RUN - 1, n - 1) do
			local a, b = point(l, k), point(l, k + 1)
			local c = (a + b) / 2
			if cellAt(c) == key and (b - a).Magnitude > 6 then
				table.insert(pieces, { l = l, k = k, n = n, c = c, u = flat(b - a).Unit })
			end
		end
	end
	for i, q in pieces do
		local l, k, n = q.l, q.k, q.n
		local stop = false -- is there a stop line or a zebra near?
		for j = math.max(k - 1, 1), math.min(k + 3, n) do
			stop = stop or stops[point(l, j)] == true
		end
		if withLanes and (k + (l.lane or 0)) % 3 == 0 then -- (beside each other they don't start at the same place)
			local room = roomAt(pieces, i)
			if room > 0 then
				local last = math.min(k + 3, n)
				local wide = 10 * math.clamp(room / 10, 0.75, 1.05)
				local m = newMark("lane", point(l, k), point(l, last), heading(l, k, n), heading(l, last, n), wide, if stop then LANE_STOP else LANE_STRENGTH, LANE, 6)
				m.e0, m.e1 = if k <= 3 then 0 else 1, if last == n then 0 else 1
				table.insert(list, m)
			end
		end
		seed(q.c)
		dice(0, 1)
		local r, kind = dice(0, 1), nil :: string?
		for _, t in KINDS do
			r -= t[2] :: number
			if r < 0 then
				kind = t[1] :: string
				break
			end
		end
		if stops[point(l, k + 1)] and k > 3 then
			-- cars wait here: always heavier, up to the line
			local a = k - 2
			if not withLanes and roomAt(pieces, i) > 0 then
				local m = newMark("heavy", point(l, a), point(l, k + 1), heading(l, a, n), q.u, 10, 0.75, LANE, 6)
				m.soft = true
				table.insert(list, m)
			end
		elseif kind and (not stop or kind == "crack") and not (withLanes and (kind == "heavy" or kind == "joint")) then
			local room = roomAt(pieces, i)
			local m = if room > 0 then make(kind, q, room) else nil
			if m and clear(list, m) and not CalmBoxes.has(m.c, "Wear") then
				table.insert(list, m)
			end
		end
	end
end

---------------------------------------------------------------------
-- laying one on the road
---------------------------------------------------------------------
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
local collide: Instance? = nil
local function roadHere(): boolean
	if collide and collide.Parent then
		return true
	end
	local root = Config.mapRoot and Config.mapRoot()
	local roads = root and root:FindFirstChild("Roads")
	collide = roads and roads:FindFirstChild("Collide")
	if not collide then
		return false
	end
	rayParams.FilterDescendantsInstances = { collide :: Instance }
	return true
end
-- the road's height at p, or nil: only carriageway (RoadBox R) and bridge deck (D), never a pavement or a median
local function road(p: Vector3, y: number): number?
	local hit = workspace:Raycast(Vector3.new(p.X, y + 5, p.Z), Vector3.new(0, -11, 0), rayParams)
	local kind = hit and hit.Instance:GetAttribute("RoadBox")
	return if hit and (kind == "R" or kind == "D") then hit.Position.Y else nil
end
-- a cut: from its middle to the edge of the road
local function edge(c: Vector3, u: Vector3, y: number): Vector3
	local out = 0
	for off = 3, 42, 3 do
		local h = road(c + u * off, y)
		if not h or math.abs(h - y) > 0.5 then
			break
		end
		out, y = off, h
	end
	return c + u * math.max(out - 0.6, 0)
end

local function curve(a: Vector3, p1: Vector3, p2: Vector3, b: Vector3, t: number): Vector3
	local s = 1 - t
	return a * (s * s * s) + p1 * (3 * s * s * t) + p2 * (3 * s * t * t) + b * (t * t * t)
end

-- (a Beam runs along its attachments' X and is as wide as their Y: Y flat across the road lays it down)
local function turned(p: Vector3, v: Vector3, u: Vector3): CFrame
	local x, n = v.Unit, u:Cross(Vector3.yAxis)
	return CFrame.fromMatrix(p, x, n, x:Cross(n))
end

local function shapeOf(m: Mark): any
	local a, b = m.a, m.b
	if m.kind == "cut" then
		local c = m.c
		local y = road(c, c.Y)
		if not y then
			return nil
		end
		a, b = edge(c, -m.ta, y), edge(c, m.ta, y)
		if (b - a).Magnitude < 14 then
			return nil
		end
		m.a, m.b, m.c, m.r = a, b, (a + b) / 2, (b - a).Magnitude / 2
	end
	local long = flat(b - a).Magnitude
	local p1, p2 = a + m.ta * (long / 3), b - m.tb * (long / 3)
	local ya, yb = road(a, a.Y), road(b, b.Y)
	local mid = curve(a, p1, p2, b, 0.5)
	local ym = road(mid, (a.Y + b.Y) / 2)
	if not (ya and yb and ym) or math.abs(ym - (ya + yb) / 2) > long * 0.03 + 0.3 then
		return nil
	end
	-- the height: a curve through both ends and the middle
	local top = 2 * ym - (ya + yb) / 2
	a, b = Vector3.new(a.X, ya, a.Z), Vector3.new(b.X, yb, b.Z)
	p1 = Vector3.new(p1.X, ya + (top - ya) * 2 / 3, p1.Z)
	p2 = Vector3.new(p2.X, yb + (top - yb) * 2 / 3, p2.Z)
	local lift = 0
	if long > 45 then
		for _, t in { 0.25, 0.75 } do
			local p = curve(a, p1, p2, b, t)
			local h = road(p, p.Y)
			if not h or math.abs(h - p.Y) > 0.6 then
				return nil
			end
			lift = math.max(lift, h - p.Y)
		end
	end
	local up = Vector3.yAxis * (LIFT + lift)
	return { a0 = turned(a + up, p1 - a, m.ta), a1 = turned(b + up, b - p2, m.tb), c0 = (p1 - a).Magnitude, c1 = (b - p2).Magnitude }
end

---------------------------------------------------------------------
-- the Beams
---------------------------------------------------------------------
local function newSlot(folder: Instance): Slot
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Name, a1.Name = "RoadWear0", "RoadWear1"
	a0.Parent, a1.Parent = workspace.Terrain, workspace.Terrain
	local b = Instance.new("Beam")
	b.Name = "RoadWear"
	b.TextureMode = Enum.TextureMode.Stretch
	b.TextureLength = 1
	b.TextureSpeed = 0
	b.FaceCamera = false
	b.LightEmission = 0
	b.LightInfluence = 1
	b.ZOffset = -0.05 -- (under the lamps' light patches; more would sink it into the road)
	b.Enabled = false
	b.Attachment0, b.Attachment1 = a0, a1
	b.Parent = folder
	return { beam = b, a0 = a0, a1 = a1, mark = nil, k0 = 0, k1 = 0, w0 = 0, w1 = 0, s0 = 0, s1 = 0 }
end

local function place(s: Slot, m: Mark)
	local shape = m.shape :: any
	s.mark, m.slot = m, s
	s.k0, s.k1, s.s0, s.s1 = 0, 0, 0, 0
	s.a0.CFrame, s.a1.CFrame = shape.a0, shape.a1
	local b = s.beam
	b.CurveSize0, b.CurveSize1 = shape.c0, shape.c1
	b.Width0, b.Width1 = m.wide, m.wide
	b.Segments = m.segments
	if b.Texture ~= m.image then
		b.Texture = m.image
	end
end

-- strength at its two ends (s0, s1 = what the Beam shows now)
local function show(s: Slot, k0: number, k1: number)
	s.k0, s.k1 = k0, k1
	local off = k0 <= 0.004 and k1 <= 0.004
	if off then
		if s.beam.Enabled then
			s.beam.Enabled = false
			s.s0, s.s1 = 0, 0
		end
	elseif not s.beam.Enabled or math.abs(k0 - s.s0) > 0.012 or math.abs(k1 - s.s1) > 0.012 then
		s.s0, s.s1 = k0, k1
		local m = s.mark
		if m and m.soft then
			s.beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.34, 1 - k0),
				NumberSequenceKeypoint.new(0.67, 1 - k1),
				NumberSequenceKeypoint.new(1, 1),
			})
		else
			s.beam.Transparency = NumberSequence.new(1 - k0, 1 - k1)
		end
		s.beam.Enabled = true
	end
end

---------------------------------------------------------------------
-- the loop
---------------------------------------------------------------------
local started = false
function RoadWear.start()
	if started or Config.RoadWear == false then
		return
	end
	started = true
	if LANE == "rbxassetid://0" or PATCH == "rbxassetid://0" or CRACK == "rbxassetid://0" then
		warn("[RoadWear] no picture ids yet: no wear on the roads")
		return
	end
	task.spawn(function()
		-- the lane data takes seconds to build: YangonSignals makes its folder right after it is there
		local from = os.clock()
		while not workspace:FindFirstChild("YangonSignals") and os.clock() - from < 15 do
			task.wait(0.5)
		end
		local g = RivieraTraffic.build()
		if not g or not g.lanesData then
			return
		end
		index(g)
		local Driving = require(script.Parent:WaitForChild("Driving")) :: any
		local folder = Instance.new("Folder")
		folder.Name = "RoadWear"
		folder.Parent = workspace
		local slots: { Slot } = {}
		for i = 1, COUNT do
			slots[i] = newSlot(folder)
		end

		local beat, reach, cleanAt = 0, REACH, 0
		local lastAt, lastLook, lastK, busy = Vector3.zero, Vector3.zero, 0, true
		while true do
			task.wait(BEAT)
			local cam = workspace.CurrentCamera
			local off = RunService:IsStudio() and workspace:GetAttribute("RoadWearOff") == true
			if off or not cam or not roadHere() then
				for _, s in slots do
					if s.mark then
						show(s, 0, 0)
						s.mark.slot = nil
						s.mark = nil
					end
				end
				busy = true
				task.wait(0.5)
				continue
			end
			local low = LowEnd.on
			if withLanes ~= (low or not MESH_WEAR) then
				withLanes = not withLanes
				table.clear(marks) -- (those shown fade out by themselves)
				busy = true
			end
			local at = cam.CFrame.Position
			local look = flat(cam.CFrame.LookVector)
			look = if look.Magnitude > 0.05 then look.Unit else Vector3.zero
			local night = math.clamp((0.55 - WorldFx.daylight) / 0.35, 0, 1)
			local k = (1 - NIGHT * night) * (1 - WET * math.clamp(Driving.wet or 0, 0, 1))
			if not busy and (at - lastAt).Magnitude < 3 and look:Dot(lastLook) > 0.995 and math.abs(k - lastK) < 0.02 then
				continue -- (standing still: nothing to do)
			end
			lastAt, lastLook, lastK, busy = at, look, k, false
			beat += 1
			local now = os.clock()

			-- what is near, and how strong at each end
			local far, most, behind = if low then REACH_LOW else REACH, if low then COUNT_LOW else COUNT, if low then BEHIND_LOW else BEHIND
			reach = math.min(reach, far)
			local measures, filled, wanted, free, used = MEASURES, false, 0, 1, 0
			for _, s in slots do
				used += if s.mark then 1 else 0
			end
			local function fade(p: Vector3): number
				return math.clamp((reach - flat(p - at).Magnitude) / FADE, 0, 1)
			end
			for cx = math.floor((at.X - reach) / CELL), math.floor((at.X + reach) / CELL) do
				for cz = math.floor((at.Z - reach) / CELL), math.floor((at.Z + reach) / CELL) do
					local key = cellKey(cx, cz)
					if runs[key] and not marks[key] then
						if filled then
							busy = true
							continue -- (one new cell a look)
						end
						filled = true
						fill(key)
					end
					for _, m in marks[key] or {} do
						local v = m.c - at
						if m.shape == false or math.abs(v.Y) > 70 then
							continue
						end
						v = flat(v)
						local away = v.Magnitude - m.r
						if away > reach or (away > behind and v:Dot(look) < -30) then
							continue
						end
						local k0, k1 = fade(m.a), fade(m.b)
						if k0 <= 0 and k1 <= 0 then
							continue
						end
						if m.shape == nil then
							busy = true
							if measures <= 0 or now < m.nextTry then
								continue
							end
							measures -= if m.kind == "cut" then 3 else 1
							m.tries += 1
							m.nextTry = now + 1.5 * m.tries -- (the road may still be streaming in)
							local shape = shapeOf(m)
							if shape then
								m.shape = shape
							elseif m.tries >= 8 then
								m.shape = false
							end
							if not shape then
								continue
							end
						end
						wanted += 1
						m.beat = beat
						local s: Slot? = m.slot
						if not s and used < most then
							while free <= COUNT and slots[free].mark do
								free += 1
							end
							s = slots[free]
							if s then
								place(s, m)
								used += 1
							end
						end
						if s then
							s.w0, s.w1 = k0 * k * m.strength * m.e0, k1 * k * m.strength * m.e1
						end
					end
				end
			end
			-- too many: look less far, until they fit
			if wanted > most then
				reach = math.max(reach * 0.93, REACH_MIN)
				busy = true
			elseif wanted < most * 0.8 and reach < far then
				reach = math.min(reach * 1.04, far)
				busy = true
			end

			for _, s in slots do
				local m = s.mark
				if m then
					local w0, w1 = s.w0, s.w1
					if m.beat ~= beat then
						w0, w1 = 0, 0
					end
					show(s, s.k0 + math.clamp(w0 - s.k0, -STEP, STEP), s.k1 + math.clamp(w1 - s.k1, -STEP, STEP))
					if m.beat ~= beat and s.k0 <= 0 and s.k1 <= 0 then
						m.slot = nil
						s.mark = nil
					elseif math.abs(s.k0 - w0) > 0.001 or math.abs(s.k1 - w1) > 0.001 then
						busy = true
					end
				end
			end
			if now > cleanAt then
				cleanAt = now + 10
				for key in marks do
					local mid = Vector3.new((key // 4096 + 0.5) * CELL, 0, (key % 4096 + 0.5) * CELL)
					if flat(mid - at).Magnitude > 1000 then
						marks[key] = nil
					end
				end
			end
		end
	end)
end

return RoadWear
