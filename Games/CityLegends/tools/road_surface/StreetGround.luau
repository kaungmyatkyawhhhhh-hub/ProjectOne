--[[
	StreetGround (Studio, Edit; 24 Dec 2026, owner: "Fix what we need to fix too, like these for example"): the ground beside
	and under the 1:1 streets. Three faults, all terrain, all seen from the driver's seat:
	  1. leftover ridges: the land on both sides of a road was lowered to road level and a strip 20-50 studs wide between
	     them kept its old height (flat-topped grass blocks 5-10 studs high along the pavement).
	  2. the bed under a street reaching the surface: smooth terrain slopes from the lot (level with the pavement) down to
	     the carved bed, and comes up through the concrete along the kerb (dark slivers, star shapes).
	  3. asphalt-coloured terrain beside the pavement (dark blotches in the grass).
	Run on 24 Dec over the whole map: 467 ridges (25,206 columns, mean error 0.43 studs), then `bed` twice.

	local G = require(ServerStorage.ClaudeTools.StreetGround:Clone())
	G.bed(apply, x0, z0, x1, z1)   -- a task; G.state = "done ..." ; apply = false only counts. No box = whole map (about 5 min)

	How the ridges were found (in the session, not kept as code): 4-stud height grid round every hump, morphological opening
	(7 cells: only strips under ~56 studs wide count), column > 2.5 over the opening and > 2 over the nearest road top;
	lowered to max(opening, road top - 1) with ReadVoxels / WriteVoxels (occupancy = (height - 1.5 - voxel base) / 4 shows
	about at the height). Left alone: ridges with a tree or building on them, within 48 studs of water, Shwedagon's hill.
	Traps: rays right after WriteVoxels still see the old ground (wait 0.3 s); the land by (27820, 28850) is a thin skin,
	so a cut can open a hole: ray every cut column again and fill.
]]

local G = { state = "idle" }

