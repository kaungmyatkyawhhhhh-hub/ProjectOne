--[[ CalmWalls (Studio, Edit; 29 Dec 2026): the building shells' wall colours greyed like YangonKitData.CALM, and the lanes' new surface.
A shell keeps 0.45 of its colour's strength, value x 0.95 (undo: strength / 0.45, value / 0.95). return M.apply() / M.undo() ]]
local M = {}
local LANE = { new = { 90419623491103, 105059456429746, 105552009326267 }, old = { 135180145496766, 114772951342659 } }
local function shells(k, v2)
	local n = 0
	for _, p in workspace.Yangon1to1:GetDescendants() do
		if p:IsA("BasePart") and string.sub(p.Name, 1, 2) == "KW" then
			local h, s, v = p.Color:ToHSV()
			p.Color = Color3.fromHSV(h, math.min(s * k, 1), math.min(v * v2, 1))
			n += 1
			if n % 2000 == 0 then
				task.wait()
			end
		end
	end
	return n
end
local function roads(name, c)
	for _, p in workspace.Yangon1to1.Roads.Meshes:GetDescendants() do
		if p.Name == name then
			p.Color = c
		end
	end
end
function M.apply()
	if workspace:GetAttribute("Calm29") then
		return "already"
	end
	workspace:SetAttribute("Calm29", true)
	local mv = game:GetService("MaterialService"):FindFirstChild("YgnLaneConcrete", true)
	mv:SetAttribute("OldRough", mv.RoughnessMap)
	mv.ColorMap, mv.NormalMap, mv.RoughnessMap = "rbxassetid://" .. LANE.new[1], "rbxassetid://" .. LANE.new[2], "rbxassetid://" .. LANE.new[3]
	roads("RMeshRC", Color3.fromRGB(172, 170, 167)) -- was 158,155,149
	roads("RMeshP", Color3.fromRGB(176, 173, 167)) -- was 176,171,161
	return shells(0.45, 0.95) .. " shells"
end
function M.undo()
	workspace:SetAttribute("Calm29", nil)
	local mv = game:GetService("MaterialService"):FindFirstChild("YgnLaneConcrete", true)
	mv.ColorMap, mv.NormalMap, mv.RoughnessMap = "rbxassetid://" .. LANE.old[1], "rbxassetid://" .. LANE.old[2], mv:GetAttribute("OldRough")
	roads("RMeshRC", Color3.fromRGB(158, 155, 149))
	roads("RMeshP", Color3.fromRGB(176, 171, 161))
	return shells(1 / 0.45, 1 / 0.95) .. " shells back"
end
return M
