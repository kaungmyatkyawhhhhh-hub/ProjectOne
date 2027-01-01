--!nocheck
--[[ CafeCentral33 (1 Jan 2027, owner: "it could be a cafe like one of central cafe"): the counter of ORIGIN CAFE at the end of the terrace under
the LED ring of The Central (from ReplicatedStorage.WorkKit: run tools/jobs/work_kit/WorkKitPlace.luau first), and the invisible walls of the
round glass corner brought inside the glass. Those 13 blocks (Wall_Round, tools of build/swarm31/central) stand OUTSIDE it by a wrong
sign, over the terrace's tables: nobody could walk to them. Needs Central31 in the map. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.look())   -- reads only
	print(M.go())     -- builds the counter, moves the walls
	print(M.check())  -- must say FINE
	print(M.undo())   -- counter away, walls back
	print(M.away())   -- (1 Jan, second round, owner: "its supposed to be in a cafe inside") ONLY the counter away, the walls stay as they are
The job is inside ORIGIN Coffee now (shared/WorkSpots.Cafe); this file keeps the old places of the terrace for itself. ]]
local M = {}
local RS = game:GetService("ReplicatedStorage")
local V, NAME = Vector3.new, "CafeCounter33"
local D = { Counter = CFrame.lookAt(V(34948.2, 45.35, 25424.2), V(34948.2, 45.35, 25424.2) + V(-0.99, 0, -0.11)), Work = V(34951.6, 45.35, 25424.6), Guest = V(34944, 45.35, 25423.7), Tables = { V(34942.9, 45.35, 25434.6), V(34940.2, 45.35, 25460.4) } }
local MID, GLASS, INSIDE = V(34973.5, 0, 25458.5), 26, 17.5 -- middle of the round corner, its glass, where the 16 deep walls belong
local VARIANT = { CounterBody = { Enum.Material.WoodPlanks, "YgnTeakPanel" }, CounterTop = { Enum.Material.Granite, "YgnTerrazzoGrey" } }

local function map()
	return workspace:FindFirstChild("Yangon") or workspace:FindFirstChild("Yangon1to1")
end
local function marks()
	local m = map()
	return m and m:FindFirstChild("Landmarks") or m
end
local function rounds()
	local list = {}
	for _, p in map():GetDescendants() do
		if p:IsA("BasePart") and p.Name == "Wall_Round" and (V(p.Position.X, 0, p.Position.Z) - MID).Magnitude < 60 then
			table.insert(list, p)
		end
	end
	return list
end
local function off(p)
	return (V(p.Position.X, 0, p.Position.Z) - MID).Magnitude
end

-- the floor under the counter's four corners and the middle
local function floor()
	local rp, low, high = RaycastParams.new(), math.huge, -math.huge
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local skip = rounds()
	table.insert(skip, marks():FindFirstChild(NAME))
	rp.FilterDescendantsInstances = skip
	for _, c in { V(0, 3, 0), V(-4, 3, -1), V(4, 3, -1), V(-4, 3, 1), V(4, 3, 1) } do
		local hit = workspace:Raycast(D.Counter * c, V(0, -12, 0), rp)
		if hit then
			low, high = math.min(low, hit.Position.Y), math.max(high, hit.Position.Y)
		end
	end
	return low, high
end
local function inTheWay()
	local op, names = OverlapParams.new(), {}
	op.FilterType = Enum.RaycastFilterType.Exclude
	local skip = rounds()
	table.insert(skip, marks():FindFirstChild(NAME))
	op.FilterDescendantsInstances = skip
	for _, p in workspace:GetPartBoundsInBox(D.Counter * CFrame.new(0, 2.6, 0), V(9.2, 4.6, 2.7), op) do
		if not p:IsA("Terrain") then
			table.insert(names, p:GetFullName())
		end
	end
	return names
end

