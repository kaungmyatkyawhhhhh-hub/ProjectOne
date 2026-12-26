--!strict
--[[
	FirstDrive (shared; owner, 25 Dec 2026: "Redesign the tutorial to be interactive and fun instead of relying on boring
	instructions. Teach players through actual gameplay"; vault "City Legends/2026-12-25 First minute - playable tutorial.md")
	Where a new player's first drive runs: the middle lane of Kabar Aye Pagoda Road going north, no light and no junction
	for over 1,200 studs, one lane free on each side, and a drop point 9 studs from the outer lane, where client/FirstCustomer waves.
	Used by client/Guide (what happens), server/Main (the start spot, a lower speed limit for close passes) and
	server/Activities (the parcel that is already in the car). Player attribute "Guide" 1..3 = the first drive isn't over.
]]

local FirstDrive = {}

FirstDrive.LANE = 10.2 -- studs from the middle lane's middle to its neighbours'
FirstDrive.DROP = "Golden Valley Villa"
FirstDrive.CUT_MPH = 15 -- a close pass counts from here in the first drive (the game's own limit is 55)
FirstDrive.CUT_PAY = 5 -- and pays this many times as much
FirstDrive.CUTS = 12 -- only this many passes get the lower limit and the extra pay
FirstDrive.DIST = 908 -- (the drop is 832 from the start) the parcel pays for this many studs at most
FirstDrive.NEXT = "Kabar Aye Tea Shop" -- (26 Dec) the parcel after it: 1,400 studs straight on, a normal delivery
FirstDrive.NEXT_DIST = 1450

-- the middle lane's own points (the game's traffic lanes; ground height), about 24 studs apart
local PATH = {
	Vector3.new(34682.4, 47.03, 26963.7), Vector3.new(34684.9, 47.16, 26944.6), Vector3.new(34688.0, 47.37, 26920.8), Vector3.new(34691.0, 47.55, 26896.9),
	Vector3.new(34693.9, 47.74, 26873.1), Vector3.new(34696.7, 47.93, 26849.3), Vector3.new(34699.5, 48.14, 26825.5), Vector3.new(34702.4, 48.36, 26801.7),
	Vector3.new(34705.4, 48.55, 26777.9), Vector3.new(34708.4, 48.79, 26754.1), Vector3.new(34711.4, 48.99, 26730.2), Vector3.new(34714.4, 49.22, 26706.4),
	Vector3.new(34717.3, 49.46, 26682.6), Vector3.new(34720.3, 49.64, 26658.8), Vector3.new(34723.3, 49.86, 26635.0), Vector3.new(34726.2, 50.07, 26611.2),
	Vector3.new(34729.2, 50.25, 26587.4), Vector3.new(34732.1, 50.42, 26563.6), Vector3.new(34735.0, 50.55, 26539.8), Vector3.new(34737.8, 50.71, 26515.9),
	Vector3.new(34740.6, 50.83, 26492.1), Vector3.new(34743.5, 50.91, 26468.3), Vector3.new(34746.3, 51.01, 26444.5), Vector3.new(34749.1, 51.08, 26420.7),
	Vector3.new(34751.9, 51.13, 26396.8), Vector3.new(34754.7, 51.15, 26373.0), Vector3.new(34757.4, 51.17, 26349.2), Vector3.new(34760.1, 51.20, 26325.3),
	Vector3.new(34762.6, 51.18, 26301.5), Vector3.new(34765.6, 51.15, 26278.5), Vector3.new(34770.1, 51.13, 26255.7), Vector3.new(34774.8, 51.11, 26231.7),
	Vector3.new(34778.5, 51.05, 26207.4), Vector3.new(34782.0, 50.95, 26183.6), Vector3.new(34785.4, 50.86, 26159.9), Vector3.new(34788.9, 50.77, 26135.9),
	Vector3.new(34792.1, 50.62, 26112.2), Vector3.new(34795.2, 50.43, 26088.4), Vector3.new(34798.3, 50.28, 26064.6), Vector3.new(34801.4, 50.09, 26040.8),
	Vector3.new(34804.5, 49.81, 26017.0), Vector3.new(34807.6, 49.58, 25993.2), Vector3.new(34810.7, 49.28, 25969.4), Vector3.new(34813.7, 49.03, 25945.6),
	Vector3.new(34816.8, 48.74, 25921.8), Vector3.new(34820.0, 48.38, 25898.0), Vector3.new(34823.1, 48.17, 25874.2), Vector3.new(34826.2, 47.85, 25850.4),
	Vector3.new(34829.3, 47.58, 25826.6), Vector3.new(34832.4, 47.36, 25802.8), Vector3.new(34835.5, 47.12, 25779.0), Vector3.new(34838.6, 46.88, 25755.2),
	Vector3.new(34841.8, 46.72, 25731.5), Vector3.new(34845.0, 46.56, 25707.7), Vector3.new(34848.3, 46.38, 25684.1),
}
local AT: { number } = { 0 }
for i = 2, #PATH do
	AT[i] = AT[i - 1] + (PATH[i] - PATH[i - 1]).Magnitude
end
FirstDrive.LENGTH = AT[#PATH]

function FirstDrive.running(player: Player): boolean
	return (tonumber(player:GetAttribute("Guide")) or 99) < 4
end

local function point(d: number): Vector3
	d = math.clamp(d, 0, AT[#AT])
	local i = math.clamp(math.floor(d / 24) + 1, 1, #PATH - 1)
	while i > 1 and AT[i] > d do
		i -= 1
	end
	while i < #PATH - 1 and AT[i + 1] < d do
		i += 1
	end
	return PATH[i]:Lerp(PATH[i + 1], (d - AT[i]) / (AT[i + 1] - AT[i]))
end

-- the lane d studs along: the point on the ground and the way it goes (eased over the joints between two pieces)
function FirstDrive.at(d: number): (Vector3, Vector3)
	local a, b = point(d - 12), point(d + 12)
	return point(d), (b - a).Unit
end

-- a place beside the lane: how far along, how far to the right of it (left is minus), and the way the lane goes there
function FirstDrive.project(pos: Vector3): (number, number, Vector3)
	local best, bestD, bestGap = 1, 0, math.huge
	for i = 1, #PATH - 1 do
		local a, b = PATH[i], PATH[i + 1]
		local dx, dz = b.X - a.X, b.Z - a.Z
		local t = math.clamp(((pos.X - a.X) * dx + (pos.Z - a.Z) * dz) / (dx * dx + dz * dz), 0, 1)
		local gx, gz = pos.X - a.X - dx * t, pos.Z - a.Z - dz * t
		local gap = gx * gx + gz * gz
		if gap < bestGap then
			best, bestD, bestGap = i, AT[i] + (AT[i + 1] - AT[i]) * t, gap
		end
	end
	local _ = best
	local at, dir = FirstDrive.at(bestD)
	local right = Vector3.new(dir.X, 0, dir.Z).Unit:Cross(Vector3.yAxis)
	return bestD, Vector3.new(pos.X - at.X, 0, pos.Z - at.Z):Dot(right), dir
end

-- where the car comes out, best first: the middle lane, then beside it, then the row behind
function FirstDrive.starts(): { CFrame }
	local out = {}
	for _, d in { 67, 27 } do
		local pos, dir = FirstDrive.at(d)
		local along = Vector3.new(dir.X, 0, dir.Z).Unit
		for _, lane in { 0, FirstDrive.LANE, -FirstDrive.LANE } do
			local p = pos + along:Cross(Vector3.yAxis) * lane
			table.insert(out, CFrame.lookAt(p, p + along))
		end
	end
	return out
end

-- a drop in ActivityData.dropPoints (the first parcel's, or the one named): its number and place (nil on a map without it)
function FirstDrive.drop(points: { any }, name: string?): (number?, Vector3?)
	for k, p in points do
		if p.name == (name or FirstDrive.DROP) then
			return k, p.pos
		end
	end
	return nil, nil
end

return FirstDrive
