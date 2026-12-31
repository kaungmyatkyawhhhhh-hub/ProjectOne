--[[ LeafTone31 (31 Dec 2026): the trees standing in the place (Landmarks) take the same darker leaf green as the streamed
kit trees (KD.LEAF): lit leaves were 166,177,87 on screen, real Yangon ones about 100,120,70. go() / go(true) = back. ]]
local W = {}
local IDS = { "77387285317844", "109044795390662", "81524275684229", "113361616960313", "97006102441286", "86989180507805", "83273648541634", "71246075911211" }
local LEAF = { Color3.fromRGB(198, 210, 212), Color3.fromRGB(178, 198, 180), Color3.fromRGB(206, 204, 176), Color3.fromRGB(164, 188, 176) }
function W.go(back: boolean?)
	local n = 0
	for _, s in workspace.Yangon1to1.Landmarks:GetDescendants() do
		if s:IsA("SurfaceAppearance") and s.Parent:IsA("MeshPart") then
			local hit = s:GetAttribute("LeafWas") ~= nil
			for _, id in if hit then {} else IDS do
				hit = hit or string.find(s.ColorMap, id, 1, true) ~= nil
			end
			if hit then
				local was = s:GetAttribute("LeafWas") or s.Color
				if back then
					s.Color = was
					s:SetAttribute("LeafWas", nil)
				else
					local p = s.Parent.Position
					local c = LEAF[(math.floor(p.X) * 7 + math.floor(p.Z) * 13) % #LEAF + 1]
					s:SetAttribute("LeafWas", was)
					s.Color = Color3.new(was.R * c.R, was.G * c.G, was.B * c.B)
				end
				n += 1
			end
		end
	end
	return "leaves " .. n
end
return W
