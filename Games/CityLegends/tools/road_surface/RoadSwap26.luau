--[[
	RoadSwap26 (Studio, Edit; 26 Dec 2026, owner: "some roads have holes, lines, glitched textures", "most of the overhead
	bridges are messed up"): puts the rebuilt roads, kerbs, paint, lane wear and bridges (road_rebuild.py, bridge_rebuild.py,
	kerb_tidy.py, road_drape.py -> road26_<n>.glb) into Workspace.Yangon1to1.Roads.Meshes.Cell_<cell>.

	local S = loadstring(source)()
	S.place(holding)     clones every mesh of an inserted pack into its cell (attribute Road26); looks come from the old mesh of
	                     that kind in the cell, or LOOK
	S.count()            new and old meshes per kind
	S.retire()           takes out the old meshes of every kind that has new ones (undo: tools/road_surface/meshes_before_26dec.txt
	                     lists each old mesh's cell, kind, place, size and mesh id)
	S.remove()           takes the new ones out again (only before retire)
	S.plates(go, keep)   the old patch plates (Roads.VisibleFix_*), now part of the road: go = true takes them out; keep = a list of
	                     centres (Vector3) visfix_check.py says are not covered
	Collisions (Roads.Collide) are not touched.
]]
local S = {}
local CS = game:GetService("CollectionService")
local M, C3 = Enum.Material, Color3.fromRGB
S.LOOK = {
	R = { M.Asphalt, "YgnRoadAsphalt", C3(110, 110, 112) },
	RA = { M.Asphalt, "YgnRoadAsphalt", C3(140, 139, 135) },
	RC = { M.Concrete, "", C3(228, 224, 214) },
	RU = { M.Pebble, "YgnGravel", C3(176, 160, 136) },
	P = { M.Sandstone, "YgnPavementFine", C3(128, 124, 116) },
	K = { M.Concrete, "YgnKerb", C3(148, 145, 138) },
	L = { M.SmoothPlastic, "CL_RoadPaintWorn", C3(232, 232, 226) },
	LY = { M.SmoothPlastic, "CL_RoadPaintWorn", C3(232, 184, 52) },
	LZ = { M.SmoothPlastic, "CL_RoadPaintWorn", C3(230, 190, 110) },
	MG = { M.Grass, "", C3(80, 98, 58) },   -- wide medians; duller than before: a lawn-green strip read as a game
	MC = { M.Concrete, "YgnKerb", C3(196, 193, 185) },   -- thin medians and barriers (median_split.py)
	B = { M.Concrete, "YgnBridgeConcrete", C3(168, 165, 157) },   -- tools/yangon/city/bridge_concrete.py; the kerb texture made blotches like camouflage
	BR = { M.Metal, "", C3(150, 153, 156) },
	BG = { M.SmoothPlastic, "", C3(255, 255, 255) },
}
-- small far things may lose detail, the road and the bridges never
S.AUTO = { MG = true, MC = true, K = true, P = true, BR = true, BG = true }

local function root() return workspace.Yangon1to1.Roads.Meshes end
local function num(s) return string.sub(s, 1, 1) == "n" and -tonumber(string.sub(s, 2)) / 100 or tonumber(s) / 100 end

-- one old mesh per kind to copy the look from
local looks
local function oldLook(kind)
	if not looks then
		looks = {}
		for _, c in root():GetChildren() do
			for _, p in c:GetChildren() do
				local k = p:IsA("MeshPart") and not p:GetAttribute("Road26") and p.Name:match("^RMesh(%u+)$")
				if k and not looks[k] then looks[k] = p end
			end
		end
	end
	return looks[kind]
end

function S.place(holding, cells)
	local n, skipped = 0, {}
	for i, m in holding:GetDescendants() do
		if m:IsA("MeshPart") then
			local kind, id, cx, cy, cz = m.Name:match("^(%u+)_(%w+)_(n?%d+)_(n?%d+)_(n?%d+)_")
			local cell = id and (id:match("^(.-)s%d+$") or id)
			local cm = cell and root():FindFirstChild("Cell_" .. cell)
			if cell and not cm then
				cm = Instance.new("Model")
				cm.Name = "Cell_" .. cell
				cm.Parent = root()
			end
			if not kind then
				table.insert(skipped, m.Name)
			elseif not cells or cells[cell] then
				local p, L, o = m:Clone(), S.LOOK[kind], oldLook(kind)
				p:ClearAllChildren()
				p.Name = "RMesh" .. kind
				p.CFrame = CFrame.new(num(cx), num(cy), num(cz))
				p.TextureID = ""
				p.Anchored = true
				p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.DoubleSided = false, false, false, false, false
				if L then
					p.Material, p.MaterialVariant, p.Color = L[1], L[2], L[3]
				end
				if o then
					p.Material, p.MaterialVariant, p.Color, p.Transparency, p.CastShadow, p.Reflectance = o.Material, o.MaterialVariant, o.Color, o.Transparency, o.CastShadow, o.Reflectance
					for _, x in o:GetChildren() do
						if x:IsA("SurfaceAppearance") then x:Clone().Parent = p end
					end
					for _, t in CS:GetTags(o) do CS:AddTag(p, t) end
				end
				if kind == "B" or kind == "MG" then p.Material, p.MaterialVariant, p.Color = L[1], L[2], L[3] end
				p.CastShadow = p.CastShadow or kind == "B"
				p:SetAttribute("Road26", true)
				p.Parent = cm
				p.RenderFidelity = S.AUTO[kind] and Enum.RenderFidelity.Automatic or Enum.RenderFidelity.Precise
				p.CollisionFidelity = Enum.CollisionFidelity.Box
				n += 1
			end
			if i % 20 == 0 then task.wait() end
		end
	end
	return n .. " placed, skipped " .. #skipped .. " " .. table.concat(skipped, " "):sub(1, 200)
end

function S.count()
	local new, old = {}, {}
	for _, c in root():GetChildren() do
		for _, p in c:GetChildren() do
			local t = p:GetAttribute("Road26") and new or old
			t[p.Name] = (t[p.Name] or 0) + 1
		end
	end
	local o = {}
	for k, v in new do table.insert(o, k .. " new " .. v .. " old " .. (old[k] or 0)) end
	for k, v in old do if not new[k] then table.insert(o, k .. " old " .. v) end end
	return table.concat(o, "\n")
end

function S.retire(kinds, cells)
	local n = 0
	for _, c in root():GetChildren() do
		local id = c.Name:match("^Cell_(.+)$")
		if not cells or cells[id] then
			for _, p in c:GetChildren() do
				local k = p.Name:match("^RMesh(%u+)$")
				if k and kinds[k] and not p:GetAttribute("Road26") then p:Destroy() n += 1 end
			end
		end
	end
	return n .. " old meshes out"
end

function S.remove()
	local n = 0
	for _, p in root():GetDescendants() do
		if p:IsA("MeshPart") and p:GetAttribute("Road26") then p:Destroy() n += 1 end
	end
	return n .. " new meshes out"
end

function S.plates(go, keep)
	local n, kept = 0, 0
	for _, f in workspace.Yangon1to1.Roads:GetChildren() do
		if f.Name:match("^VisibleFix") then
			for _, p in f:GetDescendants() do
				if p:IsA("BasePart") then
					local stay = false
					for _, k in keep or {} do if (p.Position - k).Magnitude < 2 then stay = true end end
					if stay then kept += 1 else n += 1 if go then p:Destroy() end end
				end
			end
			if go and #f:GetChildren() == 0 then f:Destroy() end
		end
	end
	return n .. (go and " plates out, " or " plates would go, ") .. kept .. " kept"
end

return S
