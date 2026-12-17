-- NpcPath (17 Dec, owner: "The pathfinding sucks"): the one place NPCs plan and walk (GymGoerService uses it).
--   * Agent size from the NPC's own body (big bodies get a wider agent), no jumping / climbing, 4-stud waypoints.
--   * Gym equipment is off-limits for paths: every Machine-tagged model gets an invisible, non-colliding box (Workspace.NpcAvoid)
--     with a PathfindingModifier labelled "Equipment" (cost = huge). A target inside a box (a machine's own step-off
--     point) is reached by planning to the nearest open point beside it, then a short straight step.
--   * At most MAX_COMPUTE path computations run at once (phone-safe servers); the rest wait their turn.
--   * Walking: the NPC moves on to the next waypoint 2 studs before reaching it (no stop-and-turn at every point, no
--     spinning), each leg has a timeout from its length, and a blocked or stuck path is planned again (3 times at most).
--   * Give way: another NPC or a player in front within ~4 studs = stop, wait a moment, then step to the right and go on
--     (head-on pairs both step right and pass). On a stair flight it never stops (it only slows for a real bump).
--   * Spots: an NPC holds where it is going; Taken() says a spot another NPC holds or a player stands on is not free.
--   * A walk that fails on a stair flight finishes the flight (StairExit), so nobody is left standing on the stairs.
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local NpcPath = {}

local MAX_COMPUTE = 2
local FLAT = Vector3.new(1, 0, 1)
local LOOKAHEAD = 2          -- studs: move on to the next waypoint this close to the current one
local BLOCK_NPC = 4          -- studs in front that make him wait for another NPC
local BLOCK_PLAYER = 3.5     -- ...or for a player
local SPOT_CLEAR = 3.5       -- studs: a spot with another NPC / player / reservation this close is taken

local computing = 0
local agents = {} -- [npc Model] = true (every walking NPC, for give-way checks)
local holds = {}  -- [npc Model] = Vector3 (where it is going / standing)
local stairZones = nil

------------------------------------------------------------------------
-- Equipment boxes
------------------------------------------------------------------------
function NpcPath.MarkEquipment()
	local n = 0
	local folder = Workspace:FindFirstChild("NpcAvoid") or Instance.new("Folder")
	folder.Name = "NpcAvoid"
	folder.Parent = Workspace
	local done = {}
	for _, b in ipairs(folder:GetChildren()) do local m = b:FindFirstChild("For") if m and m.Value then done[m.Value] = true end end
	for _, model in ipairs(CollectionService:GetTagged("Machine")) do
		if model:IsA("Model") and model:IsDescendantOf(Workspace) and not done[model] then
			local ok, cf, size = pcall(function() return model:GetBoundingBox() end)
			if ok and size.X < 40 and size.Z < 40 then
				local box = Instance.new("Part")
				box.Name = "NpcAvoid"
				box.Anchored, box.CanCollide, box.CanQuery, box.CanTouch, box.CastShadow = true, false, false, false, false
				box.Transparency = 1
				box.Size = Vector3.new(math.max(1, size.X * 0.85), math.max(4, size.Y), math.max(1, size.Z * 0.85))
				box.CFrame = cf
				local mod = Instance.new("PathfindingModifier")
				mod.Label = "Equipment"
				mod.Parent = box
				local link = Instance.new("ObjectValue")
				link.Name = "For"
				link.Value = model
				link.Parent = box
				box.Parent = folder
				n += 1
			end
		end
	end
	return n
end

------------------------------------------------------------------------
-- Stairs (the StairRoute folders: a flight = the segment between two nodes at different heights)
------------------------------------------------------------------------
local function buildStairs()
	stairZones = {}
	for _, folder in ipairs(CollectionService:GetTagged("StairRoute")) do
		if folder:IsDescendantOf(Workspace) then
			local nodes = {}
			for _, node in ipairs(folder:GetChildren()) do
				if node:IsA("BasePart") and node:GetAttribute("Order") then table.insert(nodes, node) end
			end
			table.sort(nodes, function(a, b) return a:GetAttribute("Order") < b:GetAttribute("Order") end)
			for i = 1, #nodes - 1 do
				local a, b = nodes[i].Position, nodes[i + 1].Position
				if math.abs(a.Y - b.Y) > 2 then table.insert(stairZones, { a = a, b = b }) end
			end
		end
	end
end

function NpcPath.OnStairs(p: Vector3): boolean
	if not stairZones then buildStairs() end
	for _, z in ipairs(stairZones) do
		local a, b = z.a * FLAT, z.b * FLAT
		local ab = b - a
		local len2 = ab:Dot(ab)
		if len2 > 0.01 then
			local t = math.clamp((p * FLAT - a):Dot(ab) / len2, 0, 1)
			local closest = a + ab * t
			local lo, hi = math.min(z.a.Y, z.b.Y), math.max(z.a.Y, z.b.Y)
			-- (the very ends are floor: a stop at the top or the foot is fine)
			if ((p * FLAT) - closest).Magnitude < 5 and t > 0.04 and t < 0.96 and p.Y > lo - 3 and p.Y < hi + 4 then return true end
		end
	end
	return false
