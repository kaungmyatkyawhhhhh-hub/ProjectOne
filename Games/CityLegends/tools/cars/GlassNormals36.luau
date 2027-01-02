--!nocheck
--[[ GlassNormals36 (Studio, Edit; 2 Jan 2027). Bright jagged teeth along the edges of side windows (G20 and others): the model's normals lean over at the rim,
so dark glass mirrors the sky there. This gives every corner a new normal from the faces around it that lie within 35 degrees.
	local G = loadstring(source)()   G.fix(meshPart)   -- uploads one mesh, keeps size, place and picture ]]
local A, G = game:GetService("AssetService"), {}
function G.fix(d)
	local em = A:CreateEditableMeshAsync(d.MeshContent, { FixedSize = false })
	local lo, hi, at, faces = Vector3.one * 1e9, Vector3.one * -1e9, {}, {}
	local function key(p) return string.format("%d,%d,%d", math.round(p.X * 2000), math.round(p.Y * 2000), math.round(p.Z * 2000)) end
	local sc = d.Size / d.MeshSize:Max(Vector3.one * 1e-6) -- keys in real studs
	for _, f in em:GetFaces() do
		local v, p = em:GetFaceVertices(f), {}
		for i = 1, 3 do p[i] = em:GetPosition(v[i]) lo, hi = lo:Min(p[i]), hi:Max(p[i]) end
		local n = (p[2] - p[1]):Cross(p[3] - p[1])
		if n.Magnitude > 0 then
			local e = { f = f, n = n, u = n.Unit, k = { key(p[1] * sc), key(p[2] * sc), key(p[3] * sc) } }
			table.insert(faces, e)
			for i = 1, 3 do at[e.k[i]] = at[e.k[i]] or {} table.insert(at[e.k[i]], e) end
		end
	end
	local made = {}
	for c, e in faces do
		local ids = {}
		for i = 1, 3 do
			local s = Vector3.zero
			for _, o in at[e.k[i]] do if o.u:Dot(e.u) > 0.82 then s += o.n end end
			s = s.Unit
			local k = string.format("%.2f,%.2f,%.2f", s.X, s.Y, s.Z)
			made[k] = made[k] or em:AddNormal(s)
			ids[i] = made[k]
		end
		em:SetFaceNormals(e.f, ids)
		if c % 2000 == 0 then task.wait() end
	end
	em:RemoveUnused()
	local mid = (lo + hi) / 2
	for _, v in em:GetVertices() do em:SetPosition(v, em:GetPosition(v) - mid) end
	local res, id = A:CreateAssetAsync(em, Enum.AssetType.Mesh, { Name = "car glass", Description = "car glass", CreatorId = 33151111, CreatorType = Enum.AssetCreatorType.Group })
	assert(res == Enum.CreateAssetResult.Success, tostring(res))
	em:Destroy()
	local n = A:CreateMeshPartAsync(Content.fromAssetId(id), { CollisionFidelity = d.CollisionFidelity, RenderFidelity = Enum.RenderFidelity.Precise })
	local s, cf, t = d.Size, d.CFrame, d.TextureID
	d:SetAttribute("GlassWas", d.MeshId)
	d:ApplyMesh(n)
	d.Size, d.CFrame, d.TextureID = s, cf, t
	return id
end
return G
