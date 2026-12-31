--[[ FloorSwap31 (Studio, Edit; 31 Dec 2026): puts the invisible driving boxes right where the drawn road, kerb or pavement did not lie on them.
	F = loadstring(text of this file)()
	T = { loadstring(text of upload/<name>/floor31_1.luau)(), ... }     some or all files: each is complete for its own cells
	F.look(T)                  changes nothing. "missing" must be 0; a cell with missing boxes was changed since the dump: it is left alone, repair it again
	F.go(T, "a", { "23x24" })  round "a", only these cells;   F.go(T, "b") = every cell in T that is not in yet. Runs by itself: ask F.state() until DONE
	F.undo("b")                round b out, everything back as before it. Last round first     F.done("b")   its old boxes gone for good (after the yes, before the save)
	Old boxes wait in ServerStorage["Floor31Old_" .. round]. New ones: Roads.Collide.CollideFix_Floor31, RCol, attribute RoadBox R / P / D and Floor31 = round,
	Material Concrete under concrete, attribute Gravel under gravel (RoadKind31 is not needed for them). Boxes of Dala and Lotte are never touched. ]]
local F = {}
local SS = game:GetService("ServerStorage")
local roads = workspace.Yangon1to1.Roads
local AT, NB = {}, 0
for i = 33, 126 do
	if not string.find("\\\"'<>&`", string.char(i), 1, true) then
		AT[i] = NB
		NB += 1
	end
end
local TOP = NB * NB * NB * NB
local NOT_OURS = { LotteFloor31 = true, CollideFix_Dala29 = true, CollideFix_DalaTown31 = true }
local NEW, OLD = "CollideFix_Floor31", "Floor31Old_"
local last = os.clock()
local function rest()
	if os.clock() - last > 0.05 then
		task.wait()
		last = os.clock()
	end
end
local function num(s, i, n)
	local v = 0
	for a = i, i + n - 1 do v = v * NB + AT[string.byte(s, a)] end
	return v
end
-- the same whole numbers as BoxDump31, else the names differ
local function name(p)
	local q, s = p.Position, p.Size
	local cx, cz = q.X // 1024, q.Z // 1024
	local h = 0
	for _, v in { math.floor((q.X - cx * 1024) * 500 + 0.5) + cx * 512000, math.floor((q.Y + 200) * 500 + 0.5), math.floor((q.Z - cz * 1024) * 500 + 0.5) + cz * 512000, math.floor(s.X * 100 + 0.5), math.floor(s.Z * 100 + 0.5) } do
		h = (h * 4999 + v) % TOP
	end
	return h
end
local function cells(T, only)
	local l, want = {}, {}
	for _, c in only or {} do want[c] = true end
	for _, t in T do
		local id = string.match(t, "^id (%S+)\n")
		for i, k, a, b, old, new in string.gmatch(t, "(%d+) (%d+) (%d+) (%d+) (%S+) (%S+)\n") do
			if not only or want[i .. "x" .. k] then table.insert(l, { id = id, name = i .. "x" .. k, i = tonumber(i), k = tonumber(k), out = tonumber(a), n = tonumber(b), old = old, new = new }) end
		end
	end
	return l
end
local function have()
	local by, n = {}, 0
	for _, c in roads:GetChildren() do
		if c.Name ~= "Meshes" then
			for _, p in c:GetDescendants() do
				if p:IsA("BasePart") and p:GetAttribute("RoadBox") and not NOT_OURS[p.Parent.Name] then
					local key = p.Position.X // 1536 * 1000 + p.Position.Z // 1536
					local b = by[key]
					if not b then
						b = {}
						by[key] = b
					end
					local h = name(p)
					b[h] = b[h] or {}
					table.insert(b[h], p)
					n += 1
				end
				rest()
			end
		end
	end
	return by, n
end
local function match(c, by)
	local b, l, miss = by[c.i * 1000 + c.k] or {}, {}, 0
	local seen = {}
	for a = 1, c.out do
		local h = num(c.old, a * 4 - 3, 4)
		seen[h] = (seen[h] or 0) + 1
		local p = b[h] and b[h][seen[h]]
		if p then table.insert(l, p) else miss += 1 end
	end
	return l, miss
end
local function isIn(c)
	local f = roads.Collide:FindFirstChild(NEW)
	return f ~= nil and f:GetAttribute("c_" .. c.name) == c.id
