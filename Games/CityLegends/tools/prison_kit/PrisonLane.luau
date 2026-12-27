--[[
	PrisonLane (Studio, Edit; 27 Dec 2026): the square between the Myanmar Centre and the prison's west wall. Every new player lands here
	from the cable and gets into the first car. Seen by day: a cut-off piece of an old road with its kerbs lay on the square, and the
	paving of the ground came through the square's own stones.
	L.stub()      the piece of road (100 triangles in three meshes of Roads.Meshes.Cell_22x18) and its boxes out; old mesh ids in OldLaneMesh
	L.ground()    the ground under the square's stones 1.4 studs lower, wherever a box of the square covers it
	L.lamps()     floodlights on the posts of the west wall (PrisonKit's LampHead / LampGlass), lit at night
	L.back()      the three meshes from before (boxes and ground: not)
]]
local AS = game:GetService("AssetService")
local CollectionService = game:GetService("CollectionService")
local map = workspace.Yangon1to1
local F = CFrame.fromMatrix(Vector3.new(35546.8125, 35.9, 27792.5781), Vector3.new(0.784428239, 0, 0.620219648), Vector3.yAxis, Vector3.new(-0.620219648, 0, 0.784428239)) -- (PrisonData.Frame)
local LO, HI = Vector3.new(-498, -8, 270), Vector3.new(-430, 14, 312)
local cell = map.Roads.Meshes.Cell_22x18
local L = {}

local function swap(p: MeshPart, id: string)
	local cf, size = p.CFrame, p.Size
	local new = AS:CreateMeshPartAsync(Content.fromUri(id), { CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity })
	p:ApplyMesh(new)
	p.Size, p.CFrame = size, cf
end
local function inBox(q: Vector3): boolean
	return q.X > LO.X and q.X < HI.X and q.Y > LO.Y and q.Y < HI.Y and q.Z > LO.Z and q.Z < HI.Z
end

function L.stub(): string
	local out = {}
	for _, name in { "RMeshK", "RMeshRC", "RMeshP" } do
		local p = cell[name]
		local em = AS:CreateEditableMeshAsync(Content.fromUri(p.MeshId))
		local s, cf = p.Size / p.MeshSize, F:Inverse() * p.CFrame
		local lo, hi, gone = Vector3.one * math.huge, Vector3.one * -math.huge, {}
		for _, v in em:GetVertices() do
			local q = em:GetPosition(v)
			lo, hi = lo:Min(q), hi:Max(q)
		end
		for _, f in em:GetFaces() do
			local sum = Vector3.zero
			for _, v in em:GetFaceVertices(f) do
				sum += cf * (em:GetPosition(v) * s) / 3
			end
			if inBox(sum) then
				table.insert(gone, f)
			end
		end
		if #gone > 0 and #gone < 90 then
			for _, f in gone do
				em:RemoveFace(f)
			end
			em:RemoveUnused()
			for _, c in { lo, hi } do -- (two hair-thin triangles keep the mesh's box, so size and place stay)
				local d = if c == lo then 1 else -1
				em:AddTriangle(em:AddVertex(c), em:AddVertex(c + Vector3.new(0.002 * d, 0, 0)), em:AddVertex(c + Vector3.new(0, 0.002 * d, 0)))
			end
			local res, id = AS:CreateAssetAsync(em, Enum.AssetType.Mesh, { Name = "Road " .. name .. " 22x18", Description = "Road", CreatorId = 33151111, CreatorType = Enum.AssetCreatorType.Group })
			assert(res == Enum.CreateAssetResult.Success, "upload: " .. tostring(res))
			if not p:GetAttribute("OldLaneMesh") then
				p:SetAttribute("OldLaneMesh", p.MeshId)
			end
			local was = p.MeshSize
			swap(p, "rbxassetid://" .. id)
			table.insert(out, ("%s %d out, mesh %d, box %s -> %s"):format(name, #gone, id, tostring(was), tostring(p.MeshSize)))
		else
			table.insert(out, name .. " left alone: " .. #gone)
		end
		em:Destroy()
	end
	local n = 0
	for _, b in map.Roads.Collide:GetChildren() do
		if b:IsA("BasePart") and inBox(F:PointToObjectSpace(b.Position)) and math.max(b.Size.X, b.Size.Z) < 60 then
			table.insert(out, "box out " .. tostring(b.Size) .. " at " .. tostring(F:PointToObjectSpace(b.Position)))
			b:Destroy()
			n += 1
		end
	end
	return table.concat(out, "\n") .. "\n" .. n .. " boxes"
end

function L.back(): string
	for _, name in { "RMeshK", "RMeshRC", "RMeshP" } do
		local old = cell[name]:GetAttribute("OldLaneMesh")
		if old then
			swap(cell[name], old)
			cell[name]:SetAttribute("OldLaneMesh", nil)
		end
	end
	return "back"
end

local function rays()
	local stones, soil = RaycastParams.new(), RaycastParams.new()
	stones.FilterType, soil.FilterType = Enum.RaycastFilterType.Include, Enum.RaycastFilterType.Include
	stones.FilterDescendantsInstances, soil.FilterDescendantsInstances = { map.Landmarks.MyanmarCentre.Collide }, { workspace.Terrain }
	return stones, soil
end
-- how many spots of the square have ground less than `gap` under the stones, or over them
function L.look(gap: number): (number, string)
	local stones, soil = rays()
	local n, worst, at = 0, -99, nil
	for x = -560, -428, 2 do
		for z = 60, 420, 2 do
			local from = F:PointToWorldSpace(Vector3.new(x, 8, z))
			local a, b = workspace:Raycast(from, Vector3.new(0, -14, 0), stones), workspace:Raycast(from, Vector3.new(0, -14, 0), soil)
			if a and b and a.Position.Y < from.Y - 1 and b.Position.Y > a.Position.Y - gap then
				n += 1
				if b.Position.Y - a.Position.Y > worst then
					worst, at = b.Position.Y - a.Position.Y, Vector3.new(x, 0, z)
				end
			end
		end
	end
	return n, ("%d spots, worst %.2f at %s"):format(n, worst, tostring(at))
end
function L.ground(): string
	local stones, soil = rays()
	local n = 0
	for x = -560, -428, 2 do
		for z = 60, 420, 2 do
			local from = F:PointToWorldSpace(Vector3.new(x, 8, z))
			local a, b = workspace:Raycast(from, Vector3.new(0, -14, 0), stones), workspace:Raycast(from, Vector3.new(0, -14, 0), soil)
			-- (the ground is drawn up to 1 stud higher than it was dug)
			if a and b and a.Position.Y < from.Y - 1 and b.Position.Y > a.Position.Y - 0.6 then
				-- all four corners under the stones too: the edge of the square keeps its ground
				local all = true
				for dx = -3, 3, 6 do
					for dz = -3, 3, 6 do
						all = all and workspace:Raycast(from + Vector3.new(dx, 0, dz), Vector3.new(0, -14, 0), stones) ~= nil
					end
				end
				if all then
					workspace.Terrain:FillBlock(CFrame.new(from.X, a.Position.Y - 1.4 + 3, from.Z), Vector3.new(4, 6, 4), Enum.Material.Air)
					n += 1
				end
			end
		end
	end
	return n .. " spots dug"
end

-- the posts of the west wall (plan x -430, every 20): a floodlight on every second one, looking down on the square
function L.lamps(): string
	local kit, home = game.ReplicatedStorage.PrisonKit, map.Prison.Shell
	for _, d in home:GetChildren() do
		if d.Name:match("^WallLamp") or d.Name:match("^LandLamp") then
			d:Destroy()
		end
	end
	local out = {}
	-- one lamp: size, where it hangs, how it looks down, its light (angle, range, brightness, colour)
	local function lamp(first: string, i: any, k: number, aim: CFrame, light: { any })
		for _, name in { "LampHead", "LampGlass" } do
			local p = kit[name]:Clone()
			p.Name = first .. name:sub(5) .. i
			local off = p:GetAttribute("Off") or CFrame.identity
			p.Size *= k
			p.CFrame = aim * (CFrame.new(off.Position * k) * off.Rotation)
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Parent = home
			if name == "LampGlass" then
				CollectionService:AddTag(p, "LampGlow")
			end
		end
		local h = Instance.new("Part")
		h.Name, h.Size, h.CFrame, h.Transparency = first .. "Light" .. i, Vector3.new(0.4, 0.4, 0.4), aim * CFrame.new(0, 0, -1.3), 1
		h.Anchored, h.CanCollide, h.CanQuery, h.CanTouch, h.CastShadow = true, false, false, false, false
		local s = Instance.new("SpotLight")
		s.Face, s.Angle, s.Range, s.Brightness, s.Color, s.Shadows = Enum.NormalId.Front, light[1], light[2], light[3], light[4], false
		for _, t in { "LODLight", "PrisonLight", "DayOff" } do
			s:AddTag(t)
		end
		s.Parent = h
		h.Parent = home
		table.insert(out, first .. i)
	end
	for i, z in L.posts or { 120, 160, 200, 240, 280 } do -- (on the wall's outside, over its cap: the wire stays under them)
		lamp("WallLamp", i, 0.42, F * CFrame.new(-432.4, 19.5, z) * CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(math.rad(-40), 0, 0), { 120, 60, 3, Color3.fromRGB(236, 242, 255) })
	end
	-- on the pole where the cable ends: you land in its light, your car stands in it (seen in a Play at night, 27 Dec)
	lamp("LandLamp", "", 0.36, F * CFrame.new(-486.6, 13.2, 156) * CFrame.Angles(0, math.rad(-90), 0) * CFrame.Angles(math.rad(-55), 0, 0), { 150, 46, 2.2, Color3.fromRGB(255, 236, 206) })
	return "lamps at " .. table.concat(out, " ")
end
return L
