--!strict
-- Gates and driveways the traffic keeps free (owner, 1 Jan 2027: "the npc cars are still parked in front of the exits /
-- entrances ... i cant go out of sedona"). They were not parked: they stood in the queue at the red light, across the gate.
-- Traffic asks on(piece) for the gates on a lane piece and stop(...) where to wait instead.
-- The points: GateMouths (OpenStreetMap's service roads where they meet a road) and OURS (gaps in the walls of the places we
-- built, measured in Studio by tools/road_surface/GateFind34.luau).
local GateMouths = require(script.Parent:WaitForChild("GateMouths"))

local Gates = {}

local HALF = 13 -- half of what stays free, along the lane
local SIDE = 26 -- a lane this far from the point still belongs to it
local CELL = 64

local grid: { [number]: { Vector3 } } = {}
local function key(x: number, z: number): number
	return (x // CELL) * 8192 + z // CELL
end
local function add(x: number, z: number)
	local k = key(x, z)
	local c = grid[k]
	if not c then
		c = {}
		grid[k] = c
	end
	table.insert(c, Vector3.new(x, 0, z))
end
for _, list in { GateMouths.Osm, GateMouths.Ours } do
	for x, z in string.gmatch(list, "(%d+),(%d+)") do
		add(tonumber(x) :: number, tonumber(z) :: number)
	end
end

local known: { [any]: { number } | false } = setmetatable({}, { __mode = "k" }) :: any

-- where the gates are on this lane piece, in studs from its start (nil: none)
function Gates.on(seg: any): { number }?
	local was = known[seg]
	if was ~= nil then
		return was or nil
	end
	local found: { number }? = nil
	if seg.kind == "lane" and not seg.rivHighway then
		local a, b = seg.p0 :: Vector3, seg.p2 :: Vector3
		local way = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
		local long = way.Magnitude
		if long > 1 then
			way /= long
			local m = (a + b) / 2
			local reach = long / 2 + SIDE
			for cx = (m.X - reach) // CELL, (m.X + reach) // CELL do
				for cz = (m.Z - reach) // CELL, (m.Z + reach) // CELL do
					for _, p in grid[cx * 8192 + cz] or {} do
						local x, z = p.X - a.X, p.Z - a.Z
						local s = x * way.X + z * way.Z
						if s >= 0 and s < long and math.abs(x * way.Z - z * way.X) < SIDE then
							found = found or {}
							table.insert(found :: { number }, s)
						end
					end
				end
			end
		end
	end
	known[seg] = found or false
	return found
end

-- gates: how far ahead of the car's middle each one is. go: how far the car would still drive before it stands.
-- Returns how far to drive instead, or nil when it does not come to stand on a gate (or can't brake in time).
function Gates.stop(gates: { number }, go: number, halfLen: number, brakeWay: number): number?
	local stop: number? = nil
	for _ = 1, 2 do -- (two gates close together; never a whole street)
		local first: number? = nil
		for _, g in gates do
			if math.abs(g - go) < HALF + halfLen and g - HALF - halfLen > -1.5 and (not first or g < first) then
				first = g
			end
		end
		if not first then
			break
		end
		local before = math.max((first :: number) - HALF - halfLen - 0.5, 0)
		if before >= go or before < brakeWay - 0.5 then
			break
		end
		go, stop = before, before
	end
	return stop
end

return Gates
