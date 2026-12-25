-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- SMALL FAULTS (25 Dec, list in Progress/2026-12-25 Everything before the publish.md; switch SmallFixes). Off = as before
local PATCH = {
	{ S.Config.GlowUI, {
		{ "	IconShop = ", "	SmallFixes = false, -- (25 Dec) VIP gift says what it gave, WRESTLE says what to do, the Frost Titan's own picture\n	IconShop = " },
	} },
	-- VIP DAILY GIFT gave no message: every toast is muted (Notify.Reward does nothing), so the words never came. One line in the hint band, once the player is in the game and the band is free
	{ S.UI.Notify, {
		{ "UIBus.GeneticsVisible.Event:Connect(function(visible)\n", [[
-- (25 Dec) a gift given at the join: one line, after PLAY, when the band and the screen are free
function Notify.Gift(text: string)
	task.spawn(function()
		local player = Players.LocalPlayer
		local untilT = os.clock() + 600
		while os.clock() < untilT do
			task.wait(0.5)
			if player:GetAttribute("MenuPlayed") == true and not held and not player:GetAttribute("WindowOpen") and not player:GetAttribute("LiftHud")
				and not UIBus.TopBusy("Toast") and not UIBus.MomentOn() and (not bandText or bandText.Text == "") then
				showBand(text)
				return
			end
		end
	end)
end

UIBus.GeneticsVisible.Event:Connect(function(visible)
]] },
	} },
	{ C.BoostsClient, {
		{ "		Notify.Reward(\"VIP DAILY GIFT\", words, \"star\", Colors.Gold, \"QuestClaim\", \"vipgift\")\n", [[
		Notify.Reward("VIP DAILY GIFT", words, "star", Colors.Gold, "QuestClaim", "vipgift")
		if require(game:GetService("ReplicatedStorage").Shared.Config.GlowUI).On("SmallFixes") then -- (25 Dec: toasts are muted, so nobody was told)
			Notify.Gift("VIP gift: " .. (if info.item then "+" .. tostring(info.count or 1) .. " " .. tostring(info.text) else "+" .. tostring(info.rolls or 1) .. " free trainer roll"))
		end
]] },
	} },
	-- WRESTLE was grey without a reason when nobody sits at a table: the button now says what to do
	{ C.ArmLadderClient, {
		{ "elseif rung.kind == \"boss\" then \"Challenge\" elseif cleared then \"Rematch\" else \"Wrestle\")", "elseif not canGo and require(Shared.Config.GlowUI).On(\"SmallFixes\") then \"Sit at a table\"\n		elseif rung.kind == \"boss\" then \"Challenge\" elseif cleared then \"Rematch\" else \"Wrestle\")" },
	} },
	-- day 24 opened with a trophy: the skin's own picture (the one on the Prizes page)
	{ C.AdventClient, {
		{ "	if r.unlock then return \"trophy\" end\n", "	if r.unlock then\n		local own = Advent.ShopById[r.unlock]\n		return if own and own.image and require(Shared.Config.GlowUI).On(\"SmallFixes\") then own.image else \"trophy\"\n	end\n" },
	} },
	-- words under 12 px on the smallest phone: the tiles at the top right, and the stamina numbers
	{ S.UI.TopBar, { { "Label = 0.22, LabelBottom = 0.05 }", "Label = 0.26, LabelBottom = 0.04 }" } } },
	{ S.UI.HudBottom, {
		{ "Text = \"0\", Font = \"Number\", TextSize = 12,", "Text = \"0\", Font = \"Number\", TextSize = 14," },
		{ "Text = \"/ 100\", Font = \"Number\", TextSize = 12,", "Text = \"/ 100\", Font = \"Number\", TextSize = 14," },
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
