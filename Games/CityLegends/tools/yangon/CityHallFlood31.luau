-- CityHallFlood31 (Edit, 31 Dec 2026): nine warm floodlights at the foot of City Hall's front, on at night only (tag DayOff, WorldFx),
-- off far away (LODLight), no shadows, not in low-end mode. go(true) = take them out.
local W = {}
function W.go(back)
	local lm = workspace.Yangon1to1.Landmarks
	local old = lm:FindFirstChild("CityHallFlood31")
	if old then old:Destroy() end
	if back then return "out" end
	local f = Instance.new("Folder")
	f.Name = "CityHallFlood31"
	for i = -4, 4 do
		local x = 36306.1 + i * 36
		local p = Instance.new("Part")
		p.Name = "Flood"
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Transparency = 1
		p.Size = Vector3.one
		p.CFrame = CFrame.lookAt(Vector3.new(x, 22, 45058), Vector3.new(x, 62, 45036))
		local s = Instance.new("SpotLight")
		s.Face, s.Range, s.Angle, s.Brightness, s.Shadows = Enum.NormalId.Front, 60, 100, 3.2, false
		s.Color = Color3.fromRGB(255, 214, 160)
		s.Enabled = false
		s:AddTag("DayOff")
		s:AddTag("LODLight")
		s.Parent = p
		p.Parent = f
	end
	f.Parent = lm
	return "9 floods"
end
return W
