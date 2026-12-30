--[[ Invisible walls (Studio, Edit; 31 Dec 2026). Owner: "there is still the annoying invisible things".
	W = loadstring(this text)()   W.go()   wait for W.fin (about 3 minutes)   W.say()
Every invisible wall box (RoadBox W) must have a drawn wall (road meshes RMeshB, RMeshBG, RMeshBR) at 4 or more of its 9 points.
W.block = boxes without a wall that stand up out of a carriageway: a car hits them. Must be 0. First run: 869 without a wall, 106 in the road
(87 of them 1.5 x 2.6 x 4 in the middle of ten junctions at the foot of a flyover). The other 763 are beams under a flyover and the Dala bridge's own walls. ]]
local W = { fin = true, bad = {}, block = {}, where = "" }
local AS = game:GetService("AssetService")
local V = Vector3.new
function W.go()
	W.fin, W.bad, W.block = false, {}, {}
	task.spawn(function()
		local ok, e = pcall(function()
			local R = workspace.Yangon1to1.Roads
			local at, all, road = {}, {}, {}
			for _, c in R:GetChildren() do
				if c.Name:match("^Collide") then
					for n, p in c:GetChildren() do
						local kind = p:GetAttribute("RoadBox")
						if kind == "W" then
							local w = { p = p, hit = {} }
							table.insert(all, w)
							for i = 1, 9 do
								local q = p.CFrame:PointToWorldSpace(V(0, 0, p.Size.Z * ((i - 1) / 8 - 0.5)))
								for dx = -1, 1 do
									for dz = -1, 1 do
										local k = (q.X // 2 + dx) * 100000 + q.Z // 2 + dz
										at[k] = at[k] or {}
										table.insert(at[k], { w, i, q.Y })
									end
								end
							end
						elseif kind == "R" or kind == "D" then
							table.insert(road, p)
						end
						if n % 2000 == 0 then task.wait() end
					end
				end
			end
			for i, cell in R.Meshes:GetChildren() do
				W.where = "cell " .. i
				for _, d in cell:GetChildren() do
					if d.Name ~= "RMeshB" and d.Name ~= "RMeshBG" and d.Name ~= "RMeshBR" then continue end
					local em = AS:CreateEditableMeshAsync(d.MeshContent)
					local s, P = d.Size / d.MeshSize, {}
					for _, v in em:GetVertices() do P[v] = d.CFrame:PointToWorldSpace(em:GetPosition(v) * s) end
					for _, f in em:GetFaces() do
						local v = em:GetFaceVertices(f)
						for j = 1, 3 do
							local a, b = P[v[j]], P[v[j % 3 + 1]]
							local m = math.max(math.ceil(math.min((b - a).Magnitude, 400) / 1.5), 1)
							for t = 0, m do
								local q = a:Lerp(b, t / m)
								for _, h in at[q.X // 2 * 100000 + q.Z // 2] or {} do
									if math.abs(q.Y - h[3]) < 4 then h[1].hit[h[2]] = true end
								end
							end
						end
					end
					em:Destroy()
					task.wait()
				end
			end
			local rp = RaycastParams.new()
			rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, road
			for _, w in all do
				local n = 0
				for i = 1, 9 do n += if w.hit[i] then 1 else 0 end
				if n > 3 then continue end
				local p = w.p
				table.insert(W.bad, p)
				local top, bottom, up = p.Position.Y + p.Size.Y / 2, p.Position.Y - p.Size.Y / 2, 0
				for _, z in { -0.4, 0, 0.4 } do
					for _, x in { -0.4, 0, 0.4 } do
						local q = p.CFrame:PointToWorldSpace(V(p.Size.X * x, 0, p.Size.Z * z))
						local r = workspace:Raycast(V(q.X, top + 0.05, q.Z), V(0, -25, 0), rp)
						if r and top - r.Position.Y > 0.6 and bottom < r.Position.Y + 4 then up += 1 end
					end
				end
				if up >= 3 then table.insert(W.block, p) end
			end
		end)
		W.where, W.fin = if ok then "" else tostring(e), true
	end)
end
function W.say(): string
	local o = {}
	for i, p in W.block do
		if i <= 40 then table.insert(o, string.format("(%.0f, %.0f, %.0f)", p.Position.X, p.Position.Y, p.Position.Z)) end
	end
	return string.format("fin %s %s, without a drawn wall %d, of these in a road %d (must be 0) %s", tostring(W.fin), W.where, #W.bad, #W.block, table.concat(o, " "))
end
return W
