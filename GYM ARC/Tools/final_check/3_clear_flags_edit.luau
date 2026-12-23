-- EDIT, straight after Play has started, and again at the very end.
-- DarkOutfit was set only for my second check. In the FINAL check it may be meant to stay on: then set this to false.
local CLEAR_OUTFIT = false
if CLEAR_OUTFIT then game:GetService("ReplicatedStorage"):SetAttribute("DarkOutfit", nil) end
local left = {}
for _, s in ipairs({ workspace, game:GetService("ReplicatedStorage"), game:GetService("Lighting") }) do
	for k in pairs(s:GetAttributes()) do if string.match(k, "^Test%u") then s:SetAttribute(k, nil) table.insert(left, k) end end
end
return "cleared: " .. table.concat(left, ", ") .. " | DarkOutfit " .. tostring(game:GetService("ReplicatedStorage"):GetAttribute("DarkOutfit")) .. " | FreshPlayer " .. tostring(workspace:GetAttribute("FreshPlayer"))
