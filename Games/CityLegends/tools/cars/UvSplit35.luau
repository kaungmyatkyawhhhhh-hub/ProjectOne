--!nocheck
--[[ UvSplit35 (Studio, Edit). NOT RUN IN STUDIO YET. Takes the faces of a part that all sit on one dot of its picture (plain leather) out into a part of its own, so
they can wear a MaterialVariant. No vertex moves, no face is lost. Made after tools/cars/CarFix27.luau (pieceOf, upload).
	local S = loadstring(source)()
	S.check(model)   counts only. Must be near the numbers in ROWS (parts cut by the doors add up over body and doors)
	S.run(model)     cuts and uploads two meshes per part (group); prints one line per part
	S.undo(model)    old mesh back, piece away
model = the car's model; do <id>@doors too if it has parts of these names. Start with ONE part: S.run(model, "SteeringWheel_t20"). ]]
local AS = game:GetService("AssetService")
local GROUP = 33151111
local LEATHER = { 0.002, 0.31, 0.13, 0.37 } -- x0, y0, x1, y1 of the picture from its upper left corner
local PIC = "109217765664719" -- only parts that wear this picture (the wheel has several parts of one name)
local ROWS = {
	Body_Cabin_p1 = { uv = LEATHER, pic = PIC, faces = 9253, variant = "CL_LuxNappa", colour = { 41, 42, 45 } },
	Body_Cabin_p2 = { uv = LEATHER, pic = PIC, faces = 13214, variant = "CL_LuxNappa", colour = { 41, 42, 45 } },
	Body_Cabin_p3 = { uv = LEATHER, pic = PIC, faces = 15271, variant = "CL_LuxNappa", colour = { 41, 42, 45 } },
	Body_Cabin_p4 = { uv = LEATHER, pic = PIC, faces = 8042, variant = "CL_LuxNappa", colour = { 41, 42, 45 } },
	SteeringWheel_t20 = { uv = LEATHER, pic = PIC, faces = 3726, variant = "CL_LuxNappa", colour = { 41, 42, 45 } },
	-- toyoka_lc300: loose pieces whose middle lies in the lowest 34% of the part's box = floor carpet (the part's own Y must point up)
	Body_Fabric = { low = 0.343, faces = 2213, variant = "CL_LuxPile", colour = { 150, 137, 118 } },
}
local S = {}

local function choose(em, row)
	local yes, no = {}, {}
	if row.uv then
		local b = row.uv
		for _, f in em:GetFaces() do
			local us, mx, my = {}, 0, 0
			for _, id in em:GetFaceUVs(f) do
				local u = em:GetUV(id)
				table.insert(us, u)
				mx += u.X / 3
				my += u.Y / 3
			end
			local ok = #us == 3
			for _, u in us do
				local x, y = u.X - math.floor(mx), u.Y - math.floor(my)
				if x < b[1] or x > b[3] or y < b[2] or y > b[4] then ok = false end
			end
			table.insert(if ok then yes else no, f)
		end
		return yes, no
	end
	local lo, hi, root, at = math.huge, -math.huge, {}, {}
	local function find(a)
		while root[a] ~= a do
			root[a] = root[root[a]]
			a = root[a]
		end
		return a
	end
	for _, v in em:GetVertices() do
		local p = em:GetPosition(v)
		lo, hi = math.min(lo, p.Y), math.max(hi, p.Y)
	end
	local grid = (hi - lo) / 6000
	for _, v in em:GetVertices() do
		local p = em:GetPosition(v)
		local key = string.format("%.0f %.0f %.0f", p.X / grid, p.Y / grid, p.Z / grid)
		at[key] = at[key] or v
		root[v] = at[key]
	end
	local faces = em:GetFaces()
	for _, f in faces do
		local t = em:GetFaceVertices(f)
		root[find(t[2])] = find(t[1])
		root[find(t[3])] = find(t[1])
	end
	local low, high = {}, {}
	for _, f in faces do
		local t = em:GetFaceVertices(f)
		local r = find(t[1])
		for _, v in t do
			local y = em:GetPosition(v).Y
			low[r], high[r] = math.min(low[r] or y, y), math.max(high[r] or y, y)
		end
	end
	for _, f in faces do
		local r = find(em:GetFaceVertices(f)[1])
		table.insert(if ((low[r] + high[r]) / 2 - lo) / (hi - lo) < row.low then yes else no, f)
	end
	return yes, no
end

-- the faces as a mesh of their own in the part's own size, round its own middle
local function pieceOf(em, p, faces)
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, v in em:GetVertices() do
		local q = em:GetPosition(v)
		lo, hi = lo:Min(q), hi:Max(q)
	end
	local size, mid = hi - lo, (lo + hi) / 2
	local k = Vector3.new(p.Size.X / math.max(size.X, 1e-6), p.Size.Y / math.max(size.Y, 1e-6), p.Size.Z / math.max(size.Z, 1e-6))
	local new, vs, ns, us = AS:CreateEditableMesh(), {}, {}, {}
	local a, z = Vector3.one * math.huge, Vector3.one * -math.huge
	for i, f in faces do
		local t, nn, uu, V, N, U = em:GetFaceVertices(f), em:GetFaceNormals(f), em:GetFaceUVs(f), {}, {}, {}
		for j, v in t do
			if not vs[v] then
				local q = (em:GetPosition(v) - mid) * k
				a, z = a:Min(q), z:Max(q)
				vs[v] = new:AddVertex(q)
			end
			ns[nn[j]] = ns[nn[j]] or new:AddNormal(em:GetNormal(nn[j]))
			us[uu[j]] = us[uu[j]] or new:AddUV(em:GetUV(uu[j]))
			V[j], N[j], U[j] = vs[v], ns[nn[j]], us[uu[j]]
		end
		local made = new:AddTriangle(V[1], V[2], V[3])
		new:SetFaceNormals(made, N)
		new:SetFaceUVs(made, U)
		if i % 3000 == 0 then task.wait() end
	end
	new:RemoveUnused()
	local m = (a + z) / 2
	for _, v in new:GetVertices() do new:SetPosition(v, new:GetPosition(v) - m) end
	return new, m, (z - a):Max(Vector3.one * 0.001)
end

local function upload(em, name, like)
	local res, id = AS:CreateAssetAsync(em, Enum.AssetType.Mesh, { Name = name, Description = "car part", CreatorId = GROUP, CreatorType = Enum.AssetCreatorType.Group })
	assert(res == Enum.CreateAssetResult.Success, tostring(res))
	return AS:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. id), { CollisionFidelity = like.CollisionFidelity, RenderFidelity = like.RenderFidelity })
