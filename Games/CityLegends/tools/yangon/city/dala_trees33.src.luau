--[[ DalaTrees33 (Studio, Edit; 1 Jan 2027). Better trees for DalaTown33. Within 300 studs of the roads, crossing, toll and bridge leg a player can drive,
	trees are client kit trees (ReplicatedStorage.YgnKit.Data_DalaTrees, LOAD 300 like Data_Dala): the city's own street trees and palms (ot1, op1, op2) beside
	the road, light ones of the same leaf pictures (new templates OKA_dl1, dl2, dl3) behind. Each has a far look in Yangon1to1.Green.Far that the kit stream
	hides while the near one is built. 300 to 640 studs out: the far look alone. The old lumps there go; the cheap trees further out stay, thinner. Made by tools/yangon/city/dala_trees33.py (never edit by hand).
	T = loadstring(this text)()     DalaTown33 must be in
	T.check()    reads only          T.count()    numbers
	T.go(id)     id = model id of build/swarm31/dalatown/out/dala_trees33.glb. Works by itself: read T.say() until it says DONE
	T.undo()     new trees out, old ones back (needs ServerStorage.DalaTreesOld33)
	T.clean()    after your yes: throws the stored old trees away (then undo = T.undo(), DalaTown33 T.undo() and T.go(its id)) ]]
local T = { st = "not started" }
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local V = Vector3.new
local STORE, DATA, FAR = "DalaTreesOld33", "Data_DalaTrees", "DalaTrees33"
local X0, Z0, GY, SAFE = @X0@, @Z0@, @GY@, @SAFE@
-- name, triangles, middle, size (studs, foot of the trunk at 0)
local PIECES = [[
@PIECES@
]]
local TREES = [[
@TREES@
]]
-- the middles of the old trees that go
local GONE = [[
@GONE@
]]
local LEAF, PALM, ROUGH = "rbxassetid://131985179606788", "rbxassetid://86989180507805", "rbxassetid://129339459957618" -- Trees31, Palms
local PID = { "ot1", "op1", "op2", "dl1", "dl2", "dl3" }
local NEAR = { dl1 = "dl_rain", dl2 = "dl_broad", dl3 = "dl_palm" }
local FARS = { "df_rain", "df_broad", "df_palm" }
-- the far look for a full street tree, against the light one it was made for
local GROW = { [0] = { 1.8, 1.2 }, [1] = { 0.9, 0.93 }, [2] = { 0.95, 1.24 } }
local B64 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
local VAL = {}
for i = 1, 64 do VAL[string.byte(B64, i)] = i - 1 end
local function fields(s, at, widths)
	local out, k, have, acc = {}, at, 0, 0
	for i, w in widths do
		while have < w do
			acc = acc * 64 + VAL[string.byte(s, k)]
			have = have + 6
			k = k + 1
		end
		local f = 2 ^ (have - w)
		out[i] = math.floor(acc / f)
		acc = acc % f
		have = have - w
	end
	return out
end
local function enc(n, k)
	n = math.floor(n + 0.5)
	local s = ""
	for _ = 1, k do
		local d = n % 64
		s = string.sub(B64, d + 1, d + 1) .. s
		n = (n - d) / 64
	end
	return s
end
local function trees()
	local s, out = string.gsub(TREES, "%s", ""), {}
	for i = 1, #s, @NL@ do
		local f = fields(s, i, { 12, 13, 3, 2, 6, 6, 5 })
		table.insert(out, { x = X0 + f[1], z = Z0 + f[2], near = f[3] + 1, far = f[4] + 1, r = f[5] / 32, h = f[6] / 32, yaw = f[7] / 32 * 2 * math.pi })
	end
	return out
end
local function pieces()
	local out = {}
	for row in string.gmatch(PIECES, "[^\n]+") do
		local n = {}
		for v in string.gmatch(string.match(row, "^%S+ (.+)$"), "%-?%d+%.?%d*") do table.insert(n, tonumber(v)) end
		out[string.match(row, "^%S+")] = { tris = n[1], mid = V(n[2], n[3], n[4]), size = V(n[5], n[6], n[7]) }
	end
	return out
end
local function town() return workspace.Yangon1to1.Landmarks:FindFirstChild("DalaTown33") end
local function far() return workspace.Yangon1to1:FindFirstChild("Green") and workspace.Yangon1to1.Green:FindFirstChild("Far") end
local function oldTrees()
	local out = {}
	for _, p in town() and town():GetDescendants() or {} do if p:IsA("BasePart") and p.Name == "Tree" then table.insert(out, p) end end
	return out
