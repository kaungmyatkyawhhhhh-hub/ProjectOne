--[[ Trees through a road or on it (26 Dec 2026, owner: "in some overhead roads, there is trees or pavements poking out"). Studio, Edit.
	local G = <this text>()
	G.find()    every near tree (YgnKit.Data_*, records P and Q of ot1 / op1 / op2) and every far one (Yangon1to1.Green.Far): does its
	            trunk or crown meet a driving box, or do its roots stand on one? 330,809 trees in ~10 s
	G.cut()     takes them out of the data and the map (near and far, or the tree pops in and out). G.undo = { [StringValue] = old text }
Also G.things(): any other part with a road through it (parts more than 1 stud over and 1.5 under a road). ]]
local RS = game:GetService("ReplicatedStorage")
local Y = workspace.Yangon1to1
local KD = require(RS.Shared.YangonKitData:Clone())
local num = KD.num
local LEN = { [80] = 21, [81] = 27, [66] = 25, [76] = 31, [75] = 25, [84] = 22 }
local SHAPE = { ot1 = { 34, 24, 0.3 }, op1 = { 36, 10, 0.75 }, op2 = { 48, 11, 0.78 } } -- height, crown radius, crown starts at
local G = { near = {}, far = {}, undo = {} }
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = { Y.Roads.Collide }
local last = os.clock()
local function rest() if os.clock() - last > 0.1 then task.wait() last = os.clock() end end
local function kind(h) return h and h.Instance:GetAttribute("RoadBox") end
local function through(b, top, R, from)
	for ring = 0, 2 do
		local r = R * ({ 0, 0.45, 0.8 })[ring + 1]
		local f = ring == 0 and 1 or top * (from - 0.05)
		for a = 1, ring == 0 and 1 or 6 do
			local h = workspace:Raycast(b + Vector3.new(math.cos(a * math.pi / 3) * r, f, math.sin(a * math.pi / 3) * r), Vector3.new(0, top * (ring == 2 and 0.85 or 0.97) - f, 0), rp)
			if h and kind(h) ~= "W" then return true end
		end
	end
	return false
end
local function on(b)
	for _, o in { Vector3.zero, Vector3.new(1.5, 0, 0), Vector3.new(-1.5, 0, 0), Vector3.new(0, 0, 1.5), Vector3.new(0, 0, -1.5) } do
		local k = kind(workspace:Raycast(b + o + Vector3.new(0, 4, 0), Vector3.new(0, -8, 0), rp))
		if k ~= "R" and k ~= "D" then return false end
	end
	return true
end
function G.find()
	G.near, G.far = {}, {}
	local all, bad = 0, 0
	for _, f in RS.YgnKit:GetChildren() do
		local meta = f.Name:match("^Data_") and not f.Name:match("^Data_P%d+$") and KD.meta(f)
		for _, v in meta and f:GetChildren() or {} do
			local i, j = v.Name:match("^(%-?%d+)_(%-?%d+)$")
			if i and v:IsA("StringValue") then
				local s, p, cut = v.Value, 1, {}
				while p <= #s do
					local t = string.byte(s, p)
					local pid = (t == 80 or t == 81) and tostring(meta.pids[num(s, p + 1, 2) + 1])
					local c = pid and SHAPE[pid]
					if c then
						all += 1
						local b = Vector3.new(num(s, p + 3, 4) / 500 - 16384 + tonumber(i) * meta.tile, num(s, p + 7, 3) / 200 - 200, num(s, p + 10, 4) / 500 - 16384 + tonumber(j) * meta.tile)
						local sy = t == 81 and num(s, p + 21, 3) / 5000 + 0.05 or 1
						if through(b, c[1] * sy, c[2] * (num(s, p + 17, 3) / 50000 + 0.1), c[3]) or on(b) then table.insert(cut, { p, LEN[t] }) bad += 1 end
						rest()
					end
					p += LEN[t]
				end
				if #cut > 0 then table.insert(G.near, { v, cut }) end
			end
		end
	end
	for _, q in Y.Green.Far:GetDescendants() do
		if q:IsA("MeshPart") then
			local b = q.Position - Vector3.new(0, q.Size.Y / 2, 0)
			if through(b, q.Size.Y, math.min(q.Size.X, q.Size.Z) / 2, 0.3) or on(b) then table.insert(G.far, q) end
			rest()
		end
	end
	return string.format("%d near trees, %d in or on a road; far ones %d", all, bad, #G.far)
end
function G.cut()
	for _, w in G.near do
		local v, s = w[1], w[1].Value
		G.undo[v] = G.undo[v] or s
		local keep, at = {}, 1
		for _, c in w[2] do table.insert(keep, string.sub(s, at, c[1] - 1)) at = c[1] + c[2] end
		table.insert(keep, string.sub(s, at))
		local n, p = table.concat(keep), 1
		while p <= #n do p += LEN[string.byte(n, p)] or 1e9 end
		assert(p == #n + 1, v:GetFullName())
		v.Value = n
	end
	for _, q in G.far do q:Destroy() end
end
function G.things()
	local l = {}
	for _, top in Y:GetChildren() do
		for _, q in top.Name ~= "Roads" and top:GetDescendants() or {} do
			if q:IsA("BasePart") and q.Transparency < 0.95 then
				local cf, s, c = q.CFrame, q.Size, q.Position
				local e = (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2
				local h = workspace:Raycast(c + Vector3.new(0, e + 0.5, 0), Vector3.new(0, -2 * e - 1, 0), rp)
				local k = kind(h)
				if (k == "R" or k == "D") and c.Y + e - h.Position.Y > 1 and h.Position.Y - c.Y + e > 1.5 then table.insert(l, q) end
				rest()
			end
		end
	end
	return l
end
return G
