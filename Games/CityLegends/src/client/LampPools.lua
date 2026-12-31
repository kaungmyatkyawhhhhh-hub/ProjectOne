--[[
	LampPools (client, 2026-12-24): the light the street lamps throw on the road, without real lights.

	Why: low-end mode has no real lamp lights at all (WorldFx, YangonRoadside), so most players drove in the dark; in
	normal mode a lamp's SpotLight reaches ~50 studs, the lamps stand 100-160 apart and none is lit past ~220. Owner:
	"irl, night lights are white, not dim", "at night its hard to see because when u go fast, the streetlights & its
	lighting take time to load", "it becomes dark on some spots which we dont want".

	How: one flat Beam lies on the road under each lamp (picture: tools/lamps/lamp_pool.py). A fixed number of Beams is
	made at the start and moved to the lamps that matter: nothing is made while driving. All have the same picture and
	flags, so the engine can draw them together.
	  * which lamps: every lamp head with a glow sprite (tag LampHalo) beside a LampLight attachment: the street kit's
	    (lamp1, lamp2, ppolel), YangonRoadside's, YangonMedians' and the bridge's. A lamp stays known after it is taken
	    down. Main-road lamps that are not built yet come from YangonRoadside's plan, only past PLANNED_FROM.
	  * shape: rays on the road's collision give the width (carriageway + pavement), the slope and its bend; the length is
	    OVERLAP x the distance to the next lamp of the row, so there is no dark bar between two lamps.
	  * strength: fades to 0 at RANGE and with the daylight; where the lamp's real light is on, REAL of it stays (the real
	    light only reaches ~50 studs, the rest of the road between two lamps still needs the pool).
	  * junctions with signals have no lamps on them, so their middle was a black hole: one round pool lies on each (25 Dec).
	  * low-end mode: one more Beam in front of your own car, past the 60 studs a real headlight reaches.
	  * rain (26 Dec): a wet road mirrors each lamp as a long soft streak between its foot and you (streaks()).

	LampPools.start(); LampPools.usePlan(poles, chunks, chunkSize, built) from YangonRoadside.
	Studio only: workspace attribute LampPoolsOff = true hides them (to measure their cost).
	Vault: City Legends/2026-12-24 Low-end phones - optimisation.md
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local WorldFx = require(script.Parent:WaitForChild("WorldFx"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))

local LampPools = {}

local IMAGE = "rbxassetid://83679450963874" -- imports/ui_pack/lamp_pool.png ("" = no pools)
local RANGE, FADE_FROM = 560, 430 -- studs: gone at RANGE, full up to FADE_FROM (26 Dec: was 700, 430; past 560 the road is 6 pixels high)
local BEHIND = 260 -- lamps behind the camera count only this near
local COUNT, COUNT_LOW = 64, 44 -- pools shown at once (normal, low-end)
local SPARE = 10 -- more Beams, for the pools fading out
local MAIN, SIDE = 0.43, 0.22 -- (29 Dec: 0.36, 0.16, with the night darker around them) strength (1 - Transparency): white main roads, dim yellow side streets (26 Dec: MAIN was 0.25, SIDE 0.1)
-- (26 Dec) close by, a pool is a pale veil over the asphalt; far off it is all the light there is: this share of it at
-- NEAR_FROM studs from the camera, all of it from NEAR_TO on. Measured at PARTS places along the pool: the one under your
-- car is weak where you are and full at its far end (one share for the whole pool left a dark bar 100 studs ahead)
local PARTS = 5
local NEAR, NEAR_FROM, NEAR_TO = 0.35, 50, 150
-- NEAR on a side street: the lane was brightest at your feet, now it leads forward like a main road (1, and SIDE 0.1 = as before)
local NEAR_SIDE = 0.35
local SHARED = 0.6 -- of it, where a lamp on the other kerb lights the same road
local REAL, LIT_FROM, LIT_TO = 0.35, 25, 70 -- of it, where the lamp's real light is on: up to LIT_FROM studs from the lamp, all of it from LIT_TO on
local FADE_TIME = 0.8 -- s from nothing to MAIN
local OVERLAP = 1.35 -- pool length / distance to the next lamp (lamp_pool.py: the darkest spot is then ~63 %)
local LEN_MIN, LEN_MAX, LEN_DEFAULT = 110, 305, 142 -- (26 Dec: MAX was 215)
local ROW = 235 -- the next lamp of the row is looked for this far (26 Dec: was 200; the gap by the start is 226: a black bar)
local LIFT = 0.16 -- over the road (its paint is at 0.08)
-- a camera near the ground saw the light film in front of the tyres' feet: there it is pushed back; from above it would
-- sink into the road, so the push is gone at PUSH_NONE (degrees between the level and the lower edge of the picture)
local PUSH, PUSH_ALL, PUSH_NONE = 0.75, 20, 35
local PLANNED_FROM, PLANNED_FROM_LOW = 250, 150 -- a lamp that is only planned shows from this far (low-end builds them later)
local KEEP_SHAPE = 300 -- a pool nearer than this keeps its shape (a change would be seen)
local CELL = 256
local HEAD_NEAR, HEAD_FAR, HEAD_WIDTH, HEAD_STRENGTH = 26, 150, 46, 0.2 -- the headlight pool (low-end), studs from the car
local STREAK = "rbxassetid://137272848426104" -- imports/sync/fx/streak.png (tools/fx_pictures.py)
local STREAKS, STREAKS_LOW = 14, 6 -- lamps mirrored at once
local STREAK_FROM, STREAK_TO = 45, 330 -- studs from the camera: faded out at both
local STREAK_WIDE, STREAK_STRENGTH = 0.05, 0.42 -- width / distance (the same width on the screen everywhere); strength when soaked

type Shape = { a0: CFrame, a1: CFrame, c0: number, c1: number, width: number }
type Lamp = {
	at: Vector3, -- the head
	u: Vector3, -- along the road (flat)
	side: boolean, -- a side street's yellow lamp
	light: Light?, -- its real light, while it is built
	shape: Shape | false | nil, -- nil = not measured yet, false = no road under it
	out: boolean?, -- knocked over: no light
	base: any, -- what the lateral rays found (kept for a new length)
	length: number,
	share: number, -- 1, or SHARED
	stale: boolean, -- a neighbour came: look at the length again
	tries: number,
	nextTry: number,
	score: number,
	slot: any,
	checkAt: number, -- (planned lamps) when to look again for a real lamp beside it
	taken: boolean,
	cross: number?, -- (a junction's pool) its radius
}

local cells: { [number]: { Lamp } } = {}
local byPlace: { [string]: Lamp } = {}
local lampOf: { [Instance]: Lamp } = setmetatable({}, { __mode = "k" }) :: any
local planned: { [number]: Lamp } = {}
local crosses: { Lamp } = {} -- the junctions with signals
local plan: { poles: any, chunks: any, size: number, built: any }? = nil

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
local function cellKey(cx: number, cz: number): number
	return cx * 4096 + cz
end
local function eachNear(p: Vector3, r: number, f: (Lamp) -> ())
	for cx = math.floor((p.X - r) / CELL), math.floor((p.X + r) / CELL) do
		for cz = math.floor((p.Z - r) / CELL), math.floor((p.Z + r) / CELL) do
			for _, lamp in cells[cellKey(cx, cz)] or {} do
				f(lamp)
			end
		end
	end
end
local function newLamp(at: Vector3, u: Vector3, side: boolean): Lamp
	return { at = at, u = u, side = side, light = nil, shape = nil, base = nil, length = 0, share = 1, stale = true, tries = 0, nextTry = 0, score = 0, slot = nil, checkAt = 0, taken = false }
end

---------------------------------------------------------------------
-- which lamps there are
---------------------------------------------------------------------
local function addLamp(halo: Instance)
	local head = halo.Parent
	if not (halo:IsA("BillboardGui") and head and head:IsA("BasePart") and head:IsDescendantOf(workspace)) then
		return -- (the kit's templates in ReplicatedStorage carry the tag too)
	end
	local holder = head:FindFirstChild("LampLight")
	local light = holder and holder:FindFirstChildWhichIsA("Light")
	if not light then
		return -- (another night sign with the tag)
	end
	local p = head.Position
	local place = string.format("%d,%d,%d", p.X, p.Y, p.Z)
	local lamp = byPlace[place]
	if not lamp then
		-- a kit head (SpotLight) has its arm along Z, so the road runs along X; the bridge's box heads the other way
		local u = flat(if light:IsA("SpotLight") then head.CFrame.RightVector else head.CFrame.LookVector)
		if u.Magnitude < 0.5 then
			return
		end
		lamp = newLamp(p, u.Unit, light.Color.B < 0.6)
		byPlace[place] = lamp
		local key = cellKey(math.floor(p.X / CELL), math.floor(p.Z / CELL))
		cells[key] = cells[key] or {}
		table.insert(cells[key], lamp)
		eachNear(p, 220, function(other)
			other.stale = true
		end)
	end
	if lamp.shape == false then
		lamp.shape, lamp.tries, lamp.nextTry = nil, 0, 0 -- (built again: its road may be there now)
	end
	lamp.light = light
	lampOf[halo] = lamp
end

---------------------------------------------------------------------
-- a pool's shape on the road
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
	rayParams.FilterDescendantsInstances = { collide :: Instance, workspace.Terrain }
	return true
end
-- the ground near height y: its height and kind (RoadBox: R road, D deck, P pavement, M median ...; T terrain)
local function ground(p: Vector3, y: number, up: number, down: number): (number?, string?)
	local hit = workspace:Raycast(Vector3.new(p.X, y + up, p.Z), Vector3.new(0, -(up + down), 0), rayParams)
	if not hit then
		return nil, nil
	end
	return hit.Position.Y, if hit.Instance == workspace.Terrain then "T" else hit.Instance:GetAttribute("RoadBox")
end

-- across the road from the lamp: the carriageway and up to 12 studs of pavement on each side. A lamp may hang over the
-- pavement or stand on a median: then the road is looked for from there (a median's twin lamp lights both sides of it).
local function across(lamp: Lamp): any
	local n = lamp.u:Cross(Vector3.yAxis)
	-- (31 Dec) the Dala bridge's lamps hang a stud outside its deck: nothing under them but the river, and the whole bridge stayed black
	local at, start = lamp.at, 0
	local y0, kind0 = ground(at, at.Y, 0, 45)
	for _, off in { 4, -4, 8, -8 } do
		if y0 then
			break
		end
		at, start = lamp.at + n * off, off
		y0, kind0 = ground(at, at.Y, 0, 45)
	end
	if not y0 then
		return nil
	end
	local deck = kind0 == "D"
	local onRoad: { { off: number, y: number } } = {}
	if kind0 == "R" or deck then
		table.insert(onRoad, { off = 0, y = y0 })
	end
	local ends = {}
	for _, way in { 1, -1 } do
		local seen = kind0 == "R" or kind0 == "D"
		local last, y, walk = 0, y0, 0
		for off = 4, 60, 4 do
			local h, kind = ground(at + n * (off * way), y, 3, 4)
			if not h or math.abs(h - y) > 1.2 then
				break
			end
			if kind == "R" or kind == "D" then
				if seen and walk > 0 then
					break -- (another road past the pavement)
				end
				seen, walk = true, 0
				deck = deck or kind == "D"
				table.insert(onRoad, { off = off * way, y = h })
			elseif kind == "M" then
				if seen then
					break
				end
			elseif (kind == "P" or kind == "T") and not deck then
				walk += 4
				if walk > 12 then
					break
				end
			else
				break
			end
			last, y = off, h
		end
		table.insert(ends, last * way)
	end
	if #onRoad == 0 then
		return nil
	end
	local a, b = ends[1], ends[2]
	-- (31 Dec) lamps along both edges of a wide deck (Dala): each lights its own half. Both pools used to lie on the barrier
	-- in the middle, and the outer lanes stayed black
	local half = false
	if deck and a - b > 44 and math.min(a, -b) < 10 then
		if a > -b then
			a = (a + b) / 2
		else
			b = (a + b) / 2
		end
		half = true
	end
	local mid = (a + b) / 2
	local line = onRoad[1] -- (heights are read on the carriageway, not on a median or a kerb in the middle)
	for _, s in onRoad do
		if math.abs(s.off - mid) < math.abs(line.off - mid) then
			line = s
		end
	end
	return {
		mid = at + n * mid,
		line = at + n * line.off,
		y = line.y,
		deck = deck,
		a = a + start, -- (its two edges, from the lamp)
		b = b + start,
		-- (the picture is soft at its edges: a little wider than the road; on a deck nothing may hang over its edge)
		width = if half then (a - b) * 1.5 elseif deck then math.max(a - b, 24) else math.clamp((a - b) * 1.15, 34, 100),
		-- (27 Dec: it used to lie over the pavement, 0.6 over the road, and every tyre stood in a grey film at night. The
		-- pavement has the lamp's real light close by)
		lift = LIFT,
		bright = if half then 1.6 else 1, -- (both rows no longer lie on top of each other; the real bridge is the brightest road in town)
	}
end

-- lay it along the road: the ground at 5 points, a curve through both ends and the middle, lifted over the other two
local function lay(lamp: Lamp, base: any, length: number): Shape?
	for _, k in { 1, 0.7, 0.45 } do -- (shorter where the road ends, bends off a deck or drops)
		local half = length / 2 * k
		local ys: { [number]: number } = {}
		local mid = ground(base.line, base.y, 5, 6)
		if not mid then
			return nil
		end
		ys[0] = mid
		local good = true
		for _, way in { 1, -1 } do
			local y = mid
			for i = 1, 2 do
				local h, kind = ground(base.line + lamp.u * (half * way * i / 2), y, 12, 14)
				if not h or math.abs(h - y) > half / 2 * 0.14 + 0.8 or (base.deck and kind ~= "D" and kind ~= "R") then
					good = false
					break
				end
				ys[way * i], y = h, h
			end
			if not good then
				break
			end
		end
		if good then
			local function at(s: number, y: number): Vector3
				local p = base.mid + lamp.u * (half * s)
				return Vector3.new(p.X, y, p.Z)
			end
			local p0, pm, p3 = at(-1, ys[-2]), at(0, mid), at(1, ys[2])
			local ctl = pm * 2 - (p0 + p3) / 2
			local lift = 0
			for s, h in { [-0.5] = ys[-1], [0.5] = ys[1] } do
				local t = (s + 1) / 2
				local y = (1 - t) ^ 2 * p0.Y + 2 * t * (1 - t) * ctl.Y + t ^ 2 * p3.Y
				lift = math.max(lift, h - y)
			end
			-- (31 Dec: over a bumpy crossing the light hung 2 studs up and veiled the lower half of the cars) first a shorter
			-- pool, and never more than this over its own curve: the bump stands out of the light instead
			if lift > 0.6 and k > 0.5 then
				continue
			end
			local up = Vector3.yAxis * (base.lift + math.min(lift, 0.35))
			local v0, v1 = (ctl - p0) * (2 / 3), (p3 - ctl) * (2 / 3)
			local n = lamp.u:Cross(Vector3.yAxis)
			-- (a Beam runs along its attachments' X and is as wide as their Y: Y flat across the road lays it down)
			local function turned(p: Vector3, v: Vector3): CFrame
				local x = v.Unit
				return CFrame.fromMatrix(p + up, x, n, x:Cross(n))
			end
			return { a0 = turned(p0, v0), a1 = turned(p3, v1), c0 = v0.Magnitude, c1 = v1.Magnitude, width = base.width }
		end
	end
	return nil
end

-- the pool's length from the lamps before and after it in its row; and whether a lamp across the road shares its road
local function wantedLength(lamp: Lamp): number
	local n = lamp.u:Cross(Vector3.yAxis)
	local ahead, back = math.huge, math.huge
	local function neighbour(other: Lamp)
		local d = other.at - lamp.at
		local along = d:Dot(lamp.u)
		local side = d:Dot(n)
		if math.abs(d.Y) < 25 and math.abs(other.u:Dot(lamp.u)) > 0.85 then
			if math.abs(side) >= 16 then
				if math.abs(along) < 60 and side < lamp.base.a and side > lamp.base.b then
					lamp.share = SHARED
				end
			elseif along > 30 and along < ahead then
				ahead = along
			elseif along < -30 and -along < back then
				back = -along
			end
		end
	end
	eachNear(lamp.at, ROW, neighbour)
	if not lamp.light then
		for _, other in planned do -- (a planned lamp's neighbours are planned too)
			neighbour(other)
		end
	end
	local gap = math.max(if ahead < ROW then ahead else 0, if back < ROW then back else 0)
	return if gap == 0 then LEN_DEFAULT else math.clamp(gap * OVERLAP, LEN_MIN, LEN_MAX)
end

-- measure a lamp's pool (about 30 short rays): true when it did any work
local function measure(lamp: Lamp, now: number): boolean
	if lamp.shape == nil then
		if now < lamp.nextTry then
			return false
		end
		lamp.tries += 1
		lamp.nextTry = now + 1.5 * lamp.tries -- (the road may still be streaming in)
		local base = nil
		if lamp.cross then
			local y, kind = ground(lamp.at, lamp.at.Y, 0, 24)
			if y and (kind == "R" or kind == "D") then
				base = { mid = lamp.at, line = lamp.at, y = y, deck = kind == "D", width = lamp.cross * 2 + 24, lift = LIFT }
			end
		else
			base = across(lamp)
		end
		if not base then
			if lamp.tries >= 8 then
				lamp.shape = false -- (no road under it, or the road never came)
			end
			return true
		end
		lamp.base = base
	elseif not (lamp.shape and lamp.stale) then
		return false
	end
	lamp.stale = false
	local length = if lamp.cross then lamp.cross * 2 + 24 else wantedLength(lamp)
	if lamp.shape and math.abs(length - lamp.length) < 8 then
		return true
	end
	local shape = lay(lamp, lamp.base, length)
	if shape then
		lamp.shape, lamp.length = shape, length
	elseif lamp.shape == nil and lamp.tries >= 8 then
		lamp.shape = false
	end
	return true
end

---------------------------------------------------------------------
-- the Beams
---------------------------------------------------------------------
type Slot = { beam: Beam, a0: Attachment, a1: Attachment, lamp: Lamp?, shape: Shape?, strength: number, shown: number, real: number, parts: { number } }

local function newSlot(folder: Instance): Slot
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Name, a1.Name = "LampPool0", "LampPool1"
	a0.Parent, a1.Parent = workspace.Terrain, workspace.Terrain
	local b = Instance.new("Beam")
	b.Name = "LampPool"
	b.Texture = IMAGE
	b.TextureMode = Enum.TextureMode.Stretch
	b.TextureLength = 1
	b.TextureSpeed = 0
	b.FaceCamera = false
	b.LightEmission = 1
	b.LightInfluence = 0
	b.Segments = 8
	b.Enabled = false
	b.Attachment0, b.Attachment1 = a0, a1
	b.Parent = folder
	return { beam = b, a0 = a0, a1 = a1, lamp = nil, shape = nil, strength = 0, shown = 0, real = 0, parts = table.create(PARTS, 0) }
end
local function place(slot: Slot, shape: Shape)
	slot.shape = shape
	slot.a0.CFrame, slot.a1.CFrame = shape.a0, shape.a1
	slot.beam.CurveSize0, slot.beam.CurveSize1 = shape.c0, shape.c1
	slot.beam.Width0, slot.beam.Width1 = shape.width, shape.width
end
local function show(slot: Slot, strength: number, shares: { number }?)
	slot.strength = strength
	local new = math.abs(strength - slot.shown) > 0.004 or (strength == 0 and slot.shown > 0)
	if shares then
		for i, share in shares do
			new = new or math.abs(strength * share - slot.parts[i]) > 0.01
		end
	end
	if new then
		slot.shown = strength
		slot.beam.Enabled = strength > 0
		if shares then
			local keys = table.create(PARTS)
			for i, share in shares do
				slot.parts[i] = strength * share
				keys[i] = NumberSequenceKeypoint.new((i - 1) / (PARTS - 1), 1 - strength * share)
			end
			slot.beam.Transparency = NumberSequence.new(keys)
		else
			slot.beam.Transparency = NumberSequence.new(1 - strength)
		end
	end
end
-- what is left of a pool at each of its PARTS places: less near the camera, less where the lamp's real light is on
local shares = table.create(PARTS, 1)
local pushed = 0
local function push(slots: { Slot }, cam: Camera)
	local down = math.deg(math.asin(math.clamp(-cam.CFrame.LookVector.Y, -1, 1))) + cam.FieldOfView / 2
	local z = -PUSH * math.clamp((PUSH_NONE - down) / (PUSH_NONE - PUSH_ALL), 0, 1)
	if math.abs(z - pushed) > 0.02 or (z == 0 and pushed ~= 0) then
		pushed = z
		for _, s in slots do
			s.beam.ZOffset = z
		end
	end
end
local function sharesOf(slot: Slot, lamp: Lamp, at: Vector3): { number }
	local p0, p1 = slot.a0.WorldPosition, slot.a1.WorldPosition
	local near = if lamp.side then NEAR_SIDE else NEAR
	for i = 1, PARTS do
		local p = p0:Lerp(p1, (i - 1) / (PARTS - 1))
		local far = math.clamp((flat(p - at).Magnitude - NEAR_FROM) / (NEAR_TO - NEAR_FROM), 0, 1)
		local dark = math.clamp((flat(p - lamp.at).Magnitude - LIT_FROM) / (LIT_TO - LIT_FROM), 0, 1)
		shares[i] = (near + (1 - near) * far) * (1 - slot.real * (1 - REAL) * (1 - dark))
	end
	return shares
end

local NL = Config.NightLamps
local WHITE, YELLOW = ColorSequence.new(NL.Color), ColorSequence.new(NL.SideStreet)

-- 0 by day .. 1 at night (the lamps come on at daylight 0.55: WorldFx)
local function nightNow(): number
	if RunService:IsStudio() and workspace:GetAttribute("LampPoolsOff") == true then
		return 0
	end
	return math.clamp((0.55 - WorldFx.daylight) / 0.35, 0, 1)
end

-- low-end: a pool ahead of your own car while its headlights are on
local function headlight(folder: Instance)
	local Driving = require(script.Parent:WaitForChild("Driving")) :: any
	local slot = newSlot(folder)
	slot.beam.Name = "HeadlightPool"
	slot.beam.Color = ColorSequence.new(Color3.fromRGB(232, 240, 255))
	slot.beam.Width0, slot.beam.Width1 = HEAD_WIDTH * 0.7, HEAD_WIDTH
	slot.beam.Segments = 2
	local yNear, yFar, nextRay = nil :: number?, nil :: number?, 0
	RunService.RenderStepped:Connect(function(dt)
		local root: BasePart? = if LowEnd.on then Driving.getRoot() else nil
		local model = root and Driving.getModel()
		local beam = model and model:GetAttribute("Beam")
		local on = root ~= nil and (beam == "low" or beam == "high")
		local want = if on then HEAD_STRENGTH * nightNow() else 0
		if want == 0 and slot.strength == 0 then
			yNear, yFar = nil, nil
			return
		end
		local step = dt * 0.6
		if root then
			local look = flat(root.CFrame.LookVector)
			if look.Magnitude > 0.3 then
				look = look.Unit
				local from, to = root.Position + look * HEAD_NEAR, root.Position + look * HEAD_FAR
				local now = os.clock()
				if now >= nextRay and roadHere() then
					nextRay = now + 0.1
					local k = if yNear then 0.35 else 1
					local a = ground(from, root.Position.Y, 8, 16) or yNear or root.Position.Y - 2
					yNear = (yNear or a) + (a - (yNear or a)) * k
					local b = ground(to, yNear :: number, 14, 24) or yFar or a
					yFar = (yFar or b) + (b - (yFar or b)) * k
				end
				if yNear and yFar then
					-- (31 Dec: straight over a dip or a crest it hung in the air) a road that bends between: no pool there
					if math.abs((ground((from + to) / 2, (yNear + yFar) / 2, 8, 12) or -1e3) - (yNear + yFar) / 2) > 1.2 then
						want = 0
					end
					local p0, p1 = Vector3.new(from.X, yNear + 0.3, from.Z), Vector3.new(to.X, yFar + 0.3, to.Z)
					local x = (p1 - p0).Unit
					local n = look:Cross(Vector3.yAxis)
					slot.a0.CFrame = CFrame.fromMatrix(p0, x, n, x:Cross(n))
					slot.a1.CFrame = CFrame.fromMatrix(p1, x, n, x:Cross(n))
				else
					want = 0
				end
			end
		end
		show(slot, slot.strength + math.clamp(want - slot.strength, -step, step))
	end)
end

-- rain: the lamps ahead, mirrored in the wet road. Placed every frame from the distance alone, so nothing jumps when the
-- order of the lamps changes; costs nothing by day or on a dry road.
local nearest: { Lamp } = {}
local function streaks(folder: Instance)
	local Driving = require(script.Parent:WaitForChild("Driving")) :: any
	local slots: { Slot } = {}
	for i = 1, STREAKS do
		local slot = newSlot(folder)
		slot.beam.Name = "LampStreak"
		slot.beam.Texture = STREAK
		slot.beam.Segments = 1
		slots[i] = slot
	end
	RunService.RenderStepped:Connect(function()
		local wet = math.clamp(Driving.wet or 0, 0, 1) * nightNow()
		local used = 0
		local cam = workspace.CurrentCamera
		if wet > 0 and cam then
			local at, look = cam.CFrame.Position, flat(cam.CFrame.LookVector)
			look = if look.Magnitude > 0.05 then look.Unit else Vector3.zero
			local most = if LowEnd.on then STREAKS_LOW else STREAKS
			for _, lamp in nearest do
				local base = lamp.base
				if used >= most then
					break
				elseif not base or lamp.cross then
					continue
				end
				local v = flat(lamp.at - at)
				local d = v.Magnitude
				if d <= STREAK_FROM or d >= STREAK_TO or v:Dot(look) < d * 0.3 or at.Y < base.y or at.Y > base.y + 60 then
					continue
				end
				used += 1
				local slot = slots[used]
				local dir = v / d
				local n = dir:Cross(Vector3.yAxis)
				-- (from the lamp's foot to a point close in front of you; the road between the two is taken as flat)
				local foot = Vector3.new(lamp.at.X, base.y + LIFT + 0.06, lamp.at.Z)
				slot.a0.CFrame = CFrame.fromMatrix(foot, -dir, n, (-dir):Cross(n))
				slot.a1.CFrame = CFrame.fromMatrix(foot - dir * (d * 0.86), -dir, n, (-dir):Cross(n))
				slot.beam.Width0, slot.beam.Width1 = d * STREAK_WIDE, d * STREAK_WIDE * 0.14
				local color = if lamp.side then YELLOW else WHITE
				if slot.beam.Color ~= color then
					slot.beam.Color = color
				end
				local k = math.min(1, (d - STREAK_FROM) / 40, (STREAK_TO - d) / 90)
				show(slot, STREAK_STRENGTH * wet * k)
			end
		end
		for i = used + 1, STREAKS do
			show(slots[i], 0)
		end
	end)
end

---------------------------------------------------------------------
-- the loop
---------------------------------------------------------------------
-- YangonRoadside's plan: main-road lamp spots not built yet show far ahead (its tables, read as they change)
-- junctions = { { c = middle, r = radius, u = along one of its roads } }
function LampPools.usePlan(poles: any, chunks: any, size: number, built: any, junctions: any)
	plan = { poles = poles, chunks = chunks, size = size, built = built }
	for _, j in junctions do
		local lamp = newLamp(j.c + Vector3.new(0, 12, 0), flat(j.u).Unit, false)
		lamp.cross, lamp.share = math.min(j.r, 88), 0.8
		table.insert(crosses, lamp)
	end
end

-- (LivingMap: the lamps round a place, read only)
function LampPools.each(p: Vector3, r: number, f: (Lamp) -> ())
	eachNear(p, r, function(lamp)
		if not lamp.out then
			f(lamp)
		end
	end)
end
-- (Knock, 27 Dec: the lamp with its head at this place was knocked over / stands again)
function LampPools.dark(head: Vector3, out: boolean)
	local lamp = byPlace[string.format("%d,%d,%d", head.X, head.Y, head.Z)]
	if lamp then
		lamp.out = out or nil
	end
end

local started = false
function LampPools.start()
	if started then
		return
	end
	started = true
	if IMAGE == "" then
		warn("[LampPools] no picture id yet: no light pools")
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "LampPools"
	folder.Parent = workspace
	local queue: { Instance } = CollectionService:GetTagged("LampHalo")
	CollectionService:GetInstanceAddedSignal("LampHalo"):Connect(function(g)
		table.insert(queue, g)
	end)
	CollectionService:GetInstanceRemovedSignal("LampHalo"):Connect(function(g)
		local lamp = lampOf[g]
		if lamp then
			lamp.light = nil
			lampOf[g] = nil
		end
	end)
	local slots: { Slot } = {}
	for i = 1, COUNT + SPARE do
		slots[i] = newSlot(folder)
	end
	task.spawn(headlight, folder)
	task.spawn(streaks, folder)

	task.spawn(function()
		local list = nearest -- (streaks() reads it: filled and sorted without a pause in between)
		local wanted: { [Lamp]: boolean } = {}
		local last = os.clock()
		local dark = false
		local cleanAt = 0
		while true do
			local night = nightNow()
			-- (lamps that arrive are noted by day too, or the first night would start with thousands)
			for _ = 1, math.min(#queue, 60) do
				addLamp(table.remove(queue) :: Instance)
			end
			local now = os.clock()
			local dt = math.min(now - last, 0.3)
			last = now
			local cam = workspace.CurrentCamera
			if night <= 0 or not cam or not roadHere() then
				if dark then
					dark = false
					for _, s in slots do
						show(s, 0)
						if s.lamp then
							s.lamp.slot = nil
							s.lamp = nil
						end
					end
				end
				task.wait(if #queue > 0 then 0.1 else 0.5)
				continue
			end
			dark = true
			local at = cam.CFrame.Position
			local look = flat(cam.CFrame.LookVector)
			look = if look.Magnitude > 0.05 then look.Unit else Vector3.zero

			-- the lamps in range, the nearest first, those behind the camera last
			table.clear(list)
			local function consider(lamp: Lamp, from: number)
				local v = flat(lamp.at - at)
				local d = v.Magnitude
				if d < from or d > RANGE or lamp.shape == false or lamp.out then
					return
				end
				if v:Dot(look) < -30 then
					if d > BEHIND then
						return
					end
					d *= 2
				end
				lamp.score = d
				table.insert(list, lamp)
			end
			eachNear(at, RANGE, function(lamp)
				consider(lamp, 0)
			end)
			for _, lamp in crosses do
				consider(lamp, 0)
			end
			local p = plan
			if p then
				for cx = math.floor((at.X - RANGE) / p.size), math.floor((at.X + RANGE) / p.size) do
					for cz = math.floor((at.Z - RANGE) / p.size), math.floor((at.Z + RANGE) / p.size) do
						local key = cx .. "," .. cz
						local chunk = p.chunks[key]
						for _, id in if chunk then chunk.p else {} do
							if p.built[key] ~= nil then
								planned[id] = nil -- (its real lamps are known now)
								continue
							end
							local lamp = planned[id]
							if not lamp then
								local pole = p.poles[id]
								-- (12 over the lane: under any flyover's deck)
								lamp = newLamp(pole.pos - pole.right * 10.5 + Vector3.new(0, 12, 0), flat(pole.dir).Unit, false)
								planned[id] = lamp
							end
							if lamp.shape ~= false then
								if now > lamp.checkAt then
									lamp.checkAt, lamp.taken = now + 1, false
									eachNear(lamp.at, 60, function(other)
										lamp.taken = lamp.taken or flat(other.at - lamp.at).Magnitude < 60
									end)
								end
								if not lamp.taken then
									consider(lamp, if LowEnd.on then PLANNED_FROM_LOW else PLANNED_FROM)
								end
							end
						end
					end
				end
				if now > cleanAt then
					cleanAt = now + 5
					for id, lamp in planned do
						if not lamp.slot and flat(lamp.at - at).Magnitude > RANGE * 2 then
							planned[id] = nil
						end
					end
				end
			end
			table.sort(list, function(a, b)
				return a.score < b.score
			end)

			-- give the first ones a Beam (measuring a few new ones a beat)
			table.clear(wanted)
			local budget, free = 5, 1
			for i = 1, math.min(#list, if LowEnd.on then COUNT_LOW else COUNT) do
				local lamp = list[i]
				if budget > 0 and (lamp.shape == nil or (lamp.stale and (not lamp.slot or lamp.score > KEEP_SHAPE))) then
					if measure(lamp, now) then
						budget -= 1
					end
				end
				local shape = lamp.shape
				if shape then
					wanted[lamp] = true
					local slot: Slot? = lamp.slot
					if not slot then
						while free <= #slots and slots[free].lamp do
							free += 1
						end
						slot = slots[free]
						if slot then
							slot.lamp = lamp
							lamp.slot = slot
							slot.beam.Color = if lamp.side then YELLOW else WHITE
						end
					end
					if slot and slot.shape ~= shape then
						place(slot, shape)
					end
				end
			end

			-- strengths: towards what each should be, never a jump
			local step = MAIN / FADE_TIME * dt
			push(slots, cam)
			for _, s in slots do
				local lamp = s.lamp
				if lamp then
					local want = 0
					if wanted[lamp] then
						local d = flat(lamp.at - at).Magnitude
						local k = math.clamp((RANGE - d) / (RANGE - FADE_FROM), 0, 1)
						want = (if lamp.side then SIDE else MAIN) * lamp.share * night * k * (if lamp.base and lamp.base.bright then lamp.base.bright else 1)
					end
					local real = if lamp.light and lamp.light.Enabled then 1 else 0
					s.real = if s.strength == 0 then real else s.real + math.clamp(real - s.real, -dt / FADE_TIME, dt / FADE_TIME)
					show(s, s.strength + math.clamp(want - s.strength, -step, step), sharesOf(s, lamp, at))
					if s.strength == 0 and not wanted[lamp] then
						lamp.slot = nil
						s.lamp = nil
					end
				end
			end
			task.wait(0.1)
		end
	end)
end

return LampPools
