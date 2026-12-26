--[[
	Bench26 (Studio, Edit; 26 Dec 2026, owner: "same quality ... HIGH fps", "make everything efficient"):
	1. the street bench had 330 pieces, 326 of them bits of iron and bolts, and stands 103 times in the city (33,990 pieces, a
	   big part of what a phone gets while driving). Now 7: two iron sides and the bolts as meshes (tools/street/bench_mesh.py,
	   98.8% the same outline), its own wood and seats stay.
	2. F.empties(): bought models kept thousands of empty Models inside (the grand piano 2,136 of 2,245 things). They show
	   nothing, but Roblox sends every one of them to every player at join. Only plain Models and Folders without anything in them,
	   without tags, attributes or a value somebody could read, and only in the places named in EMPTY.

	local F = loadstring(source)()
	print(F.look())                      only counts
	print(F.bench(armPack, boltPack))    the two inserted models
	print(F.empties())
	F.undo()                             this Studio session only
]]
local F = { old = {}, new = {}, empty = {} }
F.ARM, F.BOLTS = 76098987230176, 134869969415960 -- (asset ids)
-- imports/sync/bench26/bench26.json: middles in the frame of the bench's bounding box
F.ARM_X, F.ARM_MID, F.ARM_SIZE = { -3.45615, 3.46851 }, Vector3.new(0, 0, -0.1105), Vector3.new(0.1993, 4.9874, 3.2432)
F.BOLT_MID, F.BOLT_SIZE = Vector3.new(-0.0742, 0.7202, -0.0913), Vector3.new(6.8135, 2.5714, 2.6857)
local IRON, BOLT = "111111", "635f62"
-- Roblox's upload turned both meshes half a turn (seen in the picture: the high posts stood in front)
local TURN = CFrame.Angles(0, math.pi, 0)
-- the same bench? By its box and its two pieces of wood: a saved copy keeps its pieces in any order
local BOX = Vector3.new(7.2915, 4.9874, 3.4668)
local WOOD = { Vector3.new(0.0045, -0.6901, -0.2901), Vector3.new(-0.03, 1.32, 1.25) }

local function kit(): Instance
	for _, s in { game.ServerStorage, game.ReplicatedStorage } do
		local k = s:FindFirstChild("StreetPropKit", true)
		if k then return k end
	end
	error("no StreetPropKit")
end

-- the bits that go; nil when it is not this bench
local function bits(m: Instance): { BasePart }?
	if not m:IsA("Model") or m:GetAttribute("Bench26") then return nil end
	local list, rest = {}, 0
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			local c = d.Color:ToHex()
			if d:IsA("Part") and (c == IRON or c == BOLT) and d.Transparency == 0 then table.insert(list, d) else rest += 1 end
		end
	end
	return if #list == 326 and rest == 4 then list else nil
end

function F.all(): { Model }
	local found = {}
	for i, d in workspace.Yangon1to1:GetDescendants() do
		if d.Name == "Bench" and bits(d) then table.insert(found, d) end
		if i % 60000 == 0 then task.wait() end
	end
	table.insert(found, kit().Bench)
	return found
end

local function plain(p: MeshPart, name: string, color: string, material: Enum.Material, solid: boolean)
	p:ClearAllChildren()
	p.Name = name
	p.TextureID = ""
	p.Color = Color3.fromHex(color)
	p.Material = material
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = solid, solid, false
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.RenderFidelity = Enum.RenderFidelity.Automatic
	p.CastShadow = solid
end

local function hollow(d: Instance): boolean
	return (d.ClassName == "Model" or d.ClassName == "Folder") and #d:GetChildren() == 0 and #d:GetTags() == 0 and next(d:GetAttributes()) == nil
end
-- takes the empty Models out under `root` (a Model that only held empty Models is empty after them)
local function sweep(root: Instance): number
	local got, again = 0, true
	while again do
		again = false
		for _, d in root:GetDescendants() do
			if hollow(d) then
				table.insert(F.empty, { d, d.Parent })
				d.Parent = nil
				got, again = got + 1, true
			end
		end
	end
	return got
