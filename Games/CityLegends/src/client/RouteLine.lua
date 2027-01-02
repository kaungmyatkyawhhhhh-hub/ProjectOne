--[[
	RouteLine (client, 1 Jan 2027): the line on both maps from your car to where you are going, along the real roads
	(client/RouteFinder finds it). One goal at a time, the one the goal light stands on: client/Minimap says which.
	  * ten times a second: where on the way are you? What lies behind you is gone from the line. OFF studs away from it for
	    LOST seconds (or well back along it) = a new way from where you are now
	  * the search is spread over frames (BUDGET seconds of each), the old line stays until the new one is there
	  * drawn with a fixed set of Frames: PIECES on the round map (in the map's own studs, so they turn and zoom with it), BIG
	    on the big one (in its px, cut at its edge: Roblox doesn't clip turned frames)
	No goal = nothing runs but one look ten times a second. Nothing stands in the world: the goal light does that (GoalLight).

	RouteLine.start(o)      o.map, o.radius() px, o.scale() px per stud, o.here() -> place, way you look, on foot; o.goal() -> Vector3?;
                          o.against() -> true while a fire crew drives to a fire: the way may run against the traffic (may be missing)
	RouteLine.left()        studs still to go along the road; nil = no way known (yet)
	RouteLine.big(layer)    -> draw(scale, ox, oy, w, h): the big map's line, called at every redraw
]]

local RouteFinder = require(script.Parent:WaitForChild("RouteFinder"))

local RouteLine = {}
RouteLine.COLOR = Color3.fromRGB(61, 255, 143) -- (GoalLight.COLOR: green = where you are going)
local UNDER = Color3.fromRGB(8, 20, 16)

local BUDGET = 0.0015 -- s of one frame for the search
local OFF, LOST, AGAIN = 70, 1.4, 2.5 -- studs, seconds, seconds between two searches
local MOVED, MOVED_WAIT = 90, 2.5 -- a goal that drives (the cash truck, somebody you follow)
local PIECES, BIG = 40, 110

local route: RouteFinder.Route? = nil
local seg, done = 1, 0 -- the piece of the line you are on, and the studs of it behind you
local version = 0
local goalOf: Vector3? = nil -- the goal the line leads to
local busy = false
local against = false -- (the way in hand was asked for with o.against)
local carX, carZ, close = 0, 0, false
local slack = 0 -- studs: how far off the road you stood when this way was found (a field, a car park)
RouteLine.searches = 0 -- (tests)

function RouteLine.left(): number?
	local r = route
	return if r then math.max(0, r.long - done) else nil
end
function RouteLine.route(): (RouteFinder.Route?, number)
	return route, seg
end

-- for the arrows on the road (client/RoadLine): the way, the studs behind you, your piece of it, are you on it
function RouteLine.way(): (RouteFinder.Route?, number, number, boolean)
	return route, done, seg, close
end

local function clear()
	if route then
		route = nil
		version += 1
	end
	goalOf = nil
end

local function search(from: Vector3, looks: Vector3?, to: Vector3)
	busy = true
	goalOf = to
	RouteLine.searches += 1
	task.spawn(function()
		local since = os.clock()
		local ok, r = pcall(RouteFinder.find, from, looks, to, function()
			if os.clock() - since > BUDGET then
				task.wait()
				since = os.clock()
			end
		end, { against = against })
		busy = false
		if not ok then
			warn("[CityLegends] no way found:", r)
		end
		if goalOf ~= to then
			return -- (the goal changed meanwhile)
		end
		route, seg, done = if ok and r and r.n > 1 then r else nil, 1, 0
		slack = if ok and r and r.n > 0 then math.sqrt((r.x[1] - from.X) ^ 2 + (r.z[1] - from.Z) ^ 2) else 0
		version += 1
	end)
end

-- a race: one way through all its gates, found once. Two gates with no road between them: straight on
local gatesOf: any = nil
local function searchGates(race: any)
	gatesOf = race
	route, goalOf = nil, nil
	version += 1
	RouteLine.searches += 1
	task.spawn(function()
		local since = os.clock()
		local function work()
			if os.clock() - since > BUDGET then
				task.wait()
				since = os.clock()
			end
		end
		local all = { x = {}, y = {}, z = {}, at = {}, n = 0, long = 0 }
		local function add(x: number, y: number, z: number)
			local n = all.n
			if n > 0 then
				local d = math.sqrt((x - all.x[n]) ^ 2 + (z - all.z[n]) ^ 2)
				if d < 0.5 then
					return
				end
				all.long += d
			end
			n += 1
			all.n, all.x[n], all.y[n], all.z[n], all.at[n] = n, x, y, z, all.long
		end
		local from: Vector3, looks: Vector3? = race.start, race.startDir
		add(from.X, from.Y, from.Z)
		for _, gate: Vector3 in race.checkpoints do
			local straight = (gate - from).Magnitude
			if straight > 30 then
				local ok, r = pcall(RouteFinder.find, from, looks, gate, work)
				if gatesOf ~= race then
					return
				end
				if ok and r and r.n > 1 and r.long < straight * 1.6 + 60 then
					for i = 1, r.n do
						add(r.x[i], r.y[i], r.z[i])
					end
				end
			end
			add(gate.X, gate.Y, gate.Z)
			local n = all.n
			looks = Vector3.new(all.x[n] - all.x[n - 1], 0, all.z[n] - all.z[n - 1])
			from = gate
		end
		if gatesOf == race and all.n > 1 then
			route, seg, done, slack = all :: any, 1, 0, 0
			version += 1
		end
	end)
end

-- your place on the line: the nearest piece a little behind you to 700 studs ahead. Returns how far off you are
local function follow(r: RouteFinder.Route, x: number, z: number): number
	local best, bi, bd = math.huge, seg, done
	local i = seg
	while i > 1 and r.at[i] > done - 120 do
		i -= 1
	end
	while i < r.n and r.at[i] < done + 700 do
		local ax, az = r.x[i], r.z[i]
		local dx, dz = r.x[i + 1] - ax, r.z[i + 1] - az
		local long = r.at[i + 1] - r.at[i]
		local t = math.clamp(((x - ax) * dx + (z - az) * dz) / (long * long), 0, 1)
		local d = math.sqrt((ax + dx * t - x) ^ 2 + (az + dz * t - z) ^ 2)
		-- (two roads beside each other: the piece nearest to where you were wins)
		local w = d + math.abs(r.at[i] + long * t - done) * 0.03
		if w < best then
			best, bi, bd = w, i, r.at[i] + long * t
		end
		i += 1
	end
	seg, done = bi, bd
	local t = (bd - r.at[bi]) / (r.at[bi + 1] - r.at[bi])
	return math.sqrt((r.x[bi] + (r.x[bi + 1] - r.x[bi]) * t - x) ^ 2 + (r.z[bi] + (r.z[bi + 1] - r.z[bi]) * t - z) ^ 2)
end

local function pool(parent: Instance, count: number, z: number): { Frame }
	local list = {}
	for i = 1, count do
		local f = Instance.new("Frame")
		f.Name = "Way"
		f.BorderSizePixel = 0
		f.BackgroundColor3 = if i % 2 == 1 then UNDER else RouteLine.COLOR
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.ZIndex = if i % 2 == 1 then z else z + 1
		f.Visible = false
		f.Parent = parent
		list[i] = f
	end
	return list
end
-- piece k of a pool (two frames: a dark edge under the green), from a to b
local function lay(list: { Frame }, k: number, ax: number, az: number, bx: number, bz: number, width: number)
	local dx, dz = bx - ax, bz - az
	local long = math.sqrt(dx * dx + dz * dz)
	local at, turn = UDim2.fromOffset((ax + bx) / 2, (az + bz) / 2), math.deg(math.atan2(dz, dx))
	for j = 0, 1 do
		local f = list[k * 2 - 1 + j]
		local w = if j == 0 then width * 1.7 else width
		f.Position, f.Size, f.Rotation = at, UDim2.fromOffset(long + width * 0.7, w), turn
		f.Visible = true
	end
end
local function rest(list: { Frame }, from: number, to: number)
	for i = from * 2 - 1, to * 2 do
		list[i].Visible = false
	end
end

---------------------------------------------------------------------
-- The round map
---------------------------------------------------------------------
local started = false
function RouteLine.start(o: any)
	if started then
		return
	end
	started = true
	local frames: { Frame }? = nil
	local shown = 0
	local lostFor, asked = 0, -math.huge

	local function draw()
		local r = route
		if not r then
			if shown > 0 then
				rest(frames :: { Frame }, 1, shown)
				shown = 0
			end
			return
		end
		local list = frames or pool(o.map, PIECES * 2, 9)
		frames = list
		local scale = o.scale()
		if scale <= 0 then
			return
		end
		local width = o.width / scale
		local reach = o.radius() / scale * 1.2 + 150
		local k, i = 0, seg
		local x, z = carX, carZ
		if not close then
			local t = (done - r.at[seg]) / (r.at[seg + 1] - r.at[seg])
			x, z = r.x[seg] + (r.x[seg + 1] - r.x[seg]) * t, r.z[seg] + (r.z[seg + 1] - r.z[seg]) * t
		end
		while i < r.n and k < PIECES and r.at[i] < done + reach do
			i += 1
			k += 1
			lay(list, k, x, z, r.x[i], r.z[i], width)
			x, z = r.x[i], r.z[i]
		end
		if shown > k then
			rest(list, k + 1, shown)
		end
		shown = k
	end

	local lastX, lastZ, lastScale, lastVersion = 0, 0, 0, -1
	local function look(dt: number)
		local race = if o.race then o.race() else nil
		if race then
			if gatesOf ~= race then
				searchGates(race)
			end
			local here = o.here()
			carX, carZ = here.X, here.Z
			close = route ~= nil and follow(route :: any, carX, carZ) < OFF
			lostFor = 0
			local scale = o.scale()
			if lastVersion ~= version or math.abs(scale / math.max(lastScale, 1e-6) - 1) > 0.06 or math.abs(carX - lastX) + math.abs(carZ - lastZ) > 3 then
				lastX, lastZ, lastScale, lastVersion = carX, carZ, scale, version
				draw()
			end
			return
		elseif gatesOf then
			gatesOf = nil
			clear()
		end
		local goal = o.goal()
		if not goal then
			clear()
			lostFor = 0
			draw()
			return
		end
		local here, looks, foot = o.here()
		carX, carZ = here.X, here.Z
		local now = os.clock()
		local wrong = o.against ~= nil and o.against() == true
		if wrong ~= against and not busy then
			against = wrong
			if route then -- (the siren goes on or off: another way from here; the old line stays until it is there)
				asked, lostFor = now, 0
				search(here, if foot then nil else looks, goal)
			end
		end
		local r = route
		local was = goalOf
		local new = was == nil or (was ~= goal and math.abs(was.X - goal.X) + math.abs(was.Z - goal.Z) > MOVED)
		if new then
			if was == nil or not r or (was - goal).Magnitude > 600 then
				if not busy then -- (another goal: the old line goes at once)
					route = nil
					version += 1
					asked = now
					search(here, if foot then nil else looks, goal)
				end
			elseif not busy and now - asked > MOVED_WAIT then
				asked = now
				search(here, if foot then nil else looks, goal)
			end
		elseif r then
			local before = done
			local off = follow(r, here.X, here.Z)
			close = off < OFF
			slack = math.min(slack, off)
			lostFor = if off > (if foot then OFF * 3 else OFF) + slack or done < before - 60 then lostFor + dt else 0
			if lostFor > LOST and not busy and now - asked > (if foot then AGAIN * 3 else AGAIN) then
				lostFor, asked = 0, now
				search(here, if foot then nil else looks, goal)
			end
		elseif not busy and now - asked > 5 then
			asked = now
			search(here, if foot then nil else looks, goal)
		end
		local scale = o.scale()
		if lastVersion ~= version or math.abs(scale / math.max(lastScale, 1e-6) - 1) > 0.06 or math.abs(carX - lastX) + math.abs(carZ - lastZ) > 3 then
			lastX, lastZ, lastScale, lastVersion = carX, carZ, scale, version
			draw()
		end
	end
	RouteLine.look = look
	task.spawn(function()
		while true do
			local dt = task.wait(0.1)
			local ok, err = pcall(look, dt)
			if not ok then
				warn("[CityLegends] RouteLine:", err)
				task.wait(5)
			end
		end
	end)
	-- the small streets, unpacked before anybody asks for a way
	task.delay(15, function()
		local since = os.clock()
		local ok, err = pcall(RouteFinder.load, function()
			if os.clock() - since > BUDGET then
				task.wait()
				since = os.clock()
			end
		end)
		if not ok then
			warn("[CityLegends] RouteFinder.load:", err)
		end
	end)
end

---------------------------------------------------------------------
-- The big map
---------------------------------------------------------------------
-- the corners of the way that matter when `tol` studs can't be seen
local function fewer(r: RouteFinder.Route, tol: number): { number }
	local keep: { [number]: boolean } = { [1] = true, [r.n] = true }
	local stack = { 1, r.n }
	while #stack > 0 do
		local b, a = table.remove(stack) :: number, table.remove(stack) :: number
		local ax, az = r.x[a], r.z[a]
		local dx, dz = r.x[b] - ax, r.z[b] - az
		local long = math.max(dx * dx + dz * dz, 1e-6)
		local worst, at = tol * tol, 0
		for i = a + 1, b - 1 do
			local t = math.clamp(((r.x[i] - ax) * dx + (r.z[i] - az) * dz) / long, 0, 1)
			local ex, ez = ax + dx * t - r.x[i], az + dz * t - r.z[i]
			local d = ex * ex + ez * ez
			if d > worst then
				worst, at = d, i
			end
		end
		if at > 0 then
			keep[at] = true
			table.insert(stack, a)
			table.insert(stack, at)
			table.insert(stack, at)
			table.insert(stack, b)
		end
	end
	local list = {}
	for i = 1, r.n do
		if keep[i] then
			table.insert(list, i)
		end
	end
	return list
end

-- a to b inside the box m .. w - m, m .. h - m; nil = outside
local function cut(ax: number, az: number, bx: number, bz: number, m: number, w: number, h: number): (number?, number, number, number)
	local t0, t1 = 0, 1
	local dx, dz = bx - ax, bz - az
	for _, e in { { -dx, ax - m }, { dx, w - m - ax }, { -dz, az - m }, { dz, h - m - az } } do
		local p, q = e[1], e[2]
		if p == 0 then
			if q < 0 then
				return nil, 0, 0, 0
			end
		elseif p < 0 then
			t0 = math.max(t0, q / p)
		else
			t1 = math.min(t1, q / p)
		end
	end
	if t0 >= t1 then
		return nil, 0, 0, 0
	end
	return ax + dx * t0, az + dz * t0, ax + dx * t1, az + dz * t1
end

function RouteLine.big(layer: Frame, width: number): (number, number, number, number, number) -> ()
	local frames: { Frame }? = nil
	local shown = 0
	local list: { number }, listFor, listScale = {}, -1, 0
	return function(scale: number, ox: number, oy: number, w: number, h: number)
		local r = route
		local k = 0
		if r then
			local pieces = frames or pool(layer, BIG * 2, 1)
			frames = pieces
			if listFor ~= version or scale ~= listScale then
				listFor, listScale = version, scale
				local tol = 1.2 / scale
				list = fewer(r, tol)
				while #list > BIG and tol < 2000 do
					-- (only what lies on the pane is drawn, but one way may fill it)
					tol *= 1.6
					list = fewer(r, tol)
				end
			end
			local t = (done - r.at[seg]) / (r.at[seg + 1] - r.at[seg])
			local x, z = r.x[seg] + (r.x[seg + 1] - r.x[seg]) * t, r.z[seg] + (r.z[seg + 1] - r.z[seg]) * t
			if close then
				x, z = carX, carZ
			end
			x, z = x * scale + ox, z * scale + oy
			for _, i in list do
				if i > seg then
					local bx, bz = r.x[i] * scale + ox, r.z[i] * scale + oy
					local ax, az, cx, cz = cut(x, z, bx, bz, width, w, h)
					if ax and k < BIG then
						k += 1
						lay(pieces, k, ax, az, cx, cz, width)
					end
					x, z = bx, bz
				end
			end
		end
		if shown > k then
			rest(frames :: { Frame }, k + 1, shown)
		end
		shown = k
	end
end

return RouteLine
