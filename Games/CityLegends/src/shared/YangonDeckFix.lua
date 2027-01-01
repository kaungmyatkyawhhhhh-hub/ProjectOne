-- (2026-11-22) the Hledan flyover's continuous deck (tools/yangon/HledanDeck.luau lays a new deck over the baked road's
-- dip): the traffic lanes on that stretch are lifted from the old surface to the new one. Stations along the deck:
-- x, z, old top, new top (from HledanDeck.build's output). RivieraTraffic.build calls apply on the 1:1 lanes.
local D = {}
-- (2026-11-25) EMPTY: the Hledan deck is now one deck in the roads05 data (roads05_hledan_fix.py), rebuilt in cells
-- 17x17..17x19, and Roads.HledanDeckFix is deleted; the lanes come from the data at the right height. The 22 Nov
-- stations are in git history (commit before 25 Nov).
D.S = {}
-- (2026-11-24, racers hopping) a lane point the lane writer left at a deck's height over the ground road it runs on
-- (Arzani Street: four single points 12-25 studs up, the road built under them) is put back on the line between its
-- neighbours. Only a true spike: off BOTH neighbours by more than Spike studs the same way (a real step has one side flat).
D.Spike = 1.5
local function unspike(p): number
	local n, m = 0, #p // 3
	for i = 2, m - 1 do
		-- (in order, on the fixed heights: on Arzani a spike sits every second point, the ones between are right)
		local y0, y1, y2 = p[3 * i - 4], p[3 * i - 1], p[3 * i + 2]
		local a, b = y1 - y0, y1 - y2
		if a * b > 0 and math.min(math.abs(a), math.abs(b)) > D.Spike then
			local d1 = math.sqrt((p[3 * i - 2] - p[3 * i - 5]) ^ 2 + (p[3 * i] - p[3 * i - 3]) ^ 2)
			local d2 = math.sqrt((p[3 * i + 1] - p[3 * i - 2]) ^ 2 + (p[3 * i + 3] - p[3 * i]) ^ 2)
			p[3 * i - 1] = y0 + (y2 - y0) * d1 / math.max(d1 + d2, 0.01)
			n += 1
		end
	end
	return n
end
D.unspike = unspike

-- a piece no car can drive: the lane drops or climbs more than 6 studs at over 1 in 2 (a deck that ends in the air
-- over the road it was meant to come down to: Arzani Street at (32720, 36170), 129.6 -> 90.4 in 24 studs).
-- RivieraTraffic does not join such a piece to the one before it, so traffic never drives off the edge.
function D.cliff(a: Vector3, b: Vector3): boolean
	local dy = math.abs(b.Y - a.Y)
	return dy > 6 and dy > 0.5 * Vector2.new(b.X - a.X, b.Z - a.Z).Magnitude
end

-- (2026-11-24) only the deck road's own lanes are lifted, across its whole width: the old test (any lane within 21 of
-- the middle, within 3.5 of the old top) lifted 12 points of Pyay Road #12, the ground road under the deck, 16 studs up
-- onto it, and left Pyay Road #6's outer lane 3 at the old height where it ran 21-22 out (a step at each deck end)
D.ROAD = "Pyay Road #6"
D.HALF = 26
function D.apply(lanes)
	local S = D.S
	local n = 0
	if #S < 2 then
		for _, l in lanes do
			if l.yangon and not l.deckFix then
				l.deckFix = true
				unspike(l.pts)
			end
		end
		return 0
	end
	local z0, z1 = S[1][2], S[#S][2]
	for _, l in lanes do
		if l.yangon and not l.deckFix then
			l.deckFix = true
			local p = l.pts
			unspike(p)
			for k = 1, #p - 2, 3 do
				local z = p[k + 2]
				if z > z0 and z < z1 and p[k] > 27100 and p[k] < 27440 then
					local i = 1
					while i < #S - 1 and S[i + 1][2] < z do
						i += 1
					end
					local a, b = S[i], S[i + 1]
					local t = (z - a[2]) / (b[2] - a[2])
					local cx = a[1] + (b[1] - a[1]) * t
					local e = a[3] + (b[3] - a[3]) * t
					local top = a[4] + (b[4] - a[4]) * t
					if l.road == D.ROAD and top > e + 0.05 and math.abs(p[k] - cx) < D.HALF and math.abs(p[k + 1] - e) < 3.5 then
						p[k + 1] += top - e
						n += 1
					end
				end
			end
		end
	end
	return n
end
-- (1 Jan 2027) traffic through a barrier: pieces of lane and links that cross a bridge's side wall are shut, and cars
-- change into the free lane beside it a little earlier. { lane, point, to lane, to point, x, z of the piece it starts
-- from } (to lane 0 = the piece of lane itself). Made by tools/road_surface/LaneShut34.luau: run it again when lanes or
-- decks change; a row whose piece is no longer there is left out.
D.SHUT = {
	{ 453, 508, 0, 0, 34496, 28068 }, { 190, 56, 0, 0, 27357, 29126 }, { 450, 393, 0, 0, 34541, 28098 }, { 453, 509, 0, 0, 34493, 28091 }, { 190, 55, 0, 0, 27349, 29103 }, { 833, 3, 0, 0, 28064, 41124 },
	{ 831, 135, 0, 0, 28090, 41109 }, { 881, 1, 0, 0, 34302, 42572 }, { 1601, 1, 0, 0, 18009, 17251 }, { 450, 151, 0, 0, 34988, 33633 }, { 880, 1, 0, 0, 34294, 42579 }, { 190, 58, 0, 0, 27369, 29173 },
	{ 270, 176, 0, 0, 43920, 34642 }, { 190, 60, 0, 0, 27382, 29219 }, { 832, 135, 0, 0, 28100, 41104 }, { 190, 57, 0, 0, 27363, 29149 }, { 450, 392, 0, 0, 34535, 28121 }, { 453, 750, 0, 0, 34968, 33583 },
	{ 736, 1, 0, 0, 34270, 42550 }, { 270, 175, 473, 1, 43923, 34619 }, { 270, 175, 474, 1, 43923, 34619 }, { 396, 88, 400, 1, 36112, 42860 }, { 397, 88, 400, 1, 36120, 42860 }, { 398, 88, 400, 1, 36128, 42860 },
	{ 399, 88, 400, 1, 36136, 42861 }, { 409, 127, 1280, 1, 38953, 31359 }, { 410, 127, 1280, 1, 38948, 31362 }, { 733, 193, 878, 1, 34211, 42543 }, { 733, 194, 735, 1, 34224, 42562 }, { 734, 193, 338, 4, 34202, 42548 },
	{ 734, 194, 735, 1, 34216, 42568 }, { 811, 38, 1601, 1, 18066, 17241 }, { 832, 134, 901, 1, 28109, 41126 }, { 832, 136, 901, 1, 28089, 41083 }, { 833, 1, 899, 1, 28042, 41091 }, { 833, 1, 900, 1, 28042, 41091 },
	{ 880, 1, 735, 2, 34294, 42579 }, { 880, 1, 332, 2, 34294, 42579 }, { 881, 1, 736, 2, 34302, 42572 }, { 911, 248, 1089, 135, 25758, 31030 }, { 911, 249, 1089, 135, 25762, 31053 }, { 913, 248, 1090, 135, 25752, 31031 },
	{ 945, 9, 971, 4, 36978, 44139 }, { 1014, 191, 1222, 3, 32488, 42930 }, { 1550, 1, 1283, 1, 31512, 45600 }, { 1600, 4, 814, 66, 17996, 17309 }, { 1600, 4, 813, 66, 17996, 17309 },
}
D.CHANGE = {
	{ 190, 54, 191, 56, 27342, 29080 }, { 270, 175, 269, 177, 43923, 34619 }, { 271, 168, 269, 170, 43873, 34472 }, { 316, 443, 317, 445, 26991, 27715 }, { 450, 368, 448, 370, 34463, 28689 }, { 450, 134, 448, 136, 34727, 33939 },
	{ 453, 744, 451, 746, 35050, 33473 }, { 718, 230, 717, 232, 35951, 36406 }, { 728, 143, 727, 145, 35202, 31514 }, { 797, 82, 796, 84, 36405, 29231 }, { 832, 99, 831, 101, 28636, 41769 }, { 1190, 112, 1189, 114, 38930, 36512 },
	{ 1218, 87, 1217, 89, 29102, 42396 }, { 1365, 88, 1366, 90, 26159, 24286 }, { 1492, 63, 1493, 65, 27053, 27777 }, { 1569, 80, 1570, 82, 32965, 40046 }, { 453, 502, 452, 504, 34510, 27925 },
}
-- pieces = RivieraTraffic's [lane][point]; link(from, to) makes the lane change
function D.walls(pieces, link): (number, number)
	local function at(r, li: number, k: number)
		local s = pieces[li] and pieces[li][k]
		return s and math.abs(s.p0.X - r[5]) < 2 and math.abs(s.p0.Z - r[6]) < 2 and s or nil
	end
	local n, m = 0, 0
	for _, r in D.CHANGE do
		local s, t = at(r, r[1], r[2]), pieces[r[3]] and pieces[r[3]][r[4]]
		if s and t then
			link(s, t)
			m += 1
		end
	end
	for _, r in D.SHUT do
		local s = at(r, r[1], r[2])
		if s and r[3] == 0 then
			table.clear(s.next)
			n += 1
		elseif s then
			local t = pieces[r[3]] and pieces[r[3]][r[4]]
			for i = #s.next, 1, -1 do
				if t and s.next[i].kind == "turn" and s.next[i].next[1] == t then
					table.clear(s.next[i].next)
					n += 1
				end
			end
		end
	end
	return n, m
end
return D
