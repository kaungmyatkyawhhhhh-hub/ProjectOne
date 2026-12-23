-- EDIT, straight after Play has started, and again at the very end.
local left = {}
for _, s in ipairs({ workspace, game:GetService("ReplicatedStorage"), game:GetService("Lighting") }) do
	for k in pairs(s:GetAttributes()) do if string.match(k, "^Test%u") then s:SetAttribute(k, nil) table.insert(left, k) end end
end
return "cleared: " .. table.concat(left, ", ") .. " | FreshPlayer " .. tostring(workspace:GetAttribute("FreshPlayer"))
