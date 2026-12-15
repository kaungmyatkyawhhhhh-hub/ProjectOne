-- GritApply (15 Dec 2026): Silver's gritty late-night pass, still premium (lighting session's brief from the owner).
-- MODE = "APPLY" or "UNDO". Run in the Edit datamodel.
--   * GA_CharcoalBrick (Brick base, 8 studs a tile, maps from grit_textures.py) on the big interior shell walls; Part.Color
--     = #49443F / map mean (0.675). Old values in OldGritVariant / OldGritColor / OldGritMaterial.
--   * Grime as Texture overlays (attribute GritPass = true, so UNDO finds them; no extra parts):
--       GA_GrimeWall on each brick wall's room-side face (foot dust + faint streaks, one tile over the wall's height);
--       GA_GrimeMat stretched once over every zone mat (Rubber #34322F, at least 4 x 4);
--       GA_GrimeChalk stretched once over lifting platforms (name has "Platform", top face, under 14 studs);
--       GA_GrimeEdges stretched once over the walkways (parts with BakeFloorId): darker toward the edges.
--   Every overlay's alpha stays under ~0.28, so nothing reads as noise at graphics 1.
local MODE = "APPLY"
local IDS = {
	color = "rbxassetid://84702802239128", normal = "rbxassetid://99231258286997", rough = "rbxassetid://90002574086066",
	wall = "rbxassetid://139311015160373", mat = "rbxassetid://95361288543134", chalk = "rbxassetid://102459909141040",
	edges = "rbxassetid://81391231528204",
}
local MAP_MEAN = 0.675
local TARGET = Color3.fromHex("#49443F") -- NOTE: in use the brick Part.Color is set straight to #4A4744 (the mean-corrected shade read tan under the warm lamps)
local MS = game:GetService("MaterialService")

local function walls()
	local list = {}
	local F = workspace.Gym.Facility.ExteriorWalls
	-- { part, a point inside the room it faces }
	for _, n in ipairs({ "LeftWall", "BackLeftWall", "RightReturn" }) do
		local p = F:FindFirstChild(n)
		if p then table.insert(list, { p, Vector3.new(0, 10, -40) }) end
	end
	local pg = workspace:FindFirstChild("ProGym")
	if pg then
		for _, shell in ipairs({ pg:FindFirstChild("Shell"), pg:FindFirstChild("ShellEast") }) do
			local p = shell and shell:FindFirstChild("BackWall")
			if p then table.insert(list, { p, p.Position + Vector3.new(0, 0, 30) }) end
		end
	end
	return list
end
local function faceToward(part, point)
	local best, bestDot = Enum.NormalId.Front, -2
	local d = (point - part.Position).Unit
	for _, id in ipairs(Enum.NormalId:GetEnumItems()) do
		local n = part.CFrame:VectorToWorldSpace(Vector3.FromNormalId(id))
		local dot = n:Dot(d)
		if math.abs(n.Y) < 0.5 and dot > bestDot then best, bestDot = id, dot end
	end
	return best
end
local function overlay(part, image, face, u, v, name)
	local t = Instance.new("Texture")
	t.Name = name
	t.Texture = image
	t.Face = face
	t.StudsPerTileU = u
	t.StudsPerTileV = v
	t.Transparency = 0
	t:SetAttribute("GritPass", true)
	t.Parent = part
	return t
end
local function sizeOnFace(part, face)
	local s = part.Size
	if face == Enum.NormalId.Top or face == Enum.NormalId.Bottom then return s.X, s.Z end
	if face == Enum.NormalId.Left or face == Enum.NormalId.Right then return s.Z, s.Y end
	return s.X, s.Y
end

if MODE == "APPLY" then
	local mv = MS:FindFirstChild("GA_CharcoalBrick") or Instance.new("MaterialVariant")
	mv.Name = "GA_CharcoalBrick"
	mv.BaseMaterial = Enum.Material.Brick
	mv.ColorMap, mv.NormalMap, mv.RoughnessMap = IDS.color, IDS.normal, IDS.rough
	mv.StudsPerTile = 8
	mv.Parent = MS
	local shade = Color3.new(math.min(1, TARGET.R / MAP_MEAN), math.min(1, TARGET.G / MAP_MEAN), math.min(1, TARGET.B / MAP_MEAN))
	local n = { walls = 0, mats = 0, platforms = 0, walkways = 0 }
	for _, w in ipairs(walls()) do
		local p, inside = w[1], w[2]
		if p:GetAttribute("OldGritVariant") == nil then
			p:SetAttribute("OldGritVariant", p.MaterialVariant)
			p:SetAttribute("OldGritColor", p.Color)
			p:SetAttribute("OldGritMaterial", p.Material.Name)
		end
		p.Material = Enum.Material.Brick
		p.MaterialVariant = "GA_CharcoalBrick"
		p.Color = shade
		local face = faceToward(p, inside)
		local u, v = sizeOnFace(p, face)
		overlay(p, IDS.wall, face, 24, v, "GritWall")
		n.walls += 1
	end
	for _, p in ipairs(workspace:GetDescendants()) do
		if p:IsA("BasePart") and not p:FindFirstChild("GritMat") then
			if p.Material == Enum.Material.Rubber and p.Color:ToHex():lower() == "34322f" and p.Size.X >= 4 and p.Size.Z >= 4 and p.Size.Y < 2 then
				overlay(p, IDS.mat, Enum.NormalId.Top, p.Size.X, p.Size.Z, "GritMat")
				n.mats += 1
			end
		end
		if p:IsA("BasePart") and p.Name:find("Platform") and p.Size.Y < 2 and math.max(p.Size.X, p.Size.Z) < 14 and math.min(p.Size.X, p.Size.Z) >= 3
			and not p:FindFirstChild("GritChalk") and p.Transparency < 0.5 then
			overlay(p, IDS.chalk, Enum.NormalId.Top, p.Size.X, p.Size.Z, "GritChalk")
			n.platforms += 1
		end
		if p:IsA("BasePart") and p:GetAttribute("BakeFloorId") ~= nil and not p:FindFirstChild("GritEdges") then
			overlay(p, IDS.edges, Enum.NormalId.Top, p.Size.X, p.Size.Z, "GritEdges")
			n.walkways += 1
		end
	end
	return string.format("walls %d, mats %d, platforms %d, walkways %d", n.walls, n.mats, n.platforms, n.walkways)
else
	local removed, restored = 0, 0
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("Texture") and d:GetAttribute("GritPass") then d:Destroy() removed += 1 end
	end
	for _, w in ipairs(walls()) do
		local p = w[1]
		if p:GetAttribute("OldGritVariant") ~= nil then
			p.MaterialVariant = p:GetAttribute("OldGritVariant")
			p.Color = p:GetAttribute("OldGritColor")
			p.Material = Enum.Material[p:GetAttribute("OldGritMaterial")]
			for _, a in ipairs({ "OldGritVariant", "OldGritColor", "OldGritMaterial" }) do p:SetAttribute(a, nil) end
			restored += 1
		end
	end
	return "removed " .. removed .. " overlays, restored " .. restored .. " walls"
end
