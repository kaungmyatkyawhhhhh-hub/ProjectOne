--!nocheck
--[[ LensSplit36 (Studio, Edit; 2 Jan 2027). The F90 M5's lamps were black: its lamp covers sit in the same mesh as the windows, and since 31 December windows
get a dark tint (CarFinish.darkGlass). GlassSplit31 cured seven cars, a survey of all models found about 25 more. This one works for any car, without files:
loose pieces of the window mesh in front of the windscreen, or low behind it at the tail, become their own part SeeThrough_LampCover (CarFinish: clear glass).
	local L = loadstring(source)()
	L.look("bnw_m5_f90")     the loose pieces and what they would become; changes nothing
	L.go("bnw_m5_f90")       both models (<id> and <id>@doors); uploads two meshes each
	L.undo("bnw_m5_f90")     old mesh back
Old meshes wait in ServerStorage.LensSplit36Old (delete before a save). ]]
local AS, SS, RS = game:GetService("AssetService"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local L = {}
-- the piece's box counts, in parts of the car: length from the nose (0) to the tail (1), height from the sill (0) to the roof (1)
L.FRONT_END, L.TAIL, L.TAIL_TOP = 0.3, 0.8, 0.8
L.OWN = {} -- id -> { front, tail, top } where the rule above is wrong

-- these parts are the red tail lenses (CarFinish.RED_PART finds them by name): never touched
L.SKIN_RED = { lambrini_lp670 = "SeeThrough_Window2", ferrara_458spider = "SeeThrough_Window" }

local function models(id)
	local out = {}
	for _, n in { id, id .. "@doors" } do
		local m = RS.CarModels:FindFirstChild(n)
		if m then table.insert(out, m) end
	end
	return out
end
local function frame(m)
	local piv, lo, hi = m:GetPivot(), Vector3.one * 1e9, Vector3.one * -1e9
	for _, p in m:GetDescendants() do
		if p:IsA("MeshPart") and (p.Name:find("^Body_Paint") or p.Name:find("^Body_Base") or p.Name:find("PAINT")) then
			local q = piv:PointToObjectSpace(p.Position)
			lo, hi = lo:Min(q - p.Size / 2), hi:Max(q + p.Size / 2)
		end
	end
	return piv, lo, hi
end
local function pieces(m, p)
	local piv, lo, hi = frame(m)
	local em = AS:CreateEditableMeshAsync(p.MeshContent, { FixedSize = false })
	local a, b, pos = Vector3.one * 1e9, Vector3.one * -1e9, {}
	for _, v in em:GetVertices() do
		local q = em:GetPosition(v)
		pos[v] = q
		a, b = a:Min(q), b:Max(q)
	end
	local s = b - a
	local k, mid = p.Size / Vector3.new(math.max(s.X, 1e-9), math.max(s.Y, 1e-9), math.max(s.Z, 1e-9)), (a + b) / 2
	local up, at = {}, {}
	local function root(x) while up[x] ~= x do up[x] = up[up[x]] x = up[x] end return x end
	local key, same = {}, {}
	for v, q in pos do
		local w = piv:PointToObjectSpace(p.CFrame:PointToWorldSpace((q - mid) * k))
		at[v] = w
		local c = string.format("%d,%d,%d", math.round(w.X * 2000), math.round(w.Y * 2000), math.round(w.Z * 2000))
		if not same[c] then same[c] = c up[c] = c end
		key[v] = c
	end
	local faces = em:GetFaces()
	for _, f in faces do
		local v = em:GetFaceVertices(f)
		local r = root(key[v[1]])
		up[root(key[v[2]])] = r
		up[root(key[v[3]])] = r
	end
	local list = {}
	for _, f in faces do
		local v = em:GetFaceVertices(f)
		local r = root(key[v[1]])
		local c = list[r] or { faces = {}, lo = Vector3.one * 1e9, hi = Vector3.one * -1e9 }
		list[r] = c
		table.insert(c.faces, f)
		for _, x in v do c.lo, c.hi = c.lo:Min(at[x]), c.hi:Max(at[x]) end
	end
	local id = m.Name:gsub("@doors$", "")
	local rule = L.OWN[id] or { L.FRONT_END, L.TAIL, L.TAIL_TOP }
	local size = hi - lo
	local out = {}
	for _, c in list do
		c.z1, c.z2 = (c.lo.Z - lo.Z) / size.Z, (c.hi.Z - lo.Z) / size.Z
		c.y1, c.y2 = (c.lo.Y - lo.Y) / size.Y, (c.hi.Y - lo.Y) / size.Y
		c.x1, c.x2 = c.lo.X, c.hi.X
		c.lamp = c.z2 < rule[1] or (c.z1 > rule[2] and c.y2 < rule[3])
		table.insert(out, c)
	end
	table.sort(out, function(x, y) return x.z1 < y.z1 end)
	return out, em
end
L.pieces = pieces
local function windows(m)
	local out = {}
	for _, p in m:GetChildren() do
		if p:IsA("MeshPart") and p.Name:find("^SeeThrough_Window") and p.Size.Y >= 0.15 and L.SKIN_RED[(m.Name:gsub("@doors$", ""))] ~= p.Name then table.insert(out, p) end
	end
	return out
end
function L.look(id, short)
	local out = {}
	for _, m in models(id) do
		for _, p in windows(m) do
			local list, em = pieces(m, p)
			em:Destroy()
			local lampF, winF, near = 0, 0, {}
			for _, c in list do
				if c.lamp then lampF += #c.faces else winF += #c.faces end
				-- groups of the same kind and place, so that the list stays readable
				local s = string.format("%s z%.1f-%.1f y%.1f-%.1f", if c.lamp then "LAMP" else "win", c.z1, c.z2, c.y1, c.y2)
				near[s] = (near[s] or 0) + #c.faces
			end
			table.insert(out, m.Name .. "." .. p.Name .. " lamp " .. lampF .. " window " .. winF)
			if not short then
				local t = {}
				for s, n in near do table.insert(t, s .. " x" .. n) end
				table.sort(t)
				table.insert(out, "   " .. table.concat(t, "; "))
			end
		end
	end
	return table.concat(out, "\n")
end
local function keepOnly(p, drop, name)
	local em = drop.em
	for _, c in drop.out do for _, f in c.faces do em:RemoveFace(f) end end
	em:RemoveUnused()
	local lo, hi = Vector3.one * 1e9, Vector3.one * -1e9
	for _, v in em:GetVertices() do local q = em:GetPosition(v) lo, hi = lo:Min(q), hi:Max(q) end
	-- Roblox does NOT centre a mesh made by CreateAssetAsync: left where it was, it is drawn beside its part (2 Jan 2027: windows half a metre off in 30 cars)
	local mid = (lo + hi) / 2
	for _, v in em:GetVertices() do em:SetPosition(v, em:GetPosition(v) - mid) end
	local res, id = AS:CreateAssetAsync(em, Enum.AssetType.Mesh, { Name = name, Description = "car glass", CreatorId = 33151111, CreatorType = Enum.AssetCreatorType.Group })
	assert(res == Enum.CreateAssetResult.Success, name .. " upload " .. tostring(res))
	em:Destroy()
	return id, lo, hi
end
local function box(em)
	local a, b = Vector3.one * 1e9, Vector3.one * -1e9
	for _, v in em:GetVertices() do local q = em:GetPosition(v) a, b = a:Min(q), b:Max(q) end
	return a, b
end
function L.go(id)
	local say = {}
	for _, m in models(id) do
		for _, p in windows(m) do
			local one, em1 = pieces(m, p)
			local lamp, win = {}, {}
			for _, c in one do table.insert(if c.lamp then lamp else win, c) end
			if #lamp == 0 or p:GetAttribute("Lens36") then em1:Destroy() continue end
			local a, b = box(em1)
			local s = b - a
			local k, mid = p.Size / Vector3.new(math.max(s.X, 1e-9), math.max(s.Y, 1e-9), math.max(s.Z, 1e-9)), (a + b) / 2
			local hold = SS:FindFirstChild("LensSplit36Old") or Instance.new("Folder")
			hold.Name = "LensSplit36Old"
			hold.Parent = SS
			local old = p:Clone()
			old:SetAttribute("Model", m.Name)
			old.Parent = hold
			local cf = p.CFrame
			local function part(mesh, lo, hi)
				local n = AS:CreateMeshPartAsync(Content.fromAssetId(mesh), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise })
				n.Size = (hi - lo) * k
				n.CFrame = cf * CFrame.new(((lo + hi) / 2 - mid) * k)
				return n
			end
			if #win == 0 then
				em1:Destroy()
				p.Name = "SeeThrough_LampCover"
				p:SetAttribute("Lens36", "all")
				table.insert(say, m.Name .. "." .. old.Name .. " is all lamp cover")
				continue
			end
			local two, em2 = pieces(m, p)
			local win2 = {}
			for _, c in two do if not c.lamp then table.insert(win2, c) end end
			local wid, wlo, whi = keepOnly(p, { em = em1, out = lamp }, m.Name .. " window")
			local lid, llo, lhi = keepOnly(p, { em = em2, out = win2 }, m.Name .. " lamp cover")
			local cover = p:Clone()
			for _, d in cover:GetChildren() do if d:IsA("JointInstance") or d:IsA("WeldConstraint") then d:Destroy() end end
			local wn, ln = part(wid, wlo, whi), part(lid, llo, lhi)
			local tex = p.TextureID
			p:ApplyMesh(wn)
			p.Size, p.CFrame, p.TextureID = wn.Size, wn.CFrame, tex
			cover:ApplyMesh(ln)
			cover.Size, cover.CFrame, cover.TextureID = ln.Size, ln.CFrame, tex
			cover.Name = "SeeThrough_LampCover"
			cover:SetAttribute("Lens36", "cover")
			p:SetAttribute("Lens36", "window")
			cover.Parent = m
			table.insert(say, string.format("%s.%s split, %d lamp pieces, %d window pieces", m.Name, old.Name, #lamp, #win))
		end
	end
	return table.concat(say, "\n")
end
function L.undo(id)
	local hold, n = SS:FindFirstChild("LensSplit36Old"), 0
	for _, m in models(id) do
		for _, d in m:GetChildren() do if d:GetAttribute("Lens36") then d:Destroy() end end
		for _, o in hold and hold:GetChildren() or {} do
			if o:GetAttribute("Model") == m.Name then o:SetAttribute("Model", nil) o.Parent = m n += 1 end
		end
	end
	return id .. ": " .. n .. " back"
end
return L