end

-- the nearer end of the flight p is on (nil = not on a flight)
function NpcPath.StairExit(p: Vector3): Vector3?
	if not NpcPath.OnStairs(p) then return nil end
	local best, bestD = nil, math.huge
	for _, z in ipairs(stairZones) do
		for _, e in ipairs({ z.a, z.b }) do
			local d = (e - p).Magnitude
			if d < bestD then best, bestD = e, d end
		end
	end
	return best
end

------------------------------------------------------------------------
-- Registry, spots
------------------------------------------------------------------------
function NpcPath.Register(npc) agents[npc] = true end
function NpcPath.Hold(npc, at: Vector3?) holds[npc] = at end

local function rootOf(model)
	return model and model.Parent and model:FindFirstChild("HumanoidRootPart")
end

-- true when another NPC (or its reservation) or a player is within SPOT_CLEAR of p
function NpcPath.Taken(p: Vector3, me): boolean
	for npc in pairs(agents) do
		if npc ~= me then
			local r = rootOf(npc)
			if r and ((r.Position - p) * FLAT).Magnitude < SPOT_CLEAR and math.abs(r.Position.Y - p.Y) < 5 then return true end
			local h = holds[npc]
			if h and ((h - p) * FLAT).Magnitude < SPOT_CLEAR and math.abs(h.Y - p.Y) < 5 then return true end
		end
	end
	for _, player in ipairs(Players:GetPlayers()) do
		local r = rootOf(player.Character)
		if r and ((r.Position - p) * FLAT).Magnitude < SPOT_CLEAR and math.abs(r.Position.Y - p.Y) < 5 then return true end
	end
	return NpcPath.OnStairs(p)
end

-- the floor under p (nil = nothing there)
function NpcPath.Floor(p: Vector3, ignore): Vector3?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local list = { Workspace:FindFirstChild("NPCs") }
	for _, player in ipairs(Players:GetPlayers()) do if player.Character then table.insert(list, player.Character) end end
	if ignore then table.insert(list, ignore) end
	params.FilterDescendantsInstances = list
	params.IgnoreWater = true
	local hit = Workspace:Raycast(p + Vector3.new(0, 4, 0), Vector3.new(0, -14, 0), params)
	return hit and (hit.Position + Vector3.new(0, 3, 0)) or nil
end

------------------------------------------------------------------------
-- Planning
------------------------------------------------------------------------
local function agentFor(npc)
	local radius, height = npc:GetAttribute("NpcAgentRadius"), npc:GetAttribute("NpcAgentHeight")
	if not radius then
		local ok, _, size = pcall(function() return npc:GetBoundingBox() end)
		size = ok and size or Vector3.new(4, 6, 2)
		radius = math.clamp(math.max(size.X, size.Z) * 0.5 * 0.7, 1.6, 2.2)
		height = math.clamp(size.Y, 5, 9)
		npc:SetAttribute("NpcAgentRadius", radius)
		npc:SetAttribute("NpcAgentHeight", height)
	end
	return {
		AgentRadius = radius, AgentHeight = height, AgentCanJump = false, AgentCanClimb = false, WaypointSpacing = 4,
		Costs = { Equipment = math.huge },
	}
end

local function compute(npc, from: Vector3, to: Vector3)
	while computing >= MAX_COMPUTE do task.wait(0.1) end
	computing += 1
	local path = PathfindingService:CreatePath(agentFor(npc))
	local ok = pcall(function() path:ComputeAsync(from, to) end)
	computing -= 1
	if ok and path.Status == Enum.PathStatus.Success then return path end
	return nil
end

