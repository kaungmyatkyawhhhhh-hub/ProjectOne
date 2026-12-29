--[[ Invisible walls off the roads (29 Dec 2026, owner: "the invisible thing between sule pagoda and the yangon city hall, u cant even
	drive on the roundabout"). Buildings have big see-through blocks to stop cars; some reach over the road.
	Studio, Edit:  local C = <this text>()   task.spawn(C.find)  C.state   C.report()   task.spawn(C.cut)   C.undo()
	find: every see-through solid part whose body stands over a road box (R W D) higher than a kerb.
	cut:  a block becomes smaller blocks in its own frame, without the 4-stud squares that touch the road. The old one is kept in
	      C.old (this Studio session only). Slopes (wedges, tilted blocks) are only reported. ]]
local C = { state = "new", hits = {}, odd = {}, old = {}, new = {} }
local ROAD = { R = true, W = true, D = true }
local CELL = 4
local roads = workspace.Yangon1to1.Roads
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Include
op.MaxParts = 4000
do
	local l = {}
	for _, f in roads:GetChildren() do if f.Name:match("^Collide") then table.insert(l, f) end end
	op.FilterDescendantsInstances = l
end
local last = os.clock()
local function rest() if os.clock() - last > 0.05 then task.wait() last = os.clock() end end

-- the road under / in this box: true when the box stops a car there (from 0.4 over the road up to 7 over it)
local function blocks(cf, size)
	local top, foot = cf.Position.Y + size.Y / 2, cf.Position.Y - size.Y / 2
	for _, r in workspace:GetPartBoundsInBox(cf * CFrame.new(0, -4, 0), size + Vector3.new(0, 8, 0), op) do
		if ROAD[r:GetAttribute("RoadBox") or ""] then
			-- the road's height at the middle of the box (roads are tilted boxes)
			local up = r.CFrame.UpVector
			local d = cf.Position - r.CFrame.Position
			local y = if up.Y > 0.5 then r.CFrame.Position.Y - (up.X * d.X + up.Z * d.Z) / up.Y + r.Size.Y / 2 / up.Y else r.Position.Y
			if size.X > 30 or size.Z > 30 then y = r.Position.Y + r.Size.Y / 2 end
			if top > y + 0.4 and foot < y + 7 then return true end
		end
	end
	return false
end
C.blocks = blocks

local function sort(p)
	if not (p:IsA("Part") and p.Shape == Enum.PartType.Block) then return "shape " .. p.ClassName end
	return p.CFrame.UpVector.Y > 0.999 and "block" or "tilted"
end

function C.find()
	C.hits, C.odd, C.seen = {}, {}, 0
	for _, top in workspace:GetChildren() do
		if not top:IsA("Terrain") and not top:IsA("Camera") and top.Name ~= "_IvLook" then
			for _, d in top:GetDescendants() do
				rest()
				if d:IsA("BasePart") and d.CanCollide and d.Transparency >= 0.95 and not d:IsDescendantOf(roads) then
					C.seen += 1
					if blocks(d.CFrame, d.Size) then table.insert(sort(d) == "block" and C.hits or C.odd, d) end
				end
			end
		end
		C.state = "find " .. top.Name .. " " .. C.seen
	end
	C.state = "found"
end

-- squares of one block that are free of road, joined to rectangles
local function plan(p)
	local nx, nz = math.max(1, math.ceil(p.Size.X / CELL)), math.max(1, math.ceil(p.Size.Z / CELL))
	local sx, sz = p.Size.X / nx, p.Size.Z / nz
	local free, cut = {}, 0
	for i = 1, nx do
		free[i] = {}
		for j = 1, nz do
			rest()
			local cf = p.CFrame * CFrame.new(-p.Size.X / 2 + (i - 0.5) * sx, 0, -p.Size.Z / 2 + (j - 0.5) * sz)
			free[i][j] = not blocks(cf, Vector3.new(sx + 0.6, p.Size.Y, sz + 0.6))
			if not free[i][j] then cut += 1 end
		end
	end
	local out = {}
	for i = 1, nx do
		for j = 1, nz do
			if free[i][j] then
				local w = 1
				while j + w <= nz and free[i][j + w] do w += 1 end
				local h, ok = 1, true
				while ok and i + h <= nx do
					for k = j, j + w - 1 do if not free[i + h][k] then ok = false break end end
					if ok then h += 1 end
				end
				for a = i, i + h - 1 do for k = j, j + w - 1 do free[a][k] = false end end
				table.insert(out, { p.CFrame * CFrame.new(-p.Size.X / 2 + (i - 1 + h / 2) * sx, 0, -p.Size.Z / 2 + (j - 1 + w / 2) * sz), Vector3.new(h * sx, p.Size.Y, w * sz) })
			end
		end
	end
	return out, cut, nx * nz
end

function C.cut()
	C.log = {}
	for n, p in C.hits do
		if p.Parent and not C.old[p] then
			local boxes, cut, all = plan(p)
			if cut > 0 then
				for _, b in boxes do
					local q = p:Clone()
					q.CFrame, q.Size = b[1], b[2]
					q:SetAttribute("Cut29", true)
					q.Parent = p.Parent
					table.insert(C.new, q)
				end
				table.insert(C.log, string.format("%s %s: %d of %d squares off, %d blocks", p.Parent:GetFullName():gsub("Workspace%.Yangon1to1%.", ""), p.Name, cut, all, #boxes))
				C.old[p] = p.Parent
				p.Parent = nil
			end
		end
		C.state = "cut " .. n .. "/" .. #C.hits
	end
	C.state = "cut done, new blocks " .. #C.new
end

function C.undo()
	for _, q in C.new do q:Destroy() end
	for p, was in C.old do p.Parent = was end
	C.new, C.old = {}, {}
end

function C.report()
	local k = {}
	for _, l in { C.hits, C.odd } do
		for _, p in l do
			local key = (l == C.odd and "ODD " .. sort(p) .. " " or "") .. p.Parent:GetFullName():gsub("Workspace%.", "") .. "/" .. p.Name
			k[key] = k[key] or { 0, p }
			k[key][1] += 1
		end
	end
	local o = {}
	for n, v in k do table.insert(o, string.format("%s x%d %.0fx%.0fx%.0f at %d,%d,%d", n, v[1], v[2].Size.X, v[2].Size.Y, v[2].Size.Z, v[2].Position.X, v[2].Position.Y, v[2].Position.Z)) end
	table.sort(o)
	return C.state .. " seen " .. tostring(C.seen) .. " hits " .. #C.hits .. " odd " .. #C.odd .. "\n" .. table.concat(o, "\n")
end
return C
