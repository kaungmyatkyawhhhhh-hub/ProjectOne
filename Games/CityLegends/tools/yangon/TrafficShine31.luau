-- TrafficShine31 (Edit, 31 Dec 2026): the four common street cars (taxi, van, bus, small truck) get the new shared picture without
-- people painted behind the glass (1 Jan 2027, owner), and its shine maps (tools/traffic_cars/build.py: make_atlas, shine_maps). go(true) = back.
local W = {}
local OLD = "rbxassetid://133757648423751"
local C, R, M = "rbxassetid://81007806930117", "rbxassetid://118650776537236", "rbxassetid://71791607658672"
function W.go(back)
	local n = 0
	for _, name in { "Traffic_A_probox", "Traffic_C_hiace", "Traffic_D_ybs", "Traffic_H_carry" } do
		for _, d in game.ReplicatedStorage.TrafficModels[name]:GetDescendants() do
			if d:IsA("MeshPart") and d.TextureID ~= "" then
				d.TextureID = if back then OLD else C
				local wheel = not string.find(d.Name, "Detail")
				local sa = d:FindFirstChildOfClass("SurfaceAppearance")
				if wheel and back then
					if sa then sa:Destroy() end
				else
					if not sa then
						sa = Instance.new("SurfaceAppearance")
						sa.Name = "Shine"
						sa.Parent = d
					end
					sa.ColorMap = if back then OLD else C
					sa.RoughnessMap = if back then "" else R
					sa.MetalnessMap = if back then "" else M
				end
				n += 1
			end
		end
	end
	return n .. " pieces"
end
return W
