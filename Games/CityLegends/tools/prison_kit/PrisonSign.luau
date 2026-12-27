--[[
	PrisonSign (Studio, Edit; 27 Dec 2026): the emergency-exit lamps. The "invisible tutorial" test: without any hint three blind judges
	turned to the stairs, but only 35-40 of 100 sure, because the stairs and the lit canteen door pulled equally.
	Mesh: build_sign.py -> PrisonSign.glb -> asset 92869575930179, inserted as ServerStorage.PrisonHold_Sign. Picture: exit_sign.py -> 137702044084115.
	Emergency lamps have a battery: they stay lit in the blackout (no tag PrisonLight / DayOff).
]]
local CollectionService = game:GetService("CollectionService")
local F = CFrame.fromMatrix(Vector3.new(35546.8125, 35.9, 27792.5781), Vector3.new(0.784428239, 0, 0.620219648), Vector3.yAxis, Vector3.new(-0.620219648, 0, 0.784428239)) -- (PrisonData.Frame)
local home = workspace.Yangon1to1.Prison.InsideCells
local held = game.ServerStorage:FindFirstChild("PrisonHold_Sign")
local lamp = held and held:FindFirstChild("ExitSign", true) or home:FindFirstChild("ExitSign1")
assert(lamp, "insert 92869575930179 as ServerStorage.PrisonHold_Sign first")
lamp = lamp:Clone()
for _, d in home:GetChildren() do
	if d.Name:match("^ExitSign") then
		d:Destroy()
	end
end
-- the mesh's box: the lamp's middle is not the box's middle (the tubes): 7.2 wide, from -1.75 to 3.65 high
local MID = Vector3.new(0, (3.65 - 1.75) / 2, 0)
local out = {}
for i, at in { F * CFrame.new(-318, 23.75, 156) * CFrame.Angles(0, math.rad(90), 0) } do -- over the middle stair, seen from the cells and from the landing
	local p = lamp:Clone()
	p.Name = "ExitSign" .. i
	p.Material, p.MaterialVariant, p.Color, p.TextureID = Enum.Material.Metal, "YgnSteelPainted", Color3.new(1, 1, 1), ""
	p.CFrame = at * CFrame.new(MID)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = home
	local face = Instance.new("Part")
	face.Name, face.Size, face.CFrame, face.Transparency = "ExitSignFace" .. i, Vector3.new(6.52, 2.82, 0.62), at, 1
	face.Anchored, face.CanCollide, face.CanQuery, face.CanTouch, face.CastShadow = true, false, false, false, false
	for _, side in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local g = Instance.new("SurfaceGui")
		g.Name, g.Face, g.SizingMode, g.PixelsPerStud = side.Name, side, Enum.SurfaceGuiSizingMode.PixelsPerStud, 60
		g.LightInfluence, g.Brightness, g.MaxDistance = 0, 1.5, 250
		local pic = Instance.new("ImageLabel")
		pic.Size, pic.BackgroundTransparency, pic.Image = UDim2.fromScale(1, 1), 1, "rbxassetid://137702044084115"
		pic.Parent = g
		g.Parent = face
	end
	local l = Instance.new("PointLight")
	l.Range, l.Brightness, l.Color, l.Shadows = 18, 1.1, Color3.fromRGB(130, 255, 190), false
	CollectionService:AddTag(l, "LODLight")
	l.Parent = face
	face.Parent = home
	table.insert(out, ("%s size %s"):format(p.Name, tostring(p.Size)))
end
return table.concat(out, " ")
