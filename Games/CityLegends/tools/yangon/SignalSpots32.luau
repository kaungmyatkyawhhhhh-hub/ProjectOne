--[[ Where each traffic light stands (1 Jan 2027). Studio, Edit, whole map loaded. Owner: "some of the traffic lights are on the roads /
intersecting with the overhead roads". The game asked the ground under the player's own half loaded map, 9 studs beside the lane, and never
looked up. Now every light is worked out here once, with the whole map, and the game reads the list (shared/SignalSpots).
	S = loadstring(...)()   S.go()   wait for S.fin   S.say()   S.text() = the source of shared/SignalSpots   S.before() = faults of the old rule
	Run it again after every change of roads, pavements or flyovers. ]]
local S = { fin = true, list = {}, n = 0 }
local map = workspace.Yangon1to1
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = { map, workspace.Terrain }
rp.IgnoreWater = false
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = { map }
op.MaxParts = 60
local UP = Vector3.yAxis
local FULL, LOW = 21, 9 -- pole heights: with an arm over the lanes, and the least one that is still a light
local BEAM = 4 -- the drawn beams under a deck hang lower than its solid part
local PASS = 15 -- an arm hangs over lanes only if a truck fits under it
local function solid(h: any): boolean
	local p = h.Instance
	if p == workspace.Terrain then return true end
	if p:IsA("MeshPart") and p.CollisionFidelity == Enum.CollisionFidelity.Box and p.Size.Magnitude > 12 then return false end -- (a box round a big mesh says nothing)
	return p.CanCollide or p.Transparency < 0.9
end
local function cast(from: Vector3, way: Vector3): any -- the first thing that counts
	local gone = 0
	local len = way.Magnitude
	if len < 0.05 then return nil end
	local u = way / len
	for _ = 1, 8 do
		local h = workspace:Raycast(from + u * gone, u * (len - gone), rp)
		if not h then return nil end
		if solid(h) then return h, gone + h.Distance end
		gone += h.Distance + 0.1
		if gone >= len then return nil end
	end
	return nil
end
local function kind(h: any): string?
	return h.Instance:GetAttribute("RoadBox")
end
-- the ground a pole could stand on at x, z (lane height y): its height, or nil and why
local function ground(x: number, z: number, y: number): (number?, string)
	local top = nil
	for _, o in { { 0, 0 }, { 0.9, 0 }, { -0.9, 0 }, { 0, 0.9 }, { 0, -0.9 } } do
		local h = cast(Vector3.new(x + o[1], y + 6, z + o[2]), Vector3.new(0, -12, 0))
		if not h then return nil, "no ground" end
		local k = kind(h)
		if k == "R" or k == "D" then return nil, "road" end
		if h.Material == Enum.Material.Water then return nil, "water" end
		if math.abs(h.Position.Y - y) > 3 then return nil, "step" end
		top = math.max(top or -1e9, h.Position.Y)
	end
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(x, y + 6, z), Vector3.new(1.2, 8, 1.2), op) do
		if p.CanCollide and p.Size.Y > 3 and not p:GetAttribute("RoadBox") then return nil, "in something" end
	end
	return top, "ok"
end
local function free(base: Vector3): number -- height that is free over a spot
	local best = FULL + BEAM + 1
	for _, o in { Vector3.zero, Vector3.new(0.7, 0, 0), Vector3.new(-0.7, 0, 0) } do
		local _, d = cast(base + o + UP * 1.5, UP * (FULL + BEAM))
		if d then best = math.min(best, d + 1.5) end
	end
	return best
end
-- how far an arm at height h can go from the pole, sideways way (unit), wanting `reach` + head
local function arm(base: Vector3, way: Vector3, fwd: Vector3, h: number, want: number): number
	local best = want
	for _, dy in { -1.4, 0, 1.2 } do
		for _, df in { -1, 0, 1 } do
			local _, d = cast(base + UP * (h - 0.5 + dy) + fwd * df + way * 0.8, way * (want + 7.5))
			if d then best = math.min(best, d - 7.5) end
		end
	end
	-- the road above the arm: looking down from under a deck misses a deck the arm is inside of
	for t = 0, math.max(0, math.floor(best)) + 7.5, 2.5 do -- (the head sticks out 7 past the arm)
		local at = base + way * t
		local _, d = cast(at + UP * 4, UP * (h - 4 + BEAM))
		if d then return math.min(best, t - 8) end
	end
	return best
