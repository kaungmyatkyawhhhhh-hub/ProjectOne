--[[ Traffic cars, 31 Dec 2026 (Studio, Edit). Run again after a traffic model is replaced: return loadstring(this text)()
Seen by eye: the traffic Chaser had no side windows, blank white headlights and white rims. Cause of the windows: RenderFidelity Automatic,
Roblox swaps a small glass mesh for a simplified copy with panes missing, also up close. Every glass and lamp piece must be Precise. ]]
local n = 0
for _, m in game.ReplicatedStorage.TrafficModels:GetChildren() do
	for _, d in m:GetDescendants() do
		if d:IsA("MeshPart") and d.RenderFidelity ~= Enum.RenderFidelity.Precise then
			local l = d.Name:lower()
			for _, w in { "seethrough", "window", "glass", "lamp", "lens", "wnd" } do
				if l:find(w, 1, true) then
					d.RenderFidelity = Enum.RenderFidelity.Precise
					n += 1
					break
				end
			end
		end
	end
end
local LOOK = { -- the Chaser: its flat colour pictures made these parts white
	SeeThrough_Lens_Clear = { Color3.fromRGB(14, 16, 20), 0.88 },
	SeeThrough_Lens_Orange = { Color3.fromRGB(170, 84, 18), 0.12 },
	SeeThrough_Lens_Red = { Color3.fromRGB(120, 10, 14), 0 },
	Rim = { Color3.fromRGB(112, 115, 120), 0 },
}
for _, d in game.ReplicatedStorage.TrafficModels.Traffic_E_toyoka_chaser:GetDescendants() do
	local look = d:IsA("MeshPart") and (LOOK[d.Name] or (d.Name:match("_Rim$") and LOOK.Rim))
	if look then
		if d.TextureID ~= "" then
			d:SetAttribute("OldTex31", d.TextureID)
		end
		d.TextureID, d.Color, d.Material, d.Transparency = "", look[1], Enum.Material.SmoothPlastic, look[2]
	end
end
return n .. " pieces made Precise"