function G.bed(apply, x0, z0, x1, z1)
	G.state = "running"
	task.spawn(function()
		local ok, err = pcall(function()
		local t0 = os.clock()
		local T = workspace.Terrain
		local Roads = workspace.Yangon1to1.Roads
		local tiles, n = {}, 0
		for _, d in Roads:GetDescendants() do
			if d:IsA("BasePart") then
				local a = d:GetAttribute("RoadBox")
				local p = d.Position
				if (a == "R" or a == "P") and (not x0 or (p.X > x0 and p.X < x1 and p.Z > z0 and p.Z < z1)) then
					local tx, tz = math.floor(p.X / 256), math.floor(p.Z / 256)
					tiles[tx * 4096 + tz] = { x = tx, z = tz }
				end
				n += 1
				if n % 20000 == 0 then task.wait() end
			end
		end
		local list = {} for _, t in tiles do table.insert(list, t) end
		local ov = OverlapParams.new() ov.FilterType = Enum.RaycastFilterType.Include ov.FilterDescendantsInstances = { Roads }
		local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.FilterDescendantsInstances = { T } rp.IgnoreWater = false
		local st = { inside = 0, strip = 0, paint = 0, cov = 0, w = 0 }
		local clock = os.clock()
		for ti, t in list do
			local top, kind = {}, {}
			for _, d in workspace:GetPartBoundsInBox(CFrame.new(t.x * 256 + 128, 100, t.z * 256 + 128), Vector3.new(272, 700, 272), ov) do
				local rb = d:GetAttribute("RoadBox")
				if rb == "R" or rb == "P" then
					local cf, s = d.CFrame, d.Size
					local ax = { { cf.RightVector, s.X / 2 }, { cf.UpVector, s.Y / 2 }, { cf.LookVector, s.Z / 2 } }
					table.sort(ax, function(a, b) return math.abs(a[1].Y) > math.abs(b[1].Y) end)
					local nrm, hh = ax[1][1], ax[1][2]
					if nrm.Y < 0 then nrm = -nrm end
					if nrm.Y > 0.7 then
						local a1, h1, a2, h2 = ax[2][1], ax[2][2], ax[3][1], ax[3][2]
						local c = cf.Position + nrm * hh
						local ex = math.abs(a1.X) * h1 + math.abs(a2.X) * h2 + 9
						local ez = math.abs(a1.Z) * h1 + math.abs(a2.Z) * h2 + 9
						local i0, i1 = math.max(0, math.floor((c.X - ex) / 4) - t.x * 64), math.min(63, math.floor((c.X + ex) / 4) - t.x * 64)
						local j0, j1 = math.max(0, math.floor((c.Z - ez) / 4) - t.z * 64), math.min(63, math.floor((c.Z + ez) / 4) - t.z * 64)
						local strip = rb == "R" and 12 or 1
						for i = i0, i1 do for j = j0, j1 do
							local dx, dz = (t.x * 64 + i) * 4 + 2 - c.X, (t.z * 64 + j) * 4 + 2 - c.Z
							local dy = -(nrm.X * dx + nrm.Z * dz) / nrm.Y
							local m = math.max(math.abs(dx * a1.X + dy * a1.Y + dz * a1.Z) - h1, math.abs(dx * a2.X + dy * a2.Y + dz * a2.Z) - h2)
							if m <= strip then
								local q = i * 64 + j + 1
								local y = c.Y + dy
								if m <= 0.5 then
									if kind[q] ~= 1 or y < top[q] then kind[q] = 1 top[q] = y end
								elseif kind[q] ~= 1 then
									local k = m <= 8 and 2 or 3
									if not kind[q] or k < kind[q] or (k == kind[q] and y < top[q]) then kind[q] = k top[q] = y end
								end
							end
						end end
					end
				end
			end
			local edits, y0, y1 = {}, 1e9, -1e9
			for q, tp in top do
				local i, j = (q - 1) // 64, (q - 1) % 64
				local r = workspace:Raycast(Vector3.new((t.x * 64 + i) * 4 + 2, tp + 60, (t.z * 64 + j) * 4 + 2), Vector3.new(0, -100, 0), rp)
				st.cov += 1
				if r and r.Material ~= Enum.Material.Water then
					local dy = r.Position.Y - tp
					local k = kind[q]
					local e
					if dy <= 8 then
						if k == 1 and dy > -0.35 then st.inside += 1 e = { i, j, tp - 4.5, false }
						elseif k == 2 and dy > 0.45 and dy < 3 then st.strip += 1 e = { i, j, tp - 2.2, true }
						elseif k ~= 1 and r.Material == Enum.Material.Asphalt and dy > -3 then st.paint += 1 e = { i, j, nil, true } end
					end
					if e then
						table.insert(edits, e)
						y0 = math.min(y0, r.Position.Y, tp) y1 = math.max(y1, r.Position.Y, tp)
					end
				end
			end
			if apply and #edits > 0 then
				local a = Vector3.new(t.x * 256, math.floor((y0 - 14) / 4) * 4, t.z * 256)
				local b = Vector3.new(t.x * 256 + 256, math.ceil((y1 + 8) / 4) * 4, t.z * 256 + 256)
				local reg = Region3.new(a, b)
				local m, o = T:ReadVoxels(reg, 4)
				local ny = m.Size.Y
				local Air, Grass, Asph = Enum.Material.Air, Enum.Material.Grass, Enum.Material.Asphalt
				for _, e in edits do
					local mi, oi = m[e[1] + 1], o[e[1] + 1]
					local j = e[2] + 1
					for y = 1, ny do
						if e[3] then
							local f = math.clamp((e[3] - (a.Y + (y - 1) * 4)) / 4, 0, 1)
							if f < 0.02 then
								if mi[y][j] ~= Enum.Material.Water then oi[y][j] = 0 mi[y][j] = Air end
							elseif oi[y][j] > f then oi[y][j] = f end
						end
						if e[4] and mi[y][j] == Asph then mi[y][j] = Grass end
					end
				end
				T:WriteVoxels(reg, 4, m, o)
				st.w += 1
			end
			if os.clock() - clock > 0.04 then task.wait() clock = os.clock() G.state = string.format("running %d/%d t%.0f inside %d strip %d paint %d", ti, #list, os.clock() - t0, st.inside, st.strip, st.paint) end
		end
		G.state = string.format("done %s tiles %d (written %d), columns %d, up through the street %d, up through the pavement %d, asphalt paint on grass %d, t%.0f", apply and "APPLIED" or "checked", #list, st.w, st.cov, st.inside, st.strip, st.paint, os.clock() - t0)
		end)
		if not ok then G.state = "ERR " .. tostring(err) end
	end)
end

return G
