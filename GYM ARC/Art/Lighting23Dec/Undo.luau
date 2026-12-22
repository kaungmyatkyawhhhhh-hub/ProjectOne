-- Undo of the 23 Dec lighting pass (v4706 -> the v4703 look). Run in Edit. The lamp fix (LightAreaClient / GymLightsClient) stays.
for _, r in ipairs({ workspace.Gym, workspace.ProGym, workspace.Town }) do
	for _, p in ipairs(r:GetDescendants()) do
		local c = p:GetAttribute("PreLight23Dec")
		if c then
			if p:IsA("Decal") then p.Color3 = c else p.Color = c end
			p:SetAttribute("PreLight23Dec", nil)
			local v = p:GetAttribute("PreLightVariant23Dec")
			if v then p.MaterialVariant = v p:SetAttribute("PreLightVariant23Dec", nil) end
		end
	end
	task.wait()
end
local m = game.StarterPlayer.StarterPlayerScripts.GymMoodClient
local s, n = m.Source:gsub("exposure = 0%.65", "exposure = 0.95")
assert(n == 7, "expected 7 boxes, got " .. n)
m.Source = s
game.Lighting.ExposureCompensation = 0.70
