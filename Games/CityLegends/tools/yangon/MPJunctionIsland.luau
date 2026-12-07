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
-- (7 Dec: the largest patch was the Maw Ya Waddi St median, not the island. The island is the triangle in front of
-- Myanmar Plaza's north-west corner, seen in Studio at 34703, 27050: the patch that holds SEED wins.)
local SEED = Vector2.new(34703, 27050)
local SEARCH = 110
-- (the island is a raised concrete slab in the road mesh, top ~47.35 here (road 46.75): the lawn sits on it)
local ISLAND_TOP = 47.5 -- (0.15 over the slab: no flicker)
local STEP = 1.5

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
	-- the island: a flood fill from SEED over every point that is not carriageway (no box, or a pavement box: the
	-- island's own slab may carry one), on a fine grid so its outline follows the real kerb. Roads close it in.
	local function open(x: number, z: number): boolean
		local b = boxAt(x, z)
		return b == nil or b == "P"
	end
	local best: { Vector2 } = {}
	local seeded = open(SEED.X, SEED.Y)
	if not seeded then
		return "SEED is on a road"
	end
	local seen: { [string]: boolean } = { ["0,0"] = true }
	local stack = { { 0, 0 } }
	while #stack > 0 do
		local c = table.remove(stack) :: { number }
		table.insert(best, SEED + Vector2.new(c[1] * STEP, c[2] * STEP))
		if #best > 4000 then
			return "island leaks (over 4000 cells): not closed in by roads"
		end
		for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local i, j = c[1] + d[1], c[2] + d[2]
			local k = i .. "," .. j
			if not seen[k] then
				seen[k] = true
				local w = SEED + Vector2.new(i * STEP, j * STEP)
				if (w - SEED).Magnitude < SEARCH and open(w.X, w.Y) then
					table.insert(stack, { i, j })
				end
			end
		end
		if #best % 200 == 0 then
			task.wait()
		end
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
	-- the photo's island is a mown lawn: paved terrain inside it becomes grass
	for _, v in best do
		local r = Region3.new(Vector3.new(v.X - STEP / 2, 0, v.Y - STEP / 2), Vector3.new(v.X + STEP / 2, 120, v.Y + STEP / 2))
		workspace.Terrain:ReplaceMaterial(r:ExpandToGrid(4), 4, Enum.Material.Pavement, Enum.Material.Grass)
		if math.random() < 0.01 then
			task.wait()
		end
	end
	local f = Instance.new("Folder")
	f.Name = "MPJunctionIsland"
	local tp = RaycastParams.new()
	tp.FilterType = Enum.RaycastFilterType.Include
	tp.FilterDescendantsInstances = { workspace.Terrain }
	local function ground(v: Vector2): number
		local r = workspace:Raycast(Vector3.new(v.X, 400, v.Y), Vector3.new(0, -500, 0), tp)
		return math.max(if r then r.Position.Y else 20, ISLAND_TOP)
	end
	-- the lawn: one grass strip per row of interior cells (all four neighbours on the island), so a concrete rim stays
	local cellOf: { [string]: boolean } = {}
	for _, v in best do
		cellOf[math.round(v.X * 2) .. "," .. math.round(v.Y * 2)] = true
	end
	local function has(x: number, z: number): boolean
		return cellOf[math.round(x * 2) .. "," .. math.round(z * 2)] == true
	end
	local lawn = Instance.new("Model")
	lawn.Name = "Lawn"
	local rows: { [number]: { number } } = {}
	for _, v in best do
		local inner = true
		for k = 1, 2 do
			if not (has(v.X + STEP * k, v.Y) and has(v.X - STEP * k, v.Y) and has(v.X, v.Y + STEP * k) and has(v.X, v.Y - STEP * k)) then
				inner = false
			end
		end
		if inner then
			local r = rows[math.round(v.Y * 2)] or {}
			table.insert(r, v.X)
			rows[math.round(v.Y * 2)] = r
		end
	end
	for z2, xs in rows do
		local z = z2 / 2
		table.sort(xs)
		local a = 1
		for i = 1, #xs do
			if i == #xs or xs[i + 1] - xs[i] > STEP * 1.5 then
				local g = Instance.new("Part")
				g.Name = "Grass"
				g.Anchored = true
				g.CanCollide = true
				g.Material = Enum.Material.Grass
				g.Color = Color3.fromRGB(96, 128, 58)
				g.TopSurface, g.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
				g.Size = Vector3.new(xs[i] - xs[a] + STEP, 0.6, STEP)
				g.CFrame = CFrame.new((xs[a] + xs[i]) / 2, ISLAND_TOP - 0.3, z)
				g.Parent = lawn
				a = i + 1
			end
		end
	end
	lawn.Parent = f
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
	return string.format((if seeded then "" else "NO SEED ") .. "island %d cells at %.0f, %.0f (%.0f x %.0f), %d plants", #best, cx, cz, x1 - x0, z1 - z0, placed)
end

return M
