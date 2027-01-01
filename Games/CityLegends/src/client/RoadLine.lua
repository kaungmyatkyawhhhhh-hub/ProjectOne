--!strict
--[[
	RoadLine (client, 1 Jan 2027, owner: "in car, it should have the waypoint like the one that shows which road to go like the
	one in the map. and also the same in racing too"): green arrows lying on the road in front of your car, along the way
	client/RouteLine found (the same line as on both maps). In a race it is the race's whole way through its gates.
	Beams from a fixed set (COUNT); a place on the road is looked up once, when the car comes near it. Nothing on foot, off
	the way, or without a goal.
	  RoadLine.start(o)   o.driving() -> the car's root or nil, o.small = fewer arrows (phones)
]]
local RunService = game:GetService("RunService")
local RouteLine = require(script.Parent:WaitForChild("RouteLine"))

local RoadLine = {}
RoadLine.On = true
local IMAGE = "rbxassetid://101843092619326" -- imports/map/road_line.py
local STEP = 11 -- studs from arrow to arrow
local WIDTH = 5.2
local LIFT = 0.14 -- over the road: our markings lie at 0.05
local NEAR = 12 -- studs before the car where the first one lies
local CALM = 0.28 -- how clear they are

type Spot = { p: Vector3, up: Vector3 }
local spots: { [number]: Spot } = {}
local spotsOf: any = nil

-- the place `d` studs along the way; `i` = a piece to start looking from
local function along(r: any, d: number, i: number): (number, number, number)
	d = math.clamp(d, 0, r.long)
	while i > 1 and r.at[i] > d do
		i -= 1
	end
	while i < r.n - 1 and r.at[i + 1] < d do
		i += 1
	end
	local t = math.clamp((d - r.at[i]) / math.max(r.at[i + 1] - r.at[i], 1e-3), 0, 1)
	return r.x[i] + (r.x[i + 1] - r.x[i]) * t, r.y[i] + (r.y[i + 1] - r.y[i]) * t, r.z[i] + (r.z[i + 1] - r.z[i]) * t
end

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
local loose = RaycastParams.new()
loose.FilterType = Enum.RaycastFilterType.Exclude

local function ground(p: Vector3, lastY: number?): (number?, Vector3)
	local map = workspace:FindFirstChild("Yangon1to1")
	local roads = map and map:FindFirstChild("Roads")
	local collide = roads and roads:FindFirstChild("Collide")
	local from = Vector3.new(p.X, (lastY or p.Y) + 5, p.Z)
	if collide then
		params.FilterDescendantsInstances = { collide }
		local hit = workspace:Raycast(from, Vector3.new(0, -14, 0), params)
		if hit then
			return hit.Position.Y, hit.Normal
		end
	end
	local out = {}
	for _, name in { "PlayerCars", "Traffic" } do
		local f = workspace:FindFirstChild(name)
		if f then
			table.insert(out, f)
		end
	end
	loose.FilterDescendantsInstances = out
	local hit = workspace:Raycast(from, Vector3.new(0, -14, 0), loose)
	if hit then
		return hit.Position.Y, hit.Normal
	end
	return nil, Vector3.yAxis
end

local function spot(r: any, k: number, seg: number, lastY: number?): Spot?
	local s = spots[k]
	if s then
		return s
	end
	-- (a little round at the corners: the way's own are sharp)
	local d = k * STEP
	local ax, ay, az = along(r, d - 9, seg)
	local bx, by, bz = along(r, d, seg)
	local cx, cy, cz = along(r, d + 9, seg)
	local p = Vector3.new((ax + 2 * bx + cx) / 4, (ay + 2 * by + cy) / 4, (az + 2 * bz + cz) / 4)
	local y, up = ground(p, lastY)
	if not y then
		return nil -- (the road there is not loaded yet: asked again)
	end
	local new: Spot = { p = Vector3.new(p.X, y + LIFT, p.Z), up = if up.Y > 0.8 then up else Vector3.yAxis }
	spots[k] = new
	return new
end

local function lying(p: Vector3, v: Vector3, up: Vector3): CFrame
	local x = v.Unit
	local n = up:Cross(x).Unit -- (the strip's width lies flat on the road)
	return CFrame.fromMatrix(p, x, n, x:Cross(n))
end

function RoadLine.start(o: any)
	local count = if o.small then 14 else 22
	local folder = Instance.new("Folder")
	folder.Name = "RoadLine"
	folder.Parent = workspace
	local beams: { Beam } = {}
	local a0s: { Attachment }, a1s: { Attachment } = {}, {}
	for i = 1, count do
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Name, a1.Name = "RoadLine0", "RoadLine1"
		a0.Parent, a1.Parent = workspace.Terrain, workspace.Terrain
		local b = Instance.new("Beam")
		b.Name = "RoadLine"
		b.Texture, b.TextureMode, b.TextureLength, b.TextureSpeed = IMAGE, Enum.TextureMode.Stretch, 1, 0
		b.FaceCamera, b.Segments = false, 1
		b.LightEmission, b.LightInfluence = 0.25, 0
		b.Color = ColorSequence.new(RouteLine.COLOR)
		b.Width0, b.Width1 = WIDTH, WIDTH
		b.Enabled = false
		b.Attachment0, b.Attachment1 = a1, a0 -- (the picture points to Attachment0: forward)
		b.Parent = folder
		beams[i], a0s[i], a1s[i] = b, a0, a1
	end
	local shownFrom, shown = -1, 0
	local function hide()
		if shown > 0 then
			for i = 1, count do
				beams[i].Enabled = false
			end
			shown, shownFrom = 0, -1
		end
	end
	local function look()
		local root: BasePart? = if RoadLine.On then o.driving() else nil
		local r: any, done, seg, close = RouteLine.way()
		if not (root and r and close) then
			hide()
			return
		end
		if spotsOf ~= r then
			spotsOf = r
			table.clear(spots)
			shownFrom = -1
		end
		local first = math.floor((done + NEAR) / STEP) + 1
		if first == shownFrom and shown == count then
			return
		end
		for k in spots do
			if k < first - 30 or k > first + count + 30 then
				spots[k] = nil
			end
		end
		shownFrom, shown = first, 0
		local last = math.floor(r.long / STEP)
		local y: number? = root.Position.Y - 2
		for i = 1, count do
			local k = first + i - 1
			local b = beams[i]
			local p, q = nil :: Spot?, nil :: Spot?
			if k < last then
				p = spot(r, k, seg, y)
				y = if p then p.p.Y else nil
				q = spot(r, k + 1, seg, y)
			end
			if p and q and (q.p - p.p).Magnitude < STEP * 2 and math.abs(q.p.Y - p.p.Y) < 4 then
				local v = q.p - p.p
				a0s[i].CFrame, a1s[i].CFrame = lying(p.p, v, p.up), lying(q.p, v, q.up)
				-- (far away they fade out)
				local f = i / count
				b.Transparency = NumberSequence.new(CALM + (1 - CALM) * math.clamp((f - 0.6) / 0.4, 0, 1) ^ 1.5)
				b.Enabled = true
				shown += 1
			else
				b.Enabled = false
			end
		end
	end
	RoadLine.look = look
	local last = 0
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now - last < 0.1 then
			return
		end
		last = now
		look()
	end)
end

return RoadLine