end
function S.spot(a: any): any
	local bad = {}
	for side = 1, 2 do -- 1: the right pavement as always; 2: the left one or the median
		local way = if side == 1 then a.right else -a.right
		local edge = if side == 1 then a.outer else a.inner
		local pick, score = nil, -1e9
		for _, f in { 4, 0, 8, -4, 12, -8, 16, -12, 20, 24, -20 } do
			for o = 7, 34, 1.5 do
				local p = edge + way * o + a.dir * f
				local y, why = ground(p.X, p.Z, edge.Y)
				if y then
					local base = Vector3.new(p.X, y, p.Z)
					local room = free(base) - BEAM
					local h = math.min(FULL, room)
					if h >= LOW then
						local want = math.clamp((base - a.mid):Dot(way), 0, 44)
						local r = 0
						for _, k in { 21, 19, 17, 15.5 } do -- a lower pole where a deck is in the way
							if k <= room then
								local x = arm(base, -way, a.dir, k, want)
								if x > r + 2 then r, h = x, k end
								if r >= want - 0.5 then break end
							end
						end
						if r < 4 then
							r = 0 -- no arm: the head sits on the pole itself
							h = math.min(room, 13)
						end
						local s = (if r > 0 then 30 else 0) + r * 0.4 + h * 0.5 - o * 0.7 - math.abs(f - 4) * 0.5
						if s > score then
							pick, score = { base = base, h = h, reach = r, side = side }, s
						end
						break -- further out on this line only makes the arm longer
					end
					why = "deck"
				end
				bad[why] = (bad[why] or 0) + 1
			end
		end
		if pick and (score > 12 or side == 2) then
			return pick
		end
		if pick then a.weak = pick end
	end
	return a.weak, bad
end
-- the faults of the old rule, for the "before" number
function S.old(a: any): string?
	local base = a.outer + a.right * 9 + a.dir * 4
	local h = cast(base + UP * 12, UP * -24)
	if not h then return "in the air" end
	local k = kind(h)
	if k == "R" or k == "D" then return "on a road" end
	base = Vector3.new(base.X, h.Position.Y, base.Z)
	if free(base) < 21 + BEAM / 2 then return "pole in a deck" end
	local want = math.clamp((base - a.mid):Dot(a.right), 8, 44)
	if arm(base, -a.right, a.dir, 21, want) < want - 0.5 then return "arm in something" end
	return nil
end
function S.go(list: { any })
	S.fin, S.list, S.n, S.none, S.was, S.err = false, {}, #list, {}, {}, {}
	S.low, S.left = 0, 0
	task.spawn(function()
		local t = os.clock()
		for _, a in list do
			local ok, e = pcall(function()
				local w = S.old(a)
				if w then S.was[w] = (S.was[w] or 0) + 1 end
				local p, bad = S.spot(a)
				if p then
					if p.reach == 0 then S.low += 1 end
					if p.side == 2 then S.left += 1 end
					table.insert(S.list, { a = a, p = p, was = w })
				else
					table.insert(S.none, { a = a, bad = bad, was = w })
				end
			end)
			if not ok then table.insert(S.err, e) end
			if os.clock() - t > 0.06 then task.wait() t = os.clock() end
		end
		S.fin = true
	end)
end
function S.say(): string
	local w = ""
	for k, v in S.was or {} do w ..= k .. " " .. v .. "; " end
	return `fin {S.fin}: {S.n} lights, before: {w} now placed {#S.list} (no arm {S.low}, left side {S.left}), no place {#S.none}, errors {#S.err} {tostring(S.err[1])}`
end
function S.key(a: any): string
	return string.format("%d_%d", math.round(a.outer.X), math.round(a.outer.Z))
end
function S.text(): string
	local o = { "-- made by tools/yangon/SignalSpots32.luau, never by hand: where each traffic light stands.",
		"-- key = the outer lane's stop point; x, y, z of the pole's foot, its height, how far the arm reaches (0 = head on the pole), 1 right / 2 left; false = no room, no pole",
		"return {" }
	local l = {}
	for _, q in S.list do
		local p = q.p
		table.insert(l, string.format('\t["%s"] = { %.1f, %.2f, %.1f, %.1f, %.1f, %d },', S.key(q.a), p.base.X, p.base.Y, p.base.Z, p.h, p.reach, p.side))
	end
	for _, q in S.none do table.insert(l, string.format('\t["%s"] = false,', S.key(q.a))) end
	table.sort(l)
	return table.concat(o, "\n") .. "\n" .. table.concat(l, "\n") .. "\n}\n"
end
return S
