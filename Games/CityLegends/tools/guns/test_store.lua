-- test_store.lua: see test_store.py. Frames with real numbers here (the stand-in's own answer everything with itself)
local R = dofile(arg[2])
local N = Vector3.new
local F = {}
local function dot(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end
local function cf(p, x, y, z) return setmetatable({ p = p, x = x, y = y, z = z }, F) end
local function turn(c, v) return c.x * v.X + c.y * v.Y + c.z * v.Z end
F.__index = function(c, k) if k == "Position" then return c.p end return F[k] end
F.__mul = function(a, b) if getmetatable(b) ~= F then return a.p + turn(a, b) end return cf(a.p + turn(a, b.p), turn(a, b.x), turn(a, b.y), turn(a, b.z)) end
F.Inverse = function(c) local r = cf(N(0, 0, 0), N(c.x.X, c.y.X, c.z.X), N(c.x.Y, c.y.Y, c.z.Y), N(c.x.Z, c.y.Z, c.z.Z)) r.p = turn(r, c.p) * -1 return r end
local X, Y, Z = N(1, 0, 0), N(0, 1, 0), N(0, 0, 1)
CFrame = {
	new = function(x, y, z) return cf(type(x) == "number" and N(x, y, z) or x, X, Y, Z) end,
	lookAt = function(a, b) local f = (b - a).Unit local r = N(-f.Z, 0, f.X) return cf(a, r, Y, f * -1) end, -- (level only)
	Angles = function(a, b) local ca, sa, cb, sb = math.cos(a), math.sin(a), math.cos(b), math.sin(b) return cf(N(0, 0, 0), X, N(0, ca, sa), N(0, -sa, ca)) * cf(N(0, 0, 0), N(cb, 0, -sb), Y, N(sb, 0, cb)) end,
}
local make = Instance.new
Instance.new = function(c, parent) local o = make(c, parent) o.p._loose = c ~= "Folder" and c ~= "Part" or nil return o end
local bad, n = 0, 0
local function check(ok, what) n = n + 1 if not ok then bad = bad + 1 print("FAIL  " .. what) end end

R.services.CollectionService.AddTag = function() end
R.services.ServerStorage = make("Folder")
workspace.p._loose = false
local map, marks, kit, ko = make("Folder", workspace), nil, make("Folder", R.repl), nil
map.Name, kit.Name = "Yangon1to1", "YgnKit"
marks, ko = make("Folder", map), make("Folder", kit) marks.Name, ko.Name = "Landmarks", "KeepOut"
R.services.ReplicatedStorage = R.repl
-- the gun kit: a handle and a slide that sits off it, turned
local gk = make("Folder", R.services.ServerStorage) gk.Name = "GunKit"
for _, g in ipairs({ "Kite", "Shotgun", "Smg", "Rifle" }) do
	local tool = make("Tool", gk) tool.Name = g
	for i, name in ipairs({ "Handle", "Slide" }) do local p = make("Part", tool) p.Name = name p.p.Transparency = 0 p.p.Size = N(0.2, 0.6, 2) p.p.CFrame = CFrame.new(50, 50, 50 - i) end
end
local function parts() local o = {} for _, d in ipairs(workspace:GetDescendants()) do if d.p.ClassName == "Part" then o[#o + 1] = d end end return o end
local function among(p, list) for _, a in ipairs(list) do if a and (p == a or p:IsDescendantOf(a)) then return true end end return false end
local GROUND = function() return 36.84 end
RaycastParams.new = function() return { FilterDescendantsInstances = {} } end
workspace.p.Raycast = function(_, a, d, rp) -- (level ground, then the parts)
	local best, what
	local only = rp.FilterType == Enum.RaycastFilterType.Include
	if not only and d.Y < 0 then best = (GROUND(a) - a.Y) / d.Y end
	for _, p in ipairs(parts()) do
		if among(p, rp.FilterDescendantsInstances) == only then
			local i = p.CFrame:Inverse() local o, v = i * a, turn(i, d) local s = p.Size * 0.5
			local t0, t1 = 0, best or 1
			for _, k in ipairs({ "X", "Y", "Z" }) do
				if math.abs(v[k]) < 1e-9 then if math.abs(o[k]) > s[k] then t0 = 2 end
				else local q, r = (-s[k] - o[k]) / v[k], (s[k] - o[k]) / v[k] t0, t1 = math.max(t0, math.min(q, r)), math.min(t1, math.max(q, r)) end
			end
			if t0 <= t1 then best, what = t0, p end
		end
	end
	return best and { Position = a + d * best, Instance = what } or nil
end
workspace.p.GetPartBoundsInBox = function(_, c, s, op) local o = {} for _, p in ipairs(parts()) do local v = c:Inverse() * p.CFrame.Position
	if not among(p, op.FilterDescendantsInstances) and math.abs(v.X) < s.X / 2 and math.abs(v.Y) < s.Y / 2 and math.abs(v.Z) < s.Z / 2 then o[#o + 1] = p end end return o end
local mt = getmetatable(marks) local was = mt.__index
mt.__index = function(o, k)
	local d = rawget(o, "p")
	if k == "GetFullName" then return function(x) return x.Name end
	elseif k == "IsA" and d.ClassName == "Part" then return function(_, c) return c == "Part" or c == "BasePart" end
	elseif k == "Position" and d.ClassName == "Part" and rawget(d, "CFrame") then return d.CFrame.p end
	return was(o, k)
end

local M = assert(loadfile(arg[1]))()
-- the shapes, in the shop's own directions (the tilted roof of the porch: cut into 40 flat strips)
local list = M.plan(0.5)
check(#list <= 138, "too many parts: " .. #list)
for i = #list, 1, -1 do
	local q = list[i]
	if q.more.tilt then
		table.remove(list, i)
		for k = 1, 40 do
			local z = ((k - 0.5) / 40 - 0.5) * q.size.Z
			list[#list + 1] = { name = q.name, look = q.look, more = { strip = true }, size = N(q.size.X, q.size.Y + 0.02, q.size.Z / 40), at = q.at + N(0, -z * math.sin(q.more.tilt), z * math.cos(q.more.tilt)) }
		end
		check(q.at.Y - q.size.Z / 2 * math.sin(-q.more.tilt) < q.at.Y, "rain runs into the shop")
	end
end
local function box(q)
	local s = q.size
	return { q.at.X - s.X / 2, q.at.Y - s.Y / 2, q.at.Z - s.Z / 2 }, { q.at.X + s.X / 2, q.at.Y + s.Y / 2, q.at.Z + s.Z / 2 }
end
for i = 1, #list do
	for j = i + 1, #list do
		if not (list[i].more.strip and list[j].more.strip) then
		local a0, a1 = box(list[i]) local b0, b1 = box(list[j])
		local over, thin = 0, nil
		for k = 1, 3 do if math.min(a1[k], b1[k]) - math.max(a0[k], b0[k]) > 0.001 then over = over + 1 end end
		local names = list[i].name .. " and " .. list[j].name
		check(over < 3, names .. " lie in each other")
		-- faces that look the same way in nearly one plane, one over the other
		for k = 1, 3 do
			local u, v = k % 3 + 1, (k + 1) % 3 + 1
			local covers = math.min(a1[u], b1[u]) - math.max(a0[u], b0[u]) > 0.001 and math.min(a1[v], b1[v]) - math.max(a0[v], b0[v]) > 0.001
			if covers and not list[i].more.strip and not list[j].more.strip then
				for _, d in ipairs({ a0[k] - b1[k], b0[k] - a1[k] }) do check(not (d > 0.001 and d < 0.0499), names .. " only " .. string.format("%.3f", d) .. " apart") end
			end
		end
		end
	end
	local q = list[i]
	check(q.look[2] ~= "" or q.name == "Window" or q.name:find("Lamp") or q.name == "Tube", q.name .. " is plain")
end
-- in the place
print(M.look()) local first = M.go() print(first)
check(first:sub(1, 5) == "built" and first:find("12 of them"), "go: " .. first)
local fine = M.check() print(fine) check(fine:sub(1, 4) == "FINE", "check")
local G = 0 for _, p in ipairs(marks.GunStore:GetDescendants()) do if p.Name == "WallGun" then local v = marks.GunStore:FindFirstChild("Rack").CFrame:Inverse() * p.CFrame.Position G = math.max(G, math.abs(v.X)) check(v.Z < -0.1 and v.Z > -1 and math.abs(v.Y) < 2.8 and math.abs(v.X) < 10, "a gun hangs beside the rack") end end
check(#ko:GetChildren() == 1, "one keep-out box")
local again = M.go() check(again == first and #marks:GetChildren() == 1 and #ko:GetChildren() == 1, "a second go: the same shop once")
print(M.undo()) check(#marks:GetChildren() == 0 and #ko:GetChildren() == 0, "undo")
local tree = make("Part", marks) tree.Name = "Tree" tree.p.Size = N(2, 9, 2) tree.p.CFrame = CFrame.new(38687.5, 40, 29690.9)
check(M.go():sub(1, 7) == "STOPPED" and tree.Parent == marks and marks:FindFirstChild("GunStore") == nil, "something in the way: stops")
check(M.go(true):sub(1, 5) == "built" and tree.Parent ~= marks, "go(true) puts it away") M.undo()
check(tree.Parent == marks and R.services.ServerStorage:FindFirstChild("GunStoreOld") == nil, "undo brings it back") tree:Destroy()
GROUND = function(p) return 36 + (p.X - 35675) * 0.2 end check(M.go():sub(1, 7) == "STOPPED", "too steep: stops")
print(string.format("%d parts, %d checks, %d wrong", #list, n, bad))
os.exit(bad == 0 and 0 or 1)
