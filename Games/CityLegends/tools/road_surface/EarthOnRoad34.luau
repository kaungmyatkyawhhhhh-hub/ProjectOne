--!nocheck
--[[
	EarthOnRoad34 (Studio, Edit; 1 Jan 2027). Owner, with a picture of a brown lump over the kerb: "there is some random things on the road".
	It was leftover earth (terrain) standing above the road where hills were cut away. This finds all of it and takes it out.

	    local E = loadstring(_G.Pack.EarthOnRoad34)()
	    E.scan()          -> every road and pavement box, a ray every 6 studs, from 16 studs above it. Runs by itself; E.say()
	    E.cut()           -> air from just over the surface up to 17 studs, at each place found; then looks again there, every 2.5 studs,
	                         up to 6 rounds. E.say(): left must be 0
	    E.undo()          -> the earth as it was (this Studio session only)
]]
local E = { hits = {}, boxes = 0, rays = 0, done = false, left = -1, cuts = 0, before = {} }
local T = workspace.Terrain
local prm = RaycastParams.new()
prm.FilterType, prm.FilterDescendantsInstances, prm.IgnoreWater = Enum.RaycastFilterType.Include, { T }, true
local KINDS = { R = true, P = true }

local function over(p)
	local h = workspace:Raycast(p + Vector3.new(0, 16, 0), Vector3.new(0, -15, 0), prm)
	return h and h.Position.Y - p.Y
end

function E.scan()
	E.hits, E.boxes, E.rays, E.done = {}, 0, 0, false
	task.spawn(function()
		local t = os.clock()
		for _, d in workspace:GetDescendants() do
			if d:IsA("BasePart") and KINDS[d:GetAttribute("RoadBox")] then
				E.boxes += 1
				local s = d.Size
				local nx, nz = math.max(1, math.ceil(s.X / 6)), math.max(1, math.ceil(s.Z / 6))
				for a = 1, nx do
					for b = 1, nz do
						local p = d.CFrame * Vector3.new((a - 0.5) / nx * s.X - s.X / 2, s.Y / 2, (b - 0.5) / nz * s.Z - s.Z / 2)
						E.rays += 1
						local up = over(p)
						if up then
							table.insert(E.hits, { p, up, d })
						end
					end
				end
				if os.clock() - t > 0.05 then
					task.wait()
					t = os.clock()
				end
			end
		end
		E.done = true
	end)
end

function E.cut()
	E.left = -1
	task.spawn(function()
		local list, box = E.hits, OverlapParams.new()
		for round = 1, 6 do
			local seen, near = {}, {}
			for _, h in list do
				local p = h[1]
				local lo = Vector3.new((p.X - 8) // 4, (p.Y - 4) // 4, (p.Z - 8) // 4)
				table.insert(E.before, { lo, T:CopyRegion(Region3int16.new(Vector3int16.new(lo.X, lo.Y, lo.Z), Vector3int16.new(lo.X + 5, lo.Y + 7, lo.Z + 5))) })
				T:FillBlock(CFrame.new(p + Vector3.new(0, 8.9, 0)), Vector3.new(8, 17, 8), Enum.Material.Air)
				E.cuts += 1
				-- the road round it once more, finer
				for _, d in workspace:GetPartBoundsInBox(CFrame.new(p), Vector3.new(30, 12, 30), box) do
					if KINDS[d:GetAttribute("RoadBox")] and not seen[d] then
						seen[d] = true
						table.insert(near, { d, p })
					end
				end
				if E.cuts % 20 == 0 then
					task.wait()
				end
			end
			task.wait()
			list = {}
			local t = os.clock()
			for _, q in near do
				local d = q[1]
				local s = d.Size
				local nx, nz = math.max(1, math.ceil(s.X / 2.5)), math.max(1, math.ceil(s.Z / 2.5))
				for a = 1, nx do
					for b = 1, nz do
						local p = d.CFrame * Vector3.new((a - 0.5) / nx * s.X - s.X / 2, s.Y / 2, (b - 0.5) / nz * s.Z - s.Z / 2)
						local up = over(p)
						if up then
							table.insert(list, { p, up, d })
						end
					end
				end
				if os.clock() - t > 0.05 then
					task.wait()
					t = os.clock()
				end
			end
			E.left = #list
			if #list == 0 then
				break
			end
		end
		E.hits, E.done = list, true
	end)
end

function E.undo()
	for i = #E.before, 1, -1 do
		local b = E.before[i]
		T:PasteRegion(b[2], Vector3int16.new(b[1].X, b[1].Y, b[1].Z), true)
	end
	E.before = {}
end

function E.say()
	return string.format("done %s, boxes %d, rays %d, found %d, cuts %d, left %d", tostring(E.done), E.boxes, E.rays, #E.hits, E.cuts, E.left)
end

return E