function M.look()
	local out = {}
	for _, p in rounds() do
		table.insert(out, string.format("%.1f", off(p)))
	end
	local low, high = floor()
	local way = inTheWay()
	return ("walls: %d, studs from the middle: %s (outside the glass: over %d)\nfloor %.2f to %.2f, counter foot %.2f\nkit: %s\nin the way: %d\n%s"):format(
		#out, table.concat(out, " "), GLASS, low, high, D.Counter.Y, RS:FindFirstChild("WorkKit") and "there" or "MISSING", #way, table.concat(way, "\n"))
end

function M.go(force)
	local kit = RS:FindFirstChild("WorkKit")
	if not kit then
		return "NO KIT: tools/jobs/work_kit/WorkKitPlace.luau first"
	end
	local way = inTheWay()
	if #way > 0 and not force then
		return "STOPPED, in the way (M.go(true) builds all the same):\n" .. table.concat(way, "\n")
	end
	M.undo()
	local low = floor()
	local foot = if math.abs(low - D.Counter.Y) < 1 then low else D.Counter.Y
	local m = Instance.new("Model")
	m.Name = NAME
	for _, name in { "CounterBody", "CounterTop", "CounterGear" } do
		local p = kit[name]:Clone()
		p.CFrame = (D.Counter - V(0, D.Counter.Y - foot, 0)) * kit[name].CFrame
		if VARIANT[name] then
			p.Material, p.MaterialVariant = VARIANT[name][1], VARIANT[name][2]
		end
		p.CanCollide, p.CanQuery = name ~= "CounterGear", true
		p.Parent = m
	end
	m.Parent = marks()
	local moved = 0
	for _, p in rounds() do
		if off(p) > GLASS then
			p:SetAttribute("Was33", p.CFrame)
			local out = (V(p.Position.X, 0, p.Position.Z) - MID).Unit
			p.CFrame = p.CFrame - out * (off(p) - INSIDE)
			moved = moved + 1
		end
	end
	return ("counter built at %.2f, %d walls moved inside"):format(foot, moved)
end

function M.check()
	local bad = {}
	local m = marks():FindFirstChild(NAME)
	if not m or #m:GetChildren() ~= 3 then
		table.insert(bad, "the counter isn't whole")
	end
	for _, p in rounds() do
		if off(p) + 8 > GLASS + 0.3 then
			table.insert(bad, ("a wall still reaches %.1f"):format(off(p) + 8))
		end
	end
	-- a body must fit behind the counter, before it and at every table's side, and walk there
	local op = OverlapParams.new()
	op.RespectCanCollide = true
	local spots = { Work = D.Work, Guest = D.Guest }
	for name, p in spots do
		for _, q in workspace:GetPartBoundsInBox(CFrame.new(p + V(0, 3.4, 0)), V(1.8, 4.4, 1.8), op) do
			table.insert(bad, name .. " is not free: " .. q:GetFullName())
		end
	end
	local PFS = game:GetService("PathfindingService")
	for i, t in D.Tables do
		local path = PFS:CreatePath({ AgentRadius = 1.5, AgentHeight = 5, AgentCanJump = true })
		local ok = pcall(path.ComputeAsync, path, D.Work + V(0, 2, 0), t + V(-3, 2, 0))
		if not ok or path.Status ~= Enum.PathStatus.Success then
			table.insert(bad, "no way to table " .. i)
		end
	end
	return #bad == 0 and "FINE" or "NOT YET:\n" .. table.concat(bad, "\n")
end

function M.undo()
	local m = marks():FindFirstChild(NAME)
	if m then
		m:Destroy()
	end
	local n = 0
	for _, p in rounds() do
		local was = p:GetAttribute("Was33")
		if was then
			p.CFrame = was
			p:SetAttribute("Was33", nil)
			n = n + 1
		end
	end
	return "counter away, " .. n .. " walls back"
end
function M.away()
	local m = marks():FindFirstChild(NAME)
	if m then
		m:Destroy()
	end
	return if m then "counter away, walls untouched" else "no counter there, walls untouched"
end
return M
