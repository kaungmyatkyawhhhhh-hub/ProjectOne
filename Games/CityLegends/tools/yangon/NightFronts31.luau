-- NightFronts31 (Edit, 31 Dec 2026): lamps for two fronts that were black at night (judge 3): seven warm floodlights at the foot of
-- Yangon Central Station and two small ones over the Rider Auto letters beside Optima. On at night only (tag DayOff, WorldFx),
-- off far away (LODLight), no shadows, not in low-end mode. go(true) = take them out.
local V = Vector3.new
local W = {}
local function lamp(f, from, to, range, angle, bright, color)
	local p = Instance.new("Part")
	p.Name = "Flood"
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Transparency, p.Size, p.CFrame = 1, Vector3.one, CFrame.lookAt(from, to)
	local s = Instance.new("SpotLight")
	s.Face, s.Range, s.Angle, s.Brightness, s.Shadows = Enum.NormalId.Front, range, angle, bright, false
	s.Color, s.Enabled = color, false
	s:AddTag("DayOff")
	s:AddTag("LODLight")
	s.Parent = p
	p.Parent = f
end
function W.go(back: boolean?): string
	local lm = workspace.Yangon1to1.Landmarks
	local old = lm:FindFirstChild("NightFronts31")
	if old then old:Destroy() end
	if back then return "out" end
	local f = Instance.new("Folder")
	f.Name = "NightFronts31"
	local warm, white = Color3.fromRGB(255, 208, 150), Color3.fromRGB(255, 240, 222)
	for _, l in { { 36580, 42694 }, { 36625, 42697 }, { 36670, 42693 }, { 36820, 42680 }, { 36880, 42708 }, { 36940, 42686 }, { 37030, 42704 } } do
		lamp(f, V(l[1], 27, l[2] - 17), V(l[1], 66, l[2]), 60, 105, 2.4, warm)
	end
	lamp(f, V(31638.5, 93.5, 31574), V(31644.6, 88.6, 31574), 14, 110, 2, white)
	lamp(f, V(31638.5, 93.5, 31564), V(31644.6, 88.6, 31564), 14, 110, 2, white)
	f.Parent = lm
	return #f:GetChildren() .. " lamps"
end
return W
