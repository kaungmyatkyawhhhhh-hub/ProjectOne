--[[
	KabaAyePlaza (Studio, Edit; 26 Dec 2026): the raised flat round Kaba Aye Pagoda was dry grass; the satellite picture of
	2026 shows a pale tiled plaza. One round slab with a clean edge; the ground under it is paving too, so no grass pokes out.
	Undo: destroy Landmarks.KabaAye.Plaza, and the same loop with the two materials swapped.
]]
local T = workspace.Terrain
local C, R = Vector3.new(34620, 76, 17804), 116
for x = -R, R - 8, 8 do
	local h = math.floor(math.sqrt(R * R - (x + 4) * (x + 4)) / 4) * 4
	if h > 8 then
		local reg = Region3.new(Vector3.new(C.X + x, 72, C.Z - h), Vector3.new(C.X + x + 8, 84, C.Z + h)):ExpandToGrid(4)
		T:ReplaceMaterial(reg, 4, Enum.Material.Grass, Enum.Material.Pavement)
	end
	if x % 64 == 0 then
		task.wait()
	end
end
local ka = workspace.Yangon1to1.Landmarks.KabaAye
local old = ka:FindFirstChild("Plaza")
if old then
	old:Destroy()
end
local p = Instance.new("Part")
p.Name = "Plaza"
p.Shape = Enum.PartType.Cylinder
p.Anchored = true
p.CastShadow = false
p.Size = Vector3.new(1.4, 230, 230) -- (the ground is flat, y 78.0, up to 112 studs from the middle)
p.CFrame = CFrame.new(34621.9, 78.35 - 0.7, 17802.7) * CFrame.Angles(0, 0, math.rad(90))
p.Material = Enum.Material.Pavement
p.MaterialVariant = "YgnPaversMall"
p.Color = Color3.fromRGB(200, 205, 214)
p.Parent = ka
return "Kaba Aye plaza paved"
