--[[
	YangonRoadside (client, 2026-11-25): the street dressing of real daytime Yangon (vault "2026-11-23 Real Yangon by day -
	clip study": item 1 "every city frame has them", item 2 toddy palm avenues, item 8 billboards; clips 0929-0934).

	  * main roads (RivieraTraffic's lanes, the outermost lane of each road and way): a concrete pole every EVERY studs on
	    the kerb side, black-white banded foot, thick black cable bundles sagging from pole to pole, now and then wires
	    across the road, a junction box / coil of spare cable / transformer; a white LED lamp arm on every pole (27 Nov,
	    was every second: real lamps stand 30-40 m apart; roads without a planted median: Pyay Road's median has its own
	    lamps).
	  * flyover decks (27 Nov, clips 0800 / 0807: single-arm cold-white lamps on the parapet line): a galvanised lamp
	    post on the parapet at each pole spot of a deck lane, in every district (P1's kit has none on decks); no wires.
	  * side streets (road collision boxes RoadBox "R" with no traffic lane in them): a pole on one side every SIDE_CELL
	    studs, one wire and two bundles to the next pole along the street, a white lamp on every pole (owner, 27 Nov:
	    "irl, night lights are white, not dim"; was amber on every second pole). A pole whose lamp arm would touch
	    something keeps standing without its lamp.
	  * at big signalled junctions (4+ approaches, 4+ lanes): a camera gantry over the widest approach, 3-4 cameras
	    (clips 0929: 4 cameras, 0930: 3).
	  * round real construction sites (OSM landuse / building = construction): blue sheet hoarding.
	  * billboards (24 Dec, owner: "they stand out because its so bad", "some billboards are on roads and overhead
	    roads"): real steel boards with printed ads (ReplicatedStorage.RoadsideKit Billboard_L / Billboard_S, put there by
	    tools/yangon/Billboards2.luau) on the fixed list BOARDS, every place proved off all roads, decks, lanes, trees and
	    walls by tools/yangon/billboards/ (rule.py) and by rays in Studio; asked again here before a board is built
	    (boardClear). Floodlit at night near the camera. No kit in the place = no boards.
	  * medians at least PALM_MEDIAN wide (the gap between the two ways' inner lanes): a row of toddy (palmyra) palms
	    down the middle, clip 0930.

	Nothing is placed on a road, median kerb, deck or building, inside a signalled junction, or where it would touch any
	other visible part: the client-built kit (buildings' balconies, walls and trees in workspace.YgnKitNear: CanQuery is
	off there, so they are tested point by point against each part's box), parks, landmarks, edge greenery, medians and
	signals. A wire that would touch one is left out. A chunk waits until the kit tiles round it are built (attribute
	Built). Districts whose street layer already has poles and cables (ReplicatedStorage.YgnKit.Data_<d>S, P1) are
	skipped. Built only within LOAD studs of the camera, taken down past DROP. Visual only: no collision, no rays, no
	touches, no shadows. Wires are Beams (no parts).

	YangonRoadside.start(qualityScale)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RivieraTraffic = require(Shared:WaitForChild("RivieraTraffic"))
local Config = require(Shared:WaitForChild("Config"))
local LampPools = require(script.Parent:WaitForChild("LampPools"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))
local CalmBoxes = require(script.Parent:WaitForChild("CalmBoxes"))

local YangonRoadside = {}

local LOAD, DROP = 480, 640
local CHUNK = 192
local MH_EVERY, MH_END, MH_JUNCTION = 230, 60, 70 -- manholes: studs apart along a lane, kept off lane ends and junctions
-- (27 Nov, owner: "there is a random rusted metal plate on the road, irl there isnt anything on the road") no covers
local MANHOLES = false
local outerPts: { [string]: { any } } = {} -- 64-stud cells -> outer-lane points { p, dir } (bus stops snap to them)
local EVERY = 105 -- studs between main-road poles (35 m)
local SIDE_CELL = 96 -- one side-street pole per cell of this size (CHUNK is a multiple of it)
local PALM_MEDIAN = 15 -- medians at least this wide (5 m) get toddy palms
local PALM_EVERY = 30 -- studs between palms (10 m)
local PALM_H = 45 -- trunk height (15 m)
local POLE_H = 27 -- 9 m
local BAND_H = 1.1
local W = 0.95 -- pole width
local TILE = 256 -- the kit's tile size
local CELL = 16 -- the blocker grid
local CONCRETE = Color3.fromRGB(150, 148, 142)
local BLACK, WHITE = Color3.fromRGB(24, 24, 26), Color3.fromRGB(228, 228, 224)
local CABLE = Color3.fromRGB(20, 20, 22)
local BUNDLE = "rbxassetid://137913827482688" -- tools/yangon/city/kit_tone.py
local BOXGREY = Color3.fromRGB(120, 124, 126)
local GALV = Color3.fromRGB(170, 174, 178)
local NL = Config.NightLamps
local NO_LAMPS = { ["Pyay Road"] = true, ["Kabar Aye Pagoda Road"] = true } -- their planted medians have lamps

local function baseRoad(name: string?): string
	return (string.gsub(name or "", "%s*#%d+$", ""))
end

local function part(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, shape: Enum.PartType?): BasePart
	local p = Instance.new("Part")
	if shape then
		p.Shape = shape
	end
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Parent = parent
	return p
end

local function isNight(): boolean
	local t = Lighting.ClockTime
	return t < 6.2 or t > 17.8
end

-- the camera gantries' space, known from the plan (before anything is built): wires and poles keep out of it
local gantryReg: { [string]: { Vector3 } } = {}
local function gantryAdd(p: Vector3)
	local k = math.floor(p.X / 32) .. "," .. math.floor(p.Z / 32)
	gantryReg[k] = gantryReg[k] or {}
	table.insert(gantryReg[k], p)
end
local function nearGantry(p: Vector3, r: number): boolean
	for dx = -1, 1 do
		for dz = -1, 1 do
			for _, q in gantryReg[(math.floor(p.X / 32) + dx) .. "," .. (math.floor(p.Z / 32) + dz)] or {} do
				if (q - p).Magnitude < r then
					return true
				end
			end
		end
	end
	return false
end

local GANTRY_BACK, GANTRY_SIDE, GANTRY_H = 30, 13, 20 -- studs before the stop line, out from the outer lane, arm height

---------------------------------------------------------------------
-- the plan: main-road poles from the lanes
---------------------------------------------------------------------
-- poles: id -> { pos (lane-derived), right (towards the kerb), dir, road, way, chunk, prev (id along the run), cross (id across) }
local function plan(g, skipTile: (number, number) -> boolean)
	local poles = {}
	local chunks: { [string]: any } = {} -- key -> { p = pole ids, b = boards, palms, gantries, gates, hoard }
	local laneGrid: { [string]: { Vector3 } } = {} -- every lane point, 48-stud cells (side streets are where none is)
	local outer: { [string]: number } = {}
	for _, l in g.lanesData do
		if l.yangon and not l.skip then
			local k = l.road .. "|" .. l.way
			if (outer[k] or 0) < l.lane then
				outer[k] = l.lane
			end
		end
	end
	local junctions = {}
	local seen = {}
	for _, s in g.signals or {} do
		if not seen[s.i] then
			seen[s.i] = true
			table.insert(junctions, { c = s.center, r = s.radius + 18, u = s.dir })
		end
	end
	local function inJunction(p: Vector3): boolean
		for _, j in junctions do
			if Vector3.new(p.X - j.c.X, 0, p.Z - j.c.Z).Magnitude < j.r then
				return true
			end
		end
		return false
	end
	local byRoad: { [string]: { number } } = {}
	for li, l in g.lanesData do
		if li % 150 == 0 then
			task.wait() -- (Play, 25 Nov: the whole plan in one go was a 0.4 s hitch at start)
		end
		if l.yangon and not l.skip then
			for k = 1, #l.pts // 3 do
				local p = Vector3.new(l.pts[3 * k - 2], l.pts[3 * k - 1], l.pts[3 * k])
				local key = math.floor(p.X / 48) .. "," .. math.floor(p.Z / 48)
				laneGrid[key] = laneGrid[key] or {}
				table.insert(laneGrid[key], p)
			end
		end
		if l.yangon and not l.skip and l.lane == outer[l.road .. "|" .. l.way] then
			local n = #l.pts // 3
			-- (27 Nov) the outer lanes' points with their direction: bus stops snap to them
			for k = 1, n - 1 do
				local p = Vector3.new(l.pts[3 * k - 2], l.pts[3 * k - 1], l.pts[3 * k])
				local d = Vector3.new(l.pts[3 * k + 1] - p.X, 0, l.pts[3 * k + 3] - p.Z)
				if d.Magnitude > 0.01 then
					local key = math.floor(p.X / 64) .. "," .. math.floor(p.Z / 64)
					outerPts[key] = outerPts[key] or {}
					table.insert(outerPts[key], { p = p, dir = d.Unit })
				end
			end
			local prevP: Vector3? = nil
			local acc = (string.len(l.road) * 37) % EVERY -- both sides of a road don't line up
			local last: number? = nil
			for k = 1, n do
				local p = Vector3.new(l.pts[3 * k - 2], l.pts[3 * k - 1], l.pts[3 * k])
				if prevP then
					local seg = Vector3.new(p.X - prevP.X, 0, p.Z - prevP.Z)
					local len = seg.Magnitude
					if len > 0.01 then
						local dir = seg.Unit
						local t = 0
						while acc + (len - t) >= EVERY do
							t += EVERY - acc
							acc = 0
							local at = prevP:Lerp(p, t / len)
							local right = dir:Cross(Vector3.yAxis)
							local pos = at + right * 10.5
							local tx, tz = math.floor(pos.X / TILE), math.floor(pos.Z / TILE)
							-- (27 Nov) in a district whose kit has its own poles, the spot is kept only for a flyover lamp
							-- post (deckOnly: resolve() never stands a pole there, no wires, no board)
							local skip = skipTile(tx, tz)
							if inJunction(pos) then
								last = nil
							else
								local id = #poles + 1
								local key = math.floor(pos.X / CHUNK) .. "," .. math.floor(pos.Z / CHUNK)
								poles[id] = { pos = pos, right = right, dir = dir, road = baseRoad(l.road), way = l.way, chunk = key, prev = if skip then nil else last, deckOnly = skip or nil }
								chunks[key] = chunks[key] or { p = {}, b = {} }
								table.insert(chunks[key].p, id)
								if not skip then
									byRoad[baseRoad(l.road)] = byRoad[baseRoad(l.road)] or {}
									table.insert(byRoad[baseRoad(l.road)], id)
								end
								last = if skip then nil else id
							end
						end
						acc += len - t
					end
				end
				prevP = p
			end
		end
	end
	-- every third pole on way 1 gets wires across the road to the nearest pole of the other way
	for _, ids in byRoad do
		local count = 0
		for _, id in ids do
			local a = poles[id]
			if a.way == 1 then
				count += 1
				if count % 3 == 0 then
					local best, bd = nil, 95
					for _, jd in ids do
						local b = poles[jd]
						if b.way ~= 1 then
							local d = Vector3.new(b.pos.X - a.pos.X, 0, b.pos.Z - a.pos.Z).Magnitude
							if d < bd and d > 20 and math.abs(b.pos.Y - a.pos.Y) < 8 then
								best, bd = jd, d
							end
						end
					end
					a.cross = best
				end
			end
		end
	end
	-- toddy palm spots: the middle of a median at least PALM_MEDIAN wide (between the two ways' inner lanes, a lane
	-- being 12 wide), every PALM_EVERY studs, not in a junction
	local back: { [string]: { Vector3 } } = {}
	for _, l in g.lanesData do
		if l.yangon and not l.skip and l.way == -1 and l.lane == 1 then
			for k = 1, #l.pts // 3 do
				local q = Vector3.new(l.pts[3 * k - 2], l.pts[3 * k - 1], l.pts[3 * k])
				local key = baseRoad(l.road) .. "|" .. math.floor(q.X / 64) .. "," .. math.floor(q.Z / 64)
				back[key] = back[key] or {}
				table.insert(back[key], q)
			end
		end
	end
	for li, l in g.lanesData do
		if li % 300 == 0 then
			task.wait()
		end
		if l.yangon and not l.skip and l.way == 1 and l.lane == 1 then
			local road = baseRoad(l.road)
			local acc = 0
			local prevP: Vector3? = nil
			for k = 1, #l.pts // 3 do
				local p = Vector3.new(l.pts[3 * k - 2], l.pts[3 * k - 1], l.pts[3 * k])
				if prevP then
					acc += Vector3.new(p.X - prevP.X, 0, p.Z - prevP.Z).Magnitude
				end
				prevP = p
				if acc >= PALM_EVERY then
					acc = 0
					local best, bd = nil, math.huge
					local cx, cz = math.floor(p.X / 64), math.floor(p.Z / 64)
					for dx = -1, 1 do
						for dz = -1, 1 do
							for _, q in back[road .. "|" .. (cx + dx) .. "," .. (cz + dz)] or {} do
								local d = Vector3.new(q.X - p.X, 0, q.Z - p.Z).Magnitude
								if d < bd and math.abs(q.Y - p.Y) < 4 then
									best, bd = q, d
								end
							end
						end
					end
					if best and bd >= 12 + PALM_MEDIAN and bd <= 60 then
						local mid = (p + best) / 2
						if not inJunction(mid) then
							local key = math.floor(mid.X / CHUNK) .. "," .. math.floor(mid.Z / CHUNK)
							chunks[key] = chunks[key] or { p = {}, b = {} }
							chunks[key].palms = chunks[key].palms or {}
							table.insert(chunks[key].palms, mid)
						end
					end
				end
			end
		end
	end
	-- camera gantries: at junctions with 4+ approaches, over the approach with the most lanes (4+)
	local appr: { [string]: any } = {}
	local byJ: { [number]: { any } } = {}
	for _, sg in g.signals or {} do
		local ang = math.atan2(sg.dir.X, sg.dir.Z)
		local key = sg.i .. ":" .. (math.floor((ang + math.pi) / (math.pi / 6) + 0.5) % 12)
		local a = appr[key]
		if not a then
			a = { i = sg.i, dir = Vector3.new(sg.dir.X, 0, sg.dir.Z).Unit, pts = {} }
			appr[key] = a
			byJ[sg.i] = byJ[sg.i] or {}
			table.insert(byJ[sg.i], a)
		end
		table.insert(a.pts, sg.pos)
	end
	for _, list in byJ do
		if #list >= 4 then
			local best
			for _, a in list do
				if #a.pts >= 4 and (not best or #a.pts > #best.pts) then
					best = a
				end
			end
			if best then
				local right = best.dir:Cross(Vector3.yAxis)
				local outer, inner = best.pts[1], best.pts[1]
				for _, q in best.pts do
					if q:Dot(right) > outer:Dot(right) then
						outer = q
					end
					if q:Dot(right) < inner:Dot(right) then
						inner = q
					end
				end
				local base = outer + right * GANTRY_SIDE - best.dir * GANTRY_BACK
				local reach = math.clamp((base - (outer + inner) / 2):Dot(right) + 6, 14, 52)
				local gt = { base = base, dir = best.dir, right = right, reach = reach, cams = 3 + best.i % 2 }
				local key = math.floor(base.X / CHUNK) .. "," .. math.floor(base.Z / CHUNK)
				chunks[key] = chunks[key] or { p = {}, b = {} }
				chunks[key].gantries = chunks[key].gantries or {}
				table.insert(chunks[key].gantries, gt)
				for y = 0, GANTRY_H + 1, 2 do
					gantryAdd(base + Vector3.new(0, y + 0.5, 0))
				end
				for d = 0, reach, 2 do
					gantryAdd(base + Vector3.new(0, GANTRY_H, 0) - right * d)
					gantryAdd(base + Vector3.new(0, GANTRY_H - 1.5, 0) - right * d)
				end
			end
		end
	end
	-- (27 Nov, TorqX street-level gap) manhole covers: one every MH_EVERY studs along each main-road lane (offset by
	-- lane), in a wheel track, never within MH_END of a lane's ends or MH_JUNCTION of a signalled junction's edge (zebras,
	-- stop lines and arrows are there). Every district, P1 too (its street layer has none).
	for li, l in (if MANHOLES then g.lanesData else {}) do -- (24 Dec) off = not planned either (phone memory)
		if li % 300 == 0 then
			task.wait()
		end
		if l.yangon and not l.skip then
			local n = #l.pts // 3
			local total = 0
			for k = 2, n do
				total += Vector3.new(l.pts[3 * k - 2] - l.pts[3 * k - 5], 0, l.pts[3 * k] - l.pts[3 * k - 3]).Magnitude
			end
			local acc = (li * 53) % MH_EVERY
			local run = 0
			for k = 2, n do
				local a = Vector3.new(l.pts[3 * k - 5], l.pts[3 * k - 4], l.pts[3 * k - 3])
				local b = Vector3.new(l.pts[3 * k - 2], l.pts[3 * k - 1], l.pts[3 * k])
				local seg = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
				local len = seg.Magnitude
				if len > 0.01 then
					local t = 0
					while acc + (len - t) >= MH_EVERY do
						t += MH_EVERY - acc
						acc = 0
						local s = run + t
						if s > MH_END and s < total - MH_END then
							local dir = seg.Unit
							local at = a:Lerp(b, t / len) + dir:Cross(Vector3.yAxis) * (if (li + k) % 2 == 0 then 2.6 else -2.6)
							local near = false
							for _, j in junctions do
								if Vector3.new(at.X - j.c.X, 0, at.Z - j.c.Z).Magnitude < j.r + MH_JUNCTION then
									near = true
									break
								end
							end
							if not near then
								local key = math.floor(at.X / CHUNK) .. "," .. math.floor(at.Z / CHUNK)
								chunks[key] = chunks[key] or { p = {}, b = {} }
								chunks[key].mh = chunks[key].mh or {}
								table.insert(chunks[key].mh, { at = at, n = li + k })
							end
						end
					end
					acc += len - t
					run += len
				end
			end
		end
	end
	return poles, chunks, laneGrid, inJunction, junctions
end

---------------------------------------------------------------------
-- what else is there: the parts nothing may touch
---------------------------------------------------------------------
local kitFolder: Instance? = nil
local kitTiles: { [string]: number } = {} -- tile names ("i_j" and "Si_j") that have kit data -> YangonKitStream's build radius
-- (25 Dec) where the camera is and will be, and the Render distance: which tiles YangonKitStream builds at all (the loop sets them)
local viewAt, viewAhead, viewMult = Vector3.zero, Vector3.zero, 1
local tileIndex = setmetatable({}, { __mode = "k" }) -- kit tile folder -> { [cellKey]: { BasePart } }
local staticIndex: { [string]: { BasePart } } = {}
local staticSeen = setmetatable({}, { __mode = "k" })

local function cellKey(x: number, z: number): string
	return math.floor(x / CELL) .. "," .. math.floor(z / CELL)
end

local function addPart(cells, q: BasePart, maxExt: number?)
	if q.Transparency >= 1 or math.max(q.Size.X, q.Size.Y, q.Size.Z) < 0.5 then
		return
	end
	local cf, h = q.CFrame, q.Size * 0.5
	local ex = math.abs(cf.RightVector.X) * h.X + math.abs(cf.UpVector.X) * h.Y + math.abs(cf.LookVector.X) * h.Z + 2
	local ez = math.abs(cf.RightVector.Z) * h.X + math.abs(cf.UpVector.Z) * h.Y + math.abs(cf.LookVector.Z) * h.Z + 2
	local p = cf.Position
	if ex > (maxExt or 120) or ez > (maxExt or 120) then
		return -- (a huge box: ground plates and landmark walls; their collision boxes are found by solidAt)
	end
	for gx = math.floor((p.X - ex) / CELL), math.floor((p.X + ex) / CELL) do
		for gz = math.floor((p.Z - ez) / CELL), math.floor((p.Z + ez) / CELL) do
			local k = gx .. "," .. gz
			local list = cells[k]
			if not list then
				list = {}
				cells[k] = list
			end
			table.insert(list, q)
		end
	end
end

local function indexOf(f: Instance)
	local cells = tileIndex[f]
	if cells then
		return cells
	end
	cells = {}
	local n = 0
	for _, q in f:GetDescendants() do
		if q:IsA("BasePart") then
			addPart(cells, q)
			n += 1
			if n % 2000 == 0 then
				task.wait()
			end
		end
	end
	tileIndex[f] = cells
	return cells
end

local function watchStatic(f: Instance)
	local function add(q)
		if q:IsA("BasePart") and not staticSeen[q] then
			staticSeen[q] = true
			addPart(staticIndex, q, 60)
		end
	end
	local n = 0
	for _, q in f:GetDescendants() do
		add(q)
		n += 1
		if n % 3000 == 0 then
			task.wait()
		end
	end
	f.DescendantAdded:Connect(add)
end

-- every kit tile under the box has been built (or has no data). (25 Dec) On Low and Medium render distance tiles further
-- off are never built, so waiting for them left most phones without poles, lamps and bus stops: there a tile out of reach
-- is not waited for, except the block's own
local function kitReady(x0: number, z0: number, x1: number, z1: number): boolean
	local near = kitFolder or workspace:FindFirstChild("YgnKitNear")
	kitFolder = near
	local oi, oj = math.floor((x0 + x1) / 2 / TILE), math.floor((z0 + z1) / 2 / TILE)
	for i = math.floor(x0 / TILE), math.floor(x1 / TILE) do
		for j = math.floor(z0 / TILE), math.floor(z1 / TILE) do
			for _, pre in { "", "S" } do
				local name = pre .. i .. "_" .. j
				local load = kitTiles[name]
				if load then
					local f = near and near:FindFirstChild(name)
					if not f or not f:GetAttribute("Built") then
						local mx, mz = (i + 0.5) * TILE, (j + 0.5) * TILE
						local d = math.min(
							Vector3.new(mx - viewAt.X, 0, mz - viewAt.Z).Magnitude,
							Vector3.new(mx - viewAhead.X, 0, mz - viewAhead.Z).Magnitude
						)
						-- (30 inside its edge: YangonKitStream looks again only after 24 studs)
						if viewMult >= 1 or d < load * viewMult - 30 or (i == oi and j == oj) then
							return false
						end
					end
				end
			end
		end
	end
	return true
end

-- the blockers round a box: kit tiles (indexed once each), the static map folders, the built medians and signals
local function blockersFor(x0: number, z0: number, x1: number, z1: number)
	local sets = { staticIndex }
	local near = kitFolder
	if near then
		for i = math.floor(x0 / TILE), math.floor(x1 / TILE) do
			for j = math.floor(z0 / TILE), math.floor(z1 / TILE) do
				for _, pre in { "", "S" } do
					local f = near:FindFirstChild(pre .. i .. "_" .. j)
					if f and f:GetAttribute("Built") then -- (its index is kept, so never of a half-built tile)
						table.insert(sets, indexOf(f))
					end
				end
			end
		end
	end
	local dyn = {}
	for _, n in { "YangonMedians", "YangonSignals" } do
		local f = workspace:FindFirstChild(n)
		if f then
			for _, m in f:GetChildren() do
				local ok, cf, size = pcall(function()
					return (m :: Model):GetBoundingBox()
				end)
				if ok and cf.X + size.X > x0 - 60 and cf.X - size.X < x1 + 60 and cf.Z + size.Z > z0 - 60 and cf.Z - size.Z < z1 + 60 then
					for _, q in m:GetDescendants() do
						if q:IsA("BasePart") then
							addPart(dyn, q)
						end
					end
				end
			end
		end
	end
	table.insert(sets, dyn)
	return sets
end

local function blocked(sets, p: Vector3, margin: number): boolean
	local k = cellKey(p.X, p.Z)
	for _, cells in sets do
		local list = cells[k]
		if list then
			for _, q in list do
				if q.Parent then
					local lp = q.CFrame:PointToObjectSpace(p)
					local h = q.Size
					if math.abs(lp.X) < h.X * 0.5 + margin and math.abs(lp.Y) < h.Y * 0.5 + margin and math.abs(lp.Z) < h.Z * 0.5 + margin then
						return true
					end
				end
			end
		end
	end
	return false
end

-- my own things other chunks must keep clear of: palm trunks and the wires across roads (flat 32-stud grid)
local palmReg: { [string]: { any } } = {} -- { pos, chunk key }
local crossReg: { [string]: { any } } = {}
local function regKey(x: number, z: number): string
	return math.floor(x / 32) .. "," .. math.floor(z / 32)
end
local function regAdd(reg, p: Vector3, owner: string)
	local k = regKey(p.X, p.Z)
	reg[k] = reg[k] or {}
	table.insert(reg[k], { p, owner })
end
local poleReg: { [string]: { any } } = {} -- my built poles' bases
local stopReg: { [string]: { any } } = {} -- (27 Nov) my built bus stops' footprint points (poles keep off them)
local wireReg: { [string]: { any } } = {} -- my built wires' points
local function regPurge(owner: string)
	for _, reg in { palmReg, crossReg, poleReg, wireReg, stopReg } do
		for _, list in reg do
			for i = #list, 1, -1 do
				if list[i][2] == owner then
					table.remove(list, i)
				end
			end
		end
	end
end
local function nearPalm(p: Vector3, r: number): boolean
	for dx = -1, 1 do
		for dz = -1, 1 do
			for _, e in palmReg[(math.floor(p.X / 32) + dx) .. "," .. (math.floor(p.Z / 32) + dz)] or {} do
				local q = e[1]
				if Vector3.new(p.X - q.X, 0, p.Z - q.Z).Magnitude < r and p.Y > q.Y - 1 and p.Y < q.Y + PALM_H + 12 then
					return true
				end
			end
		end
	end
	return false
end
local function nearPole(p: Vector3, r: number): boolean
	for dx = -1, 1 do
		for dz = -1, 1 do
			for _, e in poleReg[(math.floor(p.X / 32) + dx) .. "," .. (math.floor(p.Z / 32) + dz)] or {} do
				local q = e[1]
				if Vector3.new(p.X - q.X, 0, p.Z - q.Z).Magnitude < r and p.Y > q.Y - 1 and p.Y < q.Y + POLE_H + 1 then
					return true
				end
			end
		end
	end
	return false
end
local function nearWire(p: Vector3, r: number): boolean
	for dx = -1, 1 do
		for dz = -1, 1 do
			for _, e in wireReg[(math.floor(p.X / 32) + dx) .. "," .. (math.floor(p.Z / 32) + dz)] or {} do
				if (e[1] - p).Magnitude < r then
					return true
				end
			end
		end
	end
	return false
end
-- any of my wires passing through a pole's column (flat distance, the pole's height)
local function wireInColumn(base: Vector3, r: number): boolean
	for dx = -1, 1 do
		for dz = -1, 1 do
			for _, e in wireReg[(math.floor(base.X / 32) + dx) .. "," .. (math.floor(base.Z / 32) + dz)] or {} do
				local q = e[1]
				if q.Y > base.Y and q.Y < base.Y + POLE_H + 1.5 and Vector3.new(q.X - base.X, 0, q.Z - base.Z).Magnitude < r then
					return true
				end
			end
		end
	end
	return false
end
local function nearCross(p: Vector3, r: number): boolean
	for dx = -1, 1 do
		for dz = -1, 1 do
			for _, e in crossReg[(math.floor(p.X / 32) + dx) .. "," .. (math.floor(p.Z / 32) + dz)] or {} do
				if (e[1] - p).Magnitude < r then
					return true
				end
			end
		end
	end
	return false
end

-- a point within r (3D) of one of my bus stops' footprint points
local function nearStop(p: Vector3, r: number): boolean
	for dx = -1, 1 do
		for dz = -1, 1 do
			for _, e in stopReg[(math.floor(p.X / 32) + dx) .. "," .. (math.floor(p.Z / 32) + dz)] or {} do
				if (e[1] - p).Magnitude < r then
					return true
				end
			end
		end
	end
	return false
end

---------------------------------------------------------------------
-- building
---------------------------------------------------------------------
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
local overlap = OverlapParams.new()
overlap.FilterType = Enum.RaycastFilterType.Include

local function mapParts()
	local root = Config.mapRoot and Config.mapRoot()
	local roads = root and root:FindFirstChild("Roads")
	local collide = roads and roads:FindFirstChild("Collide")
	return root, collide
end

-- the ground under a spot: its height and kind ("P" pavement, "T" terrain, else the RoadBox letter or nil)
local function ground(at: Vector3): (number?, string?)
	local _, collide = mapParts()
	if not collide then
		return nil, nil
	end
	rayParams.FilterDescendantsInstances = { collide, workspace.Terrain }
	-- (a flat map point, Y = 0: the OSM gates and sites) from high up: the top surface there
	local hit = if at.Y == 0
		then workspace:Raycast(at + Vector3.new(0, 600, 0), Vector3.new(0, -1200, 0), rayParams)
		else workspace:Raycast(at + Vector3.new(0, 14, 0), Vector3.new(0, -30, 0), rayParams)
	if not hit then
		return nil, nil
	end
	if hit.Instance == workspace.Terrain then
		return hit.Position.Y, "T"
	end
	return hit.Position.Y, hit.Instance:GetAttribute("RoadBox")
end

-- the shells and other query-able map parts (buildings' collision and roofs, landmarks' collision ...)
local function solidList(): { Instance }?
	local root = mapParts()
	if not root then
		return nil
	end
	local list = {}
	for _, n in { "Buildings", "Landmarks", "Parks", "Pagodas", "CarCare", "Sites", "Green" } do
		local f = root:FindFirstChild(n)
		if f then
			table.insert(list, f)
		end
	end
	return list
end
local function solidAt(box: CFrame, size: Vector3): boolean
	local list = solidList()
	if not list then
		return true
	end
	overlap.FilterDescendantsInstances = list
	return #workspace:GetPartBoundsInBox(box, size, overlap) > 0
end

-- (29 Dec, owner: "i still see cable wires and trees on the overhead bridges intersecting") is there a road in the air over
-- this spot, lower than h? r = how far round it (a crown, an arm)
local AROUND = { Vector3.zero, Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis }
local function roadOver(base: Vector3, h: number, r: number): boolean
	local _, collide = mapParts()
	if not collide then
		return false
	end
	rayParams.FilterDescendantsInstances = { collide }
	for _, o in AROUND do
		local hit = workspace:Raycast(base + o * r + Vector3.new(0, 4, 0), Vector3.new(0, h, 0), rayParams)
		if hit and hit.Position.Y - base.Y > 5 then
			return true
		end
	end
	return false
end
-- a wire at q passes through a raised road or hangs low over one (over the street itself it has 18 studs or more)
local WIRE_FREE = 14
local function roadAtWire(q: Vector3): boolean
	local _, collide = mapParts()
	if not collide then
		return false
	end
	rayParams.FilterDescendantsInstances = { collide }
	local hit = workspace:Raycast(q + Vector3.new(0, 5, 0), Vector3.new(0, -5 - WIRE_FREE, 0), rayParams)
	local kind = hit and hit.Instance:GetAttribute("RoadBox")
	return kind == "R" or kind == "D"
end

-- a pole standing at base is clear of everything (own lamp arm included when lampDir is given)
local function poleClear(sets, base: Vector3, lampDir: Vector3?): boolean
	if roadOver(base, POLE_H + 3, 3) or (lampDir and roadOver(base + lampDir * 8, POLE_H + 3, 1)) then
		return false
	end
	if solidAt(CFrame.new(base + Vector3.new(0, POLE_H / 2 + 0.2, 0)), Vector3.new(W + 0.6, POLE_H, W + 0.6)) then
		return false
	end
	for y = 1.5, POLE_H + 1, 2 do
		local p = base + Vector3.new(0, y, 0)
		if blocked(sets, p, W / 2 + 0.25) or nearPalm(p, 2.5) or nearGantry(p, 2) or nearWire(p, W / 2 + 0.5) or nearStop(p, 1.6) then
			return false
		end
	end
	if nearPole(base + Vector3.new(0, 1, 0), 6) or wireInColumn(base, W / 2 + 0.6) then
		return false
	end
	-- the top arm (5 long along the road, either way round): its ends
	for _, d in { Vector3.xAxis, Vector3.zAxis } do
		for sgn = -1, 1, 2 do
			if blocked(sets, base + Vector3.new(0, POLE_H + 0.2, 0) + d * (2.6 * sgn), 0.4) then
				return false
			end
		end
	end
	if lampDir then
		for d = 1, 8, 1.5 do
			if blocked(sets, base + Vector3.new(0, POLE_H - 1.5, 0) + lampDir * d, 0.5) then
				return false
			end
		end
	end
	return true
end

-- (owner via coordinator, 25 Nov: "keep poles off corner islands and small traffic islands") a pole spot must have
-- land behind it, away from the street: an island has road there
local function backed(at: Vector3, out: Vector3): boolean
	for _, d in { 6, 12, 18 } do
		local _, kind = ground(at + out * d)
		if kind == "R" or kind == "D" or kind == "M" then
			return false
		end
	end
	return true
end

-- (1 Jan 2027: 6 and more: where the road is wider than its lanes every spot lay on asphalt, so Strand Road had no lamp at all)
local OFFS = { 0, -1.5, 1.5, 3, 4.5, 6, 8, 10, 12.5, 15 }
local DARK_R = 75 -- (1 Jan 2027) and any other main road where neither its pole nor another lamp stands within this
local GAP_R = 50 -- (28 Nov) a NO_LAMPS road gets a lamp where none stands within this (see gapLampSpot)
local function lampNear(at: Vector3, r: number, m: Instance?): boolean
	local function close(q: Vector3): boolean
		return Vector3.new(q.X - at.X, 0, q.Z - at.Z).Magnitude < r and math.abs(q.Y - at.Y) < 60
	end
	for _, h in CollectionService:GetTagged("LampGlow") do
		if h:IsA("BasePart") and h:IsDescendantOf(workspace) and close(h.Position) then
			return true
		end
	end
	for _, h in if m then m:GetDescendants() else {} do
		if h:IsA("BasePart") and h:HasTag("LampGlow") and close(h.Position) then
			return true
		end
	end
	return false
end
-- resolved pole spots (main-road poles): id -> base | false; nil = not known yet (kit round it not built)
local resolved: { [number]: Vector3 | false } = {}
local unlit: { [number]: boolean } = {} -- (27 Nov) resolved poles that stand without a lamp
local function resolve(poles, id: number, sets): Vector3?
	local r = resolved[id]
	if r ~= nil then
		return r or nil
	end
	local p = poles[id]
	-- the lane under the spot must not be a deck (no poles on flyovers: deckSpot puts lamp posts there); deck-only
	-- spots (districts whose kit has its own poles) stop here
	local _, under = ground(p.pos - p.right * 10.5)
	if under == "D" or p.deckOnly then
		resolved[id] = false
		return nil
	end
	-- (28 Nov) a NO_LAMPS road's pole carries a lamp too where no median / kit lamp stands near (Kabar Aye was dark)
	local lamp = if not NO_LAMPS[p.road] or not lampNear(p.pos - p.right * 6, GAP_R) then -p.right else nil
	-- (27 Nov) a lamp on every pole; where the arm would touch something the pole stands without one (unlit)
	for pass = 1, if lamp then 2 else 1 do
		for _, off in OFFS do
			for _, along in { 0, 6, -6, 12, -12 } do
				local at = p.pos + p.right * off + p.dir * along
				local y, kind = ground(at)
				if y and (kind == "P" or kind == "T") and backed(at, p.right) then
					local base = Vector3.new(at.X, y, at.Z)
					if poleClear(sets, base, if pass == 1 then lamp else nil) then
						resolved[id] = base
						unlit[id] = pass == 2 or lamp == nil
						regAdd(poleReg, base, "") -- (kept for good: resolved spots never change)
						return base
					end
				end
			end
		end
	end
	resolved[id] = false
	return nil
end

-- (27 Nov) flyover lamp posts: for a pole spot whose lane is a deck, the middle of the parapet beside that lane (the
-- deck's collision has a raised strip 1.2-5 studs over the lane at its edge); nil when there is none
local deckResolved: { [number]: Vector3 | false } = {}
local function deckSpot(poles, id: number): Vector3?
	local r = deckResolved[id]
	if r ~= nil then
		return r or nil
	end
	local p = poles[id]
	local lane = p.pos - p.right * 10.5
	local deckY, under = ground(lane)
	if under ~= "D" or not deckY then
		deckResolved[id] = false
		return nil
	end
	local first, last, top = nil, nil, nil
	for s = 0, 24, 0.25 do
		local at = Vector3.new(lane.X, deckY, lane.Z) + p.right * s
		local y = ground(at)
		if not y or y < deckY - 1 then
			break -- (off the deck's edge)
		end
		if y > deckY + 1.2 and y < deckY + 5 then
			first = first or s
			last, top = s, y
		elseif first then
			break
		end
	end
	if not first or (last :: number) - first < 0.5 then
		deckResolved[id] = false
		return nil
	end
	local mid = Vector3.new(lane.X, 0, lane.Z) + p.right * ((first + (last :: number)) / 2)
	local base = Vector3.new(mid.X, top :: number, mid.Z)
	deckResolved[id] = base
	return base
end

-- the cable anchors of a pole (world positions), by slot: 1-2 the top arm's ends, 3-5 the bundles on the road side
local function anchors(dir: Vector3, right: Vector3, base: Vector3): { Vector3 }
	local road = -right
	local top = base + Vector3.new(0, POLE_H + 0.35, 0)
	return {
		top + dir * 2.2,
		top - dir * 2.2,
		base + Vector3.new(0, POLE_H - 4.2, 0) + road * (W / 2 + 0.2),
		base + Vector3.new(0, POLE_H - 5.4, 0) + road * (W / 2 + 0.25),
		base + Vector3.new(0, POLE_H - 6.3, 0) + road * (W / 2 + 0.2),
	}
end

-- (Play, 25 Nov: with the curve's handles straight down, a wire dropped steeply next to the pole it ends on and ran
-- through its top) the handles point a third of the way along the span, sag below: the wire leaves each pole at a
-- shallow angle. P1 = a + (b - a) / 3 - sag, P2 = b - (b - a) / 3 - sag.
local function handles(a: Vector3, b: Vector3, sag: number): (Vector3, Vector3)
	local third = (b - a) / 3
	return a + third - Vector3.new(0, sag, 0), b - third - Vector3.new(0, sag, 0)
end

-- (Play, 25 Nov: a top wire tied to the far end of a pole's top arm ran over the pole's own top) the top arm's end
-- nearer the other pole
local function near(t: { Vector3 }, other: Vector3): Vector3
	return if (t[1] - other).Magnitude <= (t[2] - other).Magnitude then t[1] else t[2]
end

-- the points of a sagging wire (the beam's own curve), ends left out
local function wirePoints(a: Vector3, b: Vector3, sag: number): { Vector3 }
	local out = {}
	local p1, p2 = handles(a, b, sag)
	local n = math.max(2, math.ceil((b - a).Magnitude / 4))
	for i = 1, n - 1 do
		local t = i / n
		local u = 1 - t
		local q = a * (u * u * u) + p1 * (3 * u * u * t) + p2 * (3 * u * t * t) + b * (t * t * t)
		if (q - a).Magnitude > 2 and (q - b).Magnitude > 2 then
			table.insert(out, q)
		end
	end
	return out
end

-- (2 Jan 2027, seen at the fire station) a cable whose picture has not loaded yet is a thick white band: it waits for it
local pictures: { [string]: any } = {} -- true = there, a list = these beams wait
local function whenThere(beam: Beam)
	local id = beam.Texture
	local have = pictures[id]
	if have == true then
		return
	end
	beam.Enabled = false
	if have then
		table.insert(have, beam)
		return
	end
	pictures[id] = { beam }
	task.spawn(function()
		pcall(function()
			game:GetService("ContentProvider"):PreloadAsync({ beam })
		end)
		local list = pictures[id]
		pictures[id] = true
		for _, b in list do
			b.Enabled = true
		end
	end)
end

-- a wire from a to b, unless it would touch something; returns its points when built
local function wire(holder: BasePart, sets, a: Vector3, b: Vector3, width: number, sagK: number, color: Color3?, tex: any?): { Vector3 }?
	local wide = width
	width = if tex then tex.clear else width -- (1 Jan 2027: a strip with several wires is mostly air)
	local sag = (b - a).Magnitude * sagK
	local pts = wirePoints(a, b, sag)
	for _, q in pts do
		if CalmBoxes.has(q, "Wires") or roadAtWire(q) or blocked(sets, q, width / 2 + 0.15) or nearPalm(q, 2.2) or nearGantry(q, width / 2 + 1.5) or nearStop(q, width / 2 + 1.2) then
			return nil
		end
		-- (Play, 25 Nov: a top wire ran through the next road's pole) my own poles, away from this wire's two ends
		local own = if tex then 9 else 1 -- (the transformer hangs its wires between its own two legs)
		if (q - a).Magnitude > own and (q - b).Magnitude > own and nearPole(q, W / 2 + width / 2 + 0.25) then
			return nil
		end
	end
	-- (Play, 25 Nov: wires ran through shell roofs) the buildings' own boxes along the wire's box
	local list = solidList()
	if list then
		overlap.FilterDescendantsInstances = list
		local lo, hi = a:Min(b) - Vector3.new(1, sag + 1, 1), a:Max(b) + Vector3.new(1, 1, 1)
		local near = workspace:GetPartBoundsInBox(CFrame.new((lo + hi) / 2), hi - lo, overlap)
		if #near > 0 then
			local cells = {}
			for _, q in near do
				addPart(cells, q, 400)
			end
			for _, q in pts do
				if blocked({ cells }, q, width / 2 + 0.15) then
					return nil
				end
			end
		end
	end
	-- (parent first: a WorldCFrame set before parenting is taken as local)
	-- a Beam's handles run along each attachment's axis (its X): P1 = A0 + axis0 * CurveSize0, P2 = A1 - axis1 * CurveSize1
	local p1, p2 = handles(a, b, sag)
	local function frame(at: Vector3, axis: Vector3): CFrame
		local up = if math.abs(axis.Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
		local y = (up - axis.Unit * up:Dot(axis.Unit)).Unit
		return CFrame.fromMatrix(at, axis.Unit, y)
	end
	local a0 = Instance.new("Attachment")
	a0.Parent = holder
	a0.WorldCFrame = frame(a, p1 - a)
	local a1 = Instance.new("Attachment")
	a1.Parent = holder
	a1.WorldCFrame = frame(b, b - p2)
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = a0, a1
	beam.CurveSize0, beam.CurveSize1 = (p1 - a).Magnitude, (b - p2).Magnitude
	beam.Width0, beam.Width1 = wide, wide
	beam.Color = ColorSequence.new(color or CABLE)
	beam.Transparency = NumberSequence.new(0) -- (a Beam starts half see-through)
	if tex then
		beam.Name = tex.name or "Beam"
		beam.Texture = tex.id
		beam.TextureMode = Enum.TextureMode.Static
		beam.TextureLength = tex.len
		beam.Color = ColorSequence.new(Color3.new(1, 1, 1))
	elseif width > 0.15 and not color then
		-- (26 Dec: the thick bundles were flat strips) twisted strands with air between them
		beam.Texture = BUNDLE
		beam.TextureMode = Enum.TextureMode.Static
		beam.TextureLength = width * 6
		beam.Color = ColorSequence.new(Color3.new(1, 1, 1))
	end
	if beam.Texture ~= "" then
		whenThere(beam)
	end
	beam.LightInfluence = 1
	beam.Segments = 8
	beam.FaceCamera = true
	beam.Parent = holder
	-- registered densely (a stud apart), so a pole placed later can find it
	local owner = holder:GetAttribute("Chunk") or ""
	local prev = a
	local all = table.clone(pts)
	table.insert(all, b)
	for _, q in all do
		local n = math.max(1, math.ceil((q - prev).Magnitude))
		for i = 1, n do
			regAdd(wireReg, prev:Lerp(q, i / n), owner)
		end
		prev = q
	end
	return pts
end

local KD = require(Shared:WaitForChild("YangonKitData"))
local stopKit = nil
local function kitPieces(pid: string)
	if not stopKit then
		local store = ReplicatedStorage:FindFirstChild("YgnKit")
		store = store and store:FindFirstChild("Templates")
		if not store then
			return nil
		end
		stopKit = KD.index(store)
	end
	return stopKit[pid]
end
-- clone a street-kit piece the way YangonKitData lays a P record
local function kitPut(m: Instance, pid: string, cf: CFrame): any
	local pieces = kitPieces(pid)
	if not pieces then
		return false
	end
	local head = nil
	for _, tp in pieces do
		local q = tp.part:Clone()
		q.Size = tp.size
		q.CFrame = cf * CFrame.new(tp.c) * (tp.r or CFrame.identity)
		q.Parent = m
		if tp.kind == "SNE" then
			head = q
		end
	end
	return head or true -- (a lamp piece: its head, the SNE part)
end

local LIGHT_R = 220
local LOOK_AHEAD = 2.5 -- s: build and light for where the camera will be (top speed ~ see Config / vault note)
local SHADOW_N = 3 -- street lamps that cast shadows at once (the nearest ahead; 26 Dec: was 8, each one is 4 shadow passes a frame)
local BUILD_MS, BUILD_MS_FAST = 4, 9 -- chunk building a beat (beats are 0.05 s apart while building)
local BUILD_MS_LOW = 3 -- (28 Dec) at speed in low-end mode: 9 ms was over half a phone's frame
local AD_R = 320
-- (27 Nov, owner: "match the streetlights lighting with the ones in the video clips") a SpotLight in the head facing down,
-- wide (Config.NightLamps.Angle) so the pools are soft and meet the next lamp's; (28 Nov, owner: "in the small roads u
-- should make the streetlight dimmed yellow") a side-street lamp is dim warm yellow (NL.SideStreet), every main-road one
-- cold white; and a small glow sprite on the head (tag LampHalo: WorldFx shows it at night). The SpotLight sits on an
-- Attachment named LampLight, turned so it faces straight down whatever way the head is turned.
-- (26 Dec) on a narrow street two pole lamps face each other 13 studs apart: both lit the same spot and the pavement burnt out
-- to paper white. One light a pair (the other head still glows), which is also one light less for a phone to draw
local TWIN = 24
local lampLights: { [string]: { Light } } = {}
local function twinLit(p: Vector3): boolean
	local cx, cz = math.floor(p.X / 32), math.floor(p.Z / 32)
	for dx = -1, 1 do
		for dz = -1, 1 do
			for _, l in lampLights[(cx + dx) .. "," .. (cz + dz)] or {} do
				local a = l.Parent
				if a and a:IsA("Attachment") and a.Parent then -- (a lamp taken down has no parent; one being built has)
					local d = a.WorldPosition - p
					if Vector3.new(d.X, 0, d.Z).Magnitude < TWIN then
						return true
					end
				end
			end
		end
	end
	return false
end
local function lampLight(head: BasePart, side: boolean?)
	local p = head.Position
	local tint = if side then NL.SideStreet else NL.Color
	local twin = twinLit(p)
	local a = Instance.new("Attachment")
	a.Name = "LampLight"
	a.CFrame = head.CFrame:ToObjectSpace(CFrame.new(p) * CFrame.Angles(-math.pi / 2, 0, 0)) -- (its front, the light's Face, points down)
	local l = Instance.new("SpotLight")
	l.Face = Enum.NormalId.Front
	l.Color, l.Brightness, l.Range, l.Angle = tint, if side then NL.SideBrightness else NL.Brightness, NL.Range, NL.Angle
	l.Shadows = false -- (the main loop gives shadows to the SHADOW_N nearest lamps ahead)
	l.Enabled = false -- (the main loop turns on the near ones at night)
	if twin then
		a:Destroy()
		l:Destroy()
	else
		CollectionService:AddTag(l, "RoadsideLamp")
		l.Parent = a
		a.Parent = head
		local key = math.floor(p.X / 32) .. "," .. math.floor(p.Z / 32)
		local list = {}
		for _, q in lampLights[key] or {} do
			if q.Parent then
				table.insert(list, q)
			end
		end
		table.insert(list, l)
		lampLights[key] = list
	end
	head.Color = if side then NL.SideStreet else NL.Head
	local bb = Instance.new("BillboardGui")
	bb.Name = "LampHalo"
	bb.Size = UDim2.new(NL.GlowSize, NL.GlowPixels, NL.GlowSize, NL.GlowPixels) -- (29 Dec: a few pixels whatever the distance, so a far lamp is still a point of light and a near one no ball)
	bb.LightInfluence = 0
	bb.Brightness = NL.GlowBrightness
	bb.MaxDistance = 1400
	bb.Enabled = isNight()
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency = 1
	img.Size = UDim2.fromScale(1, 1)
	img.Image = NL.Glow
	img.ImageColor3 = tint
	img.Parent = bb
	CollectionService:AddTag(bb, "LampHalo")
	bb.Parent = head
end

-- (27 Nov, owner: "streetlights dont look like real life ones too") the lamps are street-kit meshes (street_kit.py
-- lamp1 / plamp: a tapered galvanised pole on a plinth with a curved arm, or a curved bracket on the concrete pole, and
-- a slim LED head whose only glowing face is the flat lens underneath: SNE, tag LampGlow, Neon at night by WorldFx).
-- The kit head's own light and glow are swapped for this file's (RoadsideLamp, lit by the main loop).
local function kitLamp(m: Instance, pid: string, roadSide: CFrame, side: boolean?): BasePart?
	local head = kitPut(m, pid, roadSide * CFrame.Angles(0, math.pi, 0)) -- (the kit's arm points along +Z)
	if typeof(head) == "Instance" then
		for _, ch in head:GetChildren() do
			ch:Destroy()
		end
		lampLight(head, side)
		return head
	end
	return nil
end

-- a flyover lamp post: the kit's single-arm pole on the parapet, its arm out over the lanes
local function buildDeckLamp(m: Instance, p, base: Vector3)
	kitLamp(m, "lamp1", CFrame.lookAt(base, base - p.right))
end

---------------------------------------------------------------------
-- (1 Jan 2027, owner: "the cable poles are not realistic") real poles: ReplicatedStorage.RoadsideKit.Poles (poles_edit.luau; study:
-- build/swarm35/poles). Same places, same lamps. One mesh part a pole instead of six to nine. Kinds: pole_main (11 m timber, 11 kV
-- arm), pole_side (9 m concrete), pole_trafo (two legs, the first on the spot), pole_corner (two poles, the big tangle). Needs more
-- room than the old pole above 27 studs: where it has none the 9 m one stands. Attribute Box = "x0,z0,x1,z1": only in there (a try).
---------------------------------------------------------------------
local RP = { far = 230, farLow = 110, kinds = { "pole_main", "pole_side", "pole_trafo", "pole_corner" }, looks = {} :: { [string]: any }, lod = {} :: { [any]: { any } } }
function RP.kit(at: Vector3?): any
	local k = ReplicatedStorage:FindFirstChild("RoadsideKit")
	k = k and k:FindFirstChild("Poles")
	if not k or not k:GetAttribute("Ready") then
		return nil
	end
	local x0, z0, x1, z1 = string.match(k:GetAttribute("Box") or "", "^(%-?[%d%.]+),(%-?[%d%.]+),(%-?[%d%.]+),(%-?[%d%.]+)$")
	if x0 and at and (at.X < tonumber(x0) or at.Z < tonumber(z0) or at.X > tonumber(x1) or at.Z > tonumber(z1)) then
		return nil
	end
	return k
end
-- a column of height h at p is free (walls, trees, balconies, other poles' wires)
function RP.free(sets, p: Vector3, y0: number, y1: number, r: number): boolean
	for y = y0, y1, 2 do
		local q = p + Vector3.new(0, y, 0)
		if blocked(sets, q, r) or nearPalm(q, r + 1.5) or nearGantry(q, r + 1) or nearStop(q, r + 1) then
			return false
		end
	end
	return true
end
-- which pole stands at base, for good: { kind, cf (+Z to the road, +X against dir, leaning a little), leg }
function RP.look(sets, base: Vector3, dir: Vector3, right: Vector3, n: number, main: boolean, last: boolean): any
	local key = math.floor(base.X * 4) .. "," .. math.floor(base.Z * 4)
	local l = RP.looks[key]
	if l then
		return l
	end
	local up = Vector3.yAxis
	local kind, leg = "pole_side", 0
	if n % 7 == 0 then
		for s = 1, -1, -2 do -- the second leg 7.5 along the kerb, on the same pavement
			local q = base + dir * (7.5 * s)
			local y, g = ground(q)
			if leg == 0 and y and math.abs(y - base.Y) < 0.5 and (g == "P" or g == "T") and not roadOver(q, POLE_H + 3, 2)
				and RP.free(sets, Vector3.new(q.X, y, q.Z), 1.5, POLE_H, 0.8) and RP.free(sets, base + dir * (3.75 * s), 10, 18, 2)
				and not nearPole(q + up, 3) and not wireInColumn(q, 1) and not solidAt(CFrame.lookAt(base + dir * (3.75 * s) + up * 14, base + dir * (20 * s) + up * 14), Vector3.new(3.2, 26, 9)) then
				kind, leg = "pole_trafo", s
			end
		end
	end
	if main and leg == 0 and not roadOver(base, 38, 3) and RP.free(sets, base, POLE_H, 35, 0.6)
		and not solidAt(CFrame.new(base + up * 31), Vector3.new(1.2, 8, 1.2)) then
		local clear = true
		for _, a in { Vector3.new(1.7, 32.3, 0), Vector3.new(3.3, 32.3, 0), Vector3.new(-1.7, 32.3, 0), Vector3.new(-3.3, 32.3, 0), Vector3.new(-3.2, 27.9, 0) } do
			if blocked(sets, base + right * a.X + up * a.Y, 0.4) then
				clear = false
				break
			end
		end
		if clear then
			kind = "pole_main"
			local q = base - dir * 2.3 + right * 0.5
			local y, g = ground(q)
			if last and y and math.abs(y - base.Y) < 0.5 and (g == "P" or g == "T") and RP.free(sets, q, 1.5, POLE_H, 0.7) then
				kind = "pole_corner"
			end
		end
	end
	local h = math.abs(math.floor(base.X) * 7 + math.floor(base.Z) * 13)
	local tilt = if leg ~= 0 then CFrame.identity else CFrame.Angles(math.rad((h % 11 - 5) * 0.1), 0, math.rad((h // 11 % 11 - 5) * 0.12))
	l = { kind = kind, leg = leg, cf = CFrame.fromMatrix(base, -dir, up, -right) * tilt }
	RP.looks[key] = l
	if leg ~= 0 then
		regAdd(poleReg, base + dir * (7.5 * leg), "")
	end
	return l
end
-- where the wires hang on it: 11 kV (three, or two on the 9 m poles), the four low-voltage ones, two bundles at 5 to 6 m
function RP.hooks(l): any
	local function at(x: number, y: number, z: number): Vector3
		return (l.cf * CFrame.new(x, y, z)).Position
	end
	if l.kind == "pole_main" or l.kind == "pole_corner" then
		return { mv = { at(0.47, 32.9, -2.9), at(0.47, 32.9, 2.9) }, top = at(0, 33.7, 0), lv = at(0.42, 28.1, 1.98), b1 = at(0, 17.5, 0.74), b2 = at(0, 16.6, 0.74) }
	end
	local o = -3.75 * l.leg
	return { mv = { at(o, 26.6, -2.6), at(o, 26.6, 2.6) }, lv = at(o, 21.3, 0.85), b1 = at(0, 18.5, 0.72), b2 = at(0, 17.8, 0.72) }
end
function RP.build(m: Instance, kit: any, l: any, lamp: string?, d: number, full: boolean): BasePart
	local far = d > (if full then RP.far else RP.farLow)
	local shaft = kit[l.kind .. (if far then "_far" else "")]:Clone()
	local mid = l.cf * CFrame.new(-3.75 * l.leg, 0, 0)
	shaft.CFrame = mid * CFrame.new(shaft:GetAttribute("C")) * CFrame.Angles(0, kit:GetAttribute("Turn") or 0, 0)
	shaft.Name = "Part" -- (Knock and LivingMap find a pole by this name and attribute Chunk; Foot, High and Kind are for Knock)
	shaft:SetAttribute("Chunk", m:GetAttribute("Chunk") or "")
	shaft:SetAttribute("Foot", mid.Position)
	shaft:SetAttribute("High", if l.kind == "pole_main" or l.kind == "pole_corner" then 33 else 27)
	shaft:SetAttribute("Kind", if l.leg ~= 0 then "trafo" else "pole")
	shaft.Parent = m
	RP.lod[shaft] = { kind = l.kind, far = far, at = mid.Position }
	if lamp then
		kitLamp(m, "plamp", l.cf * CFrame.Angles(0, math.pi, 0), lamp == "side") -- (the lamp leans with its pole)
	end
	return shaft
end
-- all wires of one span. full: 11 kV too and the second bundle; weak phones: the four wires and one bundle
function RP.span(shaft: BasePart, kit: any, sets, a: any, b: any, full: boolean)
	local A, B = RP.hooks(a), RP.hooks(b)
	local one = { id = kit:GetAttribute("Wire1"), len = 20, clear = 0.15 }
	local four = { id = kit:GetAttribute("Wire4"), len = 36, clear = 1.2, name = "Wires4" } -- (not "Beam": no crow sits between its wires)
	local many = { id = kit:GetAttribute("Bundle"), len = 26, clear = 0.5 }
	wire(shaft, sets, A.lv, B.lv, 2.7, 0.03, nil, four)
	wire(shaft, sets, A.b1, B.b1, 1.5, 0.046, nil, many)
	if full then
		wire(shaft, sets, A.b2, B.b2, 0.9, 0.066, nil, many)
		local p, q = A.mv, B.mv
		local cross = (p[1] - q[1]).Magnitude + (p[2] - q[2]).Magnitude > (p[1] - q[2]).Magnitude + (p[2] - q[1]).Magnitude
		for i = 1, 2 do
			wire(shaft, sets, p[i], q[if cross then 3 - i else i], 0.17, 0.02, nil, one)
		end
		if A.top and B.top then
			wire(shaft, sets, A.top, B.top, 0.17, 0.02, nil, one)
		end
	end
end
-- near poles get the full mesh, far ones the one under 60 triangles (the same part: the two meshes fill the same box)
function RP.step(at: Vector3, full: boolean)
	local r, left = if full then RP.far else RP.farLow, 8
	local kit = RP.kit()
	for q, e in RP.lod do
		if not q.Parent or not kit then
			if not q:IsDescendantOf(workspace) then
				RP.lod[q] = nil
			end
			continue
		end
		local d = (e.at - at).Magnitude
		local far = if e.far then d > r - 25 else d > r + 25
		if far ~= e.far and left > 0 then
			left -= 1
			e.far = far
			local s = q.Size
			q:ApplyMesh(kit[e.kind .. (if far then "_far" else "")])
			q.Size = s
		end
	end
end

local function buildPole(m: Instance, dir: Vector3, right: Vector3, base: Vector3, id: number, lamp: string?): BasePart
	local look = CFrame.lookAt(base, base + dir)
	-- the black-white banded foot, then the concrete shaft (stacked, not overlapping)
	for b = 0, 3 do
		part(m, Vector3.new(W, BAND_H, W), look * CFrame.new(0, BAND_H * (b + 0.5), 0), if b % 2 == 0 then BLACK else WHITE, Enum.Material.SmoothPlastic)
	end
	local shaftH = POLE_H - 4 * BAND_H
	local shaft = part(m, Vector3.new(W, shaftH, W), look * CFrame.new(0, 4 * BAND_H + shaftH / 2, 0), CONCRETE, Enum.Material.Concrete)
	shaft:SetAttribute("Chunk", m:GetAttribute("Chunk") or "")
	-- the top arm along the road, sitting on the pole's top
	part(m, Vector3.new(0.35, 0.35, 5), look * CFrame.new(0, POLE_H + 0.175, 0), CONCRETE, Enum.Material.Concrete)
	local roadSide = CFrame.lookAt(base, base - right) -- facing the road (-Z of this frame points at it)
	if id % 3 == 0 then
		part(m, Vector3.new(1.3, 1.8, 0.7), roadSide * CFrame.new(0, 11, -(W / 2 + 0.35)), BOXGREY, Enum.Material.Metal) -- junction box
	end
	if id % 7 == 0 then
		-- a transformer: two grey drums on the back of the pole
		for s = -1, 1, 2 do
			part(m, Vector3.new(2.6, 1.5, 1.5), roadSide * CFrame.new(s * 0.8, 19, W / 2 + 0.75) * CFrame.Angles(0, 0, math.pi / 2), BOXGREY, Enum.Material.Metal, Enum.PartType.Cylinder)
		end
	end
	if lamp then
		-- a curved bracket out over the road from the pole's face, the LED head at its end (kit piece plamp)
		kitLamp(m, "plamp", roadSide, lamp == "side")
	end
	return shaft
end

-- printed ads (24 Dec): made-up brands, photo prints made by tools/yangon/billboards/ads/ads.py. Wide 3:1 = 8 prints on two
-- 1024 x 1024 pictures (4 rows each), tall 2:3 = the same 8 on one (4 x 2). Owner: never code-drawn gradients with typed text.
local AD_WIDE = { "rbxassetid://117090113536963", "rbxassetid://76511835829729" }
local AD_TALL = "rbxassetid://133886941022056"
local ADS = 8
-- (29 Dec: the one in front of The Central's round corner is out: in the photos the LED ring is free)
-- size, x, ground y, z, the way the printed side looks (x, z): tools/yangon/billboards/pick_spots.py, checked by prove.py
local BOARDS = "S 34586.0 44.3 27171.5 0.130 -0.992;S 34550.2 41.6 28266.3 -0.136 0.991;L 40590.1 15.9 22956.6 -0.460 -0.888;L 38663.0 16.5 19064.5 0.367 0.930;L 24386.2 34.4 35220.5 -0.001 1.000;L 31514.4 28.6 44268.7 0.034 -0.999;L 33463.4 97.4 38319.6 0.281 0.960;L 37909.7 21.5 45254.8 -1.000 -0.027;L 39583.7 36.3 39817.3 -0.769 0.639;L 35120.3 108.1 31878.7 -0.007 1.000;L 34934.6 56.5 16471.5 -0.232 -0.973;L 34637.3 83.3 33894.4 0.440 -0.898;L 31634.5 80.4 38427.9 0.940 -0.341;L 30728.0 45 35231.5 -0.792 0.610;L 45261.5 21.3 27355.4 0.724 -0.690;L 41830.4 13.3 16237.1 -0.703 -0.711;L 42122.2 18.4 25156.2 0.445 0.895;L 30233.2 59.5 39118.0 0.284 0.959;S 27326.3 36 37854.5 0.255 0.967;S 27774.4 60.9 39807.9 -0.270 -0.963;S 27986.5 33.6 42343.0 0.644 0.765;S 25483.1 43.5 33459.8 0.049 -0.999;S 24091.5 19.7 29941.5 -0.898 -0.441;S 36985.0 40.8 38694.2 -0.357 -0.934;S 53964.3 12.8 30743.9 0.345 0.938;S 48698.3 9.9 17005.7 -0.414 0.910;S 38954.8 21.7 42056.2 0.998 0.062;S 51778.4 17.6 26826.9 0.888 -0.460;S 46465.7 11.3 33926.6 0.912 0.411;S 39930.5 24.9 44400.5 1.000 0.020;L 27488.4 55.8 29837.8 -0.276 -0.961;L 26100.7 24.2 24133.0 0.214 0.977;L 39590.7 30.2 32857.9 -0.999 -0.045;L 41481.7 23.9 41121.7 0.686 -0.728;L 42794.2 21.6 27159.8 0.237 0.972;L 36916.8 27.2 46763.4 0.999 0.041;L 43889.3 16.5 34595.4 -0.039 -0.999;L 37182.4 28.8 40141.9 1.000 -0.009;L 22399.0 16.9 17838.2 -0.967 0.256;L 51712.8 12.9 22642.7 -0.088 0.996;L 24970.2 17.4 40724.1 -0.931 0.364;S 39435.3 39.5 25574.9 0.147 0.989;L 27081.6 42.2 35294.8 1.000 0.020;S 51664.6 9.3 18606.3 -0.450 0.893;S 45561.6 16.9 21819.4 0.713 0.701;L 39452.7 21.9 45919.2 0.034 -0.999;L 26996.7 48.9 28087.3 -0.226 -0.974;S 54221.8 10.2 18314.7 -0.513 -0.858;S 51977.8 14.7 32427.8 -0.586 -0.810;S 24361.4 17.5 25442.0 -0.970 0.243;S 31116.7 12.1 47946.6 0.900 0.435;L 28813.2 72.4 33901.0 0.272 0.962;L 43443.5 17.2 29338.7 -0.735 -0.678;L 35703.1 31.3 20059.8 -0.132 0.991;L 24675.2 24.8 17642.2 -0.083 -0.997;S 46063.5 14.8 31832.1 -0.915 0.404;S 38799.6 32.7 23859.3 0.959 -0.284;S 36332.4 52 29392.5 0.437 -0.900;S 29870.9 91.4 28027.1 -0.072 0.997;S 36038.6 33.1 42631.3 0.038 -0.999;L 26008.4 18.2 42497.9 -0.702 -0.713;L 44967.0 17.9 36046.3 0.405 0.914;L 31424.0 74.9 36305.8 -0.333 -0.943;L 45061.1 12 30679.0 -0.796 -0.605;L 30664.4 60.4 40582.1 0.275 0.962;L 38871.4 40.8 31327.4 -0.638 -0.770;L 19946.0 16.3 18369.7 -0.109 0.994;L 24618.8 18.4 37829.9 0.161 0.987;L 35758.5 51.8 36091.4 0.735 0.679;S 41249.1 35.6 35854.0 0.165 0.986;S 47724.8 14.1 28380.0 -0.891 -0.453;S 50061.6 16.9 29378.7 -0.548 -0.837;S 31557.4 8.8 45717.6 -0.802 0.597;S 29311.7 70.7 25773.8 -0.715 -0.699;S 27684.2 71 32102.2 0.928 0.372;S 39928.6 23 27873.9 -0.264 -0.965;S 54749.1 14.5 32845.0 0.222 0.975;S 41982.4 20.3 44647.0 -0.743 -0.669;S 55198.4 10.4 20699.3 -0.508 -0.861;S 48854.8 14.1 22062.8 -0.699 0.715;S 44513.5 21.8 24279.7 -0.410 -0.912;L 40395.8 45.3 37479.6 0.345 -0.939;L 35279.8 57.8 41450.0 -0.578 -0.816;L 35121.9 34.9 22977.3 0.142 -0.990;S 46829.8 12.5 18058.0 0.988 -0.152;S 49218.6 23.9 25750.1 0.994 0.106;S 24559.2 22 39470.7 -0.229 -0.973;S 44521.8 13.3 32424.8 0.802 -0.597;S 53761.2 16 34831.0 0.886 -0.464;S 35310.6 65.3 18094.9 -0.245 -0.970;S 28125.2 54.3 41093.2 0.422 0.906;S 41106.2 20.8 42972.0 0.144 0.990;S 42748.4 17.8 18327.8 0.765 -0.644;S 36852.4 59.7 33280.8 -0.965 0.262;S 35913.7 33.5 28057.0 -0.775 -0.632;S 55169.5 14.6 34342.9 0.869 0.496;S 44629.5 17 38643.7 -0.210 0.978;L 35930.0 23.9 44341.0 0.032 -1.000;L 31055.0 48.5 42317.0 -0.377 -0.926;L 41184.0 16.7 46750.0 0.999 0.040;S 47194.0 22 26281.0 -0.685 0.728;L 35320.0 83.2 30448.0 0.208 0.978;L 35455.0 50.3 37568.0 -0.352 0.936;S 37486.0 31.3 26658.0 -0.197 -0.980;L 28741.0 60.9 21876.0 -0.202 0.979;L 29880.0 52.6 20289.0 -0.947 0.322;S 25395.0 24.3 21636.0 -0.220 -0.976;S 47935.0 14.7 35287.0 -0.946 -0.325;S 54406.0 11.8 15699.0 0.604 -0.797;S 25817.0 29.4 22862.0 0.230 0.973"
-- the one placement rule (the same numbers as rule.py): the board's shadow and SPARE studs round it on pavement or grass
-- only, lane middles LANE studs away from it, the ground level under the foot
local BOARD_RULE = {
	SPARE = 3,
	LANE = 12,
	L = { w = 36.8, front = 5.2, back = 5.2, foot = 2.65, y0 = 18.4, y1 = 33.7 },
	S = { w = 24.8, front = 5.2, back = 2.6, foot = 2.2, y0 = 15.8, y1 = 26.7 },
}

local function adFace(board: BasePart, face: Enum.NormalId, n: number, tall: boolean?)
	n = (n - 1) % ADS
	local sg = Instance.new("SurfaceGui")
	sg.Face = face
	sg.LightInfluence = 1 -- (by day a print is lit by the sun like everything else)
	sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	sg.CanvasSize = if tall then Vector2.new(256, 384) else Vector2.new(768, 256)
	sg.MaxDistance = if tall then 300 else 700
	local im = Instance.new("ImageLabel")
	im.Size = UDim2.fromScale(1, 1)
	im.BorderSizePixel = 0
	im.BackgroundColor3 = Color3.fromRGB(196, 190, 180) -- (bare vinyl until the picture is there)
	-- 2 pixels in from the edge, so no line of the next print shows
	if tall then
		im.Image = AD_TALL
		im.ImageRectOffset = Vector2.new(n % 4 * 256 + 2, n // 4 * 512 + 2)
		im.ImageRectSize = Vector2.new(252, 508)
	else
		im.Image = AD_WIDE[n // 4 + 1]
		im.ImageRectOffset = Vector2.new(2, n % 4 * 256 + 2)
		im.ImageRectSize = Vector2.new(1020, 252)
		-- the lamps' light on the sheet, night only: bright under the arms, falling off below
		local g = Instance.new("UIGradient")
		g.Name = "Flood"
		g.Rotation = 90
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(228, 226, 222)),
			ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 254, 249)),
			ColorSequenceKeypoint.new(0.65, Color3.fromRGB(188, 188, 190)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(124, 124, 130)),
		})
		g.Enabled = false
		g.Parent = im
	end
	im.Parent = sg
	CollectionService:AddTag(sg, "RoadsideAd") -- (lit at night near the camera by the main loop)
	sg.Parent = board
end

-- a shelter's ad box (template part SAD_busd, tag ShelterAd: P1's street-layer shelters and ours): both faces dressed
-- when a copy enters the Workspace, the ad picked by its position
local function dressShelterAd(q: Instance)
	if not q:IsA("BasePart") or not q:IsDescendantOf(workspace) or q:FindFirstChildWhichIsA("SurfaceGui") then
		return
	end
	local i = math.floor(q.Position.X / 7) + math.floor(q.Position.Z / 11)
	adFace(q, Enum.NormalId.Right, i, true)
	adFace(q, Enum.NormalId.Left, i + 3, true)
end

---------------------------------------------------------------------
-- (27 Nov) YBS bus stops at the real OSM stops off P1 (P1's street layer has its own), and manhole covers
---------------------------------------------------------------------
local SHELTER_L, SHELTER_D = 13.2, 5.4 -- the busd piece's box (plinth) along / across
-- every point of a box (local frame cf, half sizes hx / hz, heights 0.5..h) is clear of the kit, the map and my things;
-- the ground under its corners and middle is pavement / grass at one height (returned)
local function spotClear(sets, cf: CFrame, hx: number, hz: number, h: number): number?
	local ys = {}
	for _, c in { { 0, 0 }, { -hx, -hz }, { hx, -hz }, { -hx, hz }, { hx, hz } } do
		local y, kind = ground((cf * CFrame.new(c[1], 0, c[2])).Position)
		if not y or not (kind == "P" or kind == "T") then
			return nil
		end
		table.insert(ys, y)
	end
	if math.max(table.unpack(ys)) - math.min(table.unpack(ys)) > 0.3 then
		return nil
	end
	local base = cf - cf.Position + Vector3.new(cf.X, ys[1], cf.Z)
	if solidAt(base * CFrame.new(0, h / 2 + 0.3, 0), Vector3.new(2 * hx, h, 2 * hz)) then
		return nil
	end
	for x = -hx, hx, 1.5 do
		for z = -hz, hz, 1.5 do
			for y = 0.6, h, 1.5 do
				local p = (base * CFrame.new(x, y, z)).Position
				if blocked(sets, p, 0.3) or nearPole(p, 1.4) or nearPalm(p, 2.5) or nearGantry(p, 2) or nearStop(p, 1) then
					return nil
				end
			end
		end
	end
	return ys[1]
end
local function stopReserve(cf: CFrame, hx: number, hz: number, h: number, owner: string)
	for x = -hx, hx, 1.5 do
		for z = -hz, hz, 1.5 do
			for y = 1, h, 2 do
				regAdd(stopReg, (cf * CFrame.new(x, y, z)).Position, owner)
			end
		end
	end
end

local function buildStop(m: Instance, sets, s, key: string): boolean
	-- the frame: +X along the traffic, +Y up, +Z away from the road (the shelter's open side, -Z, faces the road)
	local function frame(depth: number, along: number): CFrame
		local at = s.p + s.right * depth + s.dir * along
		return CFrame.fromMatrix(at, s.dir, Vector3.yAxis, s.right)
	end
	if s.kind == "S" then
		for _, along in { 0, 8, -8, 16, -16 } do
			-- (Play, 27 Nov: the pavement runs about 5-13 studs out from the outer lane's middle, with grass 1-2 studs
			-- lower behind it) the whole strip must stand on one level of pavement
			for _, depth in { 9, 10.5, 12 } do
				-- the shelter, the bin past its open end and an ad panel past its ad end, as one strip
				local cf = frame(depth, along)
				local y = spotClear(sets, cf * CFrame.new(1.6, 0, 0), SHELTER_L / 2 + 6.2, SHELTER_D / 2 + 0.2, 9.5)
				if y then
					local base = cf - cf.Position + Vector3.new(cf.X, y, cf.Z)
					if not kitPut(m, "busd", base) then
						return false
					end
					kitPut(m, "bin", base * CFrame.new(-SHELTER_L / 2 - 2.2, 0, 0.6))
					-- the free-standing ad panel: 1.2 x 1.8 m on two legs, faces along the road
					local pcf = base * CFrame.new(SHELTER_L / 2 + 4.5, 0, 0.4) * CFrame.Angles(0, math.pi / 2, 0)
					for sx = -1, 1, 2 do
						part(m, Vector3.new(0.3, 2.4, 0.3), pcf * CFrame.new(sx * 1.6, 1.2, 0), GALV, Enum.Material.Metal)
					end
					local panel = part(m, Vector3.new(4, 5.8, 0.5), pcf * CFrame.new(0, 2.4 + 2.9, 0), Color3.fromRGB(200, 202, 206), Enum.Material.Metal)
					CollectionService:AddTag(panel, "PedBlock") -- (walkers go round it: YangonStreetLife)
					local n = math.floor(s.p.X) + math.floor(s.p.Z)
					adFace(panel, Enum.NormalId.Front, n, true)
					adFace(panel, Enum.NormalId.Back, n + 5, true)
					stopReserve(base * CFrame.new(1.6, 0, 0), SHELTER_L / 2 + 6.2, SHELTER_D / 2 + 0.2, 9.5, key)
					return true
				end
			end
		end
	end
	-- a pole stop (most real stops; also where no shelter fits)
	for _, along in { 0, 6, -6, 12, -12 } do
		for _, depth in { 7, 8.5, 10 } do
			local cf = frame(depth, along)
			local y = spotClear(sets, cf, 1, 0.5, 9.5)
			if y then
				local base = cf - cf.Position + Vector3.new(cf.X, y, cf.Z)
				if kitPut(m, "busp", base * CFrame.Angles(0, math.pi / 2, 0)) then
					stopReserve(base, 1, 0.5, 9.5, key)
					return true
				end
				return false
			end
		end
	end
	return false
end

-- a manhole cover on a lane: only on a flat stretch of road box (5 rays agree on one plane), lifted 0.04 off it
local MH_IRON = Color3.fromRGB(58, 56, 52)
local MH_RUST = Color3.fromRGB(92, 72, 58)
local function buildManhole(m: Instance, h): boolean
	local y, kind = ground(h.at)
	if not y or kind ~= "R" then
		return false
	end
	local hs = {}
	for _, d in { Vector3.new(1.4, 0, 0), Vector3.new(-1.4, 0, 0), Vector3.new(0, 0, 1.4), Vector3.new(0, 0, -1.4) } do
		local yy, k2 = ground(h.at + d)
		if not yy or k2 ~= "R" or math.abs(yy - y) > 0.15 then
			return false
		end
		table.insert(hs, yy)
	end
	-- one plane: each opposite pair averages to the middle (no box seam or crown under it)
	if math.abs(hs[1] + hs[2] - 2 * y) > 0.02 or math.abs(hs[3] + hs[4] - 2 * y) > 0.02 then
		return false
	end
	local up = Vector3.new(-(hs[1] - hs[2]) / 2.8, 1, -(hs[3] - hs[4]) / 2.8).Unit
	local at = Vector3.new(h.at.X, y, h.at.Z)
	local rust = h.n % 3 == 0
	local r = if rust then 2.0 else 2.4
	-- a Cylinder's axis is X: lay it along the road's normal; bottom 0.04 over the road, top 0.18
	local cf = CFrame.fromMatrix(at + up * 0.11, up, up:Cross(Vector3.xAxis).Magnitude > 0.1 and up:Cross(Vector3.xAxis).Unit or Vector3.zAxis)
	local p = part(m, Vector3.new(0.14, r, r), cf, if rust then MH_RUST else MH_IRON, if rust then Enum.Material.CorrodedMetal else Enum.Material.DiamondPlate, Enum.PartType.Cylinder)
	p.Name = "Manhole"
	return true
end

-- a listed place asked again on the map as it is now: the ground point for the foot, or nil
local function boardClear(ctx, sets, b): Vector3?
	local k, spare = BOARD_RULE[b.size], BOARD_RULE.SPARE
	local at, f = b.pos, b.dir
	local r = f:Cross(Vector3.yAxis)
	if ctx.inJunction(at) then
		return nil
	end
	-- from high above (Y = 0), so a deck over the place is hit first
	local function level(a: number, d: number, up: number, down: number): boolean
		local y, kind = ground(Vector3.new(at.X, 0, at.Z) + r * a + f * d)
		return y ~= nil and (kind == "P" or kind == "T") and y < at.Y + up and y > at.Y - down
	end
	for a = -1, 1 do
		for d = -1, 1 do
			if not level(a * k.foot, d * k.foot, 0.7, 0.7) then
				return nil
			end
		end
	end
	local hw, front, back = k.w / 2 + spare, k.front + spare, k.back + spare
	local na, nd = math.ceil(2 * hw / 3), math.ceil((front + back) / 3)
	for i = 0, na do
		for j = 0, nd do
			if not level(-hw + 2 * hw * i / na, -back + (front + back) * j / nd, 2.6, 4.1) then
				return nil
			end
		end
	end
	-- lane middles
	local cx, cz = math.floor(at.X / 48), math.floor(at.Z / 48)
	for dx = -1, 1 do
		for dz = -1, 1 do
			for _, q in ctx.laneGrid[(cx + dx) .. "," .. (cz + dz)] or {} do
				local o = q - at
				local a, d = math.abs(o:Dot(r)), o:Dot(f)
				local ea, ed = math.max(a - k.w / 2, 0), math.max(d - k.front, -d - k.back, 0) -- (to the shadow's edge)
				if ea * ea + ed * ed < BOARD_RULE.LANE * BOARD_RULE.LANE then
					return nil
				end
			end
		end
	end
	-- buildings, landmarks, parks: the panel, the post, and a clear space round the foot (doors)
	local cf = CFrame.lookAt(at, at + f)
	if
		solidAt(cf * CFrame.new(0, (k.y0 + k.y1) / 2, (k.back - k.front) / 2), Vector3.new(k.w + 1, k.y1 - k.y0, k.front + k.back))
		or solidAt(cf * CFrame.new(0, k.y0 / 2 + 0.6, 0), Vector3.new(5, k.y0 - 1, 5))
		or solidAt(cf * CFrame.new(0, 4.5, 0), Vector3.new(17, 7, 17))
	then
		return nil
	end
	-- everything of mine: poles and palms stand upright (one height is enough), wires need a few rows
	for i = -3, 3 do
		for _, d in { -k.front * 0.6, k.back * 0.6 } do
			for row = 0, 2 do
				local p = (cf * CFrame.new(i * k.w / 6, k.y0 + (k.y1 - k.y0) * row / 2, d)).Position
				if nearWire(p, 3.4) or nearCross(p, 3.4) then
					return nil
				elseif row == 0 and (nearPole(p, 3.4) or nearPalm(p, 4) or nearGantry(p, 4) or nearStop(p, 2)) then
					return nil
				end
			end
		end
	end
	-- the kit (walls, trees, street pieces): the post, then the panel with its walks and lamps
	for y = 1.5, k.y0, 1.5 do
		local p = (cf * CFrame.new(0, y, 0)).Position
		if blocked(sets, p, 2) or nearStop(p, 2.5) then
			return nil
		end
	end
	local hidden, seen = 0, 0
	for a = -k.w / 2, k.w / 2, k.w / 12 do
		for y = k.y0, k.y1, (k.y1 - k.y0) / 5 do
			for _, d in { -k.front, 0, k.back } do
				if blocked(sets, (cf * CFrame.new(a, y, d)).Position, 0.8) then
					return nil
				end
			end
			-- a tree crown between the drivers and the print
			for _, d in { 12, 22, 34 } do
				seen += 1
				if blocked(sets, (cf * CFrame.new(a, y, -d)).Position, 0) then
					hidden += 1
				end
			end
		end
	end
	return if hidden > seen * 0.15 then nil else at
end

local function buildBoard(m: Instance, ctx, sets, b, key: string): boolean
	local kit = ReplicatedStorage:FindFirstChild("RoadsideKit")
	local src = kit and kit:FindFirstChild("Billboard_" .. b.size)
	if not src or not src:IsA("Model") or not boardClear(ctx, sets, b) then
		return false
	end
	local cf = CFrame.lookAt(b.pos, b.pos + b.dir) -- (the model's origin: the middle of the foot; its print looks along -Z)
	local q = src:Clone()
	q:PivotTo(cf)
	q.Parent = m
	local ad = q:FindFirstChild("Ad")
	if ad and ad:IsA("BasePart") then
		adFace(ad, Enum.NormalId.Front, b.n)
		if b.size == "L" then
			adFace(ad, Enum.NormalId.Back, b.n + 3) -- (the big ones are printed on both sides)
		end
	end
	-- poles and wires built later keep out of it
	local k = BOARD_RULE[b.size]
	stopReserve(cf, 1.5, 1.5, k.y0, key)
	stopReserve(cf * CFrame.new(0, k.y0, 0), k.w / 2, 3, k.y1 - k.y0, key)
	return true
end

---------------------------------------------------------------------
-- toddy palms on wide medians (clip 0930: a row of tall palmyra palms on the median)
---------------------------------------------------------------------
local palmProto: Model? = nil
local function palmModel(): Model?
	if palmProto then
		return palmProto
	end
	local kit = ReplicatedStorage:FindFirstChild("RoadsideKit")
	local src = kit and kit:FindFirstChild("ToddyPalm")
	if src and src:IsA("Model") then
		palmProto = src
	end
	return palmProto
end

local function buildPalms(m: Instance, sets, key: string, spots: { Vector3 }?): number
	local proto = palmModel()
	local _, collide = mapParts()
	if not proto or not collide or not spots then
		return 0
	end
	local made = 0
	for _, at in spots do
		local y, kind = ground(at)
		-- on the median: its kerbed strip is a mesh over the road's own collision box (R), so R counts (the spot is
		-- 14+ studs from either inner lane's middle); never on a deck or a wall
		local ok = y ~= nil and (kind == "R" or kind == "M" or kind == "T" or kind == "P")
		local base = Vector3.new(at.X, y or at.Y, at.Z)
		if ok then
			ok = not nearPalm(base, PALM_EVERY * 0.6)
		end
		if ok then
			-- (a flyover's median has the ground road under it: no palms up there)
			rayParams.FilterDescendantsInstances = { collide, workspace.Terrain }
			local below = workspace:Raycast(base - Vector3.new(0, 2, 0), Vector3.new(0, -60, 0), rayParams)
			if below and base.Y - below.Position.Y > 8 then
				ok = false
			end
		end
		if ok and roadOver(base, PALM_H + 14, 11) then
			ok = false
		end
		if ok then
			for yy = 1.5, PALM_H, 3 do
				local p = base + Vector3.new(0, yy, 0)
				if blocked(sets, p, 1.2) or nearCross(p, 2.5) then
					ok = false
					break
				end
			end
		end
		if ok then
			-- the crown: nothing within its radius
			for _, o in { Vector3.zero, Vector3.new(10, 0, 0), Vector3.new(-10, 0, 0), Vector3.new(0, 0, 10), Vector3.new(0, 0, -10), Vector3.new(0, -5, 0), Vector3.new(0, 5, 0) } do
				if blocked(sets, base + Vector3.new(0, PALM_H + 6, 0) + o, 1.5) then
					ok = false
					break
				end
			end
		end
		if ok and solidAt(CFrame.new(base + Vector3.new(0, (PALM_H + 15) / 2 + 0.5, 0)), Vector3.new(3, PALM_H + 15, 3)) then
			ok = false
		end
		if ok then
			local c2 = proto:Clone()
			c2:PivotTo(CFrame.new(base) * CFrame.Angles(0, (math.floor(at.X) * 7 + math.floor(at.Z)) % 360 * math.pi / 180, 0))
			c2.Parent = m
			regAdd(palmReg, base, key)
			made += 1
		end
	end
	return made
end

---------------------------------------------------------------------
-- side streets: road boxes with no traffic lane in them
---------------------------------------------------------------------
local sideCache: { [string]: { any } } = {}
local function sideCandidates(key: string, laneGrid, inJunction, skipTile): { any }
	local hit = sideCache[key]
	if hit then
		return hit
	end
	local _, collide = mapParts()
	if not collide then
		return {}
	end
	local kx, kz = string.match(key, "^(%-?%d+),(%-?%d+)$")
	local x0, z0 = (tonumber(kx) :: number) * CHUNK, (tonumber(kz) :: number) * CHUNK
	overlap.FilterDescendantsInstances = { collide }
	local boxes = workspace:GetPartBoundsInBox(CFrame.new(x0 + CHUNK / 2, 0, z0 + CHUNK / 2), Vector3.new(CHUNK + 160, 2000, CHUNK + 160), overlap)
	local function nearLane(p: Vector3, r: number): boolean
		local cx, cz = math.floor(p.X / 48), math.floor(p.Z / 48)
		for dx = -1, 1 do
			for dz = -1, 1 do
				for _, q in laneGrid[(cx + dx) .. "," .. (cz + dz)] or {} do
					if Vector3.new(p.X - q.X, 0, p.Z - q.Z).Magnitude < r then
						return true
					end
				end
			end
		end
		return false
	end
	local best: { [string]: any } = {}
	for _, bx in boxes do
		if bx:GetAttribute("RoadBox") == "R" then
			local sx, sz = bx.Size.X, bx.Size.Z
			local short, long = math.min(sx, sz), math.max(sx, sz)
			local axis = if sx >= sz then bx.CFrame.RightVector else bx.CFrame.LookVector
			axis = Vector3.new(axis.X, 0, axis.Z)
			if axis.Magnitude > 0.5 and short >= 10 and short <= 36 and long >= 10 and (long >= 1.3 * short or long >= 40) and not nearLane(bx.Position, short / 2 + 10) then
				axis = axis.Unit
				if axis.X < -0.01 or (math.abs(axis.X) <= 0.01 and axis.Z < 0) then
					axis = -axis -- one way round for the whole street
				end
				local n = axis:Cross(Vector3.yAxis) -- the pole side: the same side all along a straight street
				for t = -long / 2, long / 2, 12 do
					local p = bx.Position + axis * t + n * (short / 2 + 3.5)
					if p.X >= x0 and p.X < x0 + CHUNK and p.Z >= z0 and p.Z < z0 + CHUNK then
						local gx, gz = math.floor(p.X / SIDE_CELL), math.floor(p.Z / SIDE_CELL)
						local ck = gx .. "," .. gz
						local mid = Vector3.new((gx + 0.5) * SIDE_CELL, p.Y, (gz + 0.5) * SIDE_CELL)
						local d = Vector3.new(p.X - mid.X, 0, p.Z - mid.Z).Magnitude
						if not best[ck] or d < best[ck].d then
							best[ck] = { pos = p, axis = axis, n = n, d = d }
						end
					end
				end
			end
		end
	end
	local list = {}
	for ck, c in best do
		if not inJunction(c.pos) and not nearLane(c.pos, 24) and not skipTile(math.floor(c.pos.X / TILE), math.floor(c.pos.Z / TILE)) then
			c.id = ck
			table.insert(list, c)
		end
	end
	table.sort(list, function(a, b)
		return a.id < b.id
	end)
	sideCache[key] = list
	return list
end

-- (31 Dec, seen in a Play) a wide main road has outer strips without a traffic lane: their poles counted as a side street's, so the
-- road in front of City Hall had two dim yellow lamps and was black. Traffic within 48 studs = a main road, white lamps
local function besideMain(laneGrid, p: Vector3): boolean
	local cx, cz = math.floor(p.X / 48), math.floor(p.Z / 48)
	for dx = -1, 1 do
		for dz = -1, 1 do
			for _, q in laneGrid[(cx + dx) .. "," .. (cz + dz)] or {} do
				if math.abs(p.Y - q.Y) < 14 and Vector3.new(p.X - q.X, 0, p.Z - q.Z).Magnitude < 48 then
					return true
				end
			end
		end
	end
	return false
end
local sideResolved: { [string]: Vector3 | false } = {}
local sideUnlit: { [string]: boolean } = {}
local function sideHash(c): number
	local gx, gz = string.match(c.id, "^(%-?%d+),(%-?%d+)$")
	return math.abs((tonumber(gx) :: number) * 3 + (tonumber(gz) :: number) * 5)
end
local function resolveSide(c, sets): Vector3?
	local r = sideResolved[c.id]
	if r ~= nil then
		return r or nil
	end
	local lamp = -c.n
	-- (27 Nov) a white lamp on every pole; where the arm would touch something the pole stands without one
	for pass = 1, 2 do
		for _, off in { 0, 1.5, -1, 3 } do
			for _, along in { 0, 6, -6, 12, -12 } do
				local at = c.pos + c.n * off + c.axis * along
				local y, kind = ground(at)
				if y and (kind == "P" or kind == "T") and backed(at, c.n) then
					local base = Vector3.new(at.X, y, at.Z)
					if poleClear(sets, base, if pass == 1 then lamp else nil) then
						sideResolved[c.id] = base
						sideUnlit[c.id] = pass == 2
						regAdd(poleReg, base, "")
						return base
					end
				end
			end
		end
	end
	sideResolved[c.id] = false
	return nil
end

---------------------------------------------------------------------
-- camera gantries, site hoarding (31 Dec: the guard booths are gone, they were plain boxes, one stood on the Shwedagon steps)
---------------------------------------------------------------------
local GANTRY_WHITE = Color3.fromRGB(232, 234, 236)
local LENS = Color3.fromRGB(18, 20, 24)

local function buildGantry(m: Instance, sets, gt): boolean
	for _, back in { 0, 10, 20 } do
		local at = gt.base - gt.dir * back
		local y, kind = ground(at)
		if y and (kind == "P" or kind == "T") then
			local base = Vector3.new(at.X, y, at.Z)
			local ok = not solidAt(CFrame.new(base + Vector3.new(0, GANTRY_H / 2 + 0.3, 0)), Vector3.new(1.4, GANTRY_H, 1.4))
			if ok then
				for yy = 1.5, GANTRY_H + 1, 2 do
					if blocked(sets, base + Vector3.new(0, yy, 0), 0.8) or nearPalm(base + Vector3.new(0, yy, 0), 2.5) then
						ok = false
						break
					end
				end
			end
			if ok then
				for d = 1, gt.reach, 2 do
					local q = base + Vector3.new(0, GANTRY_H - 0.8, 0) - gt.right * d
					if blocked(sets, q, 1.4) or nearPalm(q, 2.5) or nearCross(q, 2) then
						ok = false
						break
					end
				end
			end
			if ok then
				local face = CFrame.lookAt(base, base - gt.dir) -- the cameras look back at the cars coming
				part(m, Vector3.new(GANTRY_H, 0.8, 0.8), CFrame.new(base + Vector3.new(0, GANTRY_H / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2), GANTRY_WHITE, Enum.Material.Metal, Enum.PartType.Cylinder)
				-- the arm sits on the pole's top and runs out over the lanes
				local armMid = base + Vector3.new(0, GANTRY_H + 0.25, 0) - gt.right * (gt.reach / 2)
				part(m, Vector3.new(0.5, 0.5, gt.reach + 0.4), CFrame.lookAt(armMid, armMid - gt.right), GANTRY_WHITE, Enum.Material.Metal)
				-- the cameras hang under the arm, evenly along its outer two thirds
				for k = 1, gt.cams do
					local d = gt.reach * (0.3 + 0.65 * (k - 0.5) / gt.cams)
					local c = base + Vector3.new(0, GANTRY_H - 0.35, 0) - gt.right * d
					local body = face.Rotation + c
					part(m, Vector3.new(0.7, 0.7, 1.6), body, GANTRY_WHITE, Enum.Material.SmoothPlastic)
					part(m, Vector3.new(0.5, 0.5, 0.12), body * CFrame.new(0, 0, -0.86), LENS, Enum.Material.Glass)
				end
				return true
			end
		end
	end
	return false
end

local HOARD_BLUE = Color3.fromRGB(28, 86, 168)
local HOARD_H = 7.5 -- 2.5 m

local function buildHoarding(m: Instance, sets, panels: { any }): number
	local made, good = 0, {} :: { any }
	for _, pn in panels do
		local y, kind = ground(pn.c)
		if y and kind ~= "R" and kind ~= "D" and kind ~= "M" then
			local base = Vector3.new(pn.c.X, y, pn.c.Z)
			local cf = CFrame.lookAt(base, base + pn.n)
			local ok = not solidAt(cf * CFrame.new(0, HOARD_H / 2 + 0.3, 0), Vector3.new(pn.w, HOARD_H - 0.4, 0.3))
			if ok then
				for x = -pn.w / 2 + 0.5, pn.w / 2 - 0.5, 1.5 do
					for yy = 0.8, HOARD_H - 0.4, 2.2 do
						if blocked(sets, (cf * CFrame.new(x, yy, 0)).Position, 0.2) then
							ok = false
							break
						end
					end
					if not ok then
						break
					end
				end
			end
			if ok then
				table.insert(good, { cf = cf, w = pn.w })
			end
		end
	end
	-- (28 Dec: trees took boards out and single blue boards stood about in the grass) a fence is four boards in a row or more
	local run: { [any]: { any } } = {}
	for _, first in good do
		if not run[first] then
			local row = { first }
			run[first] = row
			local i = 1
			while row[i] do
				for _, g in good do
					if not run[g] and (g.cf.Position - row[i].cf.Position).Magnitude < (g.w + row[i].w) / 2 + 2 then
						run[g] = row
						table.insert(row, g)
					end
				end
				i += 1
			end
		end
		if #run[first] >= 4 then
			part(m, Vector3.new(first.w, HOARD_H, 0.25), first.cf * CFrame.new(0, HOARD_H / 2, 0), HOARD_BLUE, Enum.Material.DiamondPlate)
			made += 1
		end
	end
	return made
end

---------------------------------------------------------------------
-- a chunk
---------------------------------------------------------------------
local function chunkXZ(key: string): (number, number)
	local kx, kz = string.match(key, "^(%-?%d+),(%-?%d+)$")
	return (tonumber(kx) :: number) * CHUNK, (tonumber(kz) :: number) * CHUNK
end

-- (28 Nov, owner: "on kabaraye road, the streetlamps are so far away from each other and it becomes dark on some
-- spots") the roads in NO_LAMPS were left to their median lamps, but most of their length has no median wide enough
-- (Kabar Aye: no lamp at all for 3 km, gaps up to 480 studs in P1). At each pole spot of such a road with no lamp head
-- within GAP_R, the power pole gets its lamp (resolve) or, with no pole there (P1 kit districts), a galvanised
-- single-arm kit post (lamp1) stands at the kerb (real: 30-40 m apart, kerb side).
local function gapLampSpot(p, sets): Vector3?
	local _, under = ground(p.pos - p.right * 10.5)
	if under == "D" then
		return nil -- (decks have their parapet lamps)
	end
	for _, along in { 0, 8, -8, 16, -16 } do
		for _, off in if NO_LAMPS[p.road] then { 0, -1.5, 1.5, 3 } else OFFS do
			local at = p.pos + p.right * off + p.dir * along
			local y, kind = ground(at)
			if y and (kind == "P" or kind == "T") then
				local base = Vector3.new(at.X, y, at.Z)
				if (NO_LAMPS[p.road] or backed(at, p.right)) and poleClear(sets, base, -p.right) then
					return base
				end
			end
		end
	end
	return nil
end

-- nil = not ready yet (try again later); false = nothing here
-- (31 Dec, blind judge + measured: greenery fills 20-35% of a real street picture, ours 5-15%) a big street tree between two
-- main-road poles, behind the kerb, wherever a real one would have room. Not near a landmark, showroom, board, stop, junction
-- or a road in the air. Same pictures as the kit's trees, so they draw together. Off: STREET_TREES = false
local STREET_TREES = true
local TREE_OFF = { 9, 13, 17, 6 } -- studs behind the pole line, tried in turn
local function nearLandmark(at: Vector3): boolean
	local root = mapParts()
	local f = root and root:FindFirstChild("Landmarks")
	if not f then
		return true
	end
	overlap.FilterDescendantsInstances = { f }
	return #workspace:GetPartBoundsInBox(CFrame.new(at + Vector3.new(0, 16, 0)), Vector3.new(130, 26, 130), overlap) > 0
end
local function treeClear(ctx, sets, base: Vector3): boolean
	if roadOver(base, 70, 20) or nearLandmark(base) or ctx.inJunction(base) then
		return false
	end
	-- the trunk, then the crown (it may reach over the street and the wires, never into a wall or another tree)
	if solidAt(CFrame.new(base + Vector3.new(0, 7, 0)), Vector3.new(5, 13, 5)) or solidAt(CFrame.new(base + Vector3.new(0, 23, 0)), Vector3.new(30, 18, 30)) then
		return false
	end
	for y = 1.5, 13, 3 do
		if blocked(sets, base + Vector3.new(0, y, 0), 2) then
			return false
		end
	end
	for a = 0, 7 do
		local d = Vector3.new(math.cos(a * math.pi / 4), 0, math.sin(a * math.pi / 4))
		if blocked(sets, base + d * 17 + Vector3.new(0, 20, 0), 1) or blocked(sets, base + d * 9 + Vector3.new(0, 26, 0), 1) then
			return false
		end
	end
	return not (nearPalm(base, 26) or nearGantry(base, 30) or nearStop(base + Vector3.new(0, 2, 0), 18) or nearPole(base + Vector3.new(0, 1, 0), 12))
end
local function buildTree(m: Instance, ctx, sets, p, id: number, boards): boolean
	for _, off in TREE_OFF do
		local at = p.pos - p.dir * (EVERY / 2 + (id * 29) % 17 - 8) + p.right * off
		local y, kind = ground(at)
		if y and math.abs(y - p.pos.Y) < 5 and (kind == "P" or kind == "T") and backed(at, p.right) then
			local base = Vector3.new(at.X, y - 0.3, at.Z)
			local ok = treeClear(ctx, sets, base)
			for _, b in if ok then boards else {} do
				if math.abs(b.X - at.X) < 70 and math.abs(b.Z - at.Z) < 70 then
					ok = false
				end
			end
			if ok then
				local pieces = kitPieces("ot1")
				if not pieces then
					return false
				end
				if pieces.alts then
					pieces = KD.pick(pieces.alts, at.X, at.Z)
				end
				local k = 0.86 + (id * 37 % 30) / 100
				local cf = CFrame.new(base) * CFrame.Angles(0, id * 2.4, 0)
				for _, tp in ipairs(pieces) do
					local q = tp.part:Clone()
					q.Size = tp.size * k
					q.CFrame = cf * CFrame.new(tp.c * k) * (tp.r or CFrame.identity)
					local skin = q:FindFirstChildOfClass("SurfaceAppearance")
					if skin then
						skin.Color = KD.LEAF[id % #KD.LEAF + 1]
					end
					q:AddTag("StreetTree31")
					q.Parent = m
				end
				return true
			end
		end
	end
	return false
end

local function buildChunk(ctx, key: string, chunk, folder: Instance, full: boolean): Model | false | nil
	local x0, z0 = chunkXZ(key)
	local _, collide = mapParts()
	if not collide then
		return nil
	end
	-- the kit round the chunk (and its neighbours, for the wires out of it) must be built first
	if not kitReady(x0 - 170, z0 - 170, x0 + CHUNK + 170, z0 + CHUNK + 170) then
		return nil
	end
	regPurge(key)
	local sets = blockersFor(x0 - CHUNK, z0 - CHUNK, x0 + 2 * CHUNK, z0 + 2 * CHUNK)
	local poles = ctx.poles
	local m = Instance.new("Model")
	m.Name = "Roadside"
	m:SetAttribute("Chunk", key)
	local any = false
	-- palms first (their trunks are what the cross wires keep off)
	if buildPalms(m, sets, key, chunk and chunk.palms) > 0 then
		any = true
	end
	task.wait()
	for _, id in chunk and chunk.p or {} do
		local p = poles[id]
		local base = resolve(poles, id, sets)
		local deck = not base and deckSpot(poles, id)
		if deck then
			any = true
			buildDeckLamp(m, p, deck)
		elseif not base and not lampNear(p.pos - p.right * 6, if NO_LAMPS[p.road] then GAP_R else DARK_R, m) then
			local lb = gapLampSpot(p, sets)
			if lb then
				any = true
				kitLamp(m, "lamp1", CFrame.lookAt(lb, lb - p.right))
				regAdd(poleReg, lb, key)
			end
		end
		if base then
			any = true
			local lamp = if not unlit[id] then "white" else nil
			local rk = RP.kit(base)
			local look = rk and RP.look(sets, base, p.dir, p.right, id, true, p.prev == nil or p.cross ~= nil)
			local shaft = if look then RP.build(m, rk, look, lamp, (base - viewAt).Magnitude, full) else buildPole(m, p.dir, p.right, base, id, lamp)
			local mine = anchors(p.dir, p.right, base)
			-- the run back to the previous pole
			local prevBase = p.prev and resolve(poles, p.prev, sets)
			if prevBase then
				local q = poles[p.prev]
				local theirs = anchors(q.dir, q.right, prevBase)
				if look and RP.kit(prevBase) then
					if (base - prevBase).Magnitude < EVERY * 1.6 then
						RP.span(shaft, rk, sets, RP.look(sets, prevBase, q.dir, q.right, p.prev, true, q.prev == nil or q.cross ~= nil), look, full)
					end
				elseif (mine[1] - theirs[1]).Magnitude < EVERY * 1.6 then
					wire(shaft, sets, near(theirs, base), near(mine, prevBase), 0.12, 0.05)
					wire(shaft, sets, theirs[3], mine[3], 0.42, 0.065) -- the thick bundles
					if full then
						wire(shaft, sets, theirs[4], mine[4], 0.3, 0.08)
						wire(shaft, sets, theirs[5], mine[5], 0.22, 0.095)
					end
				end
			end
			local crossBase = p.cross and resolve(poles, p.cross, sets)
			if crossBase then
				local q = poles[p.cross]
				local theirs = anchors(q.dir, q.right, crossBase)
				local over = look and RP.kit(crossBase) and RP.look(sets, crossBase, q.dir, q.right, p.cross, true, q.prev == nil or q.cross ~= nil)
				if over then -- (over the road: a thin bundle from the low-voltage height, so it stays 6 m up)
					local a, b = (look.cf * CFrame.new(0, 23.2, 0.5)).Position, (over.cf * CFrame.new(0, 23.2, 0.5)).Position
					for _, s in wire(shaft, sets, a, b, 0.6, 0.035, nil, { id = rk:GetAttribute("Bundle"), len = 17, clear = 0.3 }) or {} do
						regAdd(crossReg, s, key)
					end
				end
				for _, pr in if over then {} else { { 1, 0.12, 0.045 }, { 3, 0.28, 0.06 } } do
					local from = if pr[1] == 1 then near(mine, crossBase) else mine[pr[1]]
					local to = if pr[1] == 1 then near(theirs, base) else theirs[pr[1]]
					local pts = wire(shaft, sets, from, to, pr[2], pr[3])
					for _, s in pts or {} do
						regAdd(crossReg, s, key)
					end
				end
			end
		end
	end
	task.wait()
	for i, id in if STREET_TREES and chunk then chunk.p else {} do
		if (full or i % 2 == 1) and buildTree(m, ctx, sets, poles[id], id, ctx.boards) then -- (low-end mode: every second one)
			any = true
		end
		if i % 4 == 0 then
			task.wait()
		end
	end
	for _, b in chunk and chunk.b or {} do
		if (full or b.n % 2 == 1) and buildBoard(m, ctx, sets, b, key) then -- (low-end mode: every second one)
			any = true
		end
	end
	for _, gt in chunk and chunk.gantries or {} do
		if buildGantry(m, sets, gt) then
			any = true
		end
	end
	if chunk and chunk.hoard and buildHoarding(m, sets, chunk.hoard) > 0 then
		any = true
	end
	for _, s in chunk and chunk.stops or {} do
		if buildStop(m, sets, s, key) then
			any = true
		end
	end
	for _, h in if MANHOLES and chunk then chunk.mh else {} do
		if buildManhole(m, h) then
			any = true
		end
	end
	-- side streets: a pole per cell, wired to the next pole along the street
	local mineSide = sideCandidates(key, ctx.laneGrid, ctx.inJunction, ctx.skipTile)
	if #mineSide > 0 then
		local around = {}
		for dx = -1, 1 do
			for dz = -1, 1 do
				local k2 = math.floor(x0 / CHUNK + dx) .. "," .. math.floor(z0 / CHUNK + dz)
				for _, c in sideCandidates(k2, ctx.laneGrid, ctx.inJunction, ctx.skipTile) do
					table.insert(around, c)
				end
			end
		end
		for _, c in mineSide do
			local base = resolveSide(c, sets)
			if base then
				any = true
				local h = sideHash(c)
				local lamp = if sideUnlit[c.id] then nil elseif besideMain(ctx.laneGrid, base) then "white" else "side"
				local rk = RP.kit(base)
				local look = rk and RP.look(sets, base, c.axis, c.n, h, false, false)
				local shaft = if look then RP.build(m, rk, look, lamp, (base - viewAt).Magnitude, full) else buildPole(m, c.axis, c.n, base, h, lamp)
				-- the next pole forward along the street
				local best, bd = nil, 150
				for _, o in around do
					if o ~= c then
						local d = Vector3.new(o.pos.X - c.pos.X, 0, o.pos.Z - c.pos.Z)
						local len = d.Magnitude
						if len > 45 and len < bd and d.Unit:Dot(c.axis) > 0.92 then
							best, bd = o, len
						end
					end
				end
				local ob = best and resolveSide(best, sets)
				if ob and look and RP.kit(ob) then
					RP.span(shaft, rk, sets, look, RP.look(sets, ob, best.axis, best.n, sideHash(best), false, false), full)
				elseif ob then
					local mine = anchors(c.axis, c.n, base)
					local theirs = anchors(best.axis, best.n, ob)
					wire(shaft, sets, near(mine, ob), near(theirs, base), 0.12, 0.05)
					wire(shaft, sets, mine[3], theirs[3], 0.36, 0.065)
					if full then
						wire(shaft, sets, mine[4], theirs[4], 0.26, 0.085)
					end
				end
			end
		end
	end
	if not any then
		m:Destroy()
		return false
	end
	m.Parent = folder
	return m
end

local started = false
function YangonRoadside.start(qualityScale: (() -> number)?)
	if started then
		return
	end
	started = true
	CollectionService:GetInstanceAddedSignal("ShelterAd"):Connect(dressShelterAd)
	for _, q in CollectionService:GetTagged("ShelterAd") do
		dressShelterAd(q)
	end
	LampPools.start() -- (24 Dec) the light the lamps throw on the road, low-end mode too
	task.spawn(function()
		local g
		for _ = 1, 60 do
			g = RivieraTraffic.build()
			if g then
				break
			end
			task.wait(2)
		end
		if not g or not g.lanesData then
			return
		end
		-- the kit's tiles (which tile names will be built), and the tiles whose street layer has poles and cables
		local kit = ReplicatedStorage:FindFirstChild("YgnKit")
		local streetTiles: { [string]: boolean } = {}
		for _, f in (kit and kit:GetChildren()) or {} do
			if f:IsA("Folder") and string.sub(f.Name, 1, 5) == "Data_" then
				local meta = f:FindFirstChild("Meta")
				local own = meta and tonumber(string.match(meta.Value, "LOAD=([%d%.]+)") or "")
				local pre = if own then "S" else ""
				for _, v in f:GetChildren() do
					if v:IsA("StringValue") and v.Name ~= "Meta" then
						kitTiles[pre .. v.Name] = math.min(own or 1000, kitTiles[pre .. v.Name] or 1000) -- (1000: YangonKitStream's LOAD)
						if string.match(f.Name, "^Data_P%d+S$") then
							streetTiles[v.Name] = true
						end
					end
				end
			end
		end
		local function skipTile(i: number, j: number): boolean
			return streetTiles[i .. "_" .. j] == true
		end
		local poles, chunks, laneGrid, inJunction, junctions = plan(g, skipTile)
		local ctx = { poles = poles, laneGrid = laneGrid, inJunction = inJunction, skipTile = skipTile, boards = {} }
		-- the billboards' places
		local nb = 0
		for size, x, y, z, fx, fz in string.gmatch(BOARDS, "(%a) (%S+) (%S+) (%S+) (%S+) ([^;]+);") do
			nb += 1
			local pos = Vector3.new(tonumber(x) :: number, tonumber(y) :: number, tonumber(z) :: number)
			table.insert(ctx.boards, pos)
			local bk = math.floor(pos.X / CHUNK) .. "," .. math.floor(pos.Z / CHUNK)
			chunks[bk] = chunks[bk] or { p = {}, b = {} }
			table.insert(chunks[bk].b, { pos = pos, dir = Vector3.new(tonumber(fx) :: number, 0, tonumber(fz) :: number).Unit, size = size, n = nb })
		end
		-- construction sites (hoarding), into the chunks
		local dataMod = Shared:FindFirstChild("YangonRoadsideData")
		local okData, data = pcall(function()
			return dataMod and require(dataMod)
		end)
		if okData and data then
			local function chunkOf(x: number, z: number)
				local key = math.floor(x / CHUNK) .. "," .. math.floor(z / CHUNK)
				chunks[key] = chunks[key] or { p = {}, b = {} }
				return chunks[key]
			end
			-- (27 Nov) bus stops: snapped to the nearest outer lane they stand to the right of (Myanmar drives on the
			-- right), off P1's street-layer tiles
			for xs, zs, ks in string.gmatch(data.Stops or "", "(%-?[%d%.]+),(%-?[%d%.]+),(%a)") do
				local x, z = tonumber(xs) :: number, tonumber(zs) :: number
				local best, bd = nil, 40
				local cx, cz = math.floor(x / 64), math.floor(z / 64)
				for dx = -1, 1 do
					for dz = -1, 1 do
						for _, q in outerPts[(cx + dx) .. "," .. (cz + dz)] or {} do
							local off = Vector3.new(x - q.p.X, 0, z - q.p.Z)
							local d = off.Magnitude
							if d < bd and off:Dot(q.dir:Cross(Vector3.yAxis)) > -2 then
								best, bd = q, d
							end
						end
					end
				end
				if best and not skipTile(math.floor(best.p.X / TILE), math.floor(best.p.Z / TILE)) and not inJunction(best.p) then
					local c = chunkOf(best.p.X, best.p.Z)
					c.stops = c.stops or {}
					table.insert(c.stops, { p = best.p, dir = best.dir, right = best.dir:Cross(Vector3.yAxis), kind = ks })
				end
			end
			for _, ring in data.Sites or {} do
				local pts = {}
				for xs, zs in string.gmatch(ring, "(%-?[%d%.]+),(%-?[%d%.]+)") do
					table.insert(pts, Vector3.new(tonumber(xs) :: number, 0, tonumber(zs) :: number))
				end
				-- each panel faces out of the ring's middle
				local mid = Vector3.zero
				for _, q in pts do
					mid += q
				end
				mid /= math.max(#pts, 1)
				for k = 1, #pts - 1 do
					local a, b = pts[k], pts[k + 1]
					local len = (b - a).Magnitude
					if len > 1 then
						local d = (b - a).Unit
						local nOut = d:Cross(Vector3.yAxis)
						if nOut:Dot((a + b) / 2 - mid) < 0 then
							nOut = -nOut
						end
						-- panels butt end to end; 0.2 kept clear at each corner so two edges' panels never meet
						local usable = len - 0.4
						local n = math.max(1, math.floor(usable / 8 + 0.5))
						local w = usable / n
						for i = 1, n do
							local cpos = a + d * (0.2 + (i - 0.5) * w)
							local c = chunkOf(cpos.X, cpos.Z)
							c.hoard = c.hoard or {}
							table.insert(c.hoard, { c = cpos, n = nOut, w = w - 0.02 })
						end
					end
				end
			end
		end
		outerPts = {} -- (24 Dec) only the bus stops above needed them: ~10 MB on a phone
		-- the map folders the overlap query can't see into (visual meshes): indexed once, then as they stream in
		task.spawn(function()
			local root = Config.mapRoot and Config.mapRoot()
			if root then
				for _, n in { "Parks", "Landmarks", "Pagodas" } do
					local f = root:FindFirstChild(n)
					if f then
						watchStatic(f)
					end
				end
				local green = root:FindFirstChild("Green")
				local edges = green and green:FindFirstChild("Edges")
				if edges then
					watchStatic(edges)
				end
			end
		end)
		local folder = Instance.new("Folder")
		folder.Name = "YangonRoadside"
		folder.Parent = workspace
		local built: { [string]: Model | false } = {}
		LampPools.usePlan(poles, chunks, CHUNK, built, junctions)
		local prevAt, prevT, vel = nil, os.clock(), Vector3.zero
		local function beat()
			local q = if qualityScale then qualityScale() else 1
			local full = q > 0.5
			local load = if full then LOAD else LOAD * 0.7
			local cam = workspace.CurrentCamera
			local at = if cam then cam.CFrame.Position else Vector3.zero
			-- (27 Nov, owner: "when u go fast, the streetlights & its lighting take time to load") everything is built and
			-- lit for where the camera WILL be: LOOK_AHEAD s ahead at its present speed (smoothed, flat)
			local now = os.clock()
			if prevAt and now > prevT then
				local v = (at - prevAt) / (now - prevT)
				vel = vel:Lerp(Vector3.new(v.X, 0, v.Z), 0.5)
				if vel.Magnitude > 600 then -- (top speed: 273 mph = 349 studs/s, tuned more)
					vel = Vector3.zero -- (a teleport, not driving)
				end
			end
			prevAt, prevT = at, now
			local ahead = at + vel * LOOK_AHEAD
			local fast = vel.Magnitude > 60
			local rd = Players.LocalPlayer:GetAttribute("RenderDist")
			RP.step(at, full)
			viewAt, viewAhead, viewMult = at, ahead, if type(rd) == "number" then rd elseif full then 1 else 0.5
			-- the lamps' lights: at night, normal quality, within LIGHT_R of the camera or of the point ahead (phones: few
			-- lights); only the SHADOW_N nearest the point ahead cast shadows (FPS)
			local lampsOn = isNight()
			local lit = {}
			for _, l in CollectionService:GetTagged("RoadsideLamp") do
				local h = l.Parent
				if l:IsA("Light") and h and h:IsA("Attachment") then
					local w = h.WorldPosition
					local on = lampsOn and full and ((w - at).Magnitude < LIGHT_R or (w - ahead).Magnitude < LIGHT_R)
					l.Enabled = on
					if on then
						table.insert(lit, l)
					end
				end
			end
			for _, l in CollectionService:GetTagged("LODLight") do
				local h = l.Parent
				if l.Enabled and h and h.Name == "LampLight" and h:IsA("Attachment") then
					table.insert(lit, l) -- (the street kit's and medians' lamps: WorldFx turns them on, shadows are kept here)
				end
			end
			local d = {}
			for _, l in lit do
				local w = (l.Parent :: Attachment).WorldPosition
				d[l] = math.min((w - ahead).Magnitude, (w - at).Magnitude * 1.5)
			end
			table.sort(lit, function(x, y)
				return d[x] < d[y]
			end)
			for i, l in lit do
				local shade = NL.Shadows and full and i <= SHADOW_N
				if (l :: Light).Shadows ~= shade then
					(l :: Light).Shadows = shade
				end
			end
			-- billboards and shelter ads: lit (no light influence) at night within AD_R of the camera, the boards by their own
			-- flood lamps (the glass goes Neon; no Light objects)
			for _, sg in CollectionService:GetTagged("RoadsideAd") do
				local h = sg.Parent
				if sg:IsA("SurfaceGui") and h and h:IsA("BasePart") then
					local on = lampsOn and (h.Position - at).Magnitude < AD_R
					if (sg.LightInfluence == 0) ~= on then
						sg.LightInfluence = if on then 0 else 1
						sg.Brightness = if on then 1.15 else 1
						local im = sg:FindFirstChildWhichIsA("ImageLabel")
						local flood = im and im:FindFirstChild("Flood")
						if flood and flood:IsA("UIGradient") then
							flood.Enabled = on
						end
						local lens = h.Parent and h.Parent:FindFirstChild("Lens")
						if lens and lens:IsA("BasePart") then
							lens.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
						end
					end
				end
			end
			-- chunks within load of the camera or of the point ahead, the nearest to the point ahead first, built for up to
			-- BUILD_MS a beat (more chunks a beat when moving fast)
			local want = {}
			for _, c in { at, ahead } do
				local cx, cz = math.floor(c.X / CHUNK), math.floor(c.Z / CHUNK)
				local reach = math.ceil(load / CHUNK)
				for dx = -reach, reach do
					for dz = -reach, reach do
						local key = (cx + dx) .. "," .. (cz + dz)
						if built[key] == nil and not want[key] then
							local mx, mz = (cx + dx + 0.5) * CHUNK, (cz + dz + 0.5) * CHUNK
							local dist = Vector3.new(mx - c.X, 0, mz - c.Z).Magnitude
							if dist < load then
								want[key] = Vector3.new(mx - ahead.X, 0, mz - ahead.Z).Magnitude
							end
						end
					end
				end
			end
			local order = {}
			for key in want do
				table.insert(order, key)
			end
			table.sort(order, function(x, y)
				return want[x] < want[y]
			end)
			local made, t0 = 0, os.clock()
			for _, key in order do
				if (os.clock() - t0) * 1000 > (if not fast then BUILD_MS elseif LowEnd.on then BUILD_MS_LOW else BUILD_MS_FAST) then
					break
				end
				local fine, r = pcall(buildChunk, ctx, key, chunks[key], folder, full)
				if not fine then
					warn("[CityLegends] roadside " .. key .. ": " .. tostring(r))
					r = false
				end
				if r ~= nil then
					built[key] = r
					made += 1
				end
			end
			for key, m in built do
				local x, z = string.match(key, "^(%-?%d+),(%-?%d+)$")
				local mx, mz = (tonumber(x) :: number + 0.5) * CHUNK, (tonumber(z) :: number + 0.5) * CHUNK
				if Vector3.new(mx - at.X, 0, mz - at.Z).Magnitude > DROP then
					if m then
						m:Destroy()
					end
					regPurge(key)
					built[key] = nil
				end
			end
			task.wait(if made > 0 or fast then 0.05 else 0.25)
		end
		-- (2 Jan 2027) a phone that hangs for a moment ends the script with a timeout: then no lamp, pole or cable came any more
		while true do
			local fine, err = pcall(beat)
			if not fine then
				warn("[CityLegends] roadside: " .. tostring(err))
				task.wait(1)
			end
		end
	end)
end

return YangonRoadside
