-- BodyAudit (7 Dec 2026, skin-textures): MapAudit-style flicker / overlap check for a character body (Play, Client).
-- Flags: (1) two skin pieces with the same size and position (a doubled piece z-fights); (2) more than one
-- SurfaceAppearance on a part (two skins fighting); (3) a SkinStage on a part that is not drawn (transparent);
-- (4) visible parts whose bounding boxes are near-identical (|pos| < 0.02 and |size| < 0.02): doubled geometry.
local model = game:GetService("Players").LocalPlayer.Character
local parts, lines = {}, {}
for _, d in ipairs(model:GetDescendants()) do
	if d:IsA("BasePart") and d.Transparency < 1 and d.Name ~= "HumanoidRootPart" then table.insert(parts, d) end
end
for _, p in ipairs(parts) do
	local n = 0
	for _, c in ipairs(p:GetChildren()) do if c:IsA("SurfaceAppearance") then n += 1 end end
	if n > 1 then table.insert(lines, "2 SAs: " .. p:GetFullName()) end
end
for _, d in ipairs(model:GetDescendants()) do
	if d:IsA("SurfaceAppearance") and d.Parent:IsA("BasePart") and d.Parent.Transparency >= 1 then
		table.insert(lines, "SA on hidden part: " .. d.Parent:GetFullName())
	end
end
for i = 1, #parts do
	for j = i + 1, #parts do
		local a, b = parts[i], parts[j]
		if (a.Position - b.Position).Magnitude < 0.02 and (a.Size - b.Size).Magnitude < 0.02
			and (a.CFrame.LookVector - b.CFrame.LookVector).Magnitude < 0.01 then
			table.insert(lines, ("doubled: %s | %s"):format(a.Name, b.Name))
		end
	end
	if i % 200 == 0 then task.wait() end
end
return ("%d visible parts checked; %d lines%s"):format(#parts, #lines, if #lines > 0 then ":\n" .. table.concat(lines, "\n") else " (clean)")
