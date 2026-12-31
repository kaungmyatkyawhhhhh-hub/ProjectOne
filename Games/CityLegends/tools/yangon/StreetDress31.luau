--!nocheck
--[[ Street edges in front of the owner's places (31 Dec 2026): painted kerbs, parked cars, street trees, one place at a time.
Made by build/swarm31/street/luau.py from the newest road drawing. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.look())                                -- what is in the way (changes nothing); M.look("central") = one place
	print(M.go({ model = 0, kerb = 0 }, "central"))  -- model = new.glb uploaded, kerb = the picture's id; no place = all six
	print(M.check())   print(M.undo("central"))    -- no place = everything of mine away again
Places: central novotel sedona melia jc di. Nothing that stands is changed or deleted.
The cars go into ReplicatedStorage.Shared.YangonStreetLifeParked4 (client/YangonStreetLife reads Parked1, 2, 3 ... by itself). ]]
local M = {}
local RS, IS = game:GetService("ReplicatedStorage"), game:GetService("InsertService")
local V = Vector3.new
local ORDER = { "central", "novotel", "sedona", "melia", "jc", "di" }
local TREE = { RainA = "OKA_ot1", RainB = "OKA_ot1v2", Shade = "OKA_ot1v3" } -- meshes in ReplicatedStorage.YgnKit.Templates
local P = {
	central = {
		kerb = { { 34896.897, 45.815, 25349.703 }, { 214.384, 3.485, 818.373 } }, -- 634 triangles
		cars = [[
C 70578 316060 449 -75 E 1 0
C 70555 316239 448 -75 T 11 0
C 70508 316598 446 -75 A 2 0
C 70460 316959 444 -75 C 1 0
C 70277 318357 444 -74 F 7 0
]],
	},
	novotel = {
		kerb = { { 27553.698, 61.435, 29941.937 }, { 167.048, 7.846, 479.779 } }, -- 498 triangles
		cars = [[
C -3797 364593 608 -1667 E 1 0
C -3745 364754 612 -1619 B 7 0
C -3693 364914 614 -1620 A 3 0
]],
	},
	sedona = {
		kerb = { { 34750.482, 49.272, 26633.097 }, { 95.680, 5.147, 687.495 } }, -- 296 triangles
		trees = { -- x, ground, z, mesh, scale, turn (degrees)
			{ 34751.99, 50.93, 26562.00, "Shade", 0.37, 0 },
			{ 34748.69, 50.76, 26588.00, "Shade", 0.40, 137 },
			{ 34745.34, 50.57, 26613.00, "Shade", 0.38, 274 },
			{ 34738.69, 50.11, 26666.00, "Shade", 0.36, 51 },
			{ 34735.85, 49.89, 26692.00, "Shade", 0.41, 188 },
			{ 34732.42, 49.65, 26717.00, "Shade", 0.38, 325 },
		},
	},
	melia = {
		kerb = { { 34666.315, 43.390, 27545.093 }, { 230.728, 7.619, 947.976 } }, -- 700 triangles
		cars = [[
C 66964 343421 398 -85 C 1 0
C 66935 343611 398 -85 T 11 0
C 66907 343800 398 -85 E 7 0
]],
	},
	jc = {
		kerb = { { 34549.136, 34.189, 43605.104 }, { 573.139, 3.535, 288.157 } }, -- 310 triangles
		cars = [[
C 64759 499863 358 -914 E 1 0
C 65340 499876 357 -914 B 7 0
C 65563 499881 357 886 F 2 0
C 65785 499887 356 -914 A 1 0
]],
	},
	di = {
		kerb = { { 33712.859, 55.609, 19644.671 }, { 780.571, 15.589, 343.285 } }, -- 1300 triangles
		trees = { -- x, ground, z, mesh, scale, turn (degrees)
			{ 33581.60, 53.40, 20065.70, "Shade", 1.00, 0 },
			{ 33499.70, 52.52, 20115.80, "Shade", 0.92, 97 },
			{ 33407.80, 51.78, 20173.90, "Shade", 0.88, 194 },
			{ 33533.80, 49.78, 20278.50, "Shade", 1.08, 291 },
			{ 33555.00, 49.46, 20262.00, "Shade", 0.95, 28 },
			{ 33629.60, 50.46, 20231.60, "RainA", 0.90, 125 },
			{ 33698.30, 50.67, 20174.40, "Shade", 1.02, 222 },
			{ 33778.00, 51.09, 20092.10, "Shade", 1.00, 319 },
			{ 33739.60, 51.65, 20042.10, "Shade", 0.92, 56 },
			{ 33691.50, 54.20, 19958.20, "RainB", 0.98, 153 },
			{ 33625.20, 55.91, 19888.30, "Shade", 1.08, 250 },
			{ 33558.20, 57.11, 19859.20, "Shade", 0.95, 347 },
			{ 33488.20, 56.03, 19965.40, "RainA", 0.90, 84 },
			{ 33523.00, 55.25, 19989.30, "Shade", 1.02, 181 },
		},
	},
}
local TOP = "-- parked cars in front of the owner's places (31 Dec 2026, build/swarm31/street/dress.py): do not edit\n-- C x*10 z*10 ground*10 yaw*10 kind colour up, origin { 27900, -6500 } (client/YangonStreetLife)\nreturn [==[\n"
local function map() return workspace:FindFirstChild("Yangon1to1") end
local function box() return map() and map().Landmarks:FindFirstChild("StreetDress31") end
local function list(place)
	if not place then return ORDER end
	assert(P[place], "no such place: " .. tostring(place))
	return { place }
