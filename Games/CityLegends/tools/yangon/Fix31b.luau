--!nocheck
--[[ Fix31b (31 Dec 2026), Studio Edit. local F = loadstring(<this file>)()
	print(F.matte())      -- the four new fronts that stand in the map: matte instead of shiny (no upload needed)
	print(F.sign())       -- the Thanlwin Rd name sign to the south corner of the next side street, away from the PV AUTO board
	print(F.undo())       -- both back ]]
local F = {}
local CS = game:GetService("CollectionService")
local NAMES = { Novotel31 = true, OptimaFront31 = true, RiderFront31 = true, Lotte31 = true }
function F.matte()
	local n = 0
	for _, m in workspace.Yangon1to1.Landmarks:GetDescendants() do
		if m:IsA("Model") and NAMES[m.Name] then
			for _, p in m:GetDescendants() do
				if p:IsA("MeshPart") and p.TextureID ~= "" and p.Material == Enum.Material.SmoothPlastic then
					p.Material = Enum.Material.Fabric
					p:SetAttribute("WasShiny31", true)
					n += 1
				end
			end
		end
	end
	return n .. " meshes are matte now"
end
function F.sign()
	local home = workspace.Yangon1to1.Parks:FindFirstChild("ThanlwinRoad")
	local post
	for _, d in home:GetDescendants() do
		if d.Name == "SignPost" and (d:IsA("BasePart") or d:IsA("Model")) then
			local q = d:GetPivot().Position
			if math.abs(q.X - 31622) < 26 and math.abs(q.Z - 31635) < 26 then post = d break end
		end
	end
	if not post then return "no SignPost near 31622, 31635" end
	local from = post:GetPivot().Position
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { home }
	local X, Z = 31639, 31669 -- pavement corner south of the side street at z 31651; clear of both carriageways
	local a, b = workspace:Raycast(Vector3.new(from.X, 90, from.Z), Vector3.new(0, -40, 0), rp), workspace:Raycast(Vector3.new(X, 90, Z), Vector3.new(0, -40, 0), rp)
	if not a or not b then return "no ground found, nothing moved" end
	local move, n = Vector3.new(X - from.X, b.Position.Y - a.Position.Y, Z - from.Z), 0
	local done = {}
	for _, d in home:GetDescendants() do -- the post, its twin and the plates on them
		if d:IsA("BasePart") and not done[d] and (Vector3.new(d.Position.X, 0, d.Position.Z) - Vector3.new(from.X, 0, from.Z)).Magnitude < 7 and math.max(d.Size.X, d.Size.Y, d.Size.Z) < 16 and d.Position.Y > a.Position.Y then
			done[d] = true
			d:SetAttribute("WasAt31", d.CFrame)
			d.CFrame += move
			n += 1
		end
	end
	return ("%d sign pieces from %.0f, %.0f to %d, %d (ground there: %s)"):format(n, from.X, from.Z, X, Z, b.Instance:GetFullName())
end
function F.undo()
	local n = 0
	for _, d in workspace.Yangon1to1:GetDescendants() do
		if d:GetAttribute("WasShiny31") then d.Material = Enum.Material.SmoothPlastic d:SetAttribute("WasShiny31", nil) n += 1 end
		if d:GetAttribute("WasAt31") then d.CFrame = d:GetAttribute("WasAt31") d:SetAttribute("WasAt31", nil) n += 1 end
	end
	return n .. " back"
end
return F
