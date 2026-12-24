--[[
	YangonRoadSwap (Studio, Edit; 24 Dec 2026, owner: "Fix what we need to fix too, like these for example": grass "stars" in
	the pavement corners, white spikes on the road; vault `City Legends/2026-12-24 Street corners - clean road meshes.md`).

	The road cells' new meshes from road_clean.py / road_pack.py (K kerb, P pavement, L / LY / LZ lines) and
	road_surface_split.py (R, RC, RA, RU) replace the old RMesh* of Workspace.Yangon1to1.Roads.Meshes.Cell_<cell>:
	shared corners and no loose slivers (Roblox's level of detail dropped those: the holes), about a third of the triangles.

	local W = require(game.ServerStorage.ClaudeTools.YangonRoadSwap:Clone())
	W.place(holding, cells?)   -> clones an inserted glb Model's meshes into their cells (all cells, or only cells = {["22x17"]=true})
	W.retire(cells?)           -> the old meshes of cells that have new ones -> ServerStorage.RoadOld24 (W.undo brings them back)
	W.undo()
	Undo after the old ones are gone: tools/road_surface/meshes_before_24dec.txt (mesh id, place, size of all 4,329).
]]

local SS = game:GetService("ServerStorage")
local W = {}
W.FIDELITY = Enum.RenderFidelity.Automatic -- 24 Dec: same picture and counts as Precise on PC, lighter on phones

-- kind -> { base material, variant, colour } (the looks the old meshes had)
W.LOOK = {
	R = { Enum.Material.Asphalt, "YgnRoadAsphalt", Color3.fromRGB(110, 110, 112) },
	RA = { Enum.Material.Asphalt, "YgnRoadAsphalt", Color3.fromRGB(140, 139, 135) },
	RC = { Enum.Material.Concrete, "", Color3.fromRGB(228, 224, 214) }, -- + SurfaceAppearance
	RU = { Enum.Material.Pebble, "YgnGravel", Color3.fromRGB(176, 160, 136) },
	P = { Enum.Material.Sandstone, "YgnPavementFine", Color3.fromRGB(128, 124, 116) },
	K = { Enum.Material.Concrete, "YgnKerb", Color3.fromRGB(148, 145, 138) },
	L = { Enum.Material.SmoothPlastic, "CL_RoadPaintWorn", Color3.fromRGB(232, 232, 226) },
	LY = { Enum.Material.SmoothPlastic, "CL_RoadPaintWorn", Color3.fromRGB(232, 184, 52) },
	LZ = { Enum.Material.SmoothPlastic, "CL_RoadPaintWorn", Color3.fromRGB(230, 190, 110) },
}
local OLD = { R = true, RC = true, RA = true, RU = true, RP = true, RT = true, KR = true, KW = true, P = true, L = true, LY = true, LZ = true }

local function root()
	return workspace.Yangon1to1.Roads.Meshes
end

local function parse(name: string)
	local kind, id, cx, cy, cz = string.match(name, "^(%u+)_(%w+)_(n?%d+)_(n?%d+)_(n?%d+)_")
	if not kind then
		return nil
	end
	local function num(s)
		return string.sub(s, 1, 1) == "n" and -tonumber(string.sub(s, 2)) / 100 or tonumber(s) / 100
	end
	return kind, string.match(id, "^(.-)s%d+$") or id, Vector3.new(num(cx), num(cy), num(cz))
end

function W.place(holding: Instance, cells: { [string]: boolean }?)
	local placed, skipped, n = 0, {}, 0
	for _, m in holding:GetDescendants() do
		if m:IsA("MeshPart") then
			local kind, cell, centre = parse(m.Name)
			local cm = kind and root():FindFirstChild("Cell_" .. cell)
			if not cells or cells[cell or ""] then
				local L = kind and W.LOOK[kind]
				if cm and L then
					local p = m:Clone()
					for _, c in p:GetChildren() do
						c:Destroy()
					end
					p.Name = "RMesh" .. kind
					p.CFrame = CFrame.new(centre)
					p.TextureID = ""
					p.Anchored = true
					p.CanCollide = false
					p.CanQuery = false
					p.CanTouch = false
					p.CastShadow = false
					p.DoubleSided = false
					p.Material = L[1]
					p.MaterialVariant = L[2]
					p.Color = L[3]
					if kind == "RC" then
						local sa = SS.YgnRoadConcreteSA:Clone()
						sa.Parent = p
						pcall(function()
							sa.Color = L[3]
						end)
					end
					p:SetAttribute("Road24", true)
					p.Parent = cm
					p.RenderFidelity = W.FIDELITY
					p.CollisionFidelity = Enum.CollisionFidelity.Box -- (after parenting: a clone's doesn't stick)
					placed += 1
				else
					table.insert(skipped, m.Name)
				end
			end
			n += 1
			if n % 10 == 0 then
				task.wait()
			end
		end
	end
	return string.format("%d placed, skipped %d %s", placed, #skipped, table.concat(skipped, " "):sub(1, 300))
end

function W.retire(cells: { [string]: boolean }?)
	local old = SS:FindFirstChild("RoadOld24") or Instance.new("Folder")
	old.Name = "RoadOld24"
	old.Parent = SS
	local moved, without = 0, {}
	for _, c in root():GetChildren() do
		local id = c.Name:match("^Cell_(.+)$")
		if id and (not cells or cells[id]) then
			local fresh = {}
			for _, p in c:GetChildren() do
				if p:GetAttribute("Road24") then
					fresh[p.Name:match("^RMesh(%u+)$")] = true
				end
			end
			for _, p in c:GetChildren() do
				local k = p.Name:match("^RMesh(%u+)$")
				if k and OLD[k] and not p:GetAttribute("Road24") then
					if next(fresh) then
						p:SetAttribute("OldCell", c.Name)
						p.Parent = old
						moved += 1
					else
						table.insert(without, c.Name .. "/" .. k)
					end
				end
			end
			task.wait()
		end
	end
	return string.format("%d old meshes out, %d in cells with nothing new %s", moved, #without, table.concat(without, " "):sub(1, 300))
end

function W.undo()
	local n, b = 0, 0
	for _, p in root():GetDescendants() do
		if p:IsA("MeshPart") and p:GetAttribute("Road24") then
			p:Destroy()
			n += 1
		end
	end
	local old = SS:FindFirstChild("RoadOld24")
	for _, p in if old then old:GetChildren() else {} do
		p.Parent = root():FindFirstChild(p:GetAttribute("OldCell"))
		b += 1
	end
	return n .. " new out, " .. b .. " old back"
end

return W
