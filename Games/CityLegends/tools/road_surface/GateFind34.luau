--!nocheck
--[[ Gaps you can drive through, beside the lanes round the places we built (Studio, Edit; 1 Jan 2027). For shared/GateMouths "Ours".
G = loadstring(text)()  G.go()  G.say() until fin.  G.list() -> "x,z x,z ...": a point in the lane in front of the middle of each gap.
A gap: from the outermost lane, 46 studs to the right, nothing in the way at bumper height, ground you drive on, 12 to 64 studs wide. ]]
local G = { fin = false, felt = 0, gates = {}, err = nil }
local GOOD = { Asphalt = true, Concrete = true, Pavement = true, Cobblestone = true, Limestone = true, SmoothPlastic = true, Plastic = true, Slate = true, Granite = true, Brick = true }
local function open(p, out)
	local rp = RaycastParams.new()
	rp.RespectCanCollide = true
	local from = nil
	local last = p.Y
	for d = 0, 46, 5 do -- the ground
		local q = p + out * d
		local r = workspace:Raycast(Vector3.new(q.X, last + 9, q.Z), Vector3.new(0, -14, 0), rp)
		if not r or math.abs(r.Position.Y - last) > 2.2 or not GOOD[r.Material.Name] then return false end
		local k = r.Instance:GetAttribute("RoadBox")
		if d > 30 and (k == "R" or k == "P" or k == "M" or k == "W") then return false end -- (a side street, or along the pavement)
		if from then -- bumper height
			local a, b = from + Vector3.yAxis * 2.4, r.Position + Vector3.yAxis * 2.4
			if workspace:Raycast(a, b - a, rp) then return false end
		end
		from, last = r.Position, r.Position.Y
	end
	return true
end
function G.go()
	task.spawn(function()
		local ok, e = pcall(function()
			local boxes = {}
			for _, m in workspace.Yangon1to1.Landmarks:GetChildren() do
				if m:IsA("Model") or m:IsA("Folder") then
					local lo, hi = Vector3.one * 1e9, Vector3.one * -1e9
					for _, d in m:GetDescendants() do
						if d:IsA("BasePart") then lo, hi = lo:Min(d.Position), hi:Max(d.Position) end
					end
					if hi.X > lo.X and (hi - lo).Magnitude < 1500 then table.insert(boxes, { lo - Vector3.one * 70, hi + Vector3.one * 70, m.Name }) end
				end
			end
			G.boxes = #boxes
			local copy = game.ReplicatedStorage.Shared:Clone()
			copy.Name, copy.Parent = "_LaneShut", game.ReplicatedStorage
			local g = require(copy.RivieraTraffic).build()
			copy:Destroy()
			local lanes, mids = {}, {}
			for _, row in g.rows do for _, s in row do
				if s.kind == "lane" and not s.rivHighway and s.length > 1 then
					local m = (s.p0 + s.p2) / 2
					for _, b in boxes do
						if m.X > b[1].X and m.X < b[2].X and m.Z > b[1].Z and m.Z < b[2].Z then
							table.insert(lanes, { s, b[3] })
							local k = (m.X // 32) * 4096 + m.Z // 32
							mids[k] = mids[k] or {}
							table.insert(mids[k], m)
							break
						end
					end
				end
			end end
			G.lanes = #lanes
			local clock = os.clock()
			local hits = {}
			for _, l in lanes do
				local s = l[1]
				local way = ((s.p2 - s.p0) * Vector3.new(1, 0, 1)).Unit
				local out = Vector3.new(-way.Z, 0, way.X) -- to the right of the way it drives
				local side = (s.p0 + s.p2) / 2 + out * 11
				local outer = true
				for i = -1, 1 do for j = -1, 1 do for _, m in mids[(side.X // 32 + i) * 4096 + side.Z // 32 + j] or {} do
					local v = m - side
					if math.abs(v:Dot(out)) < 5 and math.abs(v:Dot(way)) < 16 and math.abs(v.Y) < 6 then outer = false end
				end end end
				if outer then
					for d = 2, s.length, 4 do
						G.felt += 1
						local p = s.p0:Lerp(s.p2, d / s.length)
						if open(p, out) then table.insert(hits, { p, way, l[2] }) end
					end
				end
				if os.clock() - clock > 0.03 then task.wait() clock = os.clock() end
			end
			G.hits = #hits
			local used = {}
			for i, h in hits do if not used[i] then -- neighbours 4 to 9 studs along the same way belong together
				used[i] = true
				local group, n = { h }, 1
				while n <= #group do
					local a = group[n]
					for j, k in hits do if not used[j] and (k[1] - a[1]).Magnitude < 9 and k[2]:Dot(a[2]) > 0.7 then used[j] = true table.insert(group, k) end end
					n += 1
				end
				local lo, hi = 1e9, -1e9
				for _, k in group do local v = (k[1] - h[1]):Dot(h[2]) lo, hi = math.min(lo, v), math.max(hi, v) end
				table.insert(G.gates, { h[1] + h[2] * (lo + hi) / 2, hi - lo + 4, h[3], h[2] })
			end end
		end)
		G.fin, G.err = true, if ok then nil else e
	end)
end
function G.say()
	local o = { string.format("fin %s %s boxes %s lanes %s felt %d hits %s", tostring(G.fin), tostring(G.err), tostring(G.boxes), tostring(G.lanes), G.felt, tostring(G.hits)) }
	for _, g in G.gates do table.insert(o, string.format("%s %.0f,%.0f,%.0f wide %.0f", g[3], g[1].X, g[1].Y, g[1].Z, g[2])) end
	return table.concat(o, "\n")
end
function G.list()
	local o = {}
	for _, g in G.gates do if g[2] >= 12 then
		for i = 1, if g[2] > 64 then 0 else 1 do table.insert(o, string.format("%d,%d", g[1].X, g[1].Z)) end
	end end
	return table.concat(o, " ")
end
return G
