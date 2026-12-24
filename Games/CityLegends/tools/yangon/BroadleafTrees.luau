--[[
	BroadleafTrees (24 Dec 2026, owner: "These trees look so low quality"): the street trees rebuilt. Five shapes (two
	rain trees, a tall shade tree, two flame trees) out of tools/trees/spray_render.py -> tree_atlas.py -> tree_mesh.py,
	all on ONE 1024 leaf + bark picture. Takes the place of RainTree.luau's 27 Nov tree.

	Run in Studio Edit (execute_luau: paste this file, then call; every call yields, keep them one at a time):
	  B.stage()      the five shapes, near + far, in workspace._TreeStage (never saved)
	  B.templates()  ReplicatedStorage.YgnKit.Templates: OKA_ot1, OKA_ot1v2 .. v5 (YangonKitData picks one by the tree's
	                 place, attribute W = how often)
	  B.placed()     the hand-placed RainTree / FlameTree models + GreenEdgeKit.BANKTREE
	  B.far()        Workspace.Yangon1to1.Green.Far: every OKF_ot1far gets the far mesh of the same shape
	  B.renew(id)    a new model into trees that already stand (id = the model that stands there now; same boxes only)
	  B.undo()       all three back to the 27 Nov tree: the old templates and placed trees come out of
	                 ServerStorage.TreeSwapUndo, the far layer is turned back (its mesh is still uploaded)
	  B.done()       deletes ServerStorage.TreeSwapUndo when everything is checked (the place is near its size limit)
	  B.count()      what is where
	Scale: record scale 1 = a crown of 18.3 m (green_1to1.py). Origin of every mesh = the trunk's foot.
]]
local B = {}
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")

B.MODEL = 79265110321988 -- "CL broadleaf trees 2": <shape> + <shape>_Far (86960032760134 = the first one, bark seam open)
B.ATLAS = "rbxassetid://77387285317844" -- tree_atlas.png
B.ROUGH = "rbxassetid://129339459957618" -- plain white roughness (no sky sheen on the leaves)
-- f = how much the mesh is scaled for record scale 1; w = how often; tint = the shape's own leaf colour
B.SHAPES = {
	{ name = "RainA", w = 10, f = 0.89, tint = Color3.fromRGB(255, 255, 255) },
	{ name = "RainB", w = 9, f = 0.95, tint = Color3.fromRGB(252, 253, 238) },
	{ name = "Shade", w = 7, f = 1.05, tint = Color3.fromRGB(240, 250, 240) },
	{ name = "FlameA", w = 1, f = 0.95, tint = Color3.fromRGB(255, 255, 255) },
	{ name = "FlameB", w = 1, f = 1.0, tint = Color3.fromRGB(253, 253, 244) },
}
-- the 27 Nov tree (RainTree.luau)
B.OLD = {
	model = 125285857865594, atlas = "rbxassetid://127614795774772", flame = "rbxassetid://86540793969262", far = "rbxassetid://102023366540990",
	nearS = Vector3.new(51.97, 37.55, 51.66), nearC = Vector3.new(-0.27, 18.78, -1.01),
	farS = Vector3.new(48.64, 34.99, 46.83), farC = Vector3.new(0.16, 17.49, -1.02),
	F = 18.3 * 3 / ((51.97 + 51.66) / 2),
}

local src
local function mesh(name)
	src = src or game:GetService("InsertService"):LoadAsset(B.MODEL)
	return src:FindFirstChild(name, true)
end
local oldSrc
local function oldMesh(name)
	oldSrc = oldSrc or game:GetService("InsertService"):LoadAsset(B.OLD.model)
	return oldSrc:FindFirstChild(name, true)
end

-- the mesh's size and middle in studs at record scale 1 (the .glb is in metres)
local function box(sh, far)
	local m = mesh(sh.name .. (if far then "_Far" else ""))
	return m.Size * 3 * sh.f, m.Position * 3 * sh.f
end

local function quiet(q)
	q.Anchored = true
	q.CanCollide = false
	q.CanQuery = false
	q.CanTouch = false
	q.Color = Color3.new(1, 1, 1)
	q.DoubleSided = false -- every card that is seen from both sides has its own back: Roblox turns a back's light round