end

local function each(model, only, fn)
	for _, p in model:GetDescendants() do
		local row = ROWS[p.Name]
		if not row or not p:IsA("MeshPart") or only and p.Name ~= only or p:GetAttribute("Piece35") then continue end
		local s = p:FindFirstChildOfClass("SurfaceAppearance")
		if row.pic and not string.find(p.TextureID .. (if s then s.ColorMap else ""), row.pic, 1, true) then continue end
		fn(p, row)
	end
end

function S.check(model, only)
	each(model, only, function(p, row)
		local yes, no = choose(AS:CreateEditableMeshAsync(p.MeshContent), row)
		print(p:GetFullName(), "to take", #yes, "stay", #no, "| offline copy", row.faces)
	end)
end

function S.run(model, only)
	local list = {}
	each(model, only, function(p, row) if not p:GetAttribute("OldMesh35") then table.insert(list, { p, row }) end end)
	for _, e in list do
		local p, row = e[1], e[2]
		local em = AS:CreateEditableMeshAsync(p.MeshContent)
		local yes, no = choose(em, row)
		if #yes == 0 or #no == 0 then print(p.Name, "left alone", #yes, #no) continue end
		local m1, at1, s1 = pieceOf(em, p, yes)
		local m2, at2, s2 = pieceOf(em, p, no)
		local a, b = upload(m1, p.Name .. "_plain", p), upload(m2, p.Name .. "_rest", p) -- (both first: a failed upload leaves the part as it was)
		local cf, size = p.CFrame, p.Size
		local n = p:Clone()
		for _, c in n:GetChildren() do if c:IsA("SurfaceAppearance") then c:Destroy() end end
		n:ApplyMesh(a)
		n.TextureID, n.Size, n.CFrame = "", s1, cf * CFrame.new(at1)
		n.Material, n.MaterialVariant, n.Color = Enum.Material.SmoothPlastic, row.variant, Color3.fromRGB(row.colour[1], row.colour[2], row.colour[3])
		n:SetAttribute("Piece35", true)
		p:SetAttribute("OldMesh35", p.MeshId)
		p:SetAttribute("OldSize35", size)
		p:SetAttribute("OldMid35", at2)
		local tex = p.TextureID
		p:ApplyMesh(b)
		p.TextureID, p.Size, p.CFrame = tex, s2, cf * CFrame.new(at2)
		n.Parent = p.Parent
		print(p.Name, "done", #yes, #no)
	end
end

function S.undo(model)
	for _, p in model:GetDescendants() do
		if p:GetAttribute("Piece35") then p:Destroy() continue end
		local old = p:GetAttribute("OldMesh35")
		if not old then continue end
		local tex, cf = p.TextureID, p.CFrame * CFrame.new(-p:GetAttribute("OldMid35"))
		p:ApplyMesh(AS:CreateMeshPartAsync(Content.fromUri(old), { CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }))
		p.TextureID, p.Size, p.CFrame = tex, p:GetAttribute("OldSize35"), cf
		for _, k in { "OldMesh35", "OldSize35", "OldMid35" } do p:SetAttribute(k, nil) end
	end
end
return S