-- A path to target; a target inside equipment / a tight spot is reached from the nearest open point beside it (the
-- caller then takes a short straight step). Returns points, path (nil, nil = no way).
function NpcPath.Plan(npc, from: Vector3, target: Vector3)
	local path = compute(npc, from, target)
	if not path then
		for _, r in ipairs({ 2.5, 4.5 }) do
			for k = 0, 7 do
				local a = k * math.pi / 4
				local p = target + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
				path = compute(npc, from, p)
				if path then break end
			end
			if path then break end
		end
	end
	if path then
		local points = {}
		for _, w in ipairs(path:GetWaypoints()) do
			local last = points[#points]
			if not last or (w.Position - last).Magnitude > 1 then table.insert(points, w.Position) end
		end
		if (points[#points] - target).Magnitude > 0.8 then table.insert(points, target) end -- (the short last step)
		return points, path
	end
	if math.abs(from.Y - target.Y) < 3 and ((from - target) * FLAT).Magnitude < 14 then return { target }, nil end
	return nil, nil
end

------------------------------------------------------------------------
-- Give way
------------------------------------------------------------------------
function NpcPath.Blocker(npc, root: BasePart, dir: Vector3)
	if dir.Magnitude < 0.01 then return nil end
	dir = dir.Unit
	local function ahead(r, range)
		local off = (r.Position - root.Position) * FLAT
		local d = off.Magnitude
		if d > range or math.abs(r.Position.Y - root.Position.Y) > 4 then return false end
		return d < 1.6 or off.Unit:Dot(dir) > 0.55
	end
	for other in pairs(agents) do
		if other ~= npc then
			local r = rootOf(other)
			if r and ahead(r, BLOCK_NPC) then return other end
		end
	end
	for _, player in ipairs(Players:GetPlayers()) do
		local r = rootOf(player.Character)
		if r and ahead(r, BLOCK_PLAYER) then return player end
	end
	return nil
end

------------------------------------------------------------------------
-- Walking
------------------------------------------------------------------------
-- opts.onPause(): true while the caller wants him standing (a player talking to him); opts.speed (studs/s)
-- Returns true when he arrived.
function NpcPath.Walk(npc, humanoid: Humanoid, target: Vector3, opts)
	opts = opts or {}
	local root = npc:FindFirstChild("HumanoidRootPart")
	if not root then return false end
	holds[npc] = target
	local points, path = NpcPath.Plan(npc, root.Position, target)
	if not points then return false end
	local speed = math.max(humanoid.WalkSpeed, 4)
	local replans, index = 0, 1
	local blocked = false
	local conn = path and path.Blocked:Connect(function(i) if i >= index then blocked = true end end)
	local function replan()
		replans += 1
		if conn then conn:Disconnect() conn = nil end
		blocked = false
		local again, newPath = NpcPath.Plan(npc, root.Position, target)
		if not again then return false end
		points, index = again, 1
		conn = newPath and newPath.Blocked:Connect(function(i) if i >= index then blocked = true end end)
		return true
	end
	while index <= #points and npc.Parent do
		local point = points[index]
		local isLast = index == #points
		humanoid:MoveTo(point)
		local legStart = os.clock()
		local legTime = ((point - root.Position) * FLAT).Magnitude / speed + 2.5
		local waitedSince = nil
		local result = "stuck" -- "moved" | "replanned" | "stuck"
		while npc.Parent do
			task.wait(0.1)
			if opts.onPause and opts.onPause() then
				humanoid:MoveTo(root.Position)
				while opts.onPause() and npc.Parent do task.wait(0.2) end
				humanoid:MoveTo(point)
				legStart = os.clock()
			end
			local dist = ((point - root.Position) * FLAT).Magnitude
			if (not isLast and dist < LOOKAHEAD) or (isLast and dist < 0.9) then result = "moved" break end
			if blocked then break end
			-- give way (never stopping on a stair flight unless it's a real bump)
			local dir = (point - root.Position) * FLAT
			local who = if isLast and dist < 3 then nil else NpcPath.Blocker(npc, root, dir)
			local whoRoot = who and rootOf(if who:IsA("Player") then who.Character else who)
			local bump = whoRoot ~= nil and ((whoRoot.Position - root.Position) * FLAT).Magnitude < 2
			if who and (bump or not NpcPath.OnStairs(root.Position)) then
				waitedSince = waitedSince or os.clock()
				humanoid:MoveTo(root.Position)
				local still = whoRoot ~= nil and whoRoot.AssemblyLinearVelocity.Magnitude < 1
				if os.clock() - waitedSince > (if still then 0.3 else 1.2) then
					-- step to the right of the way he is going, then carry on (head-on pairs both go right and pass)
					local right = dir.Magnitude > 0.01 and dir.Unit:Cross(Vector3.yAxis) or Vector3.xAxis
					local side = root.Position + right * 3
					humanoid:MoveTo(side)
					local t0 = os.clock()
					while os.clock() - t0 < 1.2 and npc.Parent do task.wait(0.1) end
					waitedSince = nil
					if replans < 3 and replan() then result = "replanned" break end
					humanoid:MoveTo(point)
				end
				legStart = os.clock()
			else
				if waitedSince then humanoid:MoveTo(point) end
				waitedSince = nil
			end
			if os.clock() - legStart > legTime then break end -- stuck: plan again below
		end
		if result == "moved" then
			index += 1
		elseif result == "stuck" then
			if replans >= 3 or not replan() then break end
		end -- ("replanned": the new points start at index 1 already)
	end
	if conn then conn:Disconnect() end
	humanoid:MoveTo(root.Position)
	local arrived = ((root.Position - target) * FLAT).Magnitude < 4 and math.abs(root.Position.Y - target.Y) < 5
	if not arrived then holds[npc] = nil end
	return arrived
end

return NpcPath
