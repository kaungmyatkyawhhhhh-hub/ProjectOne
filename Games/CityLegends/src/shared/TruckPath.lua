--[[
	TruckPath (26 Dec 2026): where the cash truck is, worked out the same way on the server and on every player's game from
	its start time, so nothing about its drive is sent. The way is a real lane of Kabar Aye Pagoda Road (RivieraTraffic's
	lanes, RobData.Truck.Routes). State = workspace attributes TruckStart (server time it drives off), TruckRoute.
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
-- where the lane of that lock is, `back` studs behind the truck (along the road, so it bends with it), and its way
function TruckPath.lane(t: number, back: number): (Vector3?, Vector3)
	local start, route = workspace:GetAttribute("TruckStart"), workspace:GetAttribute("TruckRoute")
	local w = if type(route) == "number" then TruckPath.way(route) else nil
	if not w or type(start) ~= "number" then
		return nil, Vector3.zAxis
	end
	local pos, dir = TruckPath.at(w, (t - start) * T.Sps - back)
	return pos + dir:Cross(Vector3.yAxis).Unit * TruckPath.spot(t) * T.SpotOff, dir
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

-- now: the server's clock. nil = no truck on the road. The speed: 0 while it still waits
function TruckPath.now(t: number): (Vector3?, Vector3, number, number)
	local start, route = workspace:GetAttribute("TruckStart"), workspace:GetAttribute("TruckRoute")
	if type(start) ~= "number" or type(route) ~= "number" then
		return nil, Vector3.zAxis, 0, 0
	end
	local w = TruckPath.way(route)
	local s = (t - start) * T.Sps
	if not w or s > w.length then
		return nil, Vector3.zAxis, 0, 0
	end
	local pos, dir = TruckPath.at(w, s)
	return pos, dir, if s > 0 then T.Sps else 0, math.max(0, s)
end

return TruckPath
