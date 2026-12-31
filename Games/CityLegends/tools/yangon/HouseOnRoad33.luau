--[[ Houses that stand in a carriageway (1 Jan 2027: an apartment block stood in the exit lane of a main junction). Studio, Edit.
	local H = loadstring(text)()   H.find() looks only   H.go() cuts   H.say() = where it is   H.undo() (this session only)
The solid box of a house (Buildings.Cell_*.KW*) is felt with 9 x 9 rays. Road under one end: the box gets shorter there (GAP studs from the last
road spot). Road under most of it, or a pitched roof on it: the piece goes, roof too. A KeepOut box over what went hides the kit's windows there.
Run after new roads; then NightCut33. ]]
local V, N, GAP = Vector3.new, 4, 4
local Y = workspace.Yangon1to1
local K = game:GetService("ReplicatedStorage").YgnKit.KeepOut
local H, st, list, back = {}, { fin = true, n = 0, err = "" }, {}, {}
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = { Y.Roads.Collide }
local last = os.clock()
local function rest()
	if os.clock() - last > 0.03 then task.wait() last = os.clock() end
end
local function feel(d: BasePart)
	local s, cf, yb, hits = d.Size, d.CFrame, d.Position.Y - d.Size.Y / 2, {}
	for i = -N, N do
		for k = -N, N do
			local p = cf:PointToWorldSpace(V(i / N * s.X * 0.49, 0, k / N * s.Z * 0.49))
			local h = workspace:Raycast(V(p.X, yb + 4, p.Z), V(0, -7, 0), rp)
			if h and h.Instance:GetAttribute("RoadBox") == "R" then table.insert(hits, { p, i / N * s.X * 0.49, k / N * s.Z * 0.49 }) end
		end
	end
	return hits
end
local function roof(d: BasePart): { BasePart }
	local o = {}
	for _, r in d.Parent:GetChildren() do
		if r:IsA("BasePart") and r.Name:sub(1, 2) == "KR" and math.abs(r.Position.Y - d.Position.Y) < d.Size.Y / 2 + r.Size.Y / 2 + 2 then
			local l = r.CFrame:PointToObjectSpace(d.Position)
			if math.abs(l.X) < r.Size.X / 2 and math.abs(l.Z) < r.Size.Z / 2 then table.insert(o, r) end
		end
	end
	return o
end
function H.find()
	list, st = {}, { fin = false, n = 0, err = "", cut = 0, gone = 0, small = 0 }
	task.spawn(function()
		local ok, e = pcall(function()
			for _, d in Y.Buildings:GetDescendants() do
				if d:IsA("BasePart") and d.Name:sub(1, 2) == "KW" and d.CanCollide and math.abs(d.CFrame.UpVector.Y) > 0.99 then
					st.n += 1
					local hits = feel(d)
					if #hits > 0 then
						local s, best = d.Size, nil
						for _, q in { { 2, 1, s.X }, { 2, -1, s.X }, { 3, 1, s.Z }, { 3, -1, s.Z } } do
							local inner = 1e9
							for _, h in hits do inner = math.min(inner, h[q[1]] * q[2]) end
							local off = math.min(q[3] / 2 - inner + GAP, q[3]) -- cut from that end
							if not best or off / q[3] < best.off / best.len then best = { axis = q[1], side = q[2], off = off, len = q[3] } end
						end
						local up = roof(d)
						local whole = best.len - best.off < 10 or best.off / best.len > 0.6 or #up > 0
						if best.off - GAP < 3 then st.small += 1 -- less than 3 studs over the edge: stays
						elseif whole and #hits < 8 and best.off / best.len < 0.35 and #up > 0 then st.small += 1 -- a corner of a small roofed house: stays
						else
							if whole then st.gone += 1 else st.cut += 1 end
							table.insert(list, { d = d, best = best, up = up, whole = whole, hits = #hits })
						end
					end
					rest()
				end
			end
		end)
		st.fin, st.err = true, ok and "" or tostring(e)
	end)
end
local function plain(d: BasePart, cf: CFrame, s: Vector3)
	if d:GetAttribute("House33") then return end
	table.insert(back, { d, "T", d:GetAttribute("T") })
	d:SetAttribute("T", nil)
	d:SetAttribute("House33", true)
	local box = Instance.new("Part")
	box.Name, box.Anchored, box.CanCollide, box.CanQuery, box.CanTouch, box.Transparency = "house_road33", true, false, false, false, 1
	box.Size, box.CFrame, box.Parent = s + V(1.6, 6, 1.6), cf, K
	table.insert(back, { box, false })
end
function H.go()
	local near, n = {}, 0
	for _, q in list do
		local d, b = q.d, q.best
		local s, cf = d.Size, d.CFrame
		plain(d, cf, s)
		if q.whole then
			local op = OverlapParams.new()
			op.FilterType = Enum.RaycastFilterType.Include
			op.FilterDescendantsInstances = { d.Parent }
			for _, o in workspace:GetPartBoundsInBox(cf, s + V(1, -1, 1), op) do
				if o ~= d and o.Name:sub(1, 2) == "KW" then table.insert(near, o) end
			end
			for _, r in { d, table.unpack(q.up) } do table.insert(back, { r, r.Parent }) r.Parent = nil end
		else
			local X = b.axis == 2
			local dir = if X then V(b.side, 0, 0) else V(0, 0, b.side)
			table.insert(back, { d, d.Parent, s, cf })
			d.Size = if X then V(s.X - b.off, s.Y, s.Z) else V(s.X, s.Y, s.Z - b.off)
			d.CFrame = cf * CFrame.new(-dir * b.off / 2)
		end
	end
	for _, o in near do if o.Parent and not o:GetAttribute("House33") then n += 1 plain(o, o.CFrame, o.Size) end end
	list = {}
	return n .. " neighbours stay plain"
end
function H.undo()
	for i = #back, 1, -1 do
		local b = back[i]
		if b[2] == "T" then b[1]:SetAttribute("T", b[3]) b[1]:SetAttribute("House33", nil)
		elseif b[2] == false then b[1]:Destroy() else b[1].Parent = b[2] if b[3] then b[1].Size, b[1].CFrame = b[3], b[4] end end
	end
	back = {}
end
function H.say()
	table.sort(list, function(a, b) return a.hits > b.hits end)
	local o = {}
	for i = 1, math.min(25, #list) do local q = list[i] table.insert(o, ("%s %.0f,%.0f s%.0f,%.0f,%.0f hits %d %s off %.0f"):format(q.d.Name, q.d.Position.X, q.d.Position.Z, q.d.Size.X, q.d.Size.Y, q.d.Size.Z, q.hits, q.whole and "GO" or "cut", q.best.off)) end
	return ("fin %s, %d boxes, %d get shorter, %d go, %d corners stay %s\n%s"):format(tostring(st.fin), st.n, st.cut or 0, st.gone or 0, st.small or 0, st.err, table.concat(o, "\n"))
end
return H
