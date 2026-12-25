-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- (25 Dec) TRAINER AGENCY: the bottom trainers hung out of the window and the "GUARANTEED IN" bar covered their chances, on every screen size.
-- Since 14 Dec the content starts 40 px lower (the pool buttons) but kept its old height. Now its height goes with it, on both tabs.
local PATCH = {
	{ C.TrainerClient, {
		{ "		body.Position = UDim2.fromOffset(14, Kit.TitleHeight)\n", "		body.Position, body.Size = UDim2.fromOffset(14, Kit.TitleHeight), UDim2.new(1, -28, 1, -Kit.TitleHeight - 14)\n" },
		{ "		body.Position = UDim2.fromOffset(14, AGENCY_TOP)\n", "		body.Position, body.Size = UDim2.fromOffset(14, AGENCY_TOP), UDim2.new(1, -28, 1, -AGENCY_TOP - 14) -- (25 Dec: the height too; the bottom trainers hung out of the window, under the pity bar)\n" },
	} },
}
local bad, ready = {}, {}
for _, item in ipairs(PATCH) do
	local where, src = item[1], item[1].Source
	for i, p in ipairs(item[2]) do
		local a, b = string.find(src, p[1], 1, true)
		if not a then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": not found")
		elseif string.find(src, p[2], 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": already in")
		elseif string.find(src, p[1], b + 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": found twice")
		else src = string.sub(src, 1, a - 1) .. p[2] .. string.sub(src, b + 1) end
	end
	local ok, err = loadstring(src)
	if not ok then table.insert(bad, where:GetFullName() .. ": " .. tostring(err)) end
	table.insert(ready, { where, src })
end
if #bad > 0 then return "NOTHING WRITTEN\n" .. table.concat(bad, "\n") end
for _, r in ipairs(ready) do
	-- (a script over 200,000 letters cannot be set through .Source)
	if #r[2] >= 200000 then game:GetService("ScriptEditorService"):UpdateSourceAsync(r[1], function() return r[2] end) else r[1].Source = r[2] end
end
return "patched " .. #ready .. " scripts"
