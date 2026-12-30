--[[ BakedWalls30 (Edit), 31 Dec 2026. Roblox ignores a mesh's corner colours (baked soft shadow, soot, red domes) while a SurfaceAppearance sits
on it. Walls need that shadow more than a normal map, so they get the plain picture instead: shading shows, two pictures less in memory.
Run after a building's own go():  loadstring(text)()()   Glass, gold and lit windows keep their SurfaceAppearance. Run twice = harmless.
Not for a mesh whose picture has see-through holes. ]]
local WALLS = {
	CityHall30 = "WAL PAN ORN ROF", HighCourt30 = "BRK ORN ROF CRMA CRMB", DiamondInya30 = "GRY POD", InnoCity30 = "GRY POD", Ring30 = "WHT SHP",
	Shwedagon30 = "", Bogyoke30 = "",
}
return function(more)
	local AS, out = game:GetService("AssetService"), {}
	for k, v in pairs(more or {}) do WALLS[k] = v end
	for _, m in ipairs(workspace.Yangon1to1.Landmarks:GetDescendants()) do
		local names = m:IsA("Model") or m:IsA("Folder")
		names = names and WALLS[m.Name]
		if names then
			for _, d in ipairs(m:GetDescendants()) do
				local s = d:IsA("MeshPart") and string.find(" " .. names .. " ", " " .. d.Name .. " ", 1, true) and d:FindFirstChildOfClass("SurfaceAppearance")
				if s then
					local em = AS:CreateEditableMeshAsync(d.MeshContent)
					local n, sum = 0, 0
					for _, id in ipairs(em:GetColors()) do
						local c = em:GetColor(id)
						n, sum = n + 1, sum + (c.R + c.G + c.B) / 3
					end
					em:Destroy()
					if n > 1 then
						d.TextureID, d.Material, d.MaterialVariant, d.Color = s.ColorMap, Enum.Material.SmoothPlastic, "", if m.Name == "CityHall30" and d.Name ~= "ROF" then Color3.fromRGB(214, 216, 214) elseif m.Name == "HighCourt30" and d.Name == "ROF" then Color3.fromRGB(196, 186, 184) else Color3.new(1, 1, 1) -- (31 Dec: the court roof read as pink. City Hall burned out white in the sun)
						s:Destroy()
					end
					table.insert(out, string.format("%s.%s %d colours, mean %.2f", m.Name, d.Name, n, sum / math.max(n, 1)))
				end
			end
		end
	end
	return #out .. " walls\n" .. table.concat(out, "\n")
end