end

local function nearPart(sh)
	local q = mesh(sh.name):Clone()
	quiet(q)
	q.Material = Enum.Material.Plastic
	q.CastShadow = true
	-- (24 Dec) never Automatic: at a phone's quality level Roblox drops most leaf cards from ~40 studs and trees stand bare
	-- (+2 to 5% triangles, no more draw calls: measured at Sule and Novotel)
	q.RenderFidelity = Enum.RenderFidelity.Precise
	local sa = Instance.new("SurfaceAppearance")
	sa.ColorMap = B.ATLAS
	sa.RoughnessMap = B.ROUGH
	sa.AlphaMode = Enum.AlphaMode.Transparency
	sa.Color = sh.tint
	sa.Parent = q
	return q
end

local function farPart(sh)
	local q = mesh(sh.name .. "_Far"):Clone()
	quiet(q)
	q.Material = Enum.Material.Fabric
	q.TextureID = B.ATLAS
	q.CastShadow = false
	return q
end

local function keep(name)
	local u = SS:FindFirstChild("TreeSwapUndo") or Instance.new("Folder")
	u.Name = "TreeSwapUndo"
	u.Parent = SS
	local f = u:FindFirstChild(name) or Instance.new("Folder")
	f.Name = name
	f.Parent = u
	return f
end

-- YangonKitData's own pick, on a list built like KD.index builds it
local KD
local function pick(x, z, flame)
	KD = KD or require(RS.Shared.YangonKitData:Clone())
	local alts = {}
	for _, sh in B.SHAPES do
		local f = string.sub(sh.name, 1, 5) == "Flame"
		if flame == nil or f == flame then
			for _ = 1, sh.w do
				table.insert(alts, sh)
			end
		end
	end
	return KD.pick(alts, x, z)
end

function B.stage()
	local st = workspace:FindFirstChild("_TreeStage") or Instance.new("Folder")
	st.Name = "_TreeStage"
	st.Archivable = false
	st.Parent = workspace
	for _, d in st:GetChildren() do
		if d.Name ~= "Ground" and d.Name ~= "Tool" then
			d:Destroy()
		end
	end
	if not st:FindFirstChild("Ground") then
		local g = Instance.new("Part")
		g.Name, g.Anchored, g.Material, g.Color = "Ground", true, Enum.Material.Grass, Color3.fromRGB(106, 127, 63)
		g.Size, g.Position = Vector3.new(1100, 2, 1500), Vector3.new(41000, 799, -350)
		g.Parent = st
	end
	for i, sh in B.SHAPES do
		for k, z in { 0, -80 } do
			local q = if k == 1 then nearPart(sh) else farPart(sh)
			local s, c = box(sh, k == 2)
			q.Size = s
			q.CFrame = CFrame.new(41000 + (i - 3) * 62, 800, z) * CFrame.new(c)
			q.Parent = st
			q.CollisionFidelity = Enum.CollisionFidelity.Box
		end
	end
	return "stage in"
end

