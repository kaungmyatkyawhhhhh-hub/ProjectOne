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