end
local function template(kind)
	local t = RS:FindFirstChild("YgnKit") and RS.YgnKit:FindFirstChild("Templates")
	for _, q in t and t:GetDescendants() or {} do
		if q:IsA("MeshPart") and (q.Name == TREE[kind] or q:GetAttribute("T") == TREE[kind]) and q:GetAttribute("S") and q:GetAttribute("C") then return q end
	end
	return nil
end
-- the ground under a tree: terrain or paving, never a roof or a crown; the file's height when nothing answers
local function ground(t)
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain, map().Roads }
	local h = workspace:Raycast(V(t[1], t[2] + 8, t[3]), V(0, -16, 0), rp)
	return if h then h.Position.Y else t[2], h ~= nil
end
-- the module with the cars of the places that are loaded
local function carModule()
	local text, n = {}, 0
	for _, name in ORDER do
		if box() and box():FindFirstChild(name) and P[name].cars then
			for l in string.gmatch(P[name].cars, "C [^\n]+") do table.insert(text, l) n += 1 end
		end
	end
	local m = RS.Shared:FindFirstChild("YangonStreetLifeParked4")
	if n == 0 then
		if m then m:Destroy() end
		return 0
	end
	if not m then
		m = Instance.new("ModuleScript")
		m.Name = "YangonStreetLifeParked4"
		m.Parent = RS.Shared
	end
	m.Source = TOP .. table.concat(text, "\n") .. "\n]==]\n"
	return n