end
function F.look(T, only)
	local by, n = have()
	local found, miss, new, have_, bad = 0, 0, 0, 0, {}
	local l = cells(T, only)
	for _, c in l do
		if isIn(c) then
			have_ = have_ + 1
		else
			local q, m = match(c, by)
			if m > 0 then
				miss += m
				table.insert(bad, c.name .. ":" .. m)
			else
				found += #q
				new += c.n
			end
		end
	end
	return string.format("%d boxes now, %d cells (%d in already), %d old would go, missing %d in %d cells, %d new would come -> %d. %s", n, #l, have_, found, miss, #bad, new, n - found + new, table.concat(bad, " "))
end
local function add(c, f, like, round)
	local t, i = c.new, 1
	for _ = 1, c.n do
		local x, y, z = num(t, i, 3) / 400 + c.i * 1536, num(t, i + 3, 3) / 500 - 200, num(t, i + 6, 3) / 400 + c.k * 1536
		local a, gx, gz = num(t, i + 9, 3) / 2e5, num(t, i + 12, 3) / 3e5 - 1, num(t, i + 15, 3) / 3e5 - 1
		local w, l, kind = num(t, i + 18, 2) / 20, num(t, i + 20, 2) / 20, string.sub(t, i + 22, i + 22)
		local s, k = math.sin(a), math.cos(a)
		local up = Vector3.new(-gx, 1, -gz).Unit
		local along = Vector3.new(s, gx * s + gz * k, k).Unit
		local p = like:Clone()
		p.Size = Vector3.new(w, 1, l)
		p.CFrame = CFrame.fromMatrix(Vector3.new(x, y - 0.02, z) - up * 0.5, up:Cross(along), up, along)
		if kind == "C" then p.Material = Enum.Material.Concrete end
		if kind == "U" then p:SetAttribute("Gravel", true) end
		p:SetAttribute("RoadBox", (kind == "P" or kind == "D") and kind or "R")
		p:SetAttribute("Floor31", round)
		p.Parent = f
		i += 23
		rest()
	end
end
function F.go(T, round, only)
	if type(round) ~= "string" then return "F.go(T, \"a\", { \"23x24\" }): the round needs a name" end
	if SS:FindFirstChild(OLD .. round) then return "round " .. round .. " is in already: another name, or F.undo / F.done first" end
	if string.sub(tostring(_G.Floor31), 1, 7) == "running" then return "still running" end
	_G.Floor31 = "running"
	task.spawn(function()
		local ok, why = pcall(function()
			local by = have()
			local store = Instance.new("Folder")
			store.Name, store.Parent = OLD .. round, SS
			local f = roads.Collide:FindFirstChild(NEW)
			if not f then
				f = Instance.new("Folder")
				f.Name, f.Parent = NEW, roads.Collide
			end
			local like = Instance.new("Part")
			like.Name, like.Anchored, like.CanTouch, like.CanQuery, like.CastShadow, like.Transparency = "RCol", true, false, true, false, 1
			local out, new, done, left = 0, 0, 0, {}
			for _, c in cells(T, only) do
				if not isIn(c) then
					local l, miss = match(c, by)
					if miss > 0 then
						table.insert(left, c.name .. " (" .. miss .. " missing)")
					else
						store:SetAttribute("c_" .. c.name, f:GetAttribute("c_" .. c.name) or "")
						f:SetAttribute("c_" .. c.name, c.id)
						add(c, f, like, round)                             -- first the new floor, then the old one out: never a hole
						new += c.n
						done += 1
						for _, p in l do
							local home = Instance.new("ObjectValue")
							home.Name, home.Value, home.Parent = "Home31", p.Parent, p
							p.Parent = store
							out += 1
							rest()
						end
					end
				end
				_G.Floor31 = "running: " .. done .. " cells, " .. out .. " out, " .. new .. " in"
			end
			_G.Floor31 = "DONE round " .. round .. ": " .. done .. " cells, " .. out .. " old boxes out, " .. new .. " new in, cells left alone " .. #left .. ": " .. table.concat(left, ", ")
		end)
		if not ok then _G.Floor31 = "ERROR " .. tostring(why) .. "   (F.undo(\"" .. round .. "\") puts everything back)" end
	end)
	return "started, ask F.state()"
end
function F.state() return tostring(_G.Floor31) end
local function above(round)                                             -- a later round that took boxes of this one away
	for _, s in SS:GetChildren() do
		if s.Name ~= OLD .. round and string.sub(s.Name, 1, #OLD) == OLD then
			for _, p in s:GetChildren() do
				if p:GetAttribute("Floor31") == round then return string.sub(s.Name, #OLD + 1) end
			end
		end
	end
	return nil
end
function F.undo(round)
	local store, f = SS:FindFirstChild(OLD .. tostring(round)), roads.Collide:FindFirstChild(NEW)
	if not store then return "nothing to undo with that name" end
	local up = above(round)
	if up then return "first F.undo(\"" .. up .. "\")" end
	local n, lost, new = 0, 0, {}
	for _, p in f and f:GetChildren() or {} do
		if p:GetAttribute("Floor31") == round then table.insert(new, p) end
	end
	for _, p in store:GetChildren() do                                   -- first the old floor back, then the new one out
		local h = p:FindFirstChild("Home31")
		if h and h.Value then
			p.Parent = h.Value
			h:Destroy()
			n += 1
		else
			lost += 1
		end
		rest()
	end
	for _, p in new do
		p:Destroy()
		rest()
	end
	for k, v in store:GetAttributes() do
		if f then f:SetAttribute(k, v ~= "" and v or nil) end
	end
	if lost == 0 then store:Destroy() end
	return n .. " old boxes back, " .. #new .. " new ones out, " .. lost .. " without a home (0 is right)"
end
function F.done(round)
	local store = SS:FindFirstChild(OLD .. tostring(round))
	if not store then return "nothing waiting with that name" end
	for _, p in store:GetChildren() do
		local r = p:GetAttribute("Floor31")
		if r and r ~= round and SS:FindFirstChild(OLD .. r) then return "first F.done(\"" .. r .. "\")" end
	end
	local n = #store:GetChildren()
	store:Destroy()
	return n .. " old boxes gone for good"
end
return F
