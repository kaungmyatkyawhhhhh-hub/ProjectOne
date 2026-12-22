-- UndoA: one step back to v4706 (Edit). Colours, lamps, painted light, mood script, Studio Lighting.
local k = 0
for _, root in ipairs({ workspace.Gym, workspace.ProGym, workspace.Town, game.Lighting }) do
	local list = root:GetDescendants() table.insert(list, root)
	for i, d in ipairs(list) do
		if i % 2000 == 0 then task.wait() end
		for a, v in pairs(d:GetAttributes()) do
			if a == "PreA_PM" then d:SetAttribute("PhoneMidtone", v) d:SetAttribute(a, nil) k += 1
			elseif a == "PreAttr_BakeT" then d:SetAttribute("BakeT", v) d:SetAttribute(a, nil) k += 1
			elseif a:sub(1, 5) == "PreA_" then d[a:sub(6)] = v d:SetAttribute(a, nil) k += 1 end
		end
	end
end
local w = workspace.Gym:FindFirstChild("WarmLight") if w then w:Destroy() end
game.StarterPlayer.StarterPlayerScripts.GymMoodClient.Source = game.ServerStorage.Lighting_v4706.GymMoodClient_v4706.Source
return "undone " .. k
