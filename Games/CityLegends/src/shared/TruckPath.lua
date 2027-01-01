--[[
	TruckPath (26 Dec 2026): where the cash truck is, worked out the same way on the server and on every player's game from
	its start time, so nothing about its drive is sent. The way is a real lane of Kabar Aye Pagoda Road (RivieraTraffic's
	lanes, RobData.Truck.Routes). State = workspace attributes TruckStart (server time it drives off), TruckRoute, and TruckRun =
	(studs along its way, s after TruckStart, studs/s) at its last change of speed: it runs when a cable is on, and slows with its
	doors open (1 Jan 2027). At the end of its way it stands until the server takes it off the road.
]]

local RivieraTraffic = require(script.Parent:WaitForChild("RivieraTraffic"))
local T = require(script.Parent:WaitForChild("RobData")).Truck

local TruckPath = {}

type Way = { pts: { Vector3 }, at: { number }, length: number }
local ways: { [number]: Way | false } = {}

function TruckPath.way(i: number): Way?
	local w = ways[i]
	if w ~= nil then
		return w or nil
	end
	local r = T.Routes[i]
	local g = RivieraTraffic.build()
	ways[i] = false
	if not r or not g then
		return nil
	end
	for _, l in g.lanesData do
		if l.road == T.Road and l.way == r.way and l.lane == r.lane and #l.pts // 3 >= r.to then
			local pts, at, d = {}, {}, 0
			for k = r.from, r.to do
				local j = (k - 1) * 3
				local p = Vector3.new(l.pts[j + 1], l.pts[j + 2], l.pts[j + 3])
				if #pts > 0 then
					d += (p - pts[#pts]).Magnitude
				end
				table.insert(pts, p)
				table.insert(at, d)
			end
			local way = { pts = pts, at = at, length = d }
			ways[i] = way
			return way
		end
	end
	return nil
end

-- the road's height under the truck and the way it faces, `s` studs from the start
function TruckPath.at(w: Way, s: number): (Vector3, Vector3)
	s = math.clamp(s, 0, w.length)
	local lo, hi = 1, #w.pts - 1
	while lo < hi do
		local m = (lo + hi + 1) // 2
		if w.at[m] <= s then
			lo = m
		else
			hi = m - 1
		end
	end
	local a, b = w.pts[lo], w.pts[lo + 1]
	return a:Lerp(b, (s - w.at[lo]) / math.max(0.01, w.at[lo + 1] - w.at[lo])), (b - a).Unit
end

-- its back doors' lock: -1 = left, 0 = middle, 1 = right
function TruckPath.spot(t: number): number
	local start = (workspace:GetAttribute("TruckStart") :: number?) or t
	return T.Spots[math.floor(math.max(0, t - start) / T.SpotTime) % #T.Spots + 1]
end
-- studs along its way at t, and its speed (0 = it still waits). nil: no truck on the road
local function along(t: number): (number?, number)
	local start, run = workspace:GetAttribute("TruckStart"), workspace:GetAttribute("TruckRun")
	if type(start) ~= "number" then
		return nil, 0
	end
	local from, since, sps = 0, 0, T.Sps
	if typeof(run) == "Vector3" then
		from, since, sps = run.X, run.Y, run.Z
	end
	return math.max(0, from + (t - start - since) * sps), if t > start then sps else 0
end
TruckPath.along = along

-- where the lane of that lock is, `back` studs behind the truck (along the road, so it bends with it), and its way
function TruckPath.lane(t: number, back: number): (Vector3?, Vector3)
	local s, route = along(t), workspace:GetAttribute("TruckRoute")
	local w = if type(route) == "number" then TruckPath.way(route) else nil
	if not w or not s then
		return nil, Vector3.zAxis
	end
	local pos, dir = TruckPath.at(w, math.min(s, w.length) - back)
	return pos + dir:Cross(Vector3.yAxis).Unit * TruckPath.spot(t) * T.SpotOff, dir
end
-- studs this car is beside the middle of the truck's own track (the light or not)
function TruckPath.beside(t: number, car: Vector3): number
	local s, route = along(t), workspace:GetAttribute("TruckRoute")
	local w = if type(route) == "number" then TruckPath.way(route) else nil
	local pos, dir = TruckPath.now(t)
	if not w or not s or not pos then
		return math.huge
	end
	local mid, way = TruckPath.at(w, math.min(s, w.length) - (pos - car):Dot(dir))
	return math.abs((car - mid):Dot(way:Cross(Vector3.yAxis).Unit))
end
-- is this car in that lane
function TruckPath.lined(t: number, car: Vector3): boolean
	local pos, dir = TruckPath.now(t)
	if not pos then
		return false
	end
	local lane, way = TruckPath.lane(t, (pos - car):Dot(dir))
	return lane ~= nil and math.abs((car - lane):Dot(way:Cross(Vector3.yAxis).Unit)) <= T.SpotHalf
end

-- now: the server's clock. nil = no truck on the road. The speed: 0 while it still waits and at the end of its way. The last
-- value: studs it has driven (0: it waits)
function TruckPath.now(t: number): (Vector3?, Vector3, number, number)
	local route = workspace:GetAttribute("TruckRoute")
	local s, sps = along(t)
	local w = if s and type(route) == "number" then TruckPath.way(route) else nil
	if not w or not s then
		return nil, Vector3.zAxis, 0, 0
	end
	local pos, dir = TruckPath.at(w, s)
	return pos, dir, if s < w.length then sps else 0, math.min(s, w.length)
end

return TruckPath
