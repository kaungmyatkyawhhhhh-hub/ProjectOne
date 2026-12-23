-- EDIT, straight after Play has started, and again at the very end.
-- Second check: set CLEAR_OUTFIT to true (I switched DarkOutfit on only for my Play). Final check: leave it false, the switch stays as the coordinator decided.
local CLEAR_OUTFIT = false
if CLEAR_OUTFIT then game:GetService("ReplicatedStorage"):SetAttribute("DarkOutfit", nil) end
local left = {}
for _, s in ipairs({ workspace, game:GetService("ReplicatedStorage"), game:GetService("Lighting") }) do
	for k in pairs(s:GetAttributes()) do if string.match(k, "^Test%u") then s:SetAttribute(k, nil) table.insert(left, k) end end
end
return "cleared: " .. table.concat(left, ", ") .. " | DarkOutfit " .. tostring(game:GetService("ReplicatedStorage"):GetAttribute("DarkOutfit")) .. " | FreshPlayer " .. tostring(workspace:GetAttribute("FreshPlayer"))
