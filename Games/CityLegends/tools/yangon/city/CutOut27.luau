--[[
	CutOut27 (Studio, Edit; 27 Dec 2026): two mesh repairs seen in the trailer film.
	C.sedona()  the road fence of the Sedona ran through its corner sign: pillars stood in front of the red letters. The fence's faces
	            along the sign wall go out (the wall itself is the fence there).
	C.glass()   the prison hall's skylight and windows glowed like noon at night: their inside faces (blue) become a piece of their own,
	            GlassIn, with attribute NightColor (client/WorldFx). The outside keeps its warm lit windows.
	C.back()    the old meshes again (attribute OldMesh27)
]]
local AS = game:GetService("AssetService")
local map = workspace.Yangon1to1
local C = {}

local function upload(em, name: string): string
	local res, id = AS:CreateAssetAsync(em, Enum.AssetType.Mesh, { Name = name, Description = name, CreatorId = 33151111, CreatorType = Enum.AssetCreatorType.Group })
	assert(res == Enum.CreateAssetResult.Success, "upload: " .. tostring(res))
	return "rbxassetid://" .. id
end
-- a copy of p's mesh without the faces `out` says yes to; the box stays as it was
local function without(p: MeshPart, out: (Vector3, string, number) -> boolean, name: string): (string, number, number)
	local em = AS:CreateEditableMeshAsync(Content.fromUri(p.MeshId))
	local s = p.Size / p.MeshSize
	local lo, hi, gone, all = Vector3.one * math.huge, Vector3.one * -math.huge, {}, em:GetFaces()
	for _, v in em:GetVertices() do
		local q = em:GetPosition(v)
		lo, hi = lo:Min(q), hi:Max(q)
	end
	for _, f in all do
		local sum, first, long = Vector3.zero, nil, 0
		for _, v in em:GetFaceVertices(f) do
			local at = p.CFrame * (em:GetPosition(v) * s)
			sum += at / 3
			first = first or at
			long = math.max(long, (at - first).Magnitude)
		end
		local cs = em:GetFaceColors(f)
		if out(sum, cs[1] and em:GetColor(cs[1]):ToHex() or "", long) then
			table.insert(gone, f)
		end
	end
	for _, f in gone do
		em:RemoveFace(f)
	end
	em:RemoveUnused()
	for _, c in { lo, hi } do -- (two hair-thin triangles keep the mesh's box, so size and place stay)
		local d = if c == lo then 1 else -1
		em:AddTriangle(em:AddVertex(c), em:AddVertex(c + Vector3.new(0.002 * d, 0, 0)), em:AddVertex(c + Vector3.new(0, 0.002 * d, 0)))
	end
	local id = upload(em, name)
	em:Destroy()
	return id, #gone, #all
end
local function swap(p: MeshPart, id: string)
	local cf, size = p.CFrame, p.Size
	if not p:GetAttribute("OldMesh27") then
		p:SetAttribute("OldMesh27", p.MeshId)
	end
	p:ApplyMesh(AS:CreateMeshPartAsync(Content.fromUri(id), { CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }))
	p.Size, p.CFrame = size, cf
end

function C.sedona(): string
	local p = map.Landmarks.Sedona.Meshes.MUW
	local sign
	for _, c in map.Landmarks.Sedona.Collide:GetChildren() do
		if (c.Position - Vector3.new(34775.55, 53.96, 26413.12)).Magnitude < 0.3 then
			sign = c
		end
	end
	local id, n, all = without(p, function(at)
		local q = sign.CFrame:PointToObjectSpace(at)
		return math.abs(q.X) < 9.3 and math.abs(q.Z) < 3 and math.abs(q.Y) < 6
	end, "Sedona fence")
	swap(p, id)
	return ("fence: %d of %d faces out, %s"):format(n, all, id)
end
-- the two fence pillars in front of the letters are in the group SED, with the long cap of the sign wall (that stays)
function C.pillars(): string
	local home = map.Landmarks.Sedona
	local p, sign
	for _, c in home.Meshes:GetChildren() do -- (two parts have this name)
		if c.Name == "SED" and c.MeshId:find("122318295900132") then
			p = c
		end
	end
	for _, c in home.Collide:GetChildren() do
		if (c.Position - Vector3.new(34775.55, 53.96, 26413.12)).Magnitude < 0.3 then
			sign = c
		end
	end
	local id, n, all = without(p, function(at, _, long)
		local q = sign.CFrame:PointToObjectSpace(at)
		return math.abs(q.X) < 8.4 and math.abs(q.Z) < 3 and math.abs(q.Y) < 6 and long < 9
	end, "Sedona walls")
	swap(p, id)
	return ("pillars: %d of %d faces out, %s"):format(n, all, id)
end

local INSIDE = { ["84a8bc"] = true, ["708fa0"] = true }
function C.glass(): string
	local out = {}
	for _, p in map.Prison.Shell:GetChildren() do
		if p.Name == "GlassLit" and p:IsA("MeshPart") and not p:GetAttribute("OldMesh27") then
			local inside, a, all = without(p, function(_, hex) return not INSIDE[hex:lower()] end, "Prison glass inside")
			local outside, b = without(p, function(_, hex) return INSIDE[hex:lower()] == true end, "Prison glass outside")
			if a < all and b > 0 then
				local q = p:Clone()
				swap(q, inside)
				q:SetAttribute("OldMesh27", nil)
				q.Name = "GlassIn"
				q:SetAttribute("NightColor", Color3.fromRGB(78, 72, 78))
				q.Parent = p.Parent
				swap(p, outside)
			end
			table.insert(out, ("%s: %d faces, %d inside -> %s, %s"):format(tostring(p.Position), all, b, inside, outside))
		end
	end
	return table.concat(out, "\n")
end

function C.back(): string
	local n = 0
	local list = map.Landmarks.Sedona.Meshes:GetChildren()
	table.move(map.Prison.Shell:GetChildren(), 1, 999, #list + 1, list)
	for _, p in list do
		local old = p:GetAttribute("OldMesh27")
		if p.Name == "GlassIn" then
			p:Destroy()
		elseif old then
			swap(p, old)
			p:SetAttribute("OldMesh27", nil)
			n += 1
		end
	end
	return n .. " back"
end
return C
