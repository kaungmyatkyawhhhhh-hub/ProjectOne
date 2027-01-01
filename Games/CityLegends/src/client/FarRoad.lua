--!strict
--[[
	FarRoad (client, 1 Jan 2027, owner: "the terrain loading when im going fast is annoying because i cant see anything on the road
	when the terrain is loading"): a plain far road that is always there, so the way ahead shows before the map has come.
	Made on this phone from the traffic's own lanes (RivieraTraffic.build, already loaded): nothing is sent, nothing is stored in the
	place. Flat asphalt strips with a line along them lie DROP studs UNDER the real road, from NEAR to REACH studs in front of the
	car; the real road covers them as soon as it comes. Only drawn: no collision, no rays, no shadow.
	Streets without traffic lanes (small side streets) have none.
	A fixed set of parts moves along. On foot or in the menu: nothing. Off: workspace attribute FarRoadOff = true (Studio).
	  FarRoad.start(o)   o.driving() -> the car's root or nil, o.wet() -> 0..1, o.small = fewer pieces (phones)
]]
local RunService = game:GetService("RunService")

local FarRoad = {}

FarRoad.NEAR = 180 -- studs: nearer than this the road is always there (the two loading points of server/StreamAhead)
FarRoad.REACH = 1200
FarRoad.DROP = 0.5 -- studs under the road the cars drive on
FarRoad.SIDE, FarRoad.TALL, FarRoad.LONG = 0.6, 0.25, 400 -- how far a strip may leave its lane (sideways, up), its longest
local CELL = 512
local WIDE = 11 -- lanes lie 8 to 10.5 studs apart
local STEP = 0.05 -- a lane lies this much higher than the one on its left: no two faces in one plane
local LINES = 600 -- studs: lines no further out than this
local BEAT = 0.4
local BUDGET = 0.001 -- s of one frame while the strips are made
local PER_BEAT = 50 -- strips moved in one beat at most
local GREY, WHITE, YELLOW = Color3.fromRGB(84, 82, 78), Color3.fromRGB(190, 190, 184), Color3.fromRGB(190, 156, 62)

export type Strips = { n: number, ax: { number }, ay: { number }, az: { number }, bx: { number }, by: { number }, bz: { number }, lane: { number }, cells: { [number]: { number } } }

-- the points of a lane a line of straight strips needs (numbers of points, first and last always)
function FarRoad.keep(p: { number }): { number }
	local n = #p // 3
	local out = { 1 }
	local a = 1
	while a < n do
		local b = a + 1
		while b < n do
			local c = b + 1
			local x, y, z = p[3 * a - 2], p[3 * a - 1], p[3 * a]
			local vx, vy, vz = p[3 * c - 2] - x, p[3 * c - 1] - y, p[3 * c] - z
			local long = math.sqrt(vx * vx + vz * vz)
			if long < 0.01 or long > FarRoad.LONG then
				break
			end
			local fits = true
			for k = a + 1, b do
				local dx, dy, dz = p[3 * k - 2] - x, p[3 * k - 1] - y, p[3 * k] - z
				local t = (dx * vx + dz * vz) / (long * long)
				if math.abs(dx * vz - dz * vx) / long > FarRoad.SIDE or math.abs(dy - t * vy) > FarRoad.TALL then
					fits = false
					break
				end
			end
			if not fits then
				break
			end
			b = c
		end
		table.insert(out, b)
		a = b
	end
	return out
end

function FarRoad.new(): Strips
	return { n = 0, ax = {}, ay = {}, az = {}, bx = {}, by = {}, bz = {}, lane = {}, cells = {} }
end
local function key(x: number, z: number): number
	return math.floor(x / CELL) * 4096 + math.floor(z / CELL)
end
function FarRoad.add(s: Strips, l: any)
	local p = l.pts
	local kept = FarRoad.keep(p)
	for i = 1, #kept - 1 do
		local a, b = kept[i], kept[i + 1]
		local n = s.n + 1
		s.n = n
		s.ax[n], s.ay[n], s.az[n] = p[3 * a - 2], p[3 * a - 1], p[3 * a]
		s.bx[n], s.by[n], s.bz[n] = p[3 * b - 2], p[3 * b - 1], p[3 * b]
		s.lane[n] = math.clamp(l.lane or 1, 1, 4)
		local k = key((s.ax[n] + s.bx[n]) / 2, (s.az[n] + s.bz[n]) / 2)
		local cell = s.cells[k]
		if not cell then
			cell = {}
			s.cells[k] = cell
		end
		table.insert(cell, n)
	end
end

-- the strips in front of (x, z), looking along (dx, dz): the nearest `most` of them, { strip, studs } each
function FarRoad.pick(s: Strips, x: number, z: number, dx: number, dz: number, most: number): { { number } }
	local out = {}
	local r = FarRoad.REACH + FarRoad.LONG / 2
	for cx = math.floor((x - r) / CELL), math.floor((x + r) / CELL) do
		for cz = math.floor((z - r) / CELL), math.floor((z + r) / CELL) do
			for _, n in s.cells[cx * 4096 + cz] or {} do
				local ax, az, bx, bz = s.ax[n] - x, s.az[n] - z, s.bx[n] - x, s.bz[n] - z
				local da, db = math.sqrt(ax * ax + az * az), math.sqrt(bx * bx + bz * bz)
				local near, far = math.min(da, db), math.max(da, db)
				-- (60 degrees to each side; one end in front is enough)
				local front = ax * dx + az * dz > da * 0.5 or bx * dx + bz * dz > db * 0.5
				if front and far > FarRoad.NEAR and near < FarRoad.REACH then
					table.insert(out, { n, near })
				end
			end
		end
	end
	table.sort(out, function(a, b)
		return if a[2] == b[2] then a[1] < b[1] else a[2] < b[2]
	end)
	for i = #out, most + 1, -1 do
		out[i] = nil
	end
	return out
end

local function newPart(folder: Instance, name: string): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	p.Material = Enum.Material.SmoothPlastic
	p.Parent = folder
	return p
end

type Slot = { road: Part, line: Part, strip: number }

local started = false
function FarRoad.start(o: { driving: () -> BasePart?, wet: () -> number, small: boolean? })
	if started then
		return
	end
	started = true
	task.spawn(function()
		-- (as client/RoadWear: the lane data takes seconds to build, YangonSignals makes its folder right after it is there)
		local from = os.clock()
		while not workspace:FindFirstChild("YangonSignals") and os.clock() - from < 15 do
			task.wait(0.5)
		end
		local g = (require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("RivieraTraffic")) :: any).build()
		if not g or not g.lanesData then
			return
		end
		local strips = FarRoad.new()
		local t = os.clock()
		for _, l in g.lanesData do
			if l.yangon and not l.skip then
				FarRoad.add(strips, l)
				if os.clock() - t > BUDGET then
					RunService.Heartbeat:Wait()
					t = os.clock()
				end
			end
		end
		local folder = Instance.new("Folder")
		folder.Name = "FarRoad"
		folder.Parent = workspace
		local most = if o.small then 160 else 240
		local free: { Slot } = {}
		local used: { [number]: Slot } = {}
		local away = CFrame.new(0, -400, 0)
		local made, wetNow = 0, -1
		local function drop(s: Slot)
			used[s.strip] = nil
			s.road.CFrame, s.line.CFrame = away, away
			s.road.Transparency, s.line.Transparency = 1, 1
			table.insert(free, s)
		end
		while true do
			task.wait(BEAT)
			local root = o.driving()
			if not root or workspace:GetAttribute("FarRoadOff") == true then
				for _, s in table.clone(used) do
					drop(s)
				end
				continue
			end
			local v = (root :: BasePart).AssemblyLinearVelocity
			local way = Vector3.new(v.X, 0, v.Z)
			if way.Magnitude < 20 then
				way = (root :: BasePart).CFrame.LookVector * Vector3.new(1, 0, 1)
			end
			if way.Magnitude < 0.05 then
				continue
			end
			way = way.Unit
			local at = (root :: BasePart).Position
			local list = FarRoad.pick(strips, at.X, at.Z, way.X, way.Z, most)
			local want: { [number]: number } = {}
			for _, e in list do
				want[e[1]] = e[2]
			end
			for n, s in table.clone(used) do
				if not want[n] then
					drop(s)
				end
			end
			local wet = math.clamp(o.wet(), 0, 1)
			local paint = math.abs(wet - wetNow) > 0.1
			if paint then
				wetNow = wet
			end
			local grey = GREY:Lerp(Color3.new(), 0.4 * wetNow)
			local moved = 0
			for _, e in list do
				local n = e[1]
				local s = used[n]
				if not s and moved < PER_BEAT then
					moved += 1
					s = table.remove(free) :: any
					if not s then
						made += 1
						s = { road = newPart(folder, "Road" .. made), line = newPart(folder, "Line" .. made), strip = n }
						s.road.Color = grey
					end
					s.strip = n
					used[n] = s
					local a = Vector3.new(strips.ax[n], strips.ay[n], strips.az[n])
					local b = Vector3.new(strips.bx[n], strips.by[n], strips.bz[n])
					local long = (b - a).Magnitude
					local lane = strips.lane[n]
					local cf = CFrame.lookAt((a + b) / 2, b) * CFrame.new(0, lane * STEP - FarRoad.DROP - 0.1, 0)
					s.road.Size = Vector3.new(WIDE, 0.2, long + 0.5)
					s.road.CFrame = cf
					s.road.Transparency = 0
					s.line.Size = Vector3.new(0.45, 0.1, long)
					s.line.CFrame = cf * CFrame.new(-4.8, 0.12, 0) -- (lane 1 is the inner one: the line on its left is the middle of the road)
					s.line.Color = if lane == 1 then YELLOW else WHITE
				end
				if s then
					s.line.Transparency = if e[2] < LINES then 0 else 1
				end
			end
			if paint then
				for _, l in { free, used } :: { any } do
					for _, s in l do
						s.road.Color = grey
					end
				end
			end
		end
	end)
end

return FarRoad