function B.templates()
	local T, old = RS.YgnKit.Templates, keep("Templates")
	local first = #old:GetChildren() == 0
	for _, q in T:GetChildren() do
		if string.match(q.Name, "^OK[AF]_ot1") then
			if first then
				q.Parent = old
			else
				q:Destroy()
			end
		end
	end
	for i, sh in B.SHAPES do
		local q = nearPart(sh)
		local s, c = box(sh)
		q.Name = "OKA_ot1" .. (if i == 1 then "" else "v" .. i)
		q.Size = s
		q:SetAttribute("S", s)
		q:SetAttribute("C", c)
		q:SetAttribute("W", sh.w)
		q.Parent = T
		q.CollisionFidelity = Enum.CollisionFidelity.Box
	end
	local far = farPart(B.SHAPES[1]) -- (only for the tools that lay a new district's far trees: YangonGreen1to1)
	local s, c = box(B.SHAPES[1], true)
	far.Name, far.Size = "OKF_ot1far", s
	far:SetAttribute("S", s)
	far:SetAttribute("C", c)
	far.Parent = T
	far.CollisionFidelity = Enum.CollisionFidelity.Box
	return "templates in"
end

local function placedList(only)
	local list = {}
	for _, root in if only then { only } else { workspace, SS:FindFirstChild("GreenEdgeKit") } do
		for _, d in root:GetDescendants() do
			if d:IsA("Model") and (d.Name == "RainTree" or d.Name == "FlameTree") and d:FindFirstChild("Tree") then
				table.insert(list, d)
			end
		end
	end
	return list
end

function B.placed(only, most) -- (a folder and a number: only a few, to try it)
	local n = {}
	for i, m in placedList(only) do
		if most and i > most then
			break
		end
		local o = m.Tree
		if not o:GetAttribute("Shape") then
			local s = o.Size.Y / (B.OLD.nearS.Y * B.OLD.F)
			local cf = o.CFrame * CFrame.new(-B.OLD.nearC * B.OLD.F * s)
			local sh = pick(cf.X, cf.Z, m.Name == "FlameTree")
			local q = nearPart(sh)
			local S, C = box(sh)
			q.Name = "Tree"
			q.Size = S * s
			q.CFrame = cf * CFrame.new(C * s)
			q.CastShadow = o.CastShadow
			q:SetAttribute("Shape", sh.name)
			for _, t in o:GetTags() do
				q:AddTag(t)
			end
			local e = Instance.new("ObjectValue")
			e.Name, e.Value = "Of", m
			e.Parent = o
			o.Parent = keep("Placed")
			q.Parent = m
			q.CollisionFidelity = Enum.CollisionFidelity.Box
			m.WorldPivot = cf
			local ov = m:FindFirstChild("Old") -- (pointed at the 27 Nov backup)
			if ov then
				ov:Destroy()
			end
			n[sh.name] = (n[sh.name] or 0) + 1
		end
		if i % 20 == 0 then
			task.wait()
		end
	end
	local t = {}
	for k, v in n do
		table.insert(t, k .. " " .. v)
	end
	return "placed: " .. table.concat(t, ", ")
end

function B.far(only, most)
	local kit, isNew = {}, {}
	for _, sh in B.SHAPES do
		local q = farPart(sh)
		q.CollisionFidelity = Enum.CollisionFidelity.Box
		local S, C = box(sh, true)
		kit[sh.name] = { q = q, S = S, C = C }
		isNew[q.MeshId] = true
	end
	local n, k = 0, 0
	for _, q in (only or workspace.Yangon1to1.Green.Far):GetDescendants() do
		if most and n >= most then
			break
		end
		if q.Name == "OKF_ot1far" and q:IsA("MeshPart") and not isNew[q.MeshId] then
			if n == 0 then
				keep("Far"):SetAttribute("DoubleSided", q.DoubleSided)
			end
			local s = q.Size / (B.OLD.farS * B.OLD.F) -- (a Vector3: about 1,900 records are stretched a little per axis)
			local cf = q.CFrame * CFrame.new(-B.OLD.farC * B.OLD.F * s)
			local e = kit[pick(cf.X, cf.Z).name]
			q:ApplyMesh(e.q)
			q.Size = e.S * s
			q.CFrame = cf * CFrame.new(e.C * s)
			q.TextureID = B.ATLAS
			q.DoubleSided = false
			n += 1
		end
		k += 1
		if k % 150 == 0 then
			task.wait()
		end
	end
	return "far: " .. n .. " trees"
end

-- a new version of the model (same shapes, same boxes) into the trees that already stand: only the meshes change, place and
-- size stay. from = the asset id of the model whose meshes stand there now (a new version goes up as a NEW model)
function B.renew(from)
	local was, new = game:GetService("InsertService"):LoadAsset(from), {}
	for _, sh in B.SHAPES do
		for _, n in { sh.name, sh.name .. "_Far" } do
			local a, b = was:FindFirstChild(n, true), mesh(n)
			if (a.Size - b.Size).Magnitude > 0.005 or (a.Position - b.Position).Magnitude > 0.005 then
				return "STOP: the box of " .. n .. " changed, use undo + templates + placed + far"
			end
			new[a.MeshId] = b
		end
	end
	local n, k = {}, 0
	for _, root in { RS.YgnKit.Templates, workspace.Yangon1to1, SS:FindFirstChild("GreenEdgeKit") } do
		for _, q in root:GetDescendants() do
			local b = q:IsA("MeshPart") and new[q.MeshId]
			if b then
				local size, cf, tex, box = q.Size, q.CFrame, q.TextureID, q.CollisionFidelity
				q:ApplyMesh(b)
				q.Size, q.CFrame = size, cf
				if q.TextureID ~= tex then
					q.TextureID = tex
				end
				if q.CollisionFidelity ~= box and q.Name ~= "OKF_ot1far" then -- (slow to set, and a far tree collides with nothing)
					q.CollisionFidelity = box
				end
				n[b.Name] = (n[b.Name] or 0) + 1
			end
			k += 1
			if k % 1500 == 0 then
				task.wait()
			end
		end
	end
	local t = {}
	for name, c in n do
		table.insert(t, name .. " " .. c)
	end
	return "renewed: " .. table.concat(t, ", ")
end

function B.count()
	local c = {}
	for _, q in workspace.Yangon1to1.Green.Far:GetDescendants() do
		if q.Name == "OKF_ot1far" then
			c[q.MeshId] = (c[q.MeshId] or 0) + 1
		end
	end
	local t = {}
	for id, n in c do
		table.insert(t, id .. " x" .. n)
	end
	for _, m in placedList() do
		local k = m.Name .. " " .. tostring(m.Tree:GetAttribute("Shape"))
		c[k] = (c[k] or 0) + 1
	end
	for id, n in c do
		if not string.find(id, "rbx") then
			table.insert(t, id .. " x" .. n)
		end
	end
	return table.concat(t, "\n")
end

function B.undo()
	local O, F = B.OLD, B.OLD.F
	local T, kept = RS.YgnKit.Templates, keep("Templates"):GetChildren()
	if #kept > 0 then
		for _, q in T:GetChildren() do
			if string.match(q.Name, "^OK[AF]_ot1") then
				q:Destroy()
			end
		end
		for _, q in kept do
			q.Parent = T
		end
	end
	for _, o in keep("Placed"):GetChildren() do
		local m = o.Of.Value
		if m then
			if m:FindFirstChild("Tree") then
				m.Tree:Destroy()
			end
			o.Of:Destroy()
			o.Parent = m
		end
	end
	local far, by = oldMesh("RainTreeFar"), {}
	for _, sh in B.SHAPES do
		local S, C = box(sh, true)
		by[mesh(sh.name .. "_Far").MeshId] = { S = S, C = C }
	end
	local k = 0
	for _, p in workspace.Yangon1to1.Green.Far:GetDescendants() do
		local e = p.Name == "OKF_ot1far" and by[p.MeshId]
		if e then
			local s = p.Size / e.S
			local cf = p.CFrame * CFrame.new(-e.C * s)
			p:ApplyMesh(far)
			p.Size, p.CFrame, p.TextureID = O.farS * F * s, cf * CFrame.new(O.farC * F * s), O.far
			p.DoubleSided = keep("Far"):GetAttribute("DoubleSided") == true
		end
		k += 1
		if k % 150 == 0 then
			task.wait()
		end
	end
	return "the 27 Nov tree is back"
end

-- every near tree in the place to RenderFidelity Precise (see nearPart)
function B.precise()
	local n = 0
	for _, root in { RS.YgnKit.Templates, workspace.Yangon1to1, SS } do
		for i, q in root:GetDescendants() do
			if q:IsA("SurfaceAppearance") and q.ColorMap == B.ATLAS and q.Parent:IsA("MeshPart") and q.Parent.RenderFidelity ~= Enum.RenderFidelity.Precise then
				q.Parent.RenderFidelity = Enum.RenderFidelity.Precise
				n += 1
				if n % 10 == 0 then
					task.wait()
				end
			end
			if i % 20000 == 0 then
				task.wait()
			end
		end
	end
	return n .. " trees set to Precise"
end

function B.done()
	local u = SS:FindFirstChild("TreeSwapUndo")
	if u then
		u:Destroy()
	end
	return "undo copies gone"
end

return B
