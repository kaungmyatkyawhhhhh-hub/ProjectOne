--[[
	MPJunctionIsland (Studio, Edit; 30 Nov 2026, owner: "Myanmar Plaza area" like real life): the green traffic island at
	the Kabar Aye Pagoda Rd x Maw Ya Waddi St junction, in front of Myanmar Plaza's north-west corner.
	Real look (a visitor's 360 photo at the junction, Oct 2018, `City Legends/Ref - Kabar Aye Pagoda Rd x Maw Ya Waddi
	junction, corner island with toddy palms (Google Maps 360, Oct 2018).jpg`): a mown lawn inside red-and-white kerbs
	with two tall toddy palms (straight grey trunks, a round crown of fan leaves, ~15 m) side by side, and two big
	leafy rain trees nearer Maw Ya Waddi St.

	The island is found by itself: within SEARCH of CENTRE, the largest patch with no road / pavement box under it that
	has carriageway on at least three sides within 40 studs. The client kit's trees are kept off it (KeepOut
	`mp_island`), then the palms (ServerStorage.StreetPropKit.ToddyPalm, else FanPalm scaled up) and the rain trees
	(GreenEdgeKit BANKTREE) go on it.

	local M = require(ServerStorage.ClaudeTools.MPJunctionIsland:Clone())
	M.build() -> report      M.undo()
]]
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local M = {}

-- the photo's camera stood at 16.8289967, 96.1546086 = game (34670, 27016), the island 30-60 m to its south-east
local CENTRE = Vector2.new(34715, 27065)
local SEARCH = 110
local STEP = 3

function M.undo(): string
	local parks = workspace.Yangon1to1:FindFirstChild("Parks")
	local old = parks and parks:FindFirstChild("MPJunctionIsland")
	if old then
		old:Destroy()
	end
	local b = ReplicatedStorage.YgnKit.KeepOut:FindFirstChild("mp_island")
	if b then
		b:Destroy()
	end
	return "undone"
end

function M.build(): string
	M.undo()
	local Y = workspace.Yangon1to1
	local rr = RaycastParams.new()
	rr.FilterType = Enum.RaycastFilterType.Include
	local rf = {}
	for _, c in Y.Roads:GetChildren() do
		if c.Name == "Collide" or string.sub(c.Name, 1, 10) == "CollideFix" then
			table.insert(rf, c)
		end
	end
	rr.FilterDescendantsInstances = rf
	local function boxAt(x: number, z: number): string?
		local r = workspace:Raycast(Vector3.new(x, 400, z), Vector3.new(0, -500, 0), rr)
		return r and (r.Instance:GetAttribute("RoadBox") :: string?) or (if r then "?" else nil)
	end
	-- a grid of free cells (no road / pavement box) with carriageway on 3+ sides within 40
	local free: { [string]: Vector2 } = {}
	local n = math.floor(SEARCH * 2 / STEP)
	for i = 0, n do
		for j = 0, n do
			local x = CENTRE.X - SEARCH + i * STEP
			local z = CENTRE.Y - SEARCH + j * STEP
			if boxAt(x, z) == nil then
				local sides = 0
				for _, d in { Vector2.new(1, 0), Vector2.new(-1, 0), Vector2.new(0, 1), Vector2.new(0, -1) } do
					for k = 3, 40, 3 do
						if boxAt(x + d.X * k, z + d.Y * k) == "R" then
							sides += 1
							break
						end
					end
				end
				if sides >= 3 then
					free[i .. "," .. j] = Vector2.new(x, z)
				end
			end
		end
		if i % 10 == 0 then
			task.wait()
		end
	end
	-- the largest connected patch
	local seen, best = {}, {}
	for key, _ in free do
		if not seen[key] then
			local patch, stack = {}, { key }
			seen[key] = true
			while #stack > 0 do
				local k = table.remove(stack)
				table.insert(patch, free[k])
				local i, j = string.match(k, "(%-?%d+),(%-?%d+)")
				for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
					local nk = (tonumber(i) :: number + d[1]) .. "," .. (tonumber(j) :: number + d[2])
					if free[nk] and not seen[nk] then
						seen[nk] = true
						table.insert(stack, nk)
					end
				end
			end
			if #patch > #best then
				best = patch
			end
		end
	end
	if #best < 6 then
		return "no island found near " .. tostring(CENTRE)
	end
	local cx, cz, x0, x1, z0, z1 = 0, 0, math.huge, -math.huge, math.huge, -math.huge
	for _, p in best do
		cx += p.X / #best
		cz += p.Y / #best
		x0, x1, z0, z1 = math.min(x0, p.X), math.max(x1, p.X), math.min(z0, p.Y), math.max(z1, p.Y)
	end
	-- its long axis (the spread of the cells)
	local sxx, szz, sxz = 0, 0, 0
	for _, p in best do
		sxx += (p.X - cx) ^ 2
		szz += (p.Y - cz) ^ 2
		sxz += (p.X - cx) * (p.Y - cz)
	end
	local ang = 0.5 * math.atan2(2 * sxz, sxx - szz)
	local axis = Vector2.new(math.cos(ang), math.sin(ang))
	local b = Instance.new("Part")
	b.Name = "mp_island"
	b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch = true, false, false, false
	b.Transparency = 1
	b.Size = Vector3.new(x1 - x0 + 2, 400, z1 - z0 + 2)
	b.Position = Vector3.new((x0 + x1) / 2, 200, (z0 + z1) / 2)
	b.Parent = ReplicatedStorage.YgnKit.KeepOut
	local f = Instance.new("Folder")
	f.Name = "MPJunctionIsland"
	local tp = RaycastParams.new()
	tp.FilterType = Enum.RaycastFilterType.Include
	tp.FilterDescendantsInstances = { workspace.Terrain }
	local function ground(v: Vector2): number
		local r = workspace:Raycast(Vector3.new(v.X, 400, v.Y), Vector3.new(0, -500, 0), tp)
		return if r then r.Position.Y else 20
	end
	local kit = ServerStorage:FindFirstChild("StreetPropKit")
	local toddy = kit and kit:FindFirstChild("ToddyPalm") :: Model?
	local fan = kit and kit:FindFirstChild("FanPalm") :: Model?
	-- two toddy palms side by side near the island's middle, the rain trees toward its far end
	local placed = 0
	for _, off in { -5, 5 } do
		local v = Vector2.new(cx, cz) + axis * off
		local src = toddy or fan
		if src then
			local p = src:Clone()
			if not toddy then
				p:ScaleTo(1.0) -- (the fan palm at full size: ~45 studs, a tall single trunk)
			end
			p:PivotTo(CFrame.new(v.X, ground(v) - 0.3, v.Y) * CFrame.Angles(0, off, 0))
			p.Parent = f
			placed += 1
		end
	end
	local green = ServerStorage:FindFirstChild("GreenEdgeKit")
	local tree = green and green:FindFirstChild("BANKTREE") :: Model?
	if tree then
		for _, off in { 22, 34 } do
			local v = Vector2.new(cx, cz) + axis * off
			local inside = false
			for _, p in best do
				if (p - v).Magnitude < STEP * 1.2 then
					inside = true
					break
				end
			end
			if inside then
				local t = tree:Clone()
				t:PivotTo(t:GetPivot() * CFrame.Angles(0, off, 0))
				-- (stand its box bottom on the ground: the kit tree's pivot is not at its foot)
				local bcf, bsz = t:GetBoundingBox()
				t:PivotTo(t:GetPivot() + (Vector3.new(v.X, ground(v), v.Y) - (bcf.Position - Vector3.new(0, bsz.Y / 2, 0))))
				t.Parent = f
				placed += 1
			end
		end
	end
	f.Parent = Y.Parks
	return string.format("island %d cells at %.0f, %.0f (%.0f x %.0f), %d plants", #best, cx, cz, x1 - x0, z1 - z0, placed)
end

return M
