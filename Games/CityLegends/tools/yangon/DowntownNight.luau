--[[
	DowntownNight (26 Dec 2026): the eight downtown landmarks at night. Their layer "NIT" lit EVERY window as one flat
	strong-yellow Neon sheet. Offices, courts, churches and the closed market are dark at night: the layer goes (tag
	FacadeNight off, invisible, attribute Night26Dec = "off"), the dark glass behind it stays. The Strand (a hotel) keeps it,
	in a warm lamp tone (later that day NightRooms.luau gave it single lit rooms instead). City Hall's wash lights go from 2.2 to 0.9: its walls are white now, not cream.
	Run in Edit. Undo: RUN = "undo".
]]
local L = workspace.Yangon1to1.Landmarks
local RUN = "apply"
local n, w = 0, 0
for _, p in L:GetDescendants() do
	if p:IsA("BasePart") and p.Name == "NIT" then
		if RUN == "undo" then
			p:AddTag("FacadeNight")
			p.Color = Color3.fromRGB(202, 196, 186)
			p:SetAttribute("Night26Dec", nil)
		elseif p:FindFirstAncestor("strand_hotel") then
			p.Color = Color3.fromRGB(116, 128, 150)
		else
			p:RemoveTag("FacadeNight")
			p.Transparency = 1
			p:SetAttribute("Night26Dec", "off")
		end
		n += 1
	end
end
for _, l in L.IrlNight21Nov.CityHall:GetDescendants() do
	if l:IsA("SurfaceLight") and l.Parent.Name == "Wash" then
		l.Brightness = if RUN == "undo" then 2.2 else 0.9
		w += 1
	end
end
return RUN .. ": " .. n .. " night layers, " .. w .. " wash lights"
