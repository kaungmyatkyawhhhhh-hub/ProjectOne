--[[
	HeatData (1 Jan 2027, owner: "the mechanics of all robberies are bad"): what every robbery shares once you are out of the door, also
	with one player alone. Numbers and rules for server/Heat (decides), client/HeatClient (draws) and money_holes/t22_heat.lua.
	  street cameras  while you have stars and drive, a mast beside the road ahead throws a red curtain over half of the road. It goes
	                  from side to side, with a stop on each. Through the dark half: the stars run out sooner. Through the red: the
	                  clock starts again, one star more, a bit of the bag. A police player behind you: no new ones, he is the danger
	  bounty          what you bring in with stars puts a share on your head. Everybody reads it; the officer who catches you gets it
	  signs           over the roof of the big places: OPEN, ROBBERY, or the minutes left
	Why: build/swarm34/crime/THINK.md. Off: Config.Robberies.Heat.
]]

local D = {}

-- the street cameras
D.Every = { 13, 11, 9, 7.5, 6.5 } -- s from one curtain to the next, by stars
D.First = 4 -- s in the car before the first one
D.Turn = { 5.2, 4.8, 4.4, 4.0, 3.6 } -- s there and back, by stars
D.Ahead = 3.4 -- s of driving ahead of you...
D.Near, D.Far = 260, 620 -- ...but between so many studs
D.Slowest = 30 -- studs/s: slower than that nothing comes
D.Least = 11 -- half a road is at least so wide
D.Most = 30
D.Kind = 1.2 -- studs at the curtain's edge that don't count
D.Life = 16 -- s, then it goes off (you turned away, or stood)
D.Between = 3.5 -- s: the server takes no second answer sooner
D.Cool = { 9, 9, 10, 11, 12 } -- s off the clock for a clean one, by stars
D.Cost = 0.04 -- of the whole bag for a red one (never under RobData.Floor)
D.Home = 450 -- studs from the drop-off: no more of them
D.Tell = 8 -- s between two words to the police about the same robber

-- the bounty
D.BountyShare = 0.1 -- of what a bag paid, when it came in with stars
D.BountyMost = 25000
D.BountyShown = 500 -- smaller ones stand over nobody's head

-- the signs: how high over the place, and the letters' size in the world
D.Live = 75 -- s "ROBBERY" stays after the alarm
D.SignFar = 700 -- studs: client/RobSigns
D.Signs = {
	{ id = "bank", name = "CB Bank", pos = Vector3.new(38843.75, 92, 45133.71) },
	{ id = "gems", name = "Gems Museum", pos = Vector3.new(35247, 128, 18346) },
	{ id = "sedona", name = "Sedona Hotel", pos = Vector3.new(34873.4, 175, 26840.1) },
	{ id = "central", name = "CB Bank, The Central", pos = Vector3.new(34990, 92, 25080), part = "Trolley" },
}

export type Eye = { at: Vector3, dir: Vector3, half: number, turn: number, t0: number }

function D.stars(n: number): number
	return math.clamp(math.floor(n), 1, 5)
end

-- where the middle of the curtain is, -1 (left) .. 1 (right of the way you drive): it waits on a side, slides over, waits
function D.side(turn: number, t: number): number
	local k = (t / turn) % 1
	local tri = 1 - 4 * math.abs(k - 0.5) -- -1 .. 1 .. -1
	return math.clamp(tri * 2.1, -1, 1)
end

-- the curtain covers this much to the left and right of its middle
function D.wide(half: number): number
	return half / 2
end

-- is a car, lat studs right of the road's middle, in the red at t
function D.red(e: Eye, lat: number, t: number): boolean
	return math.abs(lat - D.side(e.turn, t - e.t0) * e.half / 2) < D.wide(e.half) - D.Kind
end

-- along the road from the curtain (negative: still before it) and to the right of its middle
function D.own(e: Eye, p: Vector3): (number, number)
	local dx, dz = p.X - e.at.X, p.Z - e.at.Z
	return dx * e.dir.X + dz * e.dir.Z, -dx * e.dir.Z + dz * e.dir.X
end

---------------------------------------------------------------------
-- a place for it: along the lanes ahead. lanes(pos, r) = the lane pieces there (client/Traffic.lanes)
---------------------------------------------------------------------
local function flat(v: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 0.001 then f.Unit else Vector3.zAxis
end

-- how far p is from a piece (as a straight line), how far along it, and the way from p to it
local function beside(seg: any, p: Vector3): (number, number, number, number)
	local a, b = seg.p0, seg.p2
	local dx, dz = b.X - a.X, b.Z - a.Z
	local l = dx * dx + dz * dz
	local k = if l > 0.01 then math.clamp(((p.X - a.X) * dx + (p.Z - a.Z) * dz) / l, 0, 1) else 0
	local ex, ez = a.X + dx * k - p.X, a.Z + dz * k - p.Z
	return math.sqrt(ex * ex + ez * ez), k, ex, ez
end

function D.spot(lanes: (Vector3, number) -> { any }, from: Vector3, way: Vector3, far: number): (Vector3?, Vector3, number)
	local dir = flat(way)
	local seg, best, k = nil, 26, 0
	for _, s in lanes(from, 30) do
		local d, at = beside(s, from)
		if flat(s.p2 - s.p0):Dot(dir) > 0.7 and math.abs(s.p0.Y - from.Y) < 12 and d < best then
			seg, best, k = s, d, at
		end
	end
	if not seg then
		return nil, dir, 0
	end
	local left = far + seg.length * k
	for _ = 1, 200 do
		if left <= seg.length then
			break
		end
		left -= seg.length
		-- straight on wherever the road lets you
		local own, nextOne, turn = flat(seg.p2 - seg.p1), nil, -2
		for _, n in seg.next or {} do
			local t = own:Dot(flat(n.p2 - n.p0))
			if t > turn then
				nextOne, turn = n, t
			end
		end
		if not nextOne or turn < 0.3 then
			return nil, dir, 0
		end
		seg = nextOne
	end
	if seg.turning then
		return nil, dir, 0 -- (not in the middle of a crossing)
	end
	local s = math.clamp(left / math.max(seg.length, 0.1), 0, 1)
	local r = 1 - s
	local p, d = seg.p0 * (r * r) + seg.p1 * (2 * r * s) + seg.p2 * (s * s), flat((seg.p1 - seg.p0) * r + (seg.p2 - seg.p1) * s)
	-- how wide the road is there: the lanes that go your way; a street with a single one: both ways
	local right = Vector3.new(-d.Z, 0, d.X)
	local lo, hi = 0, 0
	for pass = 1, 2 do
		for _, o in lanes(p, D.Most + 8) do
			local od = flat(o.p2 - o.p0):Dot(d)
			if (if pass == 1 then od else math.abs(od)) > 0.9 and math.abs(o.p0.Y - p.Y) < 5 then
				local _, _, ex, ez = beside(o, p)
				local lat = ex * right.X + ez * right.Z
				if math.abs(lat) < D.Most and math.abs(ex * d.X + ez * d.Z) < 3 then -- (where it crosses the curtain)
					lo, hi = math.min(lo, lat), math.max(hi, lat)
				end
			end
		end
		if hi - lo > 6 then
			break
		end
	end
	local half = math.clamp((hi - lo) / 2 + 6, D.Least, D.Most)
	return p + right * (lo + hi) / 2, d, half
end

return D
