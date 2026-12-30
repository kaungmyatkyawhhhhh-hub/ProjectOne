--[[ Small repairs from real photos (30 Dec 2026). Studio, Edit; run() again replaces its own parts, undo() takes them out.
	Novotel: the low white compound wall and the trees behind it, north of the gate (photos of December 2026: Pyay Road southbound).
	Sedona: the round bay under the big roof is green glass, not concrete (colour before: attribute Was30). ]]
local M = {}
local Y = workspace.Yangon1to1
local function part(f, name, size, cf, color, mat, var)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.Size, p.CFrame, p.Color, p.Material, p.MaterialVariant = name, true, size, cf, color, mat, var
	p.TopSurface, p.BottomSurface, p.CanTouch = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth, false
	p.Parent = f
	return p
end
function M.undo()
	local n = Y.Landmarks.NovotelYangonMax:FindFirstChild("Wall30")
	if n then n:Destroy() end
end
function M.run()
	M.undo()
	local f = Instance.new("Folder")
	f.Name = "Wall30"
	local a, b = Vector3.new(27517.3, 59.5, 29806), Vector3.new(27529.3, 60.0, 29850)
	local n = 5
	local white, foot = Color3.fromRGB(205, 201, 192), Color3.fromRGB(150, 146, 138)
	local R, V = Enum.Material.Plaster, "YgnRenderStained"
	for i = 0, n do
		local c = a:Lerp(b, i / n)
		local look = CFrame.lookAt(c, Vector3.new(b.X, c.Y, b.Z) + (b - a) * 0.01)
		part(f, "Pillar", Vector3.new(1.3, 7.4, 1.3), look * CFrame.new(0, 2.2, 0), white, R, V)
		part(f, "Cap", Vector3.new(1.7, 0.35, 1.7), look * CFrame.new(0, 6.08, 0), foot, R, V)
		if i < n then
			local d = a:Lerp(b, (i + 1) / n)
			local len = (d - c).Magnitude - 1.3
			local mid = CFrame.lookAt((c + d) / 2, d)
			part(f, "Wall", Vector3.new(0.6, 6.2, len), mid * CFrame.new(0, 1.6, 0), white, R, V)
			part(f, "Foot", Vector3.new(0.9, 2.6, len), mid * CFrame.new(0, -0.6, 0), foot, R, V)
		end
	end
	local src
	for _, p in Y.Landmarks.MyanmarCentre.Front29:GetDescendants() do
		if p:IsA("MeshPart") and p.Name == "Tree" then src = p break end
	end
	for _, t in { { 27508, 29818, 25, 40 }, { 27516, 29842, 22, 200 } } do
		local p = src:Clone()
		p.Size = src.Size * (t[3] / src.Size.Y)
		p.CFrame = CFrame.new(t[1], 57 + p.Size.Y / 2 - 0.6, t[2]) * CFrame.Angles(0, math.rad(t[4]), 0)
		p.Parent = f
	end
	f.Parent = Y.Landmarks.NovotelYangonMax
	return "wall " .. #f:GetChildren()
end
return M