end
function T.say() return T.st end
function T.count()
	local J, by, ft = pieces(), {}, 0
	for _, t in trees() do
		by[t.near] = (by[t.near] or 0) + 1
		ft = ft + J[FARS[t.far]].tris
	end
	local o = {}
	for i, pid in PID do table.insert(o, pid .. " " .. (by[i] or 0)) end
	local s = string.gsub(GONE, "%s", "")
	return string.format("near trees: %s; far only %d; %d far looks, %d triangles; old trees that go: %d", table.concat(o, ", "), by[8] or 0, #trees(), ft, #s / @GL@)
end
function T.check()
	local tp, lost = RS.YgnKit.Templates, {}
	for _, n in { "OKA_ot1", "OKA_ot1v2", "OKA_op1", "OKA_op2" } do
		local q = tp:FindFirstChild(n)
		if not (q and q:GetAttribute("S") and q:GetAttribute("C")) then table.insert(lost, n) end
	end
	local d = RS.YgnKit:FindFirstChild("Data_Dala")
	return string.format("DalaTown33 in: %s, old trees standing %d; templates missing: %s; Green.Far %s; Data_Dala %s (must be LOAD=300); in now: %s; stored old trees: %s", tostring(town() ~= nil), #oldTrees(),
		#lost == 0 and "none" or table.concat(lost, " "), tostring(far() ~= nil), d and string.match(d.Meta.Value, "LOAD=%d+") or "not in", tostring(RS.YgnKit:FindFirstChild(DATA) ~= nil), tostring(SS:FindFirstChild(STORE) ~= nil))
end
local function out()
	local n = 0
	local g = far()
	for _, f in { g and g:FindFirstChild(FAR) or false, RS.YgnKit:FindFirstChild(DATA) or false } do if f then f:Destroy() n = n + 1 end end
	for _, k in { "dl1", "dl2", "dl3" } do
		local q = RS.YgnKit.Templates:FindFirstChild("OKA_" .. k)
		if q then q:Destroy() n = n + 1 end
	end
	return n
end
function T.undo()
	local n, back, st = out(), 0, SS:FindFirstChild(STORE)
	local home = town()
	if st and home then
		for _, p in st:GetChildren() do
			local c = p:GetAttribute("Home") or "Cell"
			local f = home:FindFirstChild(c)
			if not f then
				f = Instance.new("Folder")
				f.Name = c
				f.Parent = home
			end
			p:SetAttribute("Home", nil)
			p.Parent = f
			back = back + 1
		end
		st:Destroy()
	end
	T.st = "not started"
	return n .. " new things out, " .. back .. " old trees back"
end
function T.clean()
	local st = SS:FindFirstChild(STORE)
	if not st then return "nothing stored" end
	local n = #st:GetChildren()
	st:Destroy()
	return n .. " old trees thrown away"
end
-- which way round the upload left the meshes
local function turnOf(p)
	local em = game:GetService("AssetService"):CreateEditableMeshAsync(p.MeshContent)
	local sum, area, lo, hi = 0, 0, 1e9, -1e9
	for _, f in em:GetFaces() do
		local v = em:GetFaceVertices(f)
		local a, b, c = em:GetPosition(v[1]), em:GetPosition(v[2]), em:GetPosition(v[3])
		local w = (b - a):Cross(c - a).Magnitude
		sum = sum + (a.X + b.X + c.X) / 3 * w
		area = area + w
		lo, hi = math.min(lo, a.X, b.X, c.X), math.max(hi, a.X, b.X, c.X)
	end
	em:Destroy()
	local lean = (sum / area - (lo + hi) / 2) / (hi - lo)
	if math.abs(math.abs(lean) - @LEAN@) > 0.02 then return nil end
	return (lean > 0) == @LEANPOS@ and 0 or 180
end
local function run(id)
	local J, pack = pieces(), nil
	for try = 1, 6 do
		local ok, r = pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
		if ok then pack = r break end
		task.wait(4 * try)
	end
	if not pack then T.st = "nothing changed: the model does not load" return end
	local mesh = {}
	for _, p in pack:GetDescendants() do if p:IsA("MeshPart") then mesh[p.Name] = p end end
	for n in J do if not mesh[n] then T.st = "nothing changed: no mesh " .. n return end end
	local turn = turnOf(mesh["@LEANN@"])
	if not turn then T.st = "nothing changed: @LEANN@ has another shape than the file" return end
	local flip = CFrame.Angles(0, math.rad(turn), 0)
	out()
	local tint = Color3.fromRGB(186, 198, 180) -- (the middle of KD.LEAF, the kit's four greens: one green = one draw call a kind)
	local function dress(p, palm, color)
		for _, x in p:GetChildren() do x:Destroy() end
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.TextureID, p.Transparency = true, false, false, false, "", 0
		p.Material, p.Color, p.DoubleSided = Enum.Material.Plastic, Color3.fromRGB(255, 255, 255), palm
		p.CollisionFidelity, p.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
		local a = Instance.new("SurfaceAppearance")
		a.ColorMap, a.RoughnessMap, a.AlphaMode, a.Color = palm and PALM or LEAF, ROUGH, Enum.AlphaMode.Transparency, color
		a.Parent = p
		return p
	end
	-- near templates
	for pid, n in NEAR do
		local p = dress(mesh[n]:Clone(), pid == "dl3", Color3.fromRGB(255, 255, 255))
		p.Name, p.Size, p.CastShadow = "OKA_" .. pid, J[n].size, true
		p:SetAttribute("S", J[n].size)
		p:SetAttribute("C", J[n].mid)
		p:SetAttribute("R", flip)
		p.Parent = RS.YgnKit.Templates
	end
	local master = {}
	for i, n in FARS do
		master[i] = dress(mesh[n]:Clone(), i == 3, tint)
		master[i].CastShadow = false
	end
	-- old trees: found by their middle
	local want, s = {}, string.gsub(GONE, "%s", "")
	for i = 1, #s, @GL@ do
		local f = fields(s, i, { 14, 15 })
		local x, z = X0 + f[1] / 4, Z0 + f[2] / 4
		local k = math.floor(x / 8) .. "_" .. math.floor(z / 8)
		want[k] = want[k] or {}
		table.insert(want[k], { x, z })
	end
	local st, moved = SS:FindFirstChild(STORE), 0
	if not st then
		st = Instance.new("Folder")
		st.Name, st.Parent = STORE, SS
	end
	for i, p in oldTrees() do
		local x, z, hit = p.Position.X, p.Position.Z, false
		for a = -1, 1 do for b = -1, 1 do
			for _, w in want[math.floor(x / 8) + a .. "_" .. math.floor(z / 8) + b] or {} do
				if math.abs(w[1] - x) < 0.4 and math.abs(w[2] - z) < 0.4 then hit = true end
			end
		end end
		if hit then
			p:SetAttribute("Home", p.Parent.Name)
			p.Parent = st
			moved = moved + 1
		end
		if i % 200 == 0 then T.st = "old trees " .. i task.wait() end
	end
	local ground = RaycastParams.new()
	ground.FilterType, ground.IgnoreWater = Enum.RaycastFilterType.Include, true
	ground.FilterDescendantsInstances = { workspace.Terrain }
	local g, list, tiles, n = Instance.new("Folder"), trees(), {}, 0
	g.Name = FAR
	for i, t in list do
		local y = GY
		if t.z <= SAFE then
			local r = workspace:Raycast(V(t.x, 60, t.z), V(0, -90, 0), ground)
			y = r and r.Position.Y or GY
		end
		if y > 6 then
			local ti, tj = math.floor(t.x / 256), math.floor(t.z / 256)
			local key, k = ti .. "_" .. tj, t.near <= 3 and GROW[t.near - 1] or { 1, 1 }
			local a, b = k[1], k[2]
			if t.near == 1 and t.far == 2 then a, b = 1.55, 1.42 end
			local j = J[FARS[t.far]]
			local s3 = V(t.r * a, t.h * b, t.r * a)
			local p = master[t.far]:Clone()
			p.Name, p.Size = "OKF_" .. FARS[t.far], j.size * s3
			p.CFrame = CFrame.new(t.x, y - 0.2, t.z) * CFrame.Angles(0, t.yaw, 0) * CFrame.new(j.mid * s3) * flip
			p.Parent = g
			n = n + 1
			if t.near <= 6 then
				p:SetAttribute("T", "S" .. key)
				tiles[key] = tiles[key] or {}
				table.insert(tiles[key], "Q" .. enc(t.near - 1, 2) .. enc((t.x - ti * 256 + 16384) * 500, 4) .. enc((y - 0.2 + 200) * 200, 3) .. enc((t.z - tj * 256 + 16384) * 500, 4)
					.. enc(t.yaw / (2 * math.pi) * 262144, 3) .. enc((t.r - 0.1) * 50000, 3) .. "0" .. enc((t.h - 0.05) * 5000, 3) .. enc((t.r - 0.05) * 5000, 3))
			end
		end
		if i % 150 == 0 then T.st = "trees " .. i .. " of " .. #list task.wait() end
	end
	g.Parent = far()
	local d = Instance.new("Folder")
	d.Name = DATA
	local function str(name, value) local v = Instance.new("StringValue") v.Name, v.Value, v.Parent = name, value, d end
	str("Meta", "TILE=256\nLOAD=300\nPIDS=" .. table.concat(PID, " ") .. "\nCODES=TRE\n")
	for key, rows in tiles do str(key, table.concat(rows)) end
	d.Parent = RS.YgnKit
	T.st = "DONE: " .. n .. " new trees, " .. moved .. " old ones stored. " .. T.count()
end
function T.go(id)
	if not town() then return "nothing changed: DalaTown33 is not in" end
	if not far() then return "nothing changed: no Yangon1to1.Green.Far" end
	if SS:FindFirstChild(STORE) then return "already in: T.undo() first" end
	T.st = "started"
	task.spawn(function()
		local ok, e = pcall(run, id)
		if not ok then T.st = "FAILED: " .. tostring(e) .. " (T.undo() takes out what is there)" end
	end)
	return "started, read T.say()"
end
return T