end
function M.look(place)
	local o = {}
	for _, k in { "RainA", "RainB", "Shade" } do table.insert(o, k .. (if template(k) then " there" else " MISSING in YgnKit.Templates")) end
	for k = 1, 3 do if not RS.Shared:FindFirstChild("YangonStreetLifeParked" .. k) then table.insert(o, "YangonStreetLifeParked" .. k .. " MISSING: cars would not be read") end end
	for _, name in list(place) do
		local q, n, hits = P[name], 0, {}
		for l in string.gmatch(q.cars or "", "C [^\n]+") do
			local x, z, y, yaw = string.match(l, "C (-?%d+) (-?%d+) (-?%d+) (-?%d+)")
			n += 1
			local cf = CFrame.new(x / 10 + 27900, y / 10 + 3.2, z / 10 - 6500) * CFrame.Angles(0, math.rad(yaw / 10), 0)
			for _, p in workspace:GetPartBoundsInBox(cf, V(5.9, 4.6, 14)) do
				if p.Name ~= "RoadBox" and not (box() and p:IsDescendantOf(box())) then table.insert(hits, "car " .. n .. ": " .. p.Name) end
			end
		end
		for i, t in q.trees or {} do
			local y, hit = ground(t)
			if not hit or math.abs(y - t[2]) > 1.5 then table.insert(hits, ("tree %d ground %s, file %.1f"):format(i, if hit then ("%.1f"):format(y) else "none", t[2])) end
			for _, p in workspace:GetPartBoundsInBox(CFrame.new(t[1], y + 8, t[3]), V(3, 12, 3)) do
				if not (box() and p:IsDescendantOf(box())) then table.insert(hits, "tree " .. i .. ": " .. p.Name) end
			end
		end
		table.insert(o, ("%s: %d cars, %d trees, %s; in the way: %s"):format(name, n, #(q.trees or {}), if box() and box():FindFirstChild(name) then "loaded" else "not loaded", if #hits > 0 then table.concat(hits, ", ", 1, math.min(#hits, 25)) else "nothing"))
	end
	return table.concat(o, "\n")
end
function M.go(ids, place)
	assert(ids and ids.model and ids.model > 0 and ids.kerb and ids.kerb > 0, "ids: { model =, kerb = }")
	local a = IS:LoadAsset(ids.model)
	local marks, o = map().Landmarks, {}
	for _, name in list(place) do -- all there before anything changes
		assert(a:FindFirstChild("SD31_" .. string.upper(name), true), "the model has no SD31_" .. string.upper(name))
		for _, t in P[name].trees or {} do assert(template(t[4]), "no tree mesh " .. t[4]) end
	end
	local home = box()
	if not home then
		home = Instance.new("Folder")
		home.Name = "StreetDress31"
		home.Parent = marks
	end
	for _, name in list(place) do
		if home:FindFirstChild(name) then home[name]:Destroy() end
		local q, f = P[name], Instance.new("Folder")
		f.Name = name
		local k = a:FindFirstChild("SD31_" .. string.upper(name), true):Clone()
		k:ClearAllChildren()
		k.Name = "Kerb"
		k.Anchored, k.CanCollide, k.CanTouch, k.CanQuery, k.CastShadow = true, false, false, false, false
		k.Color, k.Material, k.TextureID, k.DoubleSided = Color3.new(1, 1, 1), Enum.Material.Fabric, "rbxassetid://" .. ids.kerb, false
		k.CollisionFidelity, k.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
		k.Size, k.CFrame = V(table.unpack(q.kerb[2])), CFrame.new(table.unpack(q.kerb[1]))
		k.Parent = f
		for _, t in q.trees or {} do
			local src = template(t[4])
			local c = src:Clone()
			local s = src:GetAttribute("S").Y
			local real = ({ RainA = 42.57, RainB = 41.15, Shade = 41.06 })[t[4]] * t[5] -- the height asked for, in studs
			local g = real / s
			for _, tag in c:GetTags() do c:RemoveTag(tag) end
			for n in c:GetAttributes() do c:SetAttribute(n, nil) end
			c.Name = "Tree"
			c.Anchored, c.CanCollide, c.CanTouch, c.CanQuery = true, false, false, false
			c.RenderFidelity = Enum.RenderFidelity.Precise
			c.Size = src:GetAttribute("S") * g
			local foot = CFrame.new(t[1], ground(t) - 0.25, t[3]) * CFrame.Angles(0, math.rad(t[6]), 0)
			c.CFrame = foot * CFrame.new(src:GetAttribute("C") * g) * (src:GetAttribute("R") or CFrame.identity)
			c.Parent = f
			local trunk = Instance.new("Part") -- a car stops at the trunk
			trunk.Name = "Trunk"
			trunk.Anchored, trunk.CanTouch, trunk.CanQuery, trunk.CastShadow, trunk.Transparency = true, false, false, false, 1
			trunk.Size = V(2.2 * t[5], 11 * t[5], 2.2 * t[5])
			trunk.CFrame = foot * CFrame.new(0, 5.5 * t[5], 0)
			trunk.Parent = f
		end
		f.Parent = home
		table.insert(o, name .. " " .. #(q.trees or {}) .. " trees")
	end
	a:Destroy()
	local n = carModule()
	return "loaded: " .. table.concat(o, ", ") .. "; parked cars of all loaded places: " .. n
end
function M.check()
	local home, o, bad = box(), {}, {}
	if not home then return "nothing loaded" end
	for _, name in ORDER do
		local f = home:FindFirstChild(name)
		if f then
			local q, k, trees = P[name], f:FindFirstChild("Kerb"), 0
			if not k or (k.Position - V(table.unpack(q.kerb[1]))).Magnitude > 0.02 or (k.Size - V(table.unpack(q.kerb[2]))).Magnitude > 0.02 or k.TextureID == "" then table.insert(bad, name .. " kerb") end
			for _, p in f:GetChildren() do
				if p.Name == "Tree" then trees += 1 end
				if p:IsA("BasePart") and (not p.Anchored or p.CanTouch or p.CanQuery) then table.insert(bad, name .. " " .. p.Name .. " settings") end
			end
			if trees ~= #(q.trees or {}) then table.insert(bad, name .. " trees " .. trees) end
			table.insert(o, name)
		end
	end
	local m, n = RS.Shared:FindFirstChild("YangonStreetLifeParked4"), 0
	if m then for _ in string.gmatch(m.Source, "\nC ") do n += 1 end end
	return ("loaded %s; %d parked cars; %s"):format(table.concat(o, " "), n, if #bad == 0 then "PASS" else "FAIL " .. table.concat(bad, ", "))
end
function M.undo(place)
	local home = box()
	if not home then return "nothing to undo" end
	for _, name in list(place) do
		if home:FindFirstChild(name) then home[name]:Destroy() end
	end
	local n = carModule()
	if #home:GetChildren() == 0 then home:Destroy() end
	return "undone; parked cars left: " .. n
end
return M
