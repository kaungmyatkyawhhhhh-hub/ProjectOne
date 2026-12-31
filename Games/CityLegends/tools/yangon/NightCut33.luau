-- NightCut33 (Edit, 1 Jan 2027): the lit night windows are baked in big sheets (Buildings.Night.Cell_*.NWH). Where a new
-- place took the lot of old houses their windows still hung in the air. N.count() only counts, N.go() cuts them out of the
-- sheets (every pane whose middle stands in a KeepOut box) and uploads the sheets, both in the background: read N.said.
-- N.undo() puts the old sheets back (their ids stay on the parts: attribute NightWas). Run it after every new KeepOut box.
local N = { said = "", busy = false }
local AS = game:GetService("AssetService")
local GROUP, GROW, SMALL = 33151111, 1, 5 -- (boxes smaller than SMALL keep a tree or a lamp free, not a house)

local function boxes(p: BasePart): { { any } }
	local out = {}
	local reach = Vector2.new(p.Size.X, p.Size.Z) / 2
	for _, b in game.ReplicatedStorage.YgnKit.KeepOut:GetChildren() do
		local h = b.Size / 2
		if h.X < SMALL or h.Z < SMALL then
			continue
		end
		local d = b.Position - p.Position
		local r = h.X + h.Z
		if math.abs(d.X) < reach.X + r and math.abs(d.Z) < reach.Y + r then
			table.insert(out, { cf = b.CFrame, x = h.X + GROW, z = h.Z + GROW, name = b.Name })
		end
	end
	return out
end

local function sheet(p: MeshPart, write: boolean, by: { [string]: number }): (number, number)
	local B = boxes(p)
	if #B == 0 then
		return 0, 0
	end
	local em = AS:CreateEditableMeshAsync(p.MeshContent)
	local at, lo, hi = {}, Vector3.one * math.huge, Vector3.one * -math.huge
	for _, v in em:GetVertices() do
		local q = em:GetPosition(v)
		at[v] = q
		lo, hi = lo:Min(q), hi:Max(q)
	end
	local mid, k = (lo + hi) / 2, p.Size / (hi - lo):Max(Vector3.one * 1e-6)
	local faces, gone = em:GetFaces(), {}
	for i, f in faces do
		local vs = em:GetFaceVertices(f)
		local c = p.CFrame * (((at[vs[1]] + at[vs[2]] + at[vs[3]]) / 3 - mid) * k)
		for _, b in B do
			local q = b.cf:PointToObjectSpace(Vector3.new(c.X, b.cf.Y, c.Z))
			if math.abs(q.X) < b.x and math.abs(q.Z) < b.z then
				table.insert(gone, f)
				by[b.name] = (by[b.name] or 0) + 1
				break
			end
		end
		if i % 4000 == 0 then
			task.wait()
		end
	end
	if #gone > 0 and write then
		if #gone == #faces then
			p:SetAttribute("NightWas", p.MeshId)
			p.Transparency = 1
		else
			for _, f in gone do
				em:RemoveFace(f)
			end
			em:RemoveUnused()
			local nlo, nhi = Vector3.one * math.huge, Vector3.one * -math.huge
			for _, v in em:GetVertices() do
				local q = em:GetPosition(v)
				nlo, nhi = nlo:Min(q), nhi:Max(q)
			end
			local res, id = AS:CreateAssetAsync(em, Enum.AssetType.Mesh, { CreatorId = GROUP, CreatorType = Enum.AssetCreatorType.Group, Name = "Night windows " .. p.Parent.Name })
			assert(res == Enum.CreateAssetResult.Success, tostring(res))
			local new = AS:CreateMeshPartAsync(Content.fromAssetId(id), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = p.RenderFidelity })
			if not p:GetAttribute("NightWas") then
				p:SetAttribute("NightWas", p.MeshId)
				p:SetAttribute("NightWasSize", p.Size)
				p:SetAttribute("NightWasAt", p.CFrame)
			end
			local size, cf = (nhi - nlo) * k, p.CFrame * CFrame.new(((nlo + nhi) / 2 - mid) * k)
			p:ApplyMesh(new)
			p.Size, p.CFrame = size, cf
		end
	end
	em:Destroy()
	return #gone, #faces
end

local function all(write: boolean)
	assert(not N.busy, "still busy")
	N.busy = true
	task.spawn(function()
		local parts, by = {}, {}
		for _, d in workspace.Yangon1to1.Buildings.Night:GetDescendants() do
			if d:IsA("MeshPart") then
				table.insert(parts, d)
			end
		end
		local gone, hit, bad, done, at = 0, 0, {}, 0, 0
		local function worker()
			while at < #parts do
				at += 1
				local p = parts[at]
				local ok, a = pcall(sheet, p, write, by)
				if not ok then
					table.insert(bad, p.Parent.Name .. ": " .. tostring(a))
				elseif a > 0 then
					gone += a
					hit += 1
				end
				done += 1
				N.said = string.format("%d of %d sheets, %d faces in lots, %d sheets, bad %d %s", done, #parts, gone, hit, #bad, bad[1] or "")
			end
		end
		for _ = 1, 6 do
			task.spawn(worker)
		end
		repeat
			task.wait(0.5)
		until done >= #parts
		local t = {}
		for k, v in by do
			table.insert(t, k .. " " .. v)
		end
		table.sort(t)
		N.said ..= " | DONE | " .. table.concat(t, ", ")
		N.busy = false
	end)
end
function N.count()
	all(false)
end
function N.go()
	all(true)
end

function N.undo(): string
	local n = 0
	for _, p in workspace.Yangon1to1.Buildings.Night:GetDescendants() do
		local was = p:GetAttribute("NightWas")
		if was then
			if p:GetAttribute("NightWasSize") then
				p:ApplyMesh(AS:CreateMeshPartAsync(Content.fromUri(was), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = p.RenderFidelity }))
				p.Size, p.CFrame = p:GetAttribute("NightWasSize"), p:GetAttribute("NightWasAt")
			end
			p.Transparency = 0
			for _, a in { "NightWas", "NightWasSize", "NightWasAt" } do
				p:SetAttribute(a, nil)
			end
			n += 1
		end
	end
	return n .. " sheets back"
end
return N
