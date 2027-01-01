--[[
	RouteFinder (client, 1 Jan 2027, owner: "make it show on the map with the roads to go too like on forza horizon 5"): the way
	along the real roads, from a place to a place. It searches shared/RoadGraph (made from the traffic's own lanes: one-way
	roads, closed pieces and allowed turns are right in it), here on the player's machine: nothing goes over the network.
	  RouteFinder.find(from, facing, to, work) -> Route?   call it in a thread of its own; `work` is called often and may wait
	A Route is a line of points (x, y, z) with the studs from its start (at). No gui in here: client/RouteLine draws it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RouteFinder = {}

export type Route = { x: { number }, y: { number }, z: { number }, at: { number }, n: number, long: number }

local NEAR = 130 -- studs: roads this near to you (or to the goal) may be taken
local TALL = 7 -- a stud up or down counts as so many sideways (the road under a bridge isn't the one on it)
local BACK = 260 -- studs: what turning round costs against the way you look
local BEND = 14 -- studs for each crossing, so that the way isn't a zigzag

-- the graph: flat lists. Crossing c = nx, ny, nz; road e goes ea[e] -> eb[e], el[e] studs, its points pf[e] .. pf[e] + pn[e] - 1
-- in px, py, pz; the roads out of crossing c are first[c] .. first[c + 1] - 1 (they are stored in that order)
local nx: { number }, ny: { number }, nz: { number } = {}, {}, {}
local ea: { number }, eb: { number }, el: { number }, pf: { number }, pn: { number } = {}, {}, {}, {}, {}
local px: { number }, py: { number }, pz: { number } = {}, {}, {}
local first: { number } = {}
local ready, loading = false, false

local function nothing() end

function RouteFinder.load(work: (() -> ())?)
	local rest = work or nothing
	while loading do
		task.wait()
	end
	if ready then
		return
	end
	loading = true
	local G = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RoadGraph")) :: any
	local B, X0, Z0 = G.BASE, G.X0, G.Z0
	-- (the signs from "#" on, without the backslash)
	local function sign(c: number): number
		return if c > 92 then c - 36 else c - 35
	end
	local text, i = "", 1
	local function num(w: number): number
		local a, b, c = string.byte(text, i, i + w - 1)
		i += w
		local v = sign(a)
		if b then
			v = v * B + sign(b)
		end
		if c then
			v = v * B + sign(c)
		end
		return v
	end
	text = table.concat(G.nodes)
	for c = 1, G.crossings do
		nx[c], nz[c], ny[c] = num(3) + X0, num(3) + Z0, num(1) * 2 - 10
		if c % 25 == 0 then
			rest()
		end
	end
	text, i = table.concat(G.edges), 1
	local k, c = 1, 0
	for e = 1, G.roads do
		ea[e], eb[e], el[e], pn[e], pf[e] = num(2) + 1, num(2) + 1, num(3), num(2), k
		while c < ea[e] do
			c += 1
			first[c] = e
		end
		for _ = 1, pn[e] do
			px[k], pz[k], py[k] = num(3) + X0, num(3) + Z0, num(1) * 2 - 10
			k += 1
		end
		if e % 15 == 0 then
			rest()
		end
	end
	while c <= G.crossings do
		c += 1
		first[c] = G.roads + 1
	end
	ready, loading = true, false
end

-- corner j of road e (0 = its first crossing ... pn[e] + 1 = its last)
local function corner(e: number, j: number): (number, number, number)
	if j == 0 then
		local c = ea[e]
		return nx[c], ny[c], nz[c]
	elseif j > pn[e] then
		local c = eb[e]
		return nx[c], ny[c], nz[c]
	end
	local k = pf[e] + j - 1
	return px[k], py[k], pz[k]
end

type Spot = { e: number, j: number, x: number, y: number, z: number, s: number, cost: number }

-- the roads round a place, the cheapest first: the nearest point of each. looks = which way the car points
local function spots(p: Vector3, looks: Vector3?, rest: () -> ()): { Spot }
	local list: { Spot } = {}
	local X, Y, Z = p.X, p.Y, p.Z
	local lx, lz = if looks then looks.X else 0, if looks then looks.Z else 0
	for reach = 1, 4 do
		local R = NEAR * 3 ^ (reach - 1)
		for e = 1, #ea do
			if e % 80 == 0 then
				rest()
			end
			local ax, ay, az = corner(e, 0)
			-- (a road this long can't come near)
			local fx, fz, far = ax - X, az - Z, el[e] + R
			if fx * fx + fz * fz < far * far then
				local best, bj, bx, by, bz, bs, cost = math.huge, 0, 0, 0, 0, 0, 0
				local s = 0
				for j = 1, pn[e] + 1 do
					local cx, cy, cz = corner(e, j)
					local dx, dz = cx - ax, cz - az
					local long = math.sqrt(dx * dx + dz * dz)
					if long > 0.5 then
						local t = math.clamp(((X - ax) * dx + (Z - az) * dz) / (long * long), 0, 1)
						local qx, qy, qz = ax + dx * t, ay + (cy - ay) * t, az + dz * t
						local d = math.sqrt((X - qx) ^ 2 + (Z - qz) ^ 2)
						if d < R then
							local w = d * 1.5 + math.max(0, math.abs(Y - qy) - 6) * TALL
							if looks and (dx * lx + dz * lz) / long < -0.25 then
								w += BACK
							end
							if w < best then
								best, bj, bx, by, bz, bs, cost = w, j, qx, qy, qz, s + long * t, w
							end
						end
					end
					s += long
					ax, ay, az = cx, cy, cz
				end
				if bj > 0 then
					table.insert(list, { e = e, j = bj, x = bx, y = by, z = bz, s = bs, cost = cost })
				end
			end
		end
		if #list > 0 then
			break
		end
	end
	table.sort(list, function(a, b)
		return a.cost < b.cost
	end)
	return list
end

local function add(r: Route, x: number, y: number, z: number)
	local n = r.n
	if n > 0 then
		local d = math.sqrt((x - r.x[n]) ^ 2 + (z - r.z[n]) ^ 2)
		if d < 0.5 then
			return
		end
		r.at[n + 1] = r.at[n] + d
	else
		r.at[1] = 0
	end
	n += 1
	r.x[n], r.y[n], r.z[n], r.n = x, y, z, n
	r.long = r.at[n]
end

-- the way from `from` to `to`; nil = there is none (no graph, or far outside the city)
function RouteFinder.find(from: Vector3, looks: Vector3?, to: Vector3, work: (() -> ())?): Route?
	local rest = work or nothing
	RouteFinder.load(rest)
	local starts, goals = spots(from, looks, rest), spots(to, nil, rest)
	if not starts[1] or not goals[1] then
		return nil
	end
	-- (the far side of a wide road only when it is nearly as near)
	local atGoal: { [number]: { Spot } } = {}
	local direct: { any }?, best = nil, math.huge
	local goalAt, goalFrom = nil :: Spot?, 0
	for i, g in goals do
		if i > 6 or g.cost > goals[1].cost + 60 then
			break
		end
		local list = atGoal[ea[g.e]] or {}
		table.insert(list, g)
		atGoal[ea[g.e]] = list
	end
	local G: { [number]: number }, by: { [number]: number }, startOf: { [number]: Spot }, closed: { [number]: boolean } = {}, {}, {}, {}
	-- a heap in two lists
	local hk: { number }, hv: { number }, hn = {}, {}, 0
	local function push(key: number, v: number)
		hn += 1
		local i = hn
		while i > 1 do
			local up = i // 2
			if hk[up] <= key then
				break
			end
			hk[i], hv[i] = hk[up], hv[up]
			i = up
		end
		hk[i], hv[i] = key, v
	end
	local function pop(): (number, number)
		local key, v = hk[1], hv[1]
		local lk, lv = hk[hn], hv[hn]
		hn -= 1
		local i = 1
		while true do
			local k = i * 2
			if k > hn then
				break
			end
			if k < hn and hk[k + 1] < hk[k] then
				k += 1
			end
			if hk[k] >= lk then
				break
			end
			hk[i], hv[i] = hk[k], hv[k]
			i = k
		end
		hk[i], hv[i] = lk, lv
		return key, v
	end
	local tx, tz = to.X, to.Z
	local off = goals[1].cost + 60
	local function guess(c: number): number
		return math.max(0, math.sqrt((nx[c] - tx) ^ 2 + (nz[c] - tz) ^ 2) - off) -- (never more than what is left: the goal may lie off its road)
	end
	for i, s in starts do
		if i > 8 or s.cost > starts[1].cost + BACK + 80 then
			break
		end
		for _, g in goals do
			if g.e == s.e and g.s > s.s then
				local c = s.cost + g.cost + g.s - s.s
				if c < best then
					best, direct = c, { s, g }
				end
			end
		end
		local c, cost = eb[s.e], s.cost + math.max(0, el[s.e] - s.s)
		if cost < (G[c] or math.huge) then
			G[c], by[c], startOf[c] = cost, 0, s
			push(cost + guess(c), c)
		end
	end
	local steps = 0
	while hn > 0 do
		local key, c = pop()
		if key >= best then
			break
		end
		if not closed[c] then
			closed[c] = true
			steps += 1
			if steps % 12 == 0 then
				rest()
			end
			local g0 = G[c]
			for _, g in atGoal[c] or {} do
				local w = g0 + g.s + g.cost
				if w < best then
					best, direct, goalAt, goalFrom = w, nil, g, c
				end
			end
			for e = first[c], first[c + 1] - 1 do
				local d, w = eb[e], g0 + el[e] + BEND
				if not closed[d] and w < (G[d] or math.huge) then
					G[d], by[d], startOf[d] = w, e, nil :: any
					push(w + guess(d), d)
				end
			end
		end
	end
	local r: Route = { x = {}, y = {}, z = {}, at = {}, n = 0, long = 0 }
	local function along(e: number, from1: number, to1: number)
		for j = from1, to1 do
			add(r, corner(e, j))
		end
	end
	if direct then
		local s, g = direct[1], direct[2]
		add(r, s.x, s.y, s.z)
		along(s.e, s.j, g.j - 1)
		add(r, g.x, g.y, g.z)
		return r
	elseif not goalAt then
		return nil
	end
	local way, c = {}, goalFrom
	while by[c] ~= 0 do
		table.insert(way, by[c])
		c = ea[by[c]]
	end
	local s = startOf[c]
	add(r, s.x, s.y, s.z)
	along(s.e, s.j, pn[s.e] + 1)
	for i = #way, 1, -1 do
		along(way[i], 1, pn[way[i]] + 1)
	end
	local g = goalAt :: Spot
	along(g.e, 1, g.j - 1)
	add(r, g.x, g.y, g.z)
	return r
end

-- (tests) how big the graph is
function RouteFinder.size(): (number, number, number)
	return #nx, #ea, #px
end

return RouteFinder
