--[[
	RouteFinder (client, 1 Jan 2027, owner: "make it show on the map with the roads to go too like on forza horizon 5"): the way
	along the real roads, from a place to a place. It searches shared/RoadGraph (made from the traffic's own lanes: one-way
	roads, closed pieces and allowed turns are right in it), here on the player's machine: nothing goes over the network.
	  RouteFinder.find(from, facing, to, work, opts) -> Route?   call it in a thread of its own; `work` is called often and may wait
	A Route is a line of points (x, y, z) with the studs from its start (at). No gui in here: client/RouteLine draws it.
	Two ways of searching:
	  * without opts: the traffic's roads only, the shortest way (races: client/RouteLine.searchGates)
	  * with opts = {} (2 Jan 2027, owner: "make the waypoint lead to the small roads if its significantly faster too"): the FASTEST way over
	    the traffic's roads and every small street (shared/RoadStreets1 and 2, made by tools/map/bake_streets.py). See FASTEST below.
	    opts.against = true (fire crew on the way to a fire): one-way roads may be driven against the traffic
	    the Route then has secs, and small / against = lists of { first point, last point } of such stretches
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RouteFinder = {}

export type Route = { x: { number }, y: { number }, z: { number }, at: { number }, n: number, long: number, secs: number?, small: { { number } }?, against: { { number } }? }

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

local function loadOld(rest: () -> ())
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

-- the way along the traffic's roads; nil = there is none (no graph, or far outside the city)
local function findOld(from: Vector3, looks: Vector3?, to: Vector3, rest: () -> ()): Route?
	loadOld(rest)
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

---------------------------------------------------------------------
-- FASTEST: the traffic's roads and the small streets, in seconds
---------------------------------------------------------------------
-- studs a second by class (1 m = 3 studs): 1 big roads 90 km/h, 2, 3, 4 turns and rings, 5 wide side roads, 6 streets 43 km/h, 7 slip roads,
-- 8 lanes and yards 29 km/h, 9 across a junction (fire crew)
local SPEED = { 75, 65, 55, 45, 45, 36, 45, 24, 30 }
local KIND = { 5, 6, 7, 8, 3, 9 }
local THROUGH = { 0, 128, 64, 192 } -- worth driving through: neither way, a to b, b to a, both
-- A small street is taken only when it is clearly faster than the big road it cuts off: every way INTO the small streets costs ENTER more
-- and every second in there counts SLOW, so each such cut saves at least ENTER seconds and a fifth of its own time
local ENTER, SLOW = 8, 1.25
local AGAINST, TURN_IN = 1.15, 2 -- the same for driving against the traffic
local TURN, ROUND = 3, 15 -- seconds: a right angle, turning round
local START_ROUND = 12 -- seconds: you stand the wrong way round
local REACH = 200 -- studs: streets this near to you or the goal
local ZONE = 2000 -- studs round you and the goal where every street counts; elsewhere only those worth driving through (made with the graph)
local MORE = START_ROUND + ENTER + 4 -- seconds: streets that much dearer to reach than the nearest don't count
local TOP = 75 -- studs a second hoped for on the rest of the way: the fastest class, so the way found is the very best (70 was once slower than the old line)

-- Kept small for cheap phones: everything lies in buffers. Crossing c (1 ..): place, pocket (0 = the city's net; else a part that hangs on it by
-- one point: nobody drives through it). Piece p (1 ..): its two crossings, studs, class + 16 (a to b) + 32 (b to a); the traffic's: + 64 (b to a against the
-- traffic); small ones: + 128 (worth driving through from a to b) + 64 (from b to a), heading at both ends (90 = all round), half width, where its points lie in the text, how many. Direction d = p * 2 (a to b) or
-- p * 2 + 1 (b to a). The ways out of c: outs[outOf[c]] .. outs[outOf[c + 1] - 1]
local cx: buffer, cz: buffer, cy: buffer, cPocket: buffer
local pa: buffer, pb: buffer, pl: buffer, pf: buffer, ph: buffer, pg: buffer, pw: buffer, po: buffer, pn2: buffer
local outOf: buffer, outs: buffer
local nextOf: buffer -- by direction: the only way on through the city at its end (0 = more than one, or none): the search needn't stop there
local blocks: buffer -- of BLOCK pieces each (neighbours in the list are neighbours in the city): x, z from, x, z to (8 bytes)
local BLOCK = 32
local crossings, pieces, mains = 0, 0, 0 -- mains = the pieces of the traffic's roads, they come first
local roadText, streetText = "", ""
local BASE, X0, Z0 = 91, 0, 0
local ready2, loading2 = false, false

local function sign(c: number): number
	return if c > 92 then c - 36 else c - 35
end
local function num2(t: string, i: number): number
	local a, b = string.byte(t, i, i + 1)
	return sign(a) * BASE + sign(b)
end
local function num3(t: string, i: number): number
	local a, b, c = string.byte(t, i, i + 2)
	return (sign(a) * BASE + sign(b)) * BASE + sign(c)
end

-- the points of the piece in hand, from its a to its b
local gx: { number }, gy: { number }, gz: { number }, gn = {}, {}, {}, 0
-- the road of RoadGraph read last (i = its place in the text) with the studs from its start, and the piece s0 .. s1 cut from it
local rx: { number }, ry: { number }, rz: { number }, rs: { number }, rn, ri = {}, {}, {}, {}, 0, 0
local function readRoad(i: number)
	local t = roadText
	ri = i
	local a, b, n = num2(t, i) + 1, num2(t, i + 2) + 1, num2(t, i + 7)
	rx[1], ry[1], rz[1], rs[1] = buffer.readu16(cx, a * 2), buffer.readu8(cy, a), buffer.readu16(cz, a * 2), 0
	i += 9
	for j = 2, n + 1 do
		rx[j], rz[j], ry[j] = num3(t, i), num3(t, i + 3), sign(string.byte(t, i + 6))
		i += 7
	end
	rn = n + 2
	rx[rn], ry[rn], rz[rn] = buffer.readu16(cx, b * 2), buffer.readu8(cy, b), buffer.readu16(cz, b * 2)
	for j = 2, rn do
		rs[j] = rs[j - 1] + math.sqrt((rx[j] - rx[j - 1]) ^ 2 + (rz[j] - rz[j - 1]) ^ 2)
	end
end
local function roadPoints(i: number, s0: number, s1: number)
	if ri ~= i then
		readRoad(i)
	end
	local function on(j: number, s: number) -- the place s studs along, between corner j and the next
		local long = rs[j + 1] - rs[j]
		local k = if long > 0 then (s - rs[j]) / long else 0
		gn += 1
		gx[gn], gy[gn], gz[gn] = rx[j] + (rx[j + 1] - rx[j]) * k, ry[j] + (ry[j + 1] - ry[j]) * k, rz[j] + (rz[j + 1] - rz[j]) * k
	end
	gn = 0
	s1 = math.min(s1, rs[rn])
	local j = 1
	while j < rn - 1 and rs[j + 1] <= s0 do
		j += 1
	end
	on(j, s0)
	while j < rn - 1 and rs[j + 1] < s1 do
		j += 1
		gn += 1
		gx[gn], gy[gn], gz[gn] = rx[j], ry[j], rz[j]
	end
	on(j, s1)
end
local function streetPoints(a: number, b: number, i: number, n: number)
	local t = streetText
	local x, z = buffer.readu16(cx, a * 2), buffer.readu16(cz, a * 2)
	gx[1], gy[1], gz[1] = x, buffer.readu8(cy, a), z
	for j = 2, n + 1 do
		local dx, dz = string.byte(t, i, i + 1)
		i += 2
		x += (sign(dx) - 45) * 4
		z += (sign(dz) - 45) * 4
		gx[j], gz[j] = x, z
	end
	gn = n + 2
	gx[gn], gy[gn], gz[gn] = buffer.readu16(cx, b * 2), buffer.readu8(cy, b), buffer.readu16(cz, b * 2)
	-- (the heights between: an even slope)
	if n > 0 then
		local step = (gy[gn] - gy[1]) / (n + 1)
		for j = 2, n + 1 do
			gy[j] = gy[1] + step * (j - 1)
		end
	end
end
local function points(p: number)
	local i = buffer.readu32(po, p * 4)
	if p <= mains then
		local s0, q = 0, p - 1
		while q > 0 and buffer.readu32(po, q * 4) == i do
			s0 += buffer.readu16(pl, q * 2)
			q -= 1
		end
		local last = p == mains or buffer.readu32(po, p * 4 + 4) ~= i
		roadPoints(i, s0, if last then math.huge else s0 + buffer.readu16(pl, p * 2))
	else
		streetPoints(buffer.readu16(pa, p * 2), buffer.readu16(pb, p * 2), i, buffer.readu8(pn2, p))
	end
end
-- length of the points in hand and the headings at both ends (over the first and last 14 studs)
local function measure(p: number)
	local long, head = 0, 0
	local hx, hz
	for j = 2, gn do
		long += math.sqrt((gx[j] - gx[j - 1]) ^ 2 + (gz[j] - gz[j - 1]) ^ 2)
		if not hx and (long >= 14 or j == gn) then
			hx, hz = gx[j] - gx[1], gz[j] - gz[1]
		end
	end
	local j = gn
	while head < 14 and j > 1 do
		j -= 1
		head += math.sqrt((gx[j + 1] - gx[j]) ^ 2 + (gz[j + 1] - gz[j]) ^ 2)
	end
	local turn = 90 / (math.pi * 2)
	buffer.writeu16(pl, p * 2, math.max(1, math.floor(long + 0.5)))
	buffer.writeu8(ph, p, math.floor(math.atan2(hz or 0, hx or 0) * turn + 0.5) % 90)
	buffer.writeu8(pg, p, math.floor(math.atan2(gz[gn] - gz[j], gx[gn] - gx[j]) * turn + 0.5) % 90)
end

function RouteFinder.load(work: (() -> ())?)
	local rest = work or nothing
	while loading2 do
		task.wait()
	end
	if ready2 then
		return
	end
	loading2 = true
	local shared = ReplicatedStorage:WaitForChild("Shared")
	local G = require(shared:WaitForChild("RoadGraph")) :: any
	local S = require(shared:WaitForChild("RoadStreets1")) :: any
	local S2 = require(shared:WaitForChild("RoadStreets2")) :: any
	BASE, X0, Z0 = G.BASE, G.X0, G.Z0
	crossings, pieces = S.crossings, S.pieces
	local n, m = crossings + 2, pieces + 1
	cx, cz, cy, cPocket = buffer.create(n * 2), buffer.create(n * 2), buffer.create(n), buffer.create(n * 2)
	pa, pb, pl, po = buffer.create(m * 2), buffer.create(m * 2), buffer.create(m * 2), buffer.create(m * 4)
	pf, ph, pg, pw, pn2 = buffer.create(m), buffer.create(m), buffer.create(m), buffer.create(m), buffer.create(m)
	-- the traffic's crossings
	local text = table.concat(G.nodes)
	for c = 1, G.crossings do
		local i = c * 7 - 6
		buffer.writeu16(cx, c * 2, num3(text, i))
		buffer.writeu16(cz, c * 2, num3(text, i + 3))
		buffer.writeu8(cy, c, sign(string.byte(text, i + 6)))
		if c % 50 == 0 then
			rest()
		end
	end
	-- its roads, cut where a small street meets them
	roadText, text = table.concat(G.edges), table.concat(S.main)
	local c, p, i, k = G.crossings, 0, 1, 1
	for e = 1, G.roads do
		local from, to, count = num2(roadText, i) + 1, num2(roadText, i + 2) + 1, num2(roadText, i + 7)
		local kind, wide, cuts = string.byte(text, k, k + 2)
		kind, wide, cuts = sign(kind), sign(wide), sign(cuts)
		k += 3
		local s, first = 0, p + 1
		for j = 1, cuts + 1 do
			p += 1
			local last = j > cuts
			local v = if last then kind else num2(text, k)
			local till = if last then math.huge else s + v // 2 * 4
			roadPoints(i, s, till)
			measure(p)
			if not last then
				k += 2
				c += 1
				buffer.writeu16(cx, c * 2, math.floor(gx[gn] + 0.5))
				buffer.writeu16(cz, c * 2, math.floor(gz[gn] + 0.5))
				buffer.writeu8(cy, c, math.floor(gy[gn] + 0.5))
				buffer.writeu16(pl, p * 2, v // 2 * 4) -- (exact: the cuts are found again from these)
			end
			buffer.writeu16(pa, p * 2, if p == first then from else c - (if last then 0 else 1))
			buffer.writeu16(pb, p * 2, if last then to else c)
			buffer.writeu8(pf, p, kind // 2 + 16 + (if v % 2 == 1 then 64 else 0))
			buffer.writeu8(pw, p, wide)
			buffer.writeu32(po, p * 4, i)
			s = till
			if j % 4 == 0 then
				rest()
			end
		end
		i += 9 + count * 7
		if e % 4 == 0 then
			rest()
		end
	end
	mains = p
	-- the crossings of the small streets: steps from one to the next
	text, i = table.concat(S.nodes), 1
	local x, z, half, jump = 0, 0, BASE * BASE // 2, BASE * BASE - 1
	for q = c + 1, crossings do
		local d = num2(text, i)
		if d == jump then
			x, z = num3(text, i + 2), num3(text, i + 5)
			i += 8
		else
			x, z = x + d - half, z + num2(text, i + 2) - half
			i += 4
		end
		buffer.writeu16(cx, q * 2, x)
		buffer.writeu16(cz, q * 2, z)
		buffer.writeu8(cy, q, sign(string.byte(text, i)))
		i += 1
		if q % 50 == 0 then
			rest()
		end
	end
	-- short ways between two places of the traffic's roads
	text = table.concat(S.loose)
	for q = 1, #text, 7 do
		p += 1
		local kind = sign(string.byte(text, q))
		buffer.writeu16(pa, p * 2, num3(text, q + 1) + 1)
		buffer.writeu16(pb, p * 2, num3(text, q + 4) + 1)
		local k2 = kind // 2
		buffer.writeu8(pf, p, KIND[k2 % 6 + 1] + (if kind % 2 == 1 then 16 else 48) + THROUGH[k2 // 6 + 1])
		buffer.writeu8(pw, p, 8)
		points(p)
		measure(p)
		if p % 20 == 0 then
			rest()
		end
	end
	-- the small streets
	streetText = table.concat(S2)
	local through, nth = table.concat(S.through), 0
	i = 1
	for q = c + 1, crossings do
		local count = sign(string.byte(streetText, i))
		i += 1
		for _ = 1, count do
			local v = sign(string.byte(streetText, i))
			i += 1
			p += 1
			local many, far, way = v % 3, v // 3 % 2, v // 6 % 3
			buffer.writeu16(pa, p * 2, q)
			if far == 1 then
				buffer.writeu16(pb, p * 2, num3(streetText, i) + 1)
				i += 3
			else
				buffer.writeu16(pb, p * 2, q + num2(streetText, i))
				i += 2
			end
			if many == 2 then
				many = sign(string.byte(streetText, i))
				i += 1
			end
			buffer.writeu8(pf, p, KIND[v // 18 + 1] + (if way == 0 then 48 elseif way == 1 then 16 else 32) + THROUGH[sign(string.byte(through, nth // 3 + 1)) // 4 ^ (nth % 3) % 4 + 1])
			nth += 1
			buffer.writeu8(pw, p, 8)
			buffer.writeu32(po, p * 4, i)
			buffer.writeu8(pn2, p, many)
			i += many * 2
			points(p)
			measure(p)
		end
		if q % 10 == 0 then
			rest()
		end
	end
	-- the ways out of each crossing
	outOf = buffer.create((crossings + 3) * 4)
	for pass = 1, 2 do
		for q = 1, pieces do
			local f = buffer.readu8(pf, q)
			for d = q * 2, q * 2 + 1 do
				if (d % 2 == 0 and f // 16 % 2 == 1) or (d % 2 == 1 and f // 32 % 4 > 0) then
					local at = buffer.readu16(if d % 2 == 0 then pa else pb, q * 2) * 4
					if pass == 1 then
						buffer.writeu32(outOf, at + 4, buffer.readu32(outOf, at + 4) + 1)
					else
						-- (filled from the back: afterwards outOf[c] is where its ways begin)
						local slot = buffer.readu32(outOf, at + 4) - 1
						buffer.writeu32(outOf, at + 4, slot)
						buffer.writeu32(outs, slot * 4, d)
					end
				end
			end
			if q % 100 == 0 then
				rest()
			end
		end
		if pass == 1 then
			local sum = 0
			for q = 1, crossings + 2 do
				sum += buffer.readu32(outOf, q * 4)
				buffer.writeu32(outOf, q * 4, sum)
			end
			outs = buffer.create(math.max(4, sum * 4))
		end
	end
	for q = 1, crossings + 1 do
		buffer.writeu32(outOf, q * 4, buffer.readu32(outOf, q * 4 + 4))
		if q % 500 == 0 then
			rest()
		end
	end
	buffer.writeu32(outOf, (crossings + 1) * 4, buffer.len(outs) // 4)
	-- the pockets: crossings after the inner ones, a number for each part that hangs together
	local inner, pocket, stack = S.mains + S.inner, 0, {}
	local meets: { [number]: { number } } = {}
	for q = mains + 1, pieces do
		local a, b = buffer.readu16(pa, q * 2), buffer.readu16(pb, q * 2)
		if a > inner and b > inner then
			meets[a] = meets[a] or {}
			meets[b] = meets[b] or {}
			table.insert(meets[a], b)
			table.insert(meets[b], a)
		end
		if q % 100 == 0 then
			rest()
		end
	end
	for q = inner + 1, crossings do
		if buffer.readu16(cPocket, q * 2) == 0 then
			pocket += 1
			buffer.writeu16(cPocket, q * 2, pocket)
			stack[1] = q
			while #stack > 0 do
				for _, o in meets[table.remove(stack) :: number] or {} do
					if buffer.readu16(cPocket, o * 2) == 0 then
						buffer.writeu16(cPocket, o * 2, pocket)
						table.insert(stack, o)
					end
				end
			end
		end
		if q % 50 == 0 then
			rest()
		end
	end
	blocks = buffer.create((pieces // BLOCK + 1) * 8)
	for b = 0, pieces // BLOCK do
		local x0, z0, x1, z1 = 65535, 65535, 0, 0
		for q = math.max(1, b * BLOCK), math.min(pieces, b * BLOCK + BLOCK - 1) do
			local a, long = buffer.readu16(pa, q * 2), buffer.readu16(pl, q * 2)
			local ax, az = buffer.readu16(cx, a * 2), buffer.readu16(cz, a * 2)
			x0, z0 = math.min(x0, math.max(0, ax - long)), math.min(z0, math.max(0, az - long))
			x1, z1 = math.max(x1, math.min(65535, ax + long)), math.max(z1, math.min(65535, az + long))
		end
		buffer.writeu16(blocks, b * 8, x0)
		buffer.writeu16(blocks, b * 8 + 2, z0)
		buffer.writeu16(blocks, b * 8 + 4, x1)
		buffer.writeu16(blocks, b * 8 + 6, z1)
		if b % 4 == 0 then
			rest()
		end
	end
	nextOf = buffer.create((pieces + 1) * 4)
	for d = 2, pieces * 2 + 1 do
		local p = d // 2
		local f = buffer.readu8(pf, p)
		local only = 0
		if p <= mains and d % 2 == 0 or p > mains and (if d % 2 == 0 then f >= 128 else f // 64 % 2 == 1) then
			local c = buffer.readu16(if d % 2 == 0 then pb else pa, p * 2)
			for k = buffer.readu32(outOf, c * 4), buffer.readu32(outOf, c * 4 + 4) - 1 do
				local e = buffer.readu32(outs, k * 4)
				local q = e // 2
				local f2 = buffer.readu8(pf, q)
				if q ~= p and (if q <= mains then e % 2 == 0 elseif e % 2 == 0 then f2 >= 128 else f2 // 64 % 2 == 1) then
					only = if only == 0 then e else -1
				end
			end
		end
		buffer.writeu16(nextOf, d * 2, math.max(0, only))
		if d % 60 == 0 then
			rest()
		end
	end
	table.clear(S)
	table.clear(S2)
	ready2, loading2 = true, false
end

local turns: { [number]: number } = {} -- seconds for a turn of k * 4 degrees
for k = 0, 45 do
	turns[k] = if k <= 6 then 0 elseif k > 37 then ROUND else TURN * (1 - math.cos(math.rad(k * 4)))
end

-- d = the direction, s = studs from its start, off = studs beside the line
type Place = { d: number, x: number, y: number, z: number, s: number, cost: number, off: number, main: boolean }

-- the pieces round a place, both ways where both are allowed, the cheapest first
local function places(at: Vector3, looks: Vector3?, against: boolean, rest: () -> ()): { Place }
	local list: { Place } = {}
	local X, Y, Z = at.X - X0, (at.Y + 10) / 2, at.Z - Z0
	local lx, lz = if looks then looks.X else 0, if looks then looks.Z else 0
	for try = 1, 4 do
		local R = REACH * 3 ^ (try - 1)
		local least = math.huge
		for b = 0, pieces // BLOCK do
			if b % 100 == 0 then
				rest()
			end
			if X < buffer.readu16(blocks, b * 8) - R or Z < buffer.readu16(blocks, b * 8 + 2) - R or X > buffer.readu16(blocks, b * 8 + 4) + R or Z > buffer.readu16(blocks, b * 8 + 6) + R then
				continue
			end
			rest()
			for p = math.max(1, b * BLOCK), math.min(pieces, b * BLOCK + BLOCK - 1) do
				local a = buffer.readu16(pa, p * 2)
				local far = buffer.readu16(pl, p * 2) + R
				local fx, fz = buffer.readu16(cx, a * 2) - X, buffer.readu16(cz, a * 2) - Z
				if fx < far and fx > -far and fz < far and fz > -far and buffer.readu8(pf, p) % 16 ~= 9 then
					points(p)
					local near, bx, by, bz, bs, bw, s = math.huge, 0, 0, 0, 0, 0, 0
					local bd = 0
					for j = 2, gn do
						local ax, az = gx[j - 1], gz[j - 1]
						local dx, dz = gx[j] - ax, gz[j] - az
						local long = math.sqrt(dx * dx + dz * dz)
						if long > 0 then
							local t = math.clamp(((X - ax) * dx + (Z - az) * dz) / (long * long), 0, 1)
							local qx, qy, qz = ax + dx * t, gy[j - 1] + (gy[j] - gy[j - 1]) * t, az + dz * t
							local d = math.sqrt((X - qx) ^ 2 + (Z - qz) ^ 2)
							local w = d + math.max(0, math.abs(Y - qy) * 2 - 6) * 20
							if w < near then
								near, bx, by, bz, bs, bd, bw = w, qx, qy, qz, s + long * t, d, (dx * lx + dz * lz) / long
							end
							s += long
						end
					end
					if bd < R and near < math.huge then
						local over = math.max(0, bd - buffer.readu8(pw, p))
						-- (beside the road: 20 studs a second, behind the first houses 8; the wrong level: a second a stud)
						local cost = bd * 0.02 + math.min(over, 60) / 20 + math.max(0, over - 60) / 8 + (near - bd) / 20
						least = math.min(least, cost)
						local f = if cost < least + MORE then buffer.readu8(pf, p) else 0
						local main = p <= mains
						local long = buffer.readu16(pl, p * 2)
						local share = if s > 0 then bs / s else 0
						if f // 16 % 2 == 1 then
							table.insert(list, { d = p * 2, x = bx, y = by, z = bz, s = share * long, off = bd, main = main, cost = cost + (if looks and bw < -0.25 then START_ROUND else 0) })
						end
						if f // 32 % 2 == 1 or (against and main and f // 64 % 2 == 1) then
							local more = if main and f // 64 % 2 == 1 then TURN_IN else 0
							table.insert(list, { d = p * 2 + 1, x = bx, y = by, z = bz, s = (1 - share) * long, off = bd, main = main, cost = cost + more + (if looks and bw > 0.25 then START_ROUND else 0) })
						end
					end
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

-- what a search writes down: kept for the next one
local spare: { buffer }? = nil

local function findFast(from: Vector3, looks: Vector3?, to: Vector3, rest: () -> (), against: boolean, zone: number): Route?
	RouteFinder.load(rest)
	local starts, goals = places(from, looks, against, rest), places(to, nil, against, rest)
	if not starts[1] or not goals[1] then
		return nil
	end
	-- seconds of a whole piece that way
	local function secs(d: number): number
		local p = d // 2
		local f = buffer.readu8(pf, p)
		local t = buffer.readu16(pl, p * 2) / SPEED[f % 16]
		if p > mains then
			t *= if f % 16 == 9 then AGAINST else SLOW
		elseif d % 2 == 1 then
			t *= AGAINST
		end
		return t
	end
	local atGoal: { [number]: { Place } } = {}
	local open: { [number]: boolean } = { [0] = true } -- the pockets one may drive in
	local function opens(d: number)
		open[buffer.readu16(cPocket, buffer.readu16(pa, d // 2 * 2) * 2)] = true
		open[buffer.readu16(cPocket, buffer.readu16(pb, d // 2 * 2) * 2)] = true
	end
	local off = 0
	for i, g in goals do
		if i > 12 or g.cost > goals[1].cost + ENTER + 4 then
			break
		end
		atGoal[g.d] = atGoal[g.d] or {}
		table.insert(atGoal[g.d], g)
		opens(g.d)
		off = math.max(off, g.off)
	end
	local marks = spare or { buffer.create((pieces + 1) * 8), buffer.create((pieces + 1) * 8), buffer.create((pieces + 1) * 2) }
	spare = nil
	local cost, by, done = marks[1], marks[2], marks[3] -- by direction: seconds + 1 (0 = not seen), the direction before, 1 = finished
	buffer.fill(cost, 0, 0)
	buffer.fill(done, 0, 0)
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
	local tx, tz = to.X - X0, to.Z - Z0
	local ux, uz = from.X - X0, from.Z - Z0
	local near: { [number]: boolean } = {} -- the blocks of pieces round you and the goal
	for b = 0, pieces // BLOCK do
		local x0, z0 = buffer.readu16(blocks, b * 8) - zone, buffer.readu16(blocks, b * 8 + 2) - zone
		local x1, z1 = buffer.readu16(blocks, b * 8 + 4) + zone, buffer.readu16(blocks, b * 8 + 6) + zone
		near[b + 1] = (tx > x0 and tx < x1 and tz > z0 and tz < z1) or (ux > x0 and ux < x1 and uz > z0 and uz < z1)
	end
	rest()
	local function guess(c: number): number -- (never more than what is left)
		local dx, dz = buffer.readu16(cx, c * 2) - tx, buffer.readu16(cz, c * 2) - tz
		return math.max(0, math.sqrt(dx * dx + dz * dz) - off) / TOP
	end
	local best, bestGoal, bestFrom, bestStart = math.huge, nil :: Place?, 0, nil :: Place?
	-- you stand on a big road beside the mouth of a street: turning into it costs what it costs later too
	local onMain = false
	for i, s in starts do
		if s.main and s.off < buffer.readu8(pw, s.d // 2) + 10 and s.cost < starts[1].cost + START_ROUND + 3 then
			onMain = true
			break
		end
	end
	local startOf: { [number]: Place } = {}
	for i, s in starts do
		if i > 16 or s.cost > starts[1].cost + MORE - 4 then
			break
		end
		local c0 = s.cost + (if onMain and not s.main then ENTER else 0)
		local whole, long = secs(s.d), buffer.readu16(pl, s.d // 2 * 2)
		for _, g in atGoal[s.d] or {} do
			if g.s > s.s then
				local w = c0 + g.cost + (g.s - s.s) / long * whole
				if w < best then
					best, bestGoal, bestStart = w, g, s
				end
			end
		end
		local w = c0 + math.max(0, long - s.s) / long * whole
		local old = buffer.readf32(cost, s.d * 4)
		if old == 0 or w + 1 < old then
			opens(s.d)
			buffer.writef32(cost, s.d * 4, w + 1)
			buffer.writeu32(by, s.d * 4, 0)
			startOf[s.d] = s
			push(w + guess(buffer.readu16(if s.d % 2 == 0 then pb else pa, s.d // 2 * 2)), s.d)
		end
	end
	local steps = 0
	while hn > 0 do
		local key, d = pop()
		if key >= best then
			break
		end
		if buffer.readu8(done, d) == 0 then
			buffer.writeu8(done, d, 1)
			steps += 1
			if steps % 12 == 0 then
				rest()
			end
			local p = d // 2
			local g0 = buffer.readf32(cost, d * 4) - 1
			local c, way
			if d % 2 == 0 then
				c, way = buffer.readu16(pb, p * 2), buffer.readu8(pg, p)
			else
				c, way = buffer.readu16(pa, p * 2), (buffer.readu8(ph, p) + 45) % 90
			end
			local wasSmall = p > mains and buffer.readu8(pf, p) % 16 ~= 9
			local wasAgainst = (p <= mains and d % 2 == 1) or (p > mains and not wasSmall)
			for k = buffer.readu32(outOf, c * 4), buffer.readu32(outOf, c * 4 + 4) - 1 do
				local e = buffer.readu32(outs, k * 4)
				local q = e // 2
				if buffer.readu8(done, e) == 0 then
					local f = buffer.readu8(pf, q)
					local kind = f % 16
					local t = buffer.readu16(pl, q * 2) / SPEED[kind]
					local to2, way2
					if e % 2 == 0 then
						to2, way2 = buffer.readu16(pb, q * 2), buffer.readu8(ph, q)
					else
						to2, way2 = buffer.readu16(pa, q * 2), (buffer.readu8(pg, q) + 45) % 90
					end
					local free, more = true, 0
					if q > mains then
						if kind == 9 then
							free = against
							t *= AGAINST
							more = if wasAgainst then 0 else TURN_IN
						else
							free = open[buffer.readu16(cPocket, to2 * 2)] == true
							if free and not near[q // BLOCK + 1] then
								free = if e % 2 == 0 then f >= 128 else f // 64 % 2 == 1
							end
							t *= SLOW
							more = if wasSmall then 0 else ENTER
						end
					elseif e % 2 == 1 then
						free = against
						t *= AGAINST
						more = if wasAgainst then 0 else TURN_IN
					end
					if free then
						local turn = math.abs(way - way2)
						local w0 = g0 + more + turns[if turn > 45 then 90 - turn else turn]
						local ends = atGoal[e]
						if ends then
							local long = buffer.readu16(pl, q * 2)
							for _, g in ends do
								local w = w0 + g.cost + g.s / long * t
								if w < best then
									best, bestGoal, bestFrom, bestStart = w, g, d, nil
								end
							end
						end
						local w = w0 + t
						local old = buffer.readf32(cost, e * 4)
						if old == 0 or w + 1 < old then
							buffer.writef32(cost, e * 4, w + 1)
							buffer.writeu32(by, e * 4, d)
							-- a crossing where nothing else leads on: straight to the next one
							local on = if against then 0 else buffer.readu16(nextOf, e * 2)
							local lost = false
							while on ~= 0 and not near[on // 2 // BLOCK + 1] and not near[e // 2 // BLOCK + 1] and buffer.readu8(done, on) == 0 do
								local p2, q2 = e // 2, on // 2
								local way3 = if e % 2 == 0 then buffer.readu8(pg, p2) else (buffer.readu8(ph, p2) + 45) % 90
								if on % 2 == 0 then
									to2, way2 = buffer.readu16(pb, q2 * 2), buffer.readu8(ph, q2)
								else
									to2, way2 = buffer.readu16(pa, q2 * 2), (buffer.readu8(pg, q2) + 45) % 90
								end
								local turn2 = math.abs(way3 - way2)
								w += turns[if turn2 > 45 then 90 - turn2 else turn2]
								w += buffer.readu16(pl, q2 * 2) / SPEED[buffer.readu8(pf, q2) % 16] * (if q2 > mains then SLOW else 1)
								if q2 > mains and p2 <= mains then
									w += ENTER
								end
								local old2 = buffer.readf32(cost, on * 4)
								if old2 ~= 0 and w + 1 >= old2 then
									lost = true
									break
								end
								buffer.writef32(cost, on * 4, w + 1)
								buffer.writeu32(by, on * 4, e)
								e = on
								on = buffer.readu16(nextOf, e * 2)
							end
							if lost then
								continue
							end
							local key2 = w + guess(to2)
							if key2 < best then
								push(key2, e)
							end
						end
					end
				end
			end
		end
	end
	RouteFinder.steps = steps
	local goal = bestGoal
	local way: { number } = {}
	if goal and not bestStart then
		local d = bestFrom
		while d ~= 0 do
			table.insert(way, d)
			bestStart = startOf[d]
			d = buffer.readu32(by, d * 4)
		end
	end
	spare = marks
	local start = bestStart
	if not goal or not start then
		return nil
	end
	local r: Route = { x = {}, y = {}, z = {}, at = {}, n = 0, long = 0, secs = best, small = {}, against = {} }
	local function put(x: number, y: number, z: number)
		add(r, x + X0, y * 2 - 10, z + Z0)
	end
	local function mark(list: { { number } }, a: number, b: number)
		local last = list[#list]
		if b <= a then
			return
		elseif last and last[2] >= a then
			last[2] = b
		else
			table.insert(list, { a, b })
		end
	end
	-- direction d from s0 to s1 studs
	local function along(d: number, s0: number, s1: number)
		local a = math.max(1, r.n)
		local p = d // 2
		points(p)
		local s, long = 0, 0
		for j = 2, gn do
			long += math.sqrt((gx[j] - gx[j - 1]) ^ 2 + (gz[j] - gz[j - 1]) ^ 2)
		end
		local k = long / buffer.readu16(pl, p * 2)
		s0 *= k
		s1 *= k
		for o = 1, gn do
			local j = if d % 2 == 0 then o else gn + 1 - o
			if o > 1 then
				local i = if d % 2 == 0 then j - 1 else j + 1
				s += math.sqrt((gx[j] - gx[i]) ^ 2 + (gz[j] - gz[i]) ^ 2)
			end
			if s > s0 + 0.5 and s < s1 - 0.5 or (o == gn and s1 == math.huge) then
				put(gx[j], gy[j], gz[j])
			end
		end
		return a
	end
	local function marked(d: number, a: number)
		local p = d // 2
		if p <= mains then
			if d % 2 == 1 then
				mark(r.against :: any, a, r.n)
			end
		elseif buffer.readu8(pf, p) % 16 == 9 then
			mark(r.against :: any, a, r.n)
		else
			mark(r.small :: any, a, r.n)
		end
	end
	put(start.x, start.y, start.z)
	if #way == 0 then
		local a = along(start.d, start.s, goal.s)
		put(goal.x, goal.y, goal.z)
		marked(start.d, a)
		return r
	end
	for i = #way, 1, -1 do
		marked(way[i], along(way[i], if i == #way then start.s else -1, math.huge))
	end
	local a = along(goal.d, -1, goal.s)
	put(goal.x, goal.y, goal.z)
	marked(goal.d, a)
	return r
end

-- the way from `from` to `to`; nil = there is none
function RouteFinder.find(from: Vector3, looks: Vector3?, to: Vector3, work: (() -> ())?, opts: { against: boolean? }?): Route?
	if opts then
		local rest, against = work or nothing, opts.against == true
		return findFast(from, looks, to, rest, against, ZONE) or findFast(from, looks, to, rest, against, ZONE * 3) or findFast(from, looks, to, rest, against, math.huge)
	end
	return findOld(from, looks, to, work or nothing)
end

-- (tests) how big the graph is
function RouteFinder.size(): (number, number, number)
	return crossings, pieces, mains
end

return RouteFinder
