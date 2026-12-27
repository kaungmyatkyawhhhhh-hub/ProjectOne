--[[
	NightLeftovers (Studio, Edit; 27 Dec 2026): lit windows of houses that are gone. The lit windows of the ordinary houses are
	one mesh per map square (Yangon1to1.Buildings.Night.Cell_*.NWH). Where a house made room for a real building, its windows
	stayed: white boxes in front of The Central at night. ReplicatedStorage.YgnKit.KeepOut holds a box for every such lot; a
	window inside one belongs to nobody.
	Bigger search (every window against every wall) was tried: 314 squares, minutes each. This one takes about 4 minutes.

	F.start()             counts in the background, reads only.   F.say() -> per lot: how many, where
	F.cut(cell, boxes)    cell = "Cell_19x13", boxes = names of KeepOut boxes (nil = all): new mesh without those windows, uploaded to
	                      the group, swapped in. Returns the new id. Hair-thin triangles at two corners keep the mesh's box, so
	                      size and place stay the same.
	F.cutAll(8)           all squares with 8 or more, in the background; F.log, F.cutDone
	F.back(cell)          the mesh from before (attribute OldNWH)
]]
local AS = game:GetService("AssetService")
local night = workspace.Yangon1to1.Buildings.Night
local F = { rows = {}, bad = {}, i = 0, faces = 0, done = false }
_G.NIGHT = F

local boxes = {}
for _, b in game:GetService("ReplicatedStorage").YgnKit.KeepOut:GetChildren() do
	if b:IsA("BasePart") then
		table.insert(boxes, { cf = b.CFrame, h = b.Size / 2, n = b.Name })
	end
end

local function near(p: BasePart)
	local lo, hi = p.Position - p.Size / 2, p.Position + p.Size / 2
	local out = {}
	for _, b in boxes do
		local r, q = math.max(b.h.X, b.h.Z) * 1.42, b.cf.Position
		if q.X + r > lo.X and q.X - r < hi.X and q.Z + r > lo.Z and q.Z - r < hi.Z then
			table.insert(out, b)
		end
	end
	return out
end

local function boxAt(list, c: Vector3, only)
	for _, b in list do
		if not only or table.find(only, b.n) then
			local q = b.cf:PointToObjectSpace(c)
			if math.abs(q.X) < b.h.X and math.abs(q.Z) < b.h.Z then
				return b.n
			end
		end
	end
	return nil
end

-- calls fn(face, name of the lot it stands in or nil)
local function walk(em, p: MeshPart, only, fn)
	local list, s, cf, t = near(p), p.Size / p.MeshSize, p.CFrame, os.clock()
	for _, f in em:GetFaces() do
		local at = cf * (em:GetPosition(em:GetFaceVertices(f)[1]) * s)
		fn(f, boxAt(list, at, only), at)
		if os.clock() - t > 0.05 then
			task.wait()
			t = os.clock()
		end
	end
end

function F.start()
	task.spawn(function()
		local cells = night:GetChildren()
		F.of = #cells
		for i, c in cells do
			local p = c:FindFirstChild("NWH")
			if p and p:IsA("MeshPart") and #near(p) > 0 then
				local ok, e = pcall(function()
					local em = AS:CreateEditableMeshAsync(Content.fromUri(p.MeshId))
					local n = {}
					walk(em, p, nil, function(_, lot, at)
						F.faces += 1
						if lot then
							n[lot] = n[lot] or { n = 0, sum = Vector3.zero }
							n[lot].n += 1
							n[lot].sum += at
						end
					end)
					em:Destroy()
					for lot, x in n do
						table.insert(F.rows, { cell = c.Name, box = lot, n = x.n, at = x.sum / x.n })
					end
				end)
				if not ok then
					table.insert(F.bad, c.Name .. " " .. tostring(e))
				end
				task.wait()
			end
			F.i = i
		end
		F.done = true
	end)
	return "going"
end

function F.say()
	local out = { string.format("%d of %d squares%s, %d triangles, %d failed %s", F.i, F.of or 0, if F.done then " DONE" else "", F.faces, #F.bad, F.bad[1] or "") }
	table.sort(F.rows, function(a, b)
		return a.n > b.n
	end)
	for _, r in F.rows do
		table.insert(out, string.format("%s %s: %d triangles round (%.0f, %.0f, %.0f)", r.cell, r.box, r.n, r.at.X, r.at.Y, r.at.Z))
	end
	return table.concat(out, "\n")
end

local function swap(p: MeshPart, id: string)
	local cf, size = p.CFrame, p.Size
	local new = AS:CreateMeshPartAsync(Content.fromUri(id), { CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity })
	p:ApplyMesh(new)
	p.Size, p.CFrame = size, cf
end

function F.cut(cell: string, only)
	local p = night[cell].NWH
	local em = AS:CreateEditableMeshAsync(Content.fromUri(p.MeshId))
	local before = p.MeshSize
	local gone, lo, hi = {}, Vector3.one * math.huge, Vector3.one * -math.huge
	for _, v in em:GetVertices() do
		local q = em:GetPosition(v)
		lo, hi = lo:Min(q), hi:Max(q)
	end
	walk(em, p, only, function(f, lot)
		if lot then
			table.insert(gone, f)
		end
	end)
	if #gone == 0 then
		em:Destroy()
		return "nothing to cut in " .. cell
	end
	for _, f in gone do
		em:RemoveFace(f)
	end
	em:RemoveUnused()
	for _, c in { lo, hi } do
		local d = if c == lo then 1 else -1
		em:AddTriangle(em:AddVertex(c), em:AddVertex(c + Vector3.new(0.002 * d, 0, 0)), em:AddVertex(c + Vector3.new(0, 0.002 * d, 0)))
	end
	local res, id = AS:CreateAssetAsync(em, Enum.AssetType.Mesh, {
		Name = "Night windows " .. cell, Description = "Lit windows of ordinary houses", CreatorId = 33151111, CreatorType = Enum.AssetCreatorType.Group,
	})
	em:Destroy()
	assert(res == Enum.CreateAssetResult.Success, "upload: " .. tostring(res))
	if not p:GetAttribute("OldNWH") then
		p:SetAttribute("OldNWH", p.MeshId)
	end
	swap(p, "rbxassetid://" .. id)
	return string.format("%s: %d triangles out, new mesh %d, box %s -> %s", cell, #gone, id, tostring(before), tostring(p.MeshSize))
end

-- every square with at least `least` such triangles, one after the other in the background; F.log = what happened
function F.cutAll(least: number)
	F.log, F.cutDone = {}, false
	local n = {}
	for _, r in F.rows do
		n[r.cell] = (n[r.cell] or 0) + r.n
	end
	task.spawn(function()
		for cell, k in n do
			if k >= least then
				local ok, e = pcall(F.cut, cell)
				table.insert(F.log, (if ok then "" else "FAILED ") .. cell .. ": " .. tostring(e))
				task.wait(0.3)
			end
		end
		F.cutDone = true
	end)
	return "cutting"
end

function F.back(cell: string)
	local p = night[cell].NWH
	local old = p:GetAttribute("OldNWH")
	assert(old, "never cut")
	swap(p, old)
	p:SetAttribute("OldNWH", nil)
	return cell .. " is back"
end

return F
