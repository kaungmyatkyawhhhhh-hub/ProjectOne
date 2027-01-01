--!nocheck
--[[ UvSplit35b (Studio, Edit). UvSplit35 for the next six cars: same check / run / undo, but a car has its own rows and ONE part can be cut into
several pieces (first row that fits a face takes it; what no row wants stays in the part).
	local S = loadstring(source)()
	S.check(model)   counts only: must be near `faces` (offline copy: door R, door L, body, in no fixed order)
	S.run(model)     cuts and uploads; S.run(model, "SteeringWheel_t17") for one part
	S.undo(model)
model = the car's model; do <id>@doors too. CabinMat35: M.split = this.
A row: uv = box in the picture from its upper left corner (0 to 1), above = only loose pieces whose middle is higher than this (studs, 0 = middle of the car),
pieces = loose pieces by their middle (studs: right, up, back; 0 = middle of the car), pic = only parts wearing this picture (OFFLINE id, can be stale: check it first). ]]
local AS = game:GetService("AssetService")
local GROUP = 33151111
local ROWS = {
	bugotti_chiron = {
		Body_ChironMI_Cabin1 = {
			{ uv = { 0.4052, -0.001, 0.4698, 0.0323 }, above = 1.1, faces = { 0, 683 }, variant = "CL_CabinPiano", colour = { 74, 75, 79 } }, -- mirror shell: brushed metal would smear on this round shape
			{ uv = { 0.4052, -0.001, 0.4698, 0.0323 }, faces = { 520, 7443 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- the milled spine, vent rings, door pulls: aluminium
		},
		SteeringWheel_t16 = {
			{ uv = { 0.4052, -0.001, 0.4698, 0.0323 }, pic = "123947387778214", faces = { 4079, 873 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- spokes
			{ uv = { 0.9677, -0.001, 1.001, 0.0323 }, pic = "123947387778214", faces = { 0, 1143 }, variant = "CL_LuxNappa", colour = { 181, 128, 90 } }, -- grips and centre
		},
	},
	bugotti_veyron = {
		Body_smooth_metal_cp = {
			{ pieces = { { 0, 0.669, 0.771 }, { -0.008, 0.673, 0.765 } }, faces = { 0, 0, 192 }, variant = "CL_LuxLining", colour = { 150, 150, 152 } }, -- raised letters of the maker's sign behind the seats: same cloth as the wall, so they fade
			{ uv = { 0.9209, -0.001, 0.9541, 0.0323 }, faces = { 847, 1061, 8812 }, variant = "CL_LuxSatin", colour = { 118, 119, 123 } }, -- bezels, vents, handles; the black swatches (outside) stay
		},
		SteeringWheel_t13 = {
			{ uv = { 0.9209, -0.001, 0.9541, 0.0323 }, pic = "90147790194404", faces = { 3058 }, variant = "CL_LuxSatin", colour = { 118, 119, 123 } }, -- spokes
		},
	},
	audy_r8 = {
		SteeringWheel_t17 = {
			{ uv = { 0.0146, 0.9834, 0.0479, 1.001 }, pic = "108078589554023", faces = { 7112 }, variant = "CL_LuxNappa", colour = { 36, 37, 39 } },
		},
		Body_Cabin_p1 = {
			{ uv = { 0.0146, 0.9834, 0.0323, 1.001 }, above = 1.2, faces = { 0, 0, 374 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- roof lining
			{ uv = { 0.0302, 0.9834, 0.0479, 1.001 }, faces = { 142, 89, 2955 }, variant = "CL_LuxNappa", colour = { 36, 37, 39 } }, -- dash, console
			{ uv = { 0.1396, 0.9677, 0.251, 1.001 }, faces = { 201, 220, 80 }, variant = "CL_LuxNappa", colour = { 36, 37, 39 } }, -- door cards
			{ uv = { -0.001, -0.001, 0.0166, 0.0166 }, faces = { 0, 189, 574 }, variant = "CL_LuxSatin", colour = { 74, 75, 79 } }, -- bezels
			{ uv = { 0.0146, 0.9834, 0.0323, 1.001 }, faces = { 480, 771, 5506 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- vents, stalks, switch blocks
		},
		Body_Cabin_p2 = {
			{ uv = { 0.0146, 0.9834, 0.0323, 1.001 }, above = 1.2, faces = { 0, 0, 267 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- roof lining
			{ uv = { 0.0302, 0.9834, 0.0479, 1.001 }, faces = { 2, 0, 2059 }, variant = "CL_LuxNappa", colour = { 36, 37, 39 } }, -- dash, console
			{ uv = { 0.1396, 0.9677, 0.251, 1.001 }, faces = { 799, 822, 0 }, variant = "CL_LuxNappa", colour = { 36, 37, 39 } }, -- door cards
			{ uv = { -0.001, -0.001, 0.0166, 0.0166 }, faces = { 0, 0, 0 }, variant = "CL_LuxSatin", colour = { 74, 75, 79 } }, -- bezels
			{ uv = { 0.0146, 0.9834, 0.0323, 1.001 }, faces = { 844, 1167, 2388 }, variant = "CL_LuxNappa", colour = { 36, 37, 39 } }, -- door tops and pillars
			{ uv = { 0.74, 0.73, 0.95, 0.945 }, faces = { 0, 0, 3545 }, variant = "CL_LuxNappa", colour = { 36, 37, 39 } }, -- seat covers
		},
	},
	lambrini_svj = {
		Body_A_PLAS_BLACK = {
			{ pieces = { { -1.12, -0.22, -0.13 }, { 1.12, -0.22, -0.13 }, { -1.12, 1.13, 0.98 }, { 1.12, 1.13, 0.98 }, { 0, 0.13, -1.26 } }, faces = { 0, 0, 6376 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- seats, dash, console, roof: black suede
		},
		SteeringWheel_t10 = {
			{ pieces = { { -1.12, 0.41, -1.25 } }, faces = { 1897, 0 }, variant = "CL_LuxNappa", colour = { 38, 38, 40 } }, -- rim and spokes
		},
		Body_MAT_Details_INT_023 = {
			{ uv = { 0.9667, 0.623, 1.001, 0.6583 }, faces = { 15, 24, 521 }, variant = "CL_LuxNappa", colour = { 38, 38, 40 } }, -- glove box band, screen hood
			{ pieces = { { 0, 0.148, -2.642 } }, faces = { 0, 0, 4 }, variant = "CL_LuxNappa", colour = { 38, 38, 40 } }, -- flat sign on the glove box (the maker's script on the real car)
			{ pieces = { { -1.125, 1.155, 0.9 }, { 1.125, 1.155, 0.9 } }, faces = { 0, 0, 12 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- flat panel on the head rests (the maker's shield on the real car)
		},
	},
	dearb_focus_rs = {
		Body_Leather_p1 = {
			{ uv = { 0.5302, -0.001, 0.5635, 0.0323 }, faces = { 480 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.6552, -0.001, 0.6885, 0.0323 }, faces = { 21 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet under the pedals
			{ uv = { 0.1552, -0.001, 0.1885, 0.0323 }, faces = { 8655 }, variant = "CL_CabinHard", colour = { 36, 36, 38 } }, -- dash, front doors
			{ uv = { 0.624, -0.001, 0.6573, 0.0323 }, faces = { 3123 }, variant = "CL_CabinHard", colour = { 36, 36, 38 } }, -- lower dash and doors
		},
		Body_Leather_p2 = {
			{ uv = { 0.5302, -0.001, 0.5635, 0.0323 }, faces = { 1584 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.1552, -0.001, 0.1885, 0.0323 }, faces = { 1805 }, variant = "CL_CabinHard", colour = { 36, 36, 38 } }, -- console
			{ uv = { 0.624, -0.001, 0.6573, 0.0323 }, faces = { 6716 }, variant = "CL_CabinHard", colour = { 36, 36, 38 } }, -- door cards
		},
		Body_Leather3 = {
			{ uv = { 0.6552, -0.001, 0.6885, 0.0323 }, above = 1, faces = { 1264 }, variant = "CL_LuxLining", colour = { 44, 44, 46 } }, -- roof lining
			{ uv = { 0.6552, -0.001, 0.6885, 0.0323 }, faces = { 482 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- floor
		},
		Body_Cabin_p1 = {
			{ uv = { 0.5615, -0.001, 0.5948, 0.0323 }, faces = { 419 }, variant = "CL_LuxSatin", colour = { 74, 75, 79 } }, -- vent rings, handles, gear knob: white plastic before
		},
		Body_Cabin_p2 = {
			{ uv = { 0.5615, -0.001, 0.5948, 0.0323 }, faces = { 931 }, variant = "CL_LuxSatin", colour = { 74, 75, 79 } }, -- vent rings, handles, gear knob: white plastic before
		},
		Body_Cabin_p3 = {
			{ uv = { 0.5615, -0.001, 0.5948, 0.0323 }, faces = { 3693 }, variant = "CL_LuxSatin", colour = { 74, 75, 79 } }, -- vent rings, handles, gear knob: white plastic before
		},
		Body_Cabin_p4 = {
			{ uv = { 0.5615, -0.001, 0.5948, 0.0323 }, faces = { 332 }, variant = "CL_LuxSatin", colour = { 74, 75, 79 } }, -- vent rings, handles, gear knob: white plastic before
		},
		SteeringWheel_t22 = {
			{ uv = { 0.07, 0.035, 0.48, 0.2 }, pic = "112581660856802", faces = { 64, 0, 0, 0 }, variant = "CL_CabinHard", colour = { 36, 36, 38 } }, -- the maker's oval
			{ uv = { 0.624, -0.001, 0.6573, 0.0323 }, pic = "112581660856802", faces = { 0, 0, 1666, 3 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- rim
			{ uv = { 0.1552, -0.001, 0.1885, 0.0323 }, pic = "112581660856802", faces = { 0, 0, 0, 712 }, variant = "CL_CabinHard", colour = { 36, 36, 38 } }, -- column cover
			{ uv = { 0.499, -0.001, 0.5323, 0.0323 }, pic = "112581660856802", faces = { 3740, 2096, 0, 0 }, variant = "CL_CabinHard", colour = { 32, 32, 34 } }, -- hub, stalks
		},
		Body_Cabin2 = {
			{ pieces = { { -1.155, 0.444, 1.037 }, { 1.152, 0.444, 1.037 } }, faces = { 4 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- the maker's letters on the seats
			{ uv = { 0.83, 0.25, 0.89, 0.445 }, faces = { 4 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- seat maker's name
		},
	},
}
local S = {}

-- every face of the part gets the number of the first row it fits, or 0
local function choose(em, p, rows, model)
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, v in em:GetVertices() do
		local q = em:GetPosition(v)
		lo, hi = lo:Min(q), hi:Max(q)
	end
	local mid, size = (lo + hi) / 2, hi - lo
	local k = Vector3.new(p.Size.X / math.max(size.X, 1e-6), p.Size.Y / math.max(size.Y, 1e-6), p.Size.Z / math.max(size.Z, 1e-6))
	local faces, loose = em:GetFaces(), false
	for _, r in rows do loose = loose or r.above ~= nil or r.pieces ~= nil end
	local middle = {}
	if loose then -- loose pieces: points at the same place are one point
		local root, at = {}, {}
		local function find(a)
			while root[a] ~= a do
				root[a] = root[root[a]]
				a = root[a]
			end
			return a
		end
		local grid = math.max(size.X, size.Y, size.Z) / 6000
		for _, v in em:GetVertices() do
			local q = em:GetPosition(v)
			local key = string.format("%.0f %.0f %.0f", q.X / grid, q.Y / grid, q.Z / grid)
			at[key] = at[key] or v
			root[v] = at[key]
		end
		for _, f in faces do
			local t = em:GetFaceVertices(f)
			root[find(t[2])] = find(t[1])
			root[find(t[3])] = find(t[1])
		end
		local a, z = {}, {}
		for _, f in faces do
			local t = em:GetFaceVertices(f)
			local r = find(t[1])
			for _, v in t do
				local q = em:GetPosition(v)
				a[r], z[r] = (a[r] or q):Min(q), (z[r] or q):Max(q)
			end
		end
		local car = CFrame.new(model:GetBoundingBox().Position) * (model:GetPivot() - model:GetPivot().Position)
		for _, f in faces do
			local r = find(em:GetFaceVertices(f)[1])
			middle[f] = car:PointToObjectSpace(p.CFrame * (((a[r] + z[r]) / 2 - mid) * k)) * 3 -- (CarModels are in metres, the rows in studs)
		end
	end
	local out = {}
	for _, f in faces do
		out[f] = 0
		local us, mx, my = {}, 0, 0
		for _, id in em:GetFaceUVs(f) do
			local u = em:GetUV(id)
			table.insert(us, u)
			mx += u.X / 3
			my += u.Y / 3
		end
		for i, r in rows do
			local ok = true
			if r.uv then
				ok = #us == 3
				for _, u in us do
					local x, y = u.X - math.floor(mx), u.Y - math.floor(my)
					if x < r.uv[1] or x > r.uv[3] or y < r.uv[2] or y > r.uv[4] then ok = false end
				end
			end
			if ok and r.above then ok = middle[f].Y > r.above end
			if ok and r.pieces then
				ok = false
				for _, c in r.pieces do
					local d = middle[f] - Vector3.new(c[1], c[2], c[3])
					if math.max(math.abs(d.X), math.abs(d.Y), math.abs(d.Z)) < 0.06 then ok = true end
				end
			end
			if ok then
				out[f] = i
				break
			end
		end
	end
	local lists = { [0] = {} }
	for i in rows do lists[i] = {} end
	for _, f in faces do table.insert(lists[out[f]], f) end
	return lists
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
	local car = ROWS[string.gsub(model.Name, "@doors$", "")]
	if not car then return end -- (this car needs no cut)
	for _, p in model:GetDescendants() do
		local all = car[p.Name]
		if not all or not p:IsA("MeshPart") or only and p.Name ~= only or p:GetAttribute("Piece35") or p:GetAttribute("OldMesh35") then continue end
		local s = p:FindFirstChildOfClass("SurfaceAppearance")
		local wears, rows = p.TextureID .. " " .. (if s then s.ColorMap else ""), {}
		for _, r in all do if not r.pic or string.find(wears, r.pic, 1, true) then table.insert(rows, r) end end
		if #rows > 0 then fn(p, rows) end
	end
end

function S.check(model, only)
	each(model, only, function(p, rows)
		local lists = choose(AS:CreateEditableMeshAsync(p.MeshContent), p, rows, model)
		for i, r in rows do print(p:GetFullName(), r.variant, #lists[i], "| offline copy", table.concat(r.faces, " ")) end
		print(p:GetFullName(), "stay", #lists[0])
	end)
end

function S.run(model, only)
	local list = {}
	each(model, only, function(p, rows) table.insert(list, { p, rows }) end)
	for _, e in list do -- (choose all before the first cut: a cut can move the middle of the car)
		e[3] = AS:CreateEditableMeshAsync(e[1].MeshContent)
		e[4] = choose(e[3], e[1], e[2], model)
	end
	for _, e in list do
		local p, rows, em, lists = e[1], e[2], e[3], e[4]
		local made, most = {}, 1
		for i, r in rows do -- pieces with the same look become one mesh
			for j = 1, i - 1 do
				if #lists[j] > 0 and rows[j].variant == r.variant and table.concat(rows[j].colour, " ") == table.concat(r.colour, " ") then
					table.move(lists[i], 1, #lists[i], #lists[j] + 1, lists[j])
					lists[i] = {}
				end
			end
		end
		for i in rows do if #lists[i] > #lists[most] then most = i end end
		if #lists[most] == 0 then print(p.Name, "left alone") continue end
		if #lists[0] == 0 then lists[0] = { table.remove(lists[most]) } end -- the part must keep one face
		for i in rows do
			if #lists[i] == 0 then continue end
			local m, at, s = pieceOf(em, p, lists[i])
			table.insert(made, { upload(m, p.Name .. "_" .. i, p), at, s, rows[i] })
		end
		local m2, at2, s2 = pieceOf(em, p, lists[0])
		local b = upload(m2, p.Name .. "_rest", p) -- (all uploads first: a failed one leaves the part as it was)
		local cf, size, tex = p.CFrame, p.Size, p.TextureID
		for _, d in made do
			local n, row = p:Clone(), d[4]
			for _, c in n:GetChildren() do if c:IsA("SurfaceAppearance") then c:Destroy() end end
			n:ApplyMesh(d[1])
			n.TextureID, n.Size, n.CFrame = "", d[3], cf * CFrame.new(d[2])
			n.Material, n.MaterialVariant, n.Color = Enum.Material.SmoothPlastic, row.variant, Color3.fromRGB(row.colour[1], row.colour[2], row.colour[3])
			n:SetAttribute("Piece35", true)
			d[5] = n
		end
		p:SetAttribute("OldMesh35", p.MeshId)
		p:SetAttribute("OldSize35", size)
		p:SetAttribute("OldMid35", at2)
		p:ApplyMesh(b)
		p.TextureID, p.Size, p.CFrame = tex, s2, cf * CFrame.new(at2)
		for _, d in made do d[5].Parent = p.Parent end
		print(p.Name, "done", #made, "pieces, stay", #lists[0])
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