end

function F.bench(armPack: Instance, boltPack: Instance): string
	local arm = armPack:FindFirstChildWhichIsA("MeshPart", true):Clone()
	local bolt = boltPack:FindFirstChildWhichIsA("MeshPart", true):Clone()
	plain(arm, "Iron", IRON, Enum.Material.Metal, true)
	plain(bolt, "Bolts", BOLT, Enum.Material.Plastic, false)
	local list = F.all()
	local n, out, skipped = 0, 0, 0
	for i, m in list do
		local old = bits(m) :: { BasePart }
		local box, size = m:GetBoundingBox()
		local wood = 0
		for _, d in m:GetDescendants() do
			if d:IsA("UnionOperation") then
				local r = box:PointToObjectSpace(d.Position)
				if (r - WOOD[1]).Magnitude < 0.06 or (r - WOOD[2]).Magnitude < 0.06 then wood += 1 end
			end
		end
		if wood ~= 2 or (size - BOX).Magnitude > 0.05 or not old[1].Anchored then
			skipped += 1 -- (another size or shape: stays as it is)
			continue
		end
		for _, d in m:GetDescendants() do
			if d:IsA("JointInstance") or d:IsA("WeldConstraint") then
				table.insert(F.old, { d, d.Parent })
				d.Parent = nil
				out += 1
			end
		end
		for _, p in old do
			table.insert(F.old, { p, p.Parent })
			p.Parent = nil
			out += 1
		end
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") and not d.Anchored then d.Anchored = true end
		end
		local function put(t: MeshPart, mid: Vector3, s: Vector3)
			local c = t:Clone()
			c.Size = s
			c.CFrame = box * CFrame.new(mid) * TURN
			c.Parent = m
			table.insert(F.new, { c, m })
		end
		for _, x in F.ARM_X do put(arm, F.ARM_MID + Vector3.new(x, 0, 0), F.ARM_SIZE) end
		put(bolt, F.BOLT_MID, F.BOLT_SIZE)
		m:SetAttribute("Bench26", true)
		sweep(m)
		local parts = 0
		for _, d in m:GetDescendants() do if d:IsA("BasePart") then parts += 1 end end
		assert(parts == 7, m:GetFullName() .. " has " .. parts .. " parts, 7 wanted: F.undo()")
		n += 1
		if i % 10 == 0 then task.wait() end
	end
	return string.format("benches %d (skipped %d), old things out %d, new in %d", n, skipped, out, #F.new)
end

-- where the empty Models sit; never the whole map: a named empty folder there may be a script's marker
local function places(): { Instance }
	local Y = workspace.Yangon1to1
	local list = { game.ServerStorage.VenueKit, Y.Parks.KabarAyeLakeside }
	for _, d in Y.Landmarks:GetDescendants() do
		if d.Name == "SuitePiano" then table.insert(list, d) end
	end
	return list
end
function F.empties(only: boolean?): string
	local n, res = 0, {}
	for _, root in places() do
		local got = 0
		if only then
			for _, d in root:GetDescendants() do if hollow(d) then got += 1 end end
		else
			got = sweep(root)
		end
		n += got
		table.insert(res, root.Name .. " " .. got)
		task.wait()
	end
	return n .. " empty things: " .. table.concat(res, ", ")
end

function F.look(): string
	return #F.all() .. " benches with the kit's, " .. F.empties(true)
end

function F.undo()
	for _, x in F.new do x[1]:Destroy() x[2]:SetAttribute("Bench26", nil) end
	for i = #F.old, 1, -1 do F.old[i][1].Parent = F.old[i][2] end
	for i = #F.empty, 1, -1 do F.empty[i][1].Parent = F.empty[i][2] end
	F.old, F.new, F.empty = {}, {}, {}
end

return F
